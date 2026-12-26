// Windows only. Runs the real D3D11 backend and checks it against the CPU
// solver. CI runs this on WARP (Microsoft's software device); pass
// --hardware to use the actual GPU instead.
//
// Exit codes: 0 = pass, 1 = fail, 77 = skipped (no D3D11 device and
// REQUIRE_GPU is not set; CTest reports 77 as "skipped").
#include "fluid_sph_common.h"
#include "fluid_gpu_d3d11.h"
#include "fluid_sph_solver.h"
#include "particle_system.h"
#include "terrain_scene.h"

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

static FluidBodyDesc body_sphere(float r, float spacing, float x, float y, float z, float ratio) {
    FluidBodyDesc d; d.spacing = spacing; d.density_ratio = ratio; d.position = {x, y, z};
    const long n = std::max(1L, std::lround(2 * r / spacing));
    for (long k = 0; k < n; ++k) for (long j = 0; j < n; ++j) for (long i = 0; i < n; ++i) {
        const float sx = (i - 0.5f * (n - 1)) * spacing, sy = (j - 0.5f * (n - 1)) * spacing, sz = (k - 0.5f * (n - 1)) * spacing;
        if (sx * sx + sy * sy + sz * sz <= r * r * 1.0001f) d.samples.push_back({sx, sy, sz});
    }
    return d;
}

// Rigid bodies on the D3D11 backend: same results as the CPU solver early on, and the
// physics (sinking, floating, staying in the box) afterwards.
static void test_bodies() {
    std::printf("rigid bodies on the GPU\n");
    FluidSPHConfig cfg; cfg.threads = 1;
    cfg.bounds_min = -0.9f; cfg.bounds_max = 0.9f; cfg.viscosity = 100.0f;
    const auto init = lattice(12, cfg.particle_spacing, -0.89f);
    const auto heavy = body_sphere(0.18f, cfg.particle_spacing, -0.35f, 0.62f, 0.0f, 3.0f);
    const auto light = body_sphere(0.18f, cfg.particle_spacing, 0.35f, 0.62f, 0.1f, 0.3f);
    auto cpu = make_cpu_fluid_solver(cfg);
    cpu->set_particles(init);
    auto gpu = make_gpu(cfg);
    gpu->set_particles(init);
    CHECK(cpu->add_body(heavy) && cpu->add_body(light), "cpu add_body failed");
    CHECK(gpu->add_body(heavy) && gpu->add_body(light), "gpu add_body failed: %s", gpu->last_error());
    CHECK(gpu->bodies().size() == 2 && gpu->body_particle_count() == cpu->body_particle_count() &&
              gpu->particles().size() == cpu->particles().size(), "body bookkeeping differs from the CPU solver");
    std::vector<FluidVec3> pos;
    for (int f = 0; f < 24; ++f) { cpu->step(1.0f / 120.0f); gpu->step(1.0f / 120.0f); gpu->download_positions(pos); }
    double worst = 0.0;
    for (int b = 0; b < 2; ++b) {
        const float* x = &cpu->bodies()[b].px; const float* y = &gpu->bodies()[b].px;
        for (int k = 0; k < 13; ++k) worst = std::max(worst, (double)std::abs(x[k] - y[k]));
    }
    std::printf("  after 0.2 s: worst body state difference %.2e\n", worst);
    CHECK(worst < 2.0e-3, "GPU bodies diverged from the CPU solver by %.2e", worst);
    for (int f = 0; f < 156; ++f) { gpu->step(1.0f / 120.0f); gpu->download_positions(pos); }
    const FluidBodyState h = gpu->bodies()[0], l = gpu->bodies()[1];
    std::printf("  after 1.5 s: heavy y %.3f, light y %.3f, %s\n", h.py, l.py, gpu->last_error());
    CHECK(h.py < l.py - 0.2f && h.py < -0.4f, "heavy should sink below light (%.3f vs %.3f)", h.py, l.py);
    CHECK(std::isfinite(h.py + l.py) && gpu->last_error()[0] == '\0', "GPU body run failed");
    gpu->clear_bodies();
    CHECK(gpu->bodies().empty() && gpu->particles().size() == init.size() && gpu->body_particle_count() == 0,
          "clear_bodies must restore the fluid on the GPU");
}

static void test_particle_system_bodies_switching() {
    std::printf("ParticleSystem backend switching with bodies\n");
    ParticleSystem ps(3000);
    ps.gpu_options() = g_options;
    ps.set_shape_count(2);
    ps.set_object_count(0);  // so the instance groups hold only the bodies
    CHECK(ps.add_body_sphere(0.24f, 0.0f, 1.0f, 0.0f, 2.0f, 1), "body on the CPU");
    for (int i = 0; i < 5; ++i) ps.step(1.0f / 120.0f);
    const FluidBodyState before = ps.bodies()[0];
    std::string err;
    CHECK(ps.set_backend(FluidBackend::GpuD3D11, &err), "switch to GPU with a body failed: %s", err.c_str());
    CHECK(ps.body_count() == 1 && ps.positions().size() == 3000, "the body must move with the switch");
    if (ps.body_count() == 1) {
        const FluidBodyState after = ps.bodies()[0];
        const double moved = std::abs(after.px - before.px) + std::abs(after.py - before.py) + std::abs(after.vy - before.vy) +
                             std::abs(after.qw - before.qw);
        CHECK(moved < 1.0e-5, "body state changed across the switch (%.2e)", moved);
    }
    for (int i = 0; i < 10; ++i) ps.step(1.0f / 120.0f);
    CHECK(ps.take_error().empty(), "unexpected GPU error");
    CHECK(ps.add_body_sphere(0.2f, 0.6f, 1.0f, 0.0f, 0.5f, 1) && ps.body_count() == 2, "adding a body on the GPU");
    for (int i = 0; i < 10; ++i) ps.step(1.0f / 120.0f);
    std::vector<InstanceGroup> groups;
    ps.build_instances(groups);
    CHECK(groups.size() == 2 && groups[1].count() == 2, "two body instances expected, got %zu", groups.size() > 1 ? groups[1].count() : 0);
    CHECK(ps.set_backend(FluidBackend::Cpu, &err), "switch back to CPU with bodies failed: %s", err.c_str());
    CHECK(ps.body_count() == 2 && ps.positions().size() == 3000, "bodies must come back to the CPU");
}

// Power-law viscosity, the pour stream and the stirring rod on the real D3D11 backend.
static void test_new_forces() {
    std::printf("GPU power law, pour and stirrer vs CPU\n");
    for (float flow : {0.4f, 2.2f}) {
        FluidSPHConfig cfg; cfg.threads = 1; cfg.viscosity = 40.0f; cfg.flow_index = flow; cfg.max_substeps = 12;
        cfg.stir_radius = 0.2f; cfg.stir_x = 0.3f;
        cfg.emit_radius = 0.2f; cfg.emit_y = 1.8f; cfg.emit_vx = 2.0f;
        cfg.ghosts[0] = {-0.3f, 0.6f, 0.1f, 0.3f, 0.5f, 0.0f, 0.0f, 0.0f};
        cfg.ghosts[2] = {0.2f, 0.4f, -0.3f, 0.2f};
        cfg.well_y = 1.0f; cfg.well_strength = 6.0f; cfg.well_swirl = 1.0f;
        const auto init = lattice(10, cfg.particle_spacing, 0.3f);
        auto cpu = make_cpu_fluid_solver(cfg);
        auto gpu = make_gpu(cfg);
        cpu->set_particles(init);
        gpu->set_particles(init);
        std::vector<FluidVec3> pos;
        for (int f = 0; f < 20; ++f) { cpu->step(1.0f / 120.0f); gpu->step(1.0f / 120.0f); gpu->download_positions(pos); }
        double worst = 0.0;
        for (std::size_t i = 0; i < init.size(); ++i) {
            const auto& c = cpu->particles()[i];
            worst = std::max({worst, (double)std::abs(c.px - pos[i].x), (double)std::abs(c.py - pos[i].y), (double)std::abs(c.pz - pos[i].z)});
        }
        std::printf("  flow index %.1f: worst position difference %.2e\n", flow, worst);
        CHECK(worst < 5.0e-3 && gpu->last_error()[0] == '\0', "diverged by %.2e %s", worst, gpu->last_error());
    }
}

// one prop of every type under falling fluid, with spin, pull and surface velocity in use
static FluidSPHConfig prop_scene() {
    FluidSPHConfig cfg; cfg.threads = 1; cfg.max_substeps = 8; cfg.bounds_min = -1.6f; cfg.bounds_max = 1.6f;
    for (int t = 0; t < kPropTypeCount; ++t) {
        FluidProp& p = cfg.props[t];
        p.type = static_cast<float>(t);
        p.cx = -0.75f + 0.5f * (t % 4); p.cz = -0.3f + 0.6f * (t / 4); p.cy = -0.2f;
        p.qz = 0.17365f; p.qw = 0.98481f;
        p.a = 0.22f; p.b = 0.16f; p.c = 0.18f; p.thick = 0.07f;
        if (t == kPropTorus) p.b = 0.07f;
        p.ox = p.cx; p.oy = p.cy; p.oz = p.cz;
        p.bound = fluid_prop_bound(p);
    }
    cfg.props[1].wy = 4.0f; cfg.props[0].pull = 6.0f; cfg.props[0].swirl = 1.0f; cfg.props[2].vx = 0.3f;
    cfg.prop_count = kPropTypeCount;
    return cfg;
}
static int inside_props(const FluidSPHConfig& cfg, const std::vector<FluidVec3>& pos) {
    int n = 0;
    for (const auto& p : pos)
        for (std::uint32_t i = 0; i < cfg.prop_count; ++i)
            n += fluid_prop_distance(cfg.props[i], p.x, p.y, p.z) < -0.06f;
    return n;
}

static void test_props() {
    std::printf("GPU static props vs CPU\n");
    const FluidSPHConfig cfg = prop_scene();
    const auto init = lattice(10, cfg.particle_spacing, 0.15f);
    auto cpu = make_cpu_fluid_solver(cfg);
    auto gpu = make_gpu(cfg);
    cpu->set_particles(init);
    gpu->set_particles(init);
    std::vector<FluidVec3> pos;
    for (int f = 0; f < 60; ++f) { cpu->step(1.0f / 120.0f); gpu->step(1.0f / 120.0f); gpu->download_positions(pos); }
    double worst = 0.0;
    for (std::size_t i = 0; i < init.size(); ++i) {
        const auto& c = cpu->particles()[i];
        worst = std::max({worst, (double)std::abs(c.px - pos[i].x), (double)std::abs(c.py - pos[i].y), (double)std::abs(c.pz - pos[i].z)});
    }
    const int deep = inside_props(cfg, pos);
    std::printf("  worst position difference %.2e, particles deep inside a prop %d\n", worst, deep);
    CHECK(worst < 2.0e-2 && deep < 5 && gpu->last_error()[0] == '\0', "diverged by %.2e, %d inside %s", worst, deep, gpu->last_error());

    FluidBodyDesc body;  // a heavy box dropped on the props must come to rest on them on both backends
    for (int i = 0; i < 27; ++i) body.samples.push_back({0.1f * (i % 3), 0.1f * ((i / 3) % 3), 0.1f * (i / 9)});
    body.spacing = 0.1f; body.density_ratio = 4.0f; body.position = {-0.75f, 0.9f, -0.3f};
    CHECK(cpu->add_body(body) && gpu->add_body(body), "add_body failed: %s", gpu->last_error());
    for (int f = 0; f < 90; ++f) { cpu->step(1.0f / 120.0f); gpu->step(1.0f / 120.0f); gpu->download_positions(pos); }
    const float cy = cpu->bodies().at(0).py, gy = gpu->bodies().at(0).py;
    std::printf("  body height cpu %.3f gpu %.3f\n", cy, gy);
    CHECK(std::isfinite(cy + gy) && std::abs(cy - gy) < 0.25f, "body over props differs");
}

static void test_terrain_and_mesh() {
    std::printf("terrain and surface mesh\n");
    FluidSPHConfig cfg = hollow_config();
    auto p = hollow_pool(cfg, -0.2f);
    const auto r = two_fluids(p, cfg);
    auto cpu = make_cpu_fluid_solver(cfg);
    auto gpu = make_gpu(cfg);
    cpu->set_particles(p); cpu->set_render_state(r);
    gpu->set_particles(p); gpu->set_render_state(r);
    // The surface of (almost) the starting state, before rounding can grow.
    cpu->step(1.0e-6f); gpu->step(1.0e-6f);
    std::vector<float> want, got;
    CHECK(cpu->download_mesh(want, true) && gpu->download_mesh(got, true), "no mesh: %s", gpu->last_error());
    const int missing = unmatched_triangles(want, got, 5.0e-3f);
    std::printf("  cpu %zu triangles, gpu %zu, without a twin %d\n", want.size() / 36, got.size() / 36, missing);
    CHECK(want.size() > 36 * 300, "hardly any surface");
    CHECK(std::abs((long)want.size() - (long)got.size()) <= 36 * 8 && missing <= (int)(want.size() / 36 / 50), "meshes differ");
    CHECK(!gpu->download_mesh(got), "the same mesh was handed out twice");

    std::vector<FluidVec3> pos;
    for (int f = 0; f < 40; ++f) { cpu->step(1.0f / 120.0f); gpu->step(1.0f / 120.0f); gpu->download_positions(pos); }
    double cy = 0.0, gy = 0.0;
    int under = 0;
    for (std::size_t i = 0; i < p.size(); ++i) {
        cy += cpu->particles()[i].py; gy += pos[i].y;
        float n[3];
        under += fluid_terrain_distance(*cfg.terrain, pos[i].x, pos[i].y, pos[i].z, n) < -0.01f;
    }
    std::printf("  mean height cpu %.4f gpu %.4f, under ground %d\n", cy / p.size(), gy / p.size(), under);
    CHECK(std::abs(cy - gy) / p.size() < 0.005 && under == 0, "pool differs");

    int arrived = 0;  // nobody waits: meshes turn up in their own time, and never fall behind for good
    for (int f = 0; f < 30; ++f) { gpu->step(1.0f / 120.0f); arrived += gpu->download_mesh(got); }
    std::printf("  meshes that arrived without waiting in 30 steps: %d\n", arrived);
    CHECK(arrived >= 9 && !got.empty() && gpu->last_error()[0] == '\0', "arrived %d, %s", arrived, gpu->last_error());

    FluidSPHConfig off = cfg;   // taking the ground away and changing the box while running
    off.terrain.reset(); off.mesh.nx = 20; off.mesh.max_triangles = 5000;
    gpu->set_config(off);
    for (int f = 0; f < 3; ++f) gpu->step(1.0f / 120.0f);
    CHECK(gpu->download_mesh(got, true) && got.size() <= 5000u * 36u && gpu->last_error()[0] == '\0', "after a change: %s", gpu->last_error());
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
    test_bodies();
    test_particle_system_bodies_switching();
    test_new_forces();
    test_props();
    test_terrain_and_mesh();
    std::printf(g_failures ? "\n%d check(s) FAILED\n" : "\nall GPU tests passed\n", g_failures);
    return g_failures ? 1 : 0;
}
