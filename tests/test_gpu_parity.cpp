// Windows only. Runs the real D3D11 backend and checks it against the CPU
// solver. CI runs this on WARP (Microsoft's software device); pass
// --hardware to use the actual GPU instead.
//
// Exit codes: 0 = pass, 1 = fail, 77 = skipped (no D3D11 device and
// REQUIRE_GPU is not set; CTest reports 77 as "skipped").
#include "fluid_gpu_d3d11.h"
#include "fluid_sph_solver.h"
#include "particle_system.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <random>
#include <string>
#include <vector>

static int g_failures = 0;
#define CHECK(cond, ...)                                                  \
    do {                                                                  \
        if (!(cond)) {                                                    \
            ++g_failures;                                                 \
            std::printf("  FAIL %s:%d  %s  ", __FILE__, __LINE__, #cond); \
            std::printf(__VA_ARGS__);                                     \
            std::printf("\n");                                            \
        }                                                                 \
    } while (0)

static D3D11SolverOptions g_options;

static std::vector<FluidParticle> lattice(unsigned side, float spacing, float y0) {
    std::vector<FluidParticle> v(static_cast<std::size_t>(side) * side * side);
    for (std::size_t i = 0; i < v.size(); ++i) {
        const unsigned ix = i % side, iy = (i / side) % side, iz = i / (side * side);
        v[i] = {(ix - 0.5f * (side - 1)) * spacing, y0 + iy * spacing,
                (iz - 0.5f * (side - 1)) * spacing, 0, 0, 0, 0, 0};
    }
    return v;
}

static std::vector<FluidParticle> random_cloud(unsigned n, float half, unsigned seed) {
    std::mt19937 rng(seed);
    std::uniform_real_distribution<float> u(-half, half);
    std::vector<FluidParticle> v(n);
    for (auto& p : v) p = {u(rng), u(rng), u(rng), 0, 0, 0, 0, 0};
    return v;
}

static std::unique_ptr<IFluidSolver> make_gpu(const FluidSPHConfig& cfg) {
    std::string err;
    auto s = make_d3d11_fluid_solver(cfg, g_options, &err);
    if (!s) {
        std::printf("D3D11 device creation failed: %s\n", err.c_str());
        const char* require = std::getenv("REQUIRE_GPU");
        std::exit(require && *require ? 1 : 77);
    }
    return s;
}

static void test_density() {
    std::printf("GPU density vs CPU\n");
    struct Case { const char* name; std::vector<FluidParticle> p; } cases[] = {
        {"lattice 13^3", lattice(13, 0.12f, 0.0f)},
        {"random 2500", random_cloud(2500, 1.5f, 8)},
    };
    for (auto& c : cases) {
        FluidSPHConfig cfg; cfg.threads = 1;
        auto cpu = make_cpu_fluid_solver(cfg);
        auto gpu = make_gpu(cfg);
        cpu->set_particles(c.p);
        gpu->set_particles(c.p);
        cpu->step(1.0e-6f);
        gpu->step(1.0e-6f);
        CHECK(gpu->last_error()[0] == '\0', "%s: %s", c.name, gpu->last_error());
        const auto& g = gpu->particles();
        double worst = 0.0;
        for (std::size_t i = 0; i < c.p.size(); ++i) {
            const double a = cpu->particles()[i].density, b = g[i].density;
            worst = std::max(worst, std::abs(a - b) / std::max(a, 1e-9));
        }
        std::printf("  %-14s worst relative density error %.2e (%s)\n", c.name, worst, gpu->backend_name());
        CHECK(worst < 1.0e-3, "%s: density error %.2e", c.name, worst);
    }
}

static void test_trajectory() {
    std::printf("GPU trajectory vs CPU (30 frames)\n");
    FluidSPHConfig cfg; cfg.threads = 1;
    const auto init = lattice(10, cfg.particle_spacing, 0.5f);
    auto cpu = make_cpu_fluid_solver(cfg);
    auto gpu = make_gpu(cfg);
    cpu->set_particles(init);
    gpu->set_particles(init);
    std::vector<FluidVec3> pos;
    for (int f = 0; f < 30; ++f) {
        cpu->step(1.0f / 120.0f);
        gpu->step(1.0f / 120.0f);
        gpu->download_positions(pos);  // blocking, keeps the CFL substep choice deterministic
    }
    CHECK(gpu->last_error()[0] == '\0', "%s", gpu->last_error());
    double worst = 0.0;
    for (std::size_t i = 0; i < init.size(); ++i) {
        const auto& c = cpu->particles()[i];
        worst = std::max({worst, (double)std::abs(c.px - pos[i].x), (double)std::abs(c.py - pos[i].y),
                          (double)std::abs(c.pz - pos[i].z)});
    }
    std::printf("  worst position difference %.2e, speed cpu %.3f gpu %.3f, substeps cpu %u gpu %u, gpu step %.2f ms\n",
                worst, cpu->stats().max_speed, gpu->stats().max_speed, cpu->stats().substeps,
                gpu->stats().substeps, gpu->stats().step_ms);
    CHECK(worst < 5.0e-3, "positions diverged by %.2e", worst);
    CHECK(std::abs(cpu->stats().max_speed - gpu->stats().max_speed) < 0.1f, "max speed mismatch");
    CHECK(cpu->stats().substeps == gpu->stats().substeps, "substep count mismatch");
    CHECK(std::abs(cpu->stats().mean_density_ratio - gpu->stats().mean_density_ratio) < 0.03f, "density ratio mismatch");
}

static void test_readback_consistency() {
    std::printf("readback paths agree\n");
    FluidSPHConfig cfg;
    auto gpu = make_gpu(cfg);
    gpu->set_particles(lattice(8, 0.12f, 0.0f));
    for (int i = 0; i < 3; ++i) gpu->step(1.0f / 120.0f);
    std::vector<FluidVec3> pos;
    gpu->download_positions(pos);
    const auto& full = gpu->particles();
    bool same = pos.size() == full.size();
    for (std::size_t i = 0; same && i < pos.size(); ++i)
        same = pos[i].x == full[i].px && pos[i].y == full[i].py && pos[i].z == full[i].pz;
    CHECK(same, "download_positions and particles() disagree");
}

static void test_state_view() {
    std::printf("opaque state view\n");
    FluidSPHConfig cfg;
    auto gpu = make_gpu(cfg);
    gpu->set_particles(lattice(8, 0.12f, 0.0f));
    gpu->step(1.0f / 120.0f);
    const FluidStateView v = gpu->state();
    CHECK(v.kind == FluidStateKind::D3D11Buffer, "GPU state kind");
    CHECK(v.count == 512 && v.stride_bytes == sizeof(FluidParticle), "GPU state size fields");
    CHECK(v.data != nullptr && v.device != nullptr, "GPU state must expose the buffer and its device");
}

// Spin and instance output on the real D3D11 backend vs the CPU solver.
static void test_spin_and_instances() {
    std::printf("GPU spin and instance records vs CPU\n");
    FluidSPHConfig cfg; cfg.threads = 1; cfg.gravity_y = 0.0f;
    auto init = lattice(10, cfg.particle_spacing, 0.0f);
    for (auto& p : init) { p.vx = 2.0f * p.pz; p.vz = -2.0f * p.px; }
    std::vector<FluidRenderState> rs(init.size());
    for (std::size_t i = 0; i < rs.size(); ++i) {
        rs[i].flags = kFluidFlagActive | ((i % 2) ? kFluidFlagObject : 0u);
        rs[i].shape = static_cast<std::uint32_t>(i % 3);
        rs[i].sx = 0.5f; rs[i].sy = 0.75f; rs[i].sz = 1.25f;
    }
    auto cpu = make_cpu_fluid_solver(cfg);
    auto gpu = make_gpu(cfg);
    cpu->set_particles(init); cpu->set_render_state(rs);
    gpu->set_particles(init); gpu->set_render_state(rs);
    std::vector<FluidVec3> pos;
    for (int f = 0; f < 20; ++f) {
        cpu->step(1.0f / 120.0f);
        gpu->step(1.0f / 120.0f);
        gpu->download_positions(pos);  // keep substep choices in lockstep
    }
    CHECK(gpu->last_error()[0] == '\0', "%s", gpu->last_error());
    std::vector<FluidInstance> ci, gi;
    cpu->download_instances(ci);
    gpu->download_instances(gi);
    double worst_q = 0.0, worst_p = 0.0, peak = 0.0;
    bool attrs_same = ci.size() == gi.size();
    for (std::size_t i = 0; attrs_same && i < ci.size(); ++i) {
        worst_q = std::max({worst_q, (double)std::abs(ci[i].qx - gi[i].qx), (double)std::abs(ci[i].qy - gi[i].qy),
                            (double)std::abs(ci[i].qz - gi[i].qz), (double)std::abs(ci[i].qw - gi[i].qw)});
        worst_p = std::max({worst_p, (double)std::abs(ci[i].px - gi[i].px), (double)std::abs(ci[i].pz - gi[i].pz)});
        peak = std::max(peak, (double)std::abs(ci[i].qy));
        attrs_same = ci[i].shape == gi[i].shape && ci[i].flags == gi[i].flags && ci[i].sy == gi[i].sy;
    }
    std::printf("  worst orientation diff %.2e, worst position diff %.2e, peak |q_y| %.3f\n", worst_q, worst_p, peak);
    CHECK(peak > 0.05, "objects did not spin (peak |q_y| %.3f)", peak);
    CHECK(worst_q < 2.0e-3, "orientation diverged by %.2e", worst_q);
    CHECK(worst_p < 5.0e-3, "positions diverged by %.2e", worst_p);
    CHECK(attrs_same, "shape/flags/scale differ between CPU and GPU instance records");

    // Changing attributes between steps must show up in the next readback.
    rs[1].shape = 7; rs[1].sx = 3.0f;
    auto current = gpu->render_state();
    current[1].shape = 7; current[1].sx = 3.0f;
    gpu->set_render_state(current);
    gpu->download_instances(gi);
    CHECK(gi[1].shape == 7 && gi[1].sx == 3.0f, "attribute change not visible in instance readback");
}

static void test_nan_and_bounds() {
    std::printf("GPU NaN recovery\n");
    FluidSPHConfig cfg;
    auto gpu = make_gpu(cfg);
    auto v = lattice(6, 0.12f, 0.0f);
    v[3].px = std::nanf("");
    v[7].vy = INFINITY;
    v[11].px = 50.0f;
    gpu->set_particles(v);
    for (int i = 0; i < 10; ++i) gpu->step(1.0f / 120.0f);
    bool ok = true;
    for (const auto& p : gpu->particles())
        ok &= std::isfinite(p.px + p.py + p.pz + p.vx + p.vy + p.vz) && p.px >= -5.0f && p.px <= 5.0f &&
              p.py >= -5.0f && p.py <= 5.0f && p.pz >= -5.0f && p.pz <= 5.0f;
    CHECK(ok, "non-finite or out-of-bounds particle survived on the GPU");
}

static void test_particle_system_switching() {
    std::printf("ParticleSystem backend switching\n");
    ParticleSystem ps(3000);
    ps.gpu_options() = g_options;
    for (int i = 0; i < 5; ++i) ps.step(1.0f / 120.0f);
    const auto before = ps.positions();
    std::string err;
    const bool ok = ps.set_backend(FluidBackend::GpuD3D11, &err);
    CHECK(ok, "switch to GPU failed: %s", err.c_str());
    if (ok) {
        CHECK(std::strncmp(ps.backend_name(), "d3d11", 5) == 0, "backend name %s", ps.backend_name());
        double worst = 0.0;
        for (std::size_t i = 0; i < before.size(); ++i)
            worst = std::max(worst, (double)std::abs(before[i].y - ps.positions()[i].y));
        CHECK(worst < 1.0e-6, "positions changed across the switch by %.2e", worst);
        for (int i = 0; i < 5; ++i) ps.step(1.0f / 120.0f);
        CHECK(ps.take_error().empty(), "unexpected GPU error");
        std::vector<InstanceGroup> groups;
        ps.build_instances(groups);
        CHECK(!groups.empty() && groups[0].count() == ps.object_count(), "GPU instance groups: %zu objects",
              groups.empty() ? 0 : groups[0].count());
        CHECK(ps.set_backend(FluidBackend::Cpu, &err), "switch back to CPU failed");
        CHECK(ps.count() == 3000 && ps.positions().size() == 3000, "particle count changed");
    }
}

int main(int argc, char** argv) {
    g_options.use_warp = true;
    for (int i = 1; i < argc; ++i)
        if (std::strcmp(argv[i], "--hardware") == 0) g_options.use_warp = false;

    test_density();
    test_trajectory();
    test_readback_consistency();
    test_state_view();
    test_spin_and_instances();
    test_nan_and_bounds();
    test_particle_system_switching();
    std::printf(g_failures ? "\n%d check(s) FAILED\n" : "\nall GPU tests passed\n", g_failures);
    return g_failures ? 1 : 0;
}
