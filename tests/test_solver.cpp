#include "fluid_sph_solver.h"
#include "particle_system.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <random>

static int g_failures = 0;
#define CHECK(cond, ...)                                              \
    do {                                                              \
        if (!(cond)) {                                                \
            ++g_failures;                                             \
            std::printf("  FAIL %s:%d  %s  ", __FILE__, __LINE__, #cond); \
            std::printf(__VA_ARGS__);                                 \
            std::printf("\n");                                        \
        }                                                             \
    } while (0)

static std::vector<FluidParticle> lattice(unsigned side, float spacing, float y0) {
    std::vector<FluidParticle> v(static_cast<std::size_t>(side) * side * side);
    for (std::size_t i = 0; i < v.size(); ++i) {
        const unsigned ix = i % side, iy = (i / side) % side, iz = i / (side * side);
        v[i] = {(ix - 0.5f * (side - 1)) * spacing, y0 + iy * spacing,
                (iz - 0.5f * (side - 1)) * spacing, 0, 0, 0, 0, 0};
    }
    return v;
}

// 1. The default lattice must start near rest density (was ~0.59x before the fix).
static void test_lattice_rest_density() {
    std::printf("lattice rest density\n");
    auto solver = make_cpu_fluid_solver();
    solver->set_particles(lattice(16, solver->config().particle_spacing, 0.0f));
    solver->step(1.0e-6f);
    const auto& p = solver->particles();
    const std::size_t mid = 8 + 8 * 16 + 8 * 16 * 16;
    const float ratio = p[mid].density / solver->config().rest_density;
    CHECK(ratio > 0.9f && ratio < 1.15f, "interior density ratio = %.3f", ratio);
}

// 2. Grid neighbor search (with hash collisions) must match brute force.
static void test_grid_matches_brute_force() {
    std::printf("grid vs brute-force density\n");
    for (unsigned n : {300u, 2500u}) {
        std::mt19937 rng(1234 + n);
        std::uniform_real_distribution<float> u(-1.5f, 1.5f);
        std::vector<FluidParticle> v(n);
        for (auto& p : v) p = {u(rng), u(rng), u(rng), 0, 0, 0, 0, 0};

        FluidSPHConfig cfg;
        cfg.threads = 1;
        auto solver = make_cpu_fluid_solver(cfg);
        solver->set_particles(v);
        solver->step(1.0e-6f);

        const float h = cfg.support_radius, h2 = h * h;
        const double mass = cfg.rest_density * cfg.particle_spacing * cfg.particle_spacing * cfg.particle_spacing;
        const double poly6 = 315.0 / (64.0 * 3.14159265358979 * std::pow(h, 9));
        double worst = 0.0;
        for (unsigned i = 0; i < n; ++i) {
            double sum = 0.0;
            for (unsigned j = 0; j < n; ++j) {
                const double dx = v[i].px - v[j].px, dy = v[i].py - v[j].py, dz = v[i].pz - v[j].pz;
                const double r2 = dx * dx + dy * dy + dz * dz;
                if (r2 < h2) sum += std::pow(h2 - r2, 3);
            }
            const double expected = std::max(sum * mass * poly6, cfg.rest_density * 1e-4);
            const double got = solver->particles()[i].density;
            worst = std::max(worst, std::abs(got - expected) / expected);
        }
        CHECK(worst < 1.0e-3, "n=%u worst relative density error = %.2e", n, worst);
    }
}

// 3. Threaded and single-threaded runs must be bit-identical.
static void test_thread_determinism() {
    std::printf("thread determinism\n");
    FluidSPHConfig a, b;
    a.threads = 1;
    b.threads = 4;
    auto sa = make_cpu_fluid_solver(a);
    auto sb = make_cpu_fluid_solver(b);
    const auto init = lattice(13, a.particle_spacing, 0.5f);  // 2197 particles > parallel threshold
    sa->set_particles(init);
    sb->set_particles(init);
    for (int i = 0; i < 20; ++i) { sa->step(1.0f / 120.0f); sb->step(1.0f / 120.0f); }
    std::size_t mismatches = 0;
    for (std::size_t i = 0; i < init.size(); ++i) {
        const auto &p = sa->particles()[i], &q = sb->particles()[i];
        if (p.px != q.px || p.py != q.py || p.pz != q.pz || p.vx != q.vx || p.vy != q.vy || p.vz != q.vz)
            ++mismatches;
    }
    CHECK(mismatches == 0, "%zu particles differ between 1 and 4 threads", mismatches);
}

// 4. A dropped block stays finite, inside the box, and only mildly compressible.
static void test_drop_stability() {
    std::printf("drop stability\n");
    ParticleSystem ps(3000);
    float worst_ratio = 0.0f;
    for (int f = 0; f < 300; ++f) {  // 2.5 simulated seconds: covers the floor impact
        ps.step(1.0f / 120.0f);
        if (f > 120) worst_ratio = std::max(worst_ratio, ps.stats().mean_density_ratio);
    }
    const auto& cfg = ps.config();
    bool finite = true, inside = true;
    for (const auto& p : ps.positions()) {
        finite &= std::isfinite(p.x + p.y + p.z);
        inside &= p.x >= cfg.bounds_min && p.x <= cfg.bounds_max && p.y >= cfg.bounds_min &&
                  p.y <= cfg.bounds_max && p.z >= cfg.bounds_min && p.z <= cfg.bounds_max;
    }
    CHECK(finite, "non-finite positions");
    CHECK(inside, "particle left the bounds");
    CHECK(worst_ratio < 1.25f, "mean density ratio reached %.3f", worst_ratio);
    CHECK(ps.stats().max_speed < cfg.sound_speed + 1e-3f, "speed exceeded sound speed");
}

// 5. Garbage in must not crash or poison the simulation.
static void test_nan_recovery() {
    std::printf("NaN recovery\n");
    auto solver = make_cpu_fluid_solver();
    auto v = lattice(6, 0.12f, 0.0f);
    v[3].px = std::nanf("");
    v[7].vy = INFINITY;
    solver->set_particles(v);
    for (int i = 0; i < 5; ++i) solver->step(1.0f / 120.0f);
    bool finite = true;
    for (const auto& p : solver->particles()) finite &= std::isfinite(p.px + p.py + p.pz + p.vx + p.vy + p.vz);
    CHECK(finite, "non-finite state survived");
}

// 6. Config handling: auto mass, unknown params, bad bounds.
static void test_config() {
    std::printf("config handling\n");
    ParticleSystem ps(100);
    CHECK(!ps.set_param("nonsense", 1.0f), "unknown param accepted");
    CHECK(!ps.set_param("viscosity", NAN), "NaN param accepted");
    CHECK(ps.set_param("sound_speed", 30.0f), "sound_speed rejected");
    ps.set_bounds(5.0f, -5.0f);
    CHECK(ps.config().bounds_min < ps.config().bounds_max, "inverted bounds accepted");
    ps.set_param("substeps", 100.0f);
    CHECK(ps.config().max_substeps <= 32, "substeps not capped");
}

// 7. Backend switching keeps particles and reports unavailable backends.
static void test_backend_switching() {
    std::printf("backend switching\n");
    ParticleSystem ps(500);
    for (int i = 0; i < 3; ++i) ps.step(1.0f / 120.0f);
    const auto before = ps.positions();
    CHECK(ps.backend() == FluidBackend::Cpu, "should start on the CPU backend");
    CHECK(ps.set_backend(FluidBackend::Cpu), "switching to the active backend must succeed");
#if !defined(_WIN32)
    std::string err;
    CHECK(!ps.set_backend(FluidBackend::GpuD3D11, &err), "D3D11 must be unavailable off Windows");
    CHECK(!err.empty(), "missing error message");
    CHECK(ps.backend() == FluidBackend::Cpu, "backend changed despite failure");
    CHECK(ps.positions().size() == before.size(), "particles lost after failed switch");
#endif
    CHECK(ps.take_error().empty(), "unexpected pending error");

    const FluidStateView view = ps.state();
    CHECK(view.kind == FluidStateKind::CpuArray, "CPU state kind");
    CHECK(view.count == 500 && view.stride_bytes == sizeof(FluidParticle) && view.data != nullptr,
          "CPU state view fields");
}

int main() {
    test_lattice_rest_density();
    test_grid_matches_brute_force();
    test_thread_determinism();
    test_drop_stability();
    test_nan_recovery();
    test_config();
    test_backend_switching();
    std::printf(g_failures ? "\n%d check(s) FAILED\n" : "\nall tests passed\n", g_failures);
    return g_failures ? 1 : 0;
}
