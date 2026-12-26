#include "fluid_sph_solver.h"
#include "fluid_sph_common.h"
#include "terrain_scene.h"
#include "particle_system.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <random>
#include <string>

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
    CHECK(ps.config().max_substeps <= 64, "substeps not capped");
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

static void rotate_vec(const FluidRenderState& q, float vx, float vy, float vz, float out[3]) {
    // v' = v + 2 qw (u x v) + 2 u x (u x v), u = (qx, qy, qz)
    const float ux = q.qx, uy = q.qy, uz = q.qz;
    const float cx = uy * vz - uz * vy, cy = uz * vx - ux * vz, cz = ux * vy - uy * vx;
    const float dx = uy * cz - uz * cy, dy = uz * cx - ux * cz, dz = ux * cy - uy * cx;
    out[0] = vx + 2.0f * (q.qw * cx + dx);
    out[1] = vy + 2.0f * (q.qw * cy + dy);
    out[2] = vz + 2.0f * (q.qw * cz + dz);
}

// 8. Object particles spin with the flow: sign, size and orientation convention.
static void test_spin_dynamics() {
    std::printf("spin dynamics\n");
    const unsigned side = 15;
    const float spacing = 0.12f, omega = 2.0f;
    FluidSPHConfig cfg;
    cfg.threads = 1; cfg.gravity_y = 0.0f; cfg.viscosity = 0.0f; cfg.spin_response = 1000.0f;

    auto make = [&](std::uint32_t flags, FluidSPHConfig c) {
        auto s = make_cpu_fluid_solver(c);
        std::vector<FluidParticle> v(side * side * side);
        for (std::size_t i = 0; i < v.size(); ++i) {
            const unsigned ix = i % side, iy = (i / side) % side, iz = i / (side * side);
            const float x = (ix - 0.5f * (side - 1)) * spacing, y = (iy - 0.5f * (side - 1)) * spacing,
                        z = (iz - 0.5f * (side - 1)) * spacing;
            v[i] = {x, y, z, omega * z, 0, -omega * x, 0, 0};  // solid rotation about +Y
        }
        s->set_particles(v);
        std::vector<FluidRenderState> rs(v.size());
        for (auto& r : rs) r.flags = flags;
        s->set_render_state(rs);
        return s;
    };
    const std::size_t mid = side / 2 + (side / 2) * side + (side / 2) * side * side;

    auto spinning = make(kFluidFlagActive | kFluidFlagObject, cfg);
    spinning->step(1.0e-3f);
    const auto& w = spinning->render_state()[mid];
    std::printf("  interior angular velocity (%.3f, %.3f, %.3f), expected (0, %.1f, 0)\n", w.wx, w.wy, w.wz, omega);
    CHECK(std::abs(w.wy - omega) < 0.1f * omega, "w_y = %.3f, expected about %.1f", w.wy, omega);
    CHECK(std::abs(w.wx) < 0.05f && std::abs(w.wz) < 0.05f, "off-axis spin (%.3f, %.3f)", w.wx, w.wz);

    // The orientation must turn the same way the particles move: x moves toward -z.
    for (int i = 0; i < 10; ++i) spinning->step(0.005f);
    float xr[3];
    rotate_vec(spinning->render_state()[mid], 1.0f, 0.0f, 0.0f, xr);
    const float expected_angle = omega * 0.95f * 0.05f;  // measured |w| is ~5% under omega, over 0.05 s
    std::printf("  rotated x axis (%.3f, %.3f, %.3f); expected z about %.3f\n", xr[0], xr[1], xr[2], -std::sin(expected_angle));
    CHECK(xr[2] < -0.06f && xr[2] > -0.13f, "x axis turned to z = %.3f (wrong direction or size)", xr[2]);
    CHECK(std::abs(xr[1]) < 0.02f, "x axis tilted out of the xz plane: y = %.3f", xr[1]);
    const auto& q = spinning->render_state()[mid];
    CHECK(std::abs(q.qx * q.qx + q.qy * q.qy + q.qz * q.qz + q.qw * q.qw - 1.0f) < 1.0e-5f, "quaternion not unit length");

    // Flag and switch gating.
    auto plain = make(kFluidFlagActive, cfg);
    plain->step(1.0e-3f);
    CHECK(plain->render_state()[mid].wy == 0.0f && plain->render_state()[mid].qw == 1.0f, "non-object particle spun");
    FluidSPHConfig off = cfg; off.spin_response = 0.0f;
    auto disabled = make(kFluidFlagActive | kFluidFlagObject, off);
    disabled->step(1.0e-3f);
    CHECK(disabled->render_state()[mid].wy == 0.0f, "spin_response 0 must disable spin");
}

// Axis changes expose quaternion product order: R_y applied after R_x.
static void test_spin_composition() {
    std::printf("spin composition order\n");
    FluidRenderState rs;
    fluid_update_spin(rs, 5.0f, 0.0f, 0.0f, 1.0e6f, 0.1f);  // 0.5 rad about world x
    fluid_update_spin(rs, 0.0f, 5.0f, 0.0f, 1.0e6f, 0.1f);  // then 0.5 rad about world y
    float z[3];
    rotate_vec(rs, 0.0f, 0.0f, 1.0f, z);
    const float s = std::sin(0.5f), c = std::cos(0.5f);
    CHECK(std::abs(z[0] - c * s) < 1.0e-5f && std::abs(z[1] + s) < 1.0e-5f && std::abs(z[2] - c * c) < 1.0e-5f,
          "got (%.4f, %.4f, %.4f), expected (%.4f, %.4f, %.4f)", z[0], z[1], z[2], c * s, -s, c * c);
    FluidRenderState capped;
    fluid_update_spin(capped, 1.0e4f, 0.0f, 0.0f, 1.0e6f, 0.001f);
    CHECK(std::abs(capped.wx - kFluidMaxSpin) < 1.0e-3f, "spin not capped: %.2f", capped.wx);
}

// 9. Render-state API: defaults, resets, size checks, instance records.
static void test_render_state_api() {
    std::printf("render state API\n");
    auto s = make_cpu_fluid_solver();
    std::vector<FluidParticle> v(10);
    for (std::size_t i = 0; i < v.size(); ++i) v[i] = {float(i), 1.0f, 2.0f, 0, 0, 0, 0, 0};
    s->set_particles(v);
    CHECK(s->render_state().size() == 10 && s->render_state()[3].qw == 1.0f && s->render_state()[3].sx == 1.0f &&
          s->render_state()[3].flags == kFluidFlagActive, "default render state");

    std::vector<FluidRenderState> wrong(7);
    s->set_render_state(wrong);
    CHECK(s->render_state().size() == 10, "wrong-sized render state must be ignored");

    std::vector<FluidRenderState> rs(10);
    rs[4].shape = 3; rs[4].sx = 2.0f; rs[4].sy = 3.0f; rs[4].sz = 4.0f; rs[4].flags = kFluidFlagActive | kFluidFlagObject;
    s->set_render_state(rs);
    std::vector<FluidInstance> inst;
    s->download_instances(inst);
    CHECK(inst.size() == 10 && inst[4].px == 4.0f && inst[4].py == 1.0f && inst[4].pz == 2.0f, "instance position");
    CHECK(inst[4].shape == 3 && inst[4].sx == 2.0f && inst[4].sy == 3.0f && inst[4].sz == 4.0f &&
          inst[4].flags == (kFluidFlagActive | kFluidFlagObject) && inst[4].qw == 1.0f, "instance attributes");

    s->set_particles(v);  // a fresh particle set resets render state
    CHECK(s->render_state()[4].shape == 0 && s->render_state()[4].sx == 1.0f, "set_particles must reset render state");
}

// 10. Quaternion -> Jitter angle/axis conversion.
static void test_angle_axis() {
    std::printf("quaternion to angle/axis\n");
    float a[4];
    const float h = std::sqrt(0.5f);
    fluid_quaternion_to_angle_axis(0, 0, 0, 1, a);
    CHECK(a[0] == 0.0f && a[1] == 0.0f && a[2] == 0.0f && a[3] == 1.0f, "identity -> 0 about (0,0,1), got %.3f (%.2f %.2f %.2f)", a[0], a[1], a[2], a[3]);
    fluid_quaternion_to_angle_axis(0, h, 0, h, a);  // 90 degrees about +Y
    CHECK(std::abs(a[0] - 90.0f) < 1e-3f && std::abs(a[2] - 1.0f) < 1e-5f && std::abs(a[1]) < 1e-5f, "90 about y: %.3f (%.3f %.3f %.3f)", a[0], a[1], a[2], a[3]);
    fluid_quaternion_to_angle_axis(0, -h, 0, -h, a);  // same rotation, opposite sign
    CHECK(std::abs(a[0] - 90.0f) < 1e-3f && std::abs(a[2] - 1.0f) < 1e-5f, "negated quaternion must give the same rotation: %.3f (%.3f %.3f %.3f)", a[0], a[1], a[2], a[3]);
    fluid_quaternion_to_angle_axis(1, 0, 0, 0, a);  // 180 about +X
    CHECK(std::abs(a[0] - 180.0f) < 1e-3f && std::abs(a[1] - 1.0f) < 1e-5f, "180 about x: %.3f (%.3f %.3f %.3f)", a[0], a[1], a[2], a[3]);
    const float s = std::sin(0.25f), c = std::cos(0.25f), n = 1.0f / std::sqrt(14.0f);  // 0.5 rad about (1,2,3)
    fluid_quaternion_to_angle_axis(s * 1 * n, s * 2 * n, s * 3 * n, c, a);
    CHECK(std::abs(a[0] - 0.5f * 57.29578f) < 1e-3f && std::abs(a[1] - n) < 1e-5f && std::abs(a[2] - 2 * n) < 1e-5f && std::abs(a[3] - 3 * n) < 1e-5f,
          "tilted axis: %.3f (%.4f %.4f %.4f)", a[0], a[1], a[2], a[3]);
}

// 11. Object layout, shape groups and instance output.
static void test_object_layout() {
    std::printf("object layout and instance groups\n");
    ParticleSystem ps(2000);
    ps.set_object_count(100);
    ps.set_shape_count(3);
    std::vector<InstanceGroup> g;
    ps.step(1.0f / 120.0f);
    ps.build_instances(g);
    CHECK(g.size() == 3, "expected 3 groups, got %zu", g.size());
    CHECK(g[0].count() == 34 && g[1].count() == 33 && g[2].count() == 33, "group sizes %zu %zu %zu", g[0].count(), g[1].count(), g[2].count());
    CHECK(g[0].rotate.size() == 4 * g[0].count() && g[0].scale.size() == 3 * g[0].count(), "matrix cell sizes");
    CHECK(g[0].rotate[0] == 0.0f && g[0].rotate[3] == 1.0f, "an unrotated object must report identity rotation");
    CHECK(g[0].scale[0] == 1.0f, "default scale");

    ps.set_param("object_scale", 2.5f);
    ps.build_instances(g);
    CHECK(g[1].scale[0] == 2.5f && g[1].scale[2] == 2.5f, "object_scale not applied: %.3f", g[1].scale[0]);

    CHECK(ps.assign_shape(0, 2), "assign_shape rejected a valid request");
    CHECK(!ps.assign_shape(5000, 0) && !ps.assign_shape(0, 3), "assign_shape accepted out-of-range arguments");
    ps.build_instances(g);
    CHECK(g[0].count() == 33 && g[2].count() == 34, "assign_shape did not move the instance (%zu / %zu)", g[0].count(), g[2].count());

    ps.set_object_count(2);
    ps.set_shape_count(4);
    ps.build_instances(g);
    CHECK(g.size() == 4 && g[0].count() == 1 && g[1].count() == 1, "two objects over four shapes");
    CHECK(g[2].count() == 1 && g[2].scale[0] == 0.0f && g[3].scale[2] == 0.0f, "empty groups must hold one invisible instance");

    ps.set_object_count(0);
    ps.build_instances(g);
    CHECK(g[0].scale[0] == 0.0f, "no objects: every group should be a single invisible instance");

    // Objects are spread evenly and are real particles: positions match the particle list.
    ParticleSystem small(10);
    small.set_object_count(5);
    std::vector<InstanceGroup> sg;
    small.build_instances(sg);
    CHECK(sg[0].count() == 5, "5 objects of 10 particles, got %zu", sg[0].count());
    CHECK(small.positions()[0].x == sg[0].position[0] && small.positions()[2].x == sg[0].position[3] &&
          small.positions()[8].x == sg[0].position[12], "objects should be particles 0,2,4,6,8");

    // More objects than particles is clamped; layout survives init/reset.
    ps.set_object_count(5000000);
    ps.resize(300);
    ps.build_instances(g);
    std::size_t total = 0;
    for (auto& grp : g) total += grp.count();
    CHECK(total == 300, "all 300 particles should be objects, got %zu", total);
}

// 12. Per-shape scale and pivot offset, including the offset turning with the instance.
static void test_shape_transforms() {
    std::printf("shape scale and offset\n");
    ParticleSystem ps(1);
    ps.set_object_count(1);
    ps.set_shape_count(2);
    std::vector<InstanceGroup> g;
    ps.build_instances(g);
    const float px = g[0].position[0], py = g[0].position[1], pz = g[0].position[2];

    CHECK(ps.set_shape_scale(0, 2.0f, 3.0f, 4.0f), "set_shape_scale rejected shape 0");
    CHECK(!ps.set_shape_scale(64, 1, 1, 1) && !ps.set_shape_offset(64, 0, 0, 0), "out-of-range shape accepted");
    ps.set_param("object_scale", 0.5f);
    ps.build_instances(g);
    CHECK(g[0].scale[0] == 1.0f && g[0].scale[1] == 1.5f && g[0].scale[2] == 2.0f,
          "scale = particle * object_scale * shape_scale, got %.2f %.2f %.2f", g[0].scale[0], g[0].scale[1], g[0].scale[2]);

    // Unrotated: offset (1,0,0) in mesh units -> +x by the x scale (1.0).
    ps.set_shape_offset(0, 1.0f, 0.0f, 0.0f);
    ps.build_instances(g);
    CHECK(std::abs(g[0].position[0] - (px + 1.0f)) < 1e-6f && g[0].position[1] == py && g[0].position[2] == pz,
          "unrotated offset: got (%.3f %.3f %.3f) from (%.3f %.3f %.3f)", g[0].position[0], g[0].position[1], g[0].position[2], px, py, pz);

    // Rotated 90 degrees about +Y: local +x points to world -z.
    ParticleSystem r(1);
    r.set_object_count(1);
    r.set_param("spin_response", 1.0e6f);
    r.set_shape_offset(0, 1.0f, 0.0f, 0.0f);
    r.set_param("object_scale", 1.0f);
    // Drive a known rotation through the public path: one large-response step of pure Y spin.
    FluidRenderState rs;
    rs.flags = kFluidFlagActive | kFluidFlagObject;
    fluid_update_spin(rs, 0.0f, 3.14159265f, 0.0f, 1.0e6f, 0.5f);  // pi rad/s for 0.5 s = 90 degrees
    std::vector<InstanceGroup> rg;
    r.build_instances(rg);
    const float bx = rg[0].position[0], bz = rg[0].position[2];
    // Feed the orientation in via a CPU solver round-trip.
    auto s = make_cpu_fluid_solver();
    std::vector<FluidParticle> one(1);
    one[0] = {bx, rg[0].position[1], bz, 0, 0, 0, 0, 0};
    s->set_particles(one);
    s->set_render_state({rs});
    std::vector<FluidInstance> inst;
    s->download_instances(inst);
    float aa[4];
    fluid_quaternion_to_angle_axis(inst[0].qx, inst[0].qy, inst[0].qz, inst[0].qw, aa);
    CHECK(std::abs(aa[0] - 90.0f) < 0.01f && std::abs(aa[2] - 1.0f) < 1e-4f, "setup: expected 90 about y, got %.3f", aa[0]);
    // Same math as build_instances, checked against the expected world direction.
    const float ux = inst[0].qx, uy = inst[0].qy, uz = inst[0].qz, w = inst[0].qw;
    const float vx = 1.0f, vy = 0.0f, vz = 0.0f;
    const float cx = uy * vz - uz * vy, cy = uz * vx - ux * vz, cz = ux * vy - uy * vx;
    const float dx = uy * cz - uz * cy, dy = uz * cx - ux * cz, dz = ux * cy - uy * cx;
    const float ox = vx + 2.0f * (w * cx + dx), oy = vy + 2.0f * (w * cy + dy), oz = vz + 2.0f * (w * cz + dz);
    CHECK(std::abs(ox) < 1e-4f && std::abs(oy) < 1e-4f && std::abs(oz + 1.0f) < 1e-4f,
          "local +x after 90 deg about +y should be world -z, got (%.3f %.3f %.3f)", ox, oy, oz);
}

// 13. End to end: a spinning object's pivot offset follows its orientation.
static void test_offset_follows_spin() {
    std::printf("offset follows spin\n");
    ParticleSystem ps(3375);  // 15^3 lattice
    ps.set_object_count(3375);
    ps.set_param("spin_response", 1000.0f);
    ps.set_gravity(0.0f, 0.0f, 0.0f);
    ps.set_param("viscosity", 0.0f);
    ps.set_shape_offset(0, 1.0f, 0.0f, 0.0f);
    std::vector<InstanceGroup> base, moved;
    ps.build_instances(base);
    // No spin yet: every offset is +x exactly.
    const auto& pos0 = ps.positions();
    bool all_plus_x = true;
    for (std::size_t i = 0; i < pos0.size(); ++i)
        all_plus_x &= std::abs(base[0].position[3 * i] - (pos0[i].x + 1.0f)) < 1e-6f;
    CHECK(all_plus_x, "unrotated offsets should all be +x");

    // After a step the offset must equal R * (1,0,0) for each instance's reported rotation.
    ps.step(1.0f / 120.0f);
    ps.build_instances(moved);
    const auto& pos = ps.positions();
    double worst = 0.0;
    for (std::size_t i = 0; i < pos.size(); ++i) {
        const float ang = moved[0].rotate[4 * i] * 0.017453292f;
        const float ax = moved[0].rotate[4 * i + 1], ay = moved[0].rotate[4 * i + 2], az = moved[0].rotate[4 * i + 3];
        // Rodrigues: v cos + (k x v) sin + k (k.v)(1 - cos), v = (1,0,0)
        const float c = std::cos(ang), s = std::sin(ang);
        const float ex = c + ax * ax * (1 - c), ey = az * s + ay * ax * (1 - c), ez = -ay * s + az * ax * (1 - c);
        worst = std::max({worst, (double)std::abs(moved[0].position[3 * i] - (pos[i].x + ex)),
                          (double)std::abs(moved[0].position[3 * i + 1] - (pos[i].y + ey)),
                          (double)std::abs(moved[0].position[3 * i + 2] - (pos[i].z + ez))});
    }
    CHECK(worst < 1e-5, "offset disagrees with the reported angle/axis by %.2e", worst);
}

// 14. Tilt turns gravity like a rotated container and keeps its magnitude.
static void test_tilt() {
    std::printf("tilt\n");
    ParticleSystem ps(1000);
    ps.set_gravity(0.0f, -9.8f, 0.0f);
    auto g = [&] { const auto& c = ps.config(); return FluidVec3{c.gravity_x, c.gravity_y, c.gravity_z}; };
    ps.set_tilt(0.0f, 0.0f);
    CHECK(std::abs(g().x) < 1e-5f && std::abs(g().y + 9.8f) < 1e-4f && std::abs(g().z) < 1e-5f, "0,0 should be straight down");
    ps.set_tilt(90.0f, 0.0f);
    CHECK(std::abs(g().x - 9.8f) < 1e-4f && std::abs(g().y) < 1e-4f, "roll 90 should point +x, got %.3f %.3f", g().x, g().y);
    ps.set_tilt(0.0f, 90.0f);
    CHECK(std::abs(g().z - 9.8f) < 1e-4f && std::abs(g().y) < 1e-4f, "pitch 90 should point +z");
    float worst = 0.0f;
    for (float r = -170.0f; r <= 170.0f; r += 17.0f)
        for (float p = -80.0f; p <= 80.0f; p += 16.0f) {
            ps.set_tilt(r, p);
            const auto v = g();
            worst = std::max(worst, std::abs(std::sqrt(v.x * v.x + v.y * v.y + v.z * v.z) - 9.8f));
        }
    CHECK(worst < 1e-4f, "tilt changed |g| by %.2e", worst);
    ps.set_tilt(30.0f, 0.0f, 20.0f);  // explicit magnitude
    CHECK(std::abs(std::sqrt(g().x * g().x + g().y * g().y + g().z * g().z) - 20.0f) < 1e-3f, "explicit g not applied");
    ps.set_tilt(std::nanf(""), 0.0f);  // ignored
    CHECK(std::isfinite(g().x), "NaN tilt must be ignored");

    // Sloshing: a settled block, then tilt toward +x; the centre of mass must move +x.
    ParticleSystem tank(2744);  // 14^3
    tank.set_object_count(0);
    for (int f = 0; f < 60; ++f) tank.step(1.0f / 60.0f);
    auto mean_x = [&] { double s = 0; for (const auto& p : tank.positions()) s += p.x; return s / tank.positions().size(); };
    const double before = mean_x();
    tank.set_tilt(45.0f, 0.0f);
    for (int f = 0; f < 90; ++f) tank.step(1.0f / 60.0f);
    const double after = mean_x();
    std::printf("  centre of mass x %.3f -> %.3f after tilting 45 degrees\n", before, after);
    CHECK(after > before + 0.2, "fluid did not slosh toward +x (%.3f -> %.3f)", before, after);
}

// 15. Object density ratio: lighter objects rise through the fluid, heavier ones sink,
// neutral ones move with it. Runs the same settled state three times.
static double buoyancy_drift(float ratio, double* fluid_drift) {
    // A tank just wide enough for the block, so it settles instead of spreading out.
    FluidSPHConfig cfg; cfg.threads = 1;
    cfg.bounds_min = -0.9f; cfg.bounds_max = 0.9f; cfg.viscosity = 300.0f;  // calm pool
    auto settled = lattice(14, cfg.particle_spacing, -0.89f);
    auto solver = make_cpu_fluid_solver(cfg);
    solver->set_particles(settled);
    for (int f = 0; f < 150; ++f) solver->step(1.0f / 60.0f);  // let the block come to rest
    std::vector<FluidParticle> rest = solver->particles();
    std::vector<FluidRenderState> rs(rest.size());
    std::vector<std::size_t> objects;
    for (std::size_t i = 0; i < rs.size(); ++i) {
        const bool inner = std::abs(rest[i].px) < 0.3f && std::abs(rest[i].pz) < 0.3f && i % 5 == 0;
        if (inner) { rs[i].flags = kFluidFlagActive | kFluidFlagObject; rs[i].density_ratio = ratio; objects.push_back(i); }
    }
    solver->set_render_state(rs);
    for (int f = 0; f < 30; ++f) solver->step(1.0f / 60.0f);
    double obj = 0.0, fl = 0.0; std::size_t nf = 0;
    const auto& now = solver->particles();
    std::vector<char> is_obj(rest.size(), 0);
    for (auto i : objects) { obj += now[i].py - rest[i].py; is_obj[i] = 1; }
    for (std::size_t i = 0; i < rest.size(); ++i) if (!is_obj[i]) { fl += now[i].py - rest[i].py; ++nf; }
    if (fluid_drift) *fluid_drift = fl / nf;
    return obj / objects.size();
}

static void test_buoyancy() {
    std::printf("buoyancy\n");
    double fluid_light = 0, fluid_neutral = 0, fluid_heavy = 0;
    const double light = buoyancy_drift(0.2f, &fluid_light);
    const double neutral = buoyancy_drift(1.0f, &fluid_neutral);
    const double heavy = buoyancy_drift(5.0f, &fluid_heavy);
    std::printf("  mean height change: light %.4f, neutral %.4f, heavy %.4f (fluid %.4f)\n", light, neutral, heavy, fluid_neutral);
    CHECK(light > neutral + 0.05, "light objects should rise relative to neutral (%.4f vs %.4f)", light, neutral);
    CHECK(heavy < neutral - 0.035, "heavy objects should sink relative to neutral (%.4f vs %.4f)", heavy, neutral);
    CHECK(std::abs(neutral) < 0.03, "neutral objects should stay put in a calm pool (%.4f)", neutral);
    (void)fluid_light; (void)fluid_heavy;
    // Default ratio must not change behaviour: object flag with ratio 1 equals no object at all.
    ParticleSystem a(2197), b(2197);
    a.set_object_count(0); b.set_object_count(2197);
    a.set_param("spin_response", 0.0f); b.set_param("spin_response", 0.0f);
    for (int f = 0; f < 10; ++f) { a.step(1.0f / 60.0f); b.step(1.0f / 60.0f); }
    double worst = 0.0;
    for (std::size_t i = 0; i < a.positions().size(); ++i)
        worst = std::max(worst, (double)std::abs(a.positions()[i].y - b.positions()[i].y));
    CHECK(worst == 0.0, "ratio 1 objects differ from plain particles by %.2e", worst);
    // API: ratio is clamped, applies to every object, and survives a layout change.
    ParticleSystem ps(1000);
    ps.set_object_count(10);
    ps.set_param("object_density", 3.0f);
    std::size_t counted = 0; bool all3 = true;
    for (const auto& r : ps.render_state())
        if (r.flags & kFluidFlagObject) { ++counted; all3 &= r.density_ratio == 3.0f; }
    CHECK(counted == 10 && all3, "object density not applied to all %zu objects", counted);
    ps.set_param("object_density", 1000.0f);
    CHECK(ps.object_density() == kFluidMaxDensityRatio, "ratio not clamped (%.3f)", ps.object_density());
}

// 16. Density grid: the scalar field behind the isosurface.
static void test_density_grid() {
    std::printf("density grid\n");
    const float s = 0.12f;
    FluidGridSpec spec; spec.nx = spec.ny = spec.nz = 48; spec.lo = -1.5f; spec.hi = 1.5f; spec.spacing = s;
    const float cell = (spec.hi - spec.lo) / spec.nx;
    auto at = [&](const std::vector<float>& g, int x, int y, int z) { return g[x + spec.nx * (y + spec.ny * z)]; };
    auto cell_of = [&](float v) { return static_cast<int>(std::floor((v - spec.lo) / cell)); };

    // A block of 20^3 lattice particles reads ~1 inside.
    std::vector<FluidVec3> block;
    for (int k = 0; k < 20; ++k) for (int j = 0; j < 20; ++j) for (int i = 0; i < 20; ++i)
        block.push_back({(i - 9.5f) * s, (j - 9.5f) * s, (k - 9.5f) * s});
    std::vector<float> g;
    CHECK(fluid_density_grid(block.data(), block.size(), spec, g) && g.size() == 48u * 48u * 48u, "grid not built");
    float lo = 1e9f, hi = -1e9f;
    for (int z = 20; z < 28; ++z) for (int y = 20; y < 28; ++y) for (int x = 20; x < 28; ++x) {
        lo = std::min(lo, at(g, x, y, z)); hi = std::max(hi, at(g, x, y, z));
    }
    std::printf("  interior value range %.3f .. %.3f\n", lo, hi);
    CHECK(lo > 0.96f && hi < 1.04f, "interior should read ~1.0, got %.3f..%.3f", lo, hi);
    CHECK(at(g, 0, 0, 0) == 0.0f && at(g, 47, 47, 47) == 0.0f, "empty space should read exactly 0");

    // The 0.5 contour sits about half a spacing outside the outermost particles.
    const float face = 9.5f * s;  // x of the outermost particle layer
    const int yc = cell_of(0.0f), zc = cell_of(0.0f);
    float crossing = std::nanf("");
    for (int x = cell_of(0.0f); x + 1 < spec.nx; ++x) {
        const float a = at(g, x, yc, zc), b = at(g, x + 1, yc, zc);
        if (a >= 0.5f && b < 0.5f) {
            const float t = (a - 0.5f) / (a - b);
            crossing = spec.lo + (x + 0.5f + t) * cell;
            break;
        }
    }
    std::printf("  0.5 contour at x = %.3f, outermost particles at %.3f (%.2f spacings outside)\n", crossing, face, (crossing - face) / s);
    CHECK(std::isfinite(crossing) && crossing > face && crossing < face + 1.0f * s,
          "surface should lie within one spacing outside the particles");

    // A particle's total contribution must not depend on where it sits relative to the voxels.
    double lo_sum = 1e30, hi_sum = 0.0;
    for (int t = 0; t < 8; ++t) {
        const FluidVec3 p{0.013f * t, 0.007f * t, -0.011f * t};
        std::vector<float> one;
        fluid_density_grid(&p, 1, spec, one);
        double sum = 0.0; for (float v : one) sum += v;
        lo_sum = std::min(lo_sum, sum); hi_sum = std::max(hi_sum, sum);
    }
    std::printf("  single-particle sum varies %.3f .. %.3f with sub-voxel offset\n", lo_sum, hi_sum);
    CHECK(hi_sum > 0.0 && (hi_sum - lo_sum) / hi_sum < 0.02, "voxel aliasing above 2%%");

    // Memory layout: x is the fastest index, then y, then z.
    const FluidVec3 corner_x{1.45f, -1.45f, -1.45f}, corner_z{-1.45f, -1.45f, 1.45f};
    std::vector<float> cx, cz;
    fluid_density_grid(&corner_x, 1, spec, cx); fluid_density_grid(&corner_z, 1, spec, cz);
    const auto peak = [](const std::vector<float>& v) { return static_cast<std::size_t>(std::max_element(v.begin(), v.end()) - v.begin()); };
    CHECK(peak(cx) % 48 == 47 && (peak(cx) / 48) % 48 == 0 && peak(cx) / (48 * 48) == 0, "+x corner peak at index %zu", peak(cx));
    CHECK(peak(cz) % 48 == 0 && (peak(cz) / 48) % 48 == 0 && peak(cz) / (48 * 48) == 47, "+z corner peak at index %zu", peak(cz));

    // Robustness.
    std::vector<float> bad;
    FluidGridSpec s2 = spec; s2.nx = 1;
    CHECK(!fluid_density_grid(block.data(), block.size(), s2, bad) && bad.empty(), "nx=1 must be rejected");
    s2 = spec; s2.nx = 257;                      CHECK(!fluid_density_grid(block.data(), 1, s2, bad), "nx=257 must be rejected");
    s2 = spec; s2.hi = s2.lo;                    CHECK(!fluid_density_grid(block.data(), 1, s2, bad), "empty extent must be rejected");
    s2 = spec; s2.spacing = 0.0f;                CHECK(!fluid_density_grid(block.data(), 1, s2, bad), "zero spacing must be rejected");
    s2 = spec; s2.radius_factor = std::nanf(""); CHECK(!fluid_density_grid(block.data(), 1, s2, bad), "NaN radius must be rejected");
    CHECK(fluid_density_grid(nullptr, 0, spec, bad) && bad.size() == g.size(), "no particles gives an all-zero grid");
    std::vector<FluidVec3> nasty = {{std::nanf(""), 0, 0}, {INFINITY, 0, 0}, {50.0f, 0, 0}, {0.0f, 0.0f, 0.0f}};
    fluid_density_grid(nasty.data(), nasty.size(), spec, bad);
    double sum = 0.0; bool finite = true;
    for (float v : bad) { sum += v; finite &= std::isfinite(v); }
    CHECK(finite && sum > 0.0, "NaN/inf/far particles must be skipped without poisoning the grid");

    // Through ParticleSystem: follows the simulation and respects grid_radius.
    ParticleSystem ps(2744);
    ps.set_object_count(0);
    for (int f = 0; f < 5; ++f) ps.step(1.0f / 60.0f);
    std::vector<float> a, b;
    CHECK(ps.build_density_grid(32, 32, 32, a), "ParticleSystem grid failed");
    CHECK(ps.set_param("grid_radius", 3.0f) && ps.build_density_grid(32, 32, 32, b), "grid_radius not accepted");
    CHECK(!ps.set_param("grid_radius", 0.5f), "grid_radius < 1 must be rejected");
    double sa = 0, sb = 0; for (float v : a) sa += v; for (float v : b) sb += v;
    CHECK(sa > 0.0 && std::abs(sa - sb) / sa < 0.05, "grid_radius should barely change the total (%.2f vs %.2f)", sa, sb);
    CHECK(!ps.build_density_grid(1, 32, 32, a), "bad size must fail");
    // gridrange: a smaller cube puts the same fluid on more cells; equal values go back to the bounds.
    ps.set_grid_range(-2.0f, 2.0f);
    std::vector<float> small;
    CHECK(ps.build_density_grid(32, 32, 32, small), "ranged grid failed");
    auto nonzero = [](const std::vector<float>& v) { std::size_t c = 0; for (float f : v) c += f > 0.0f; return c; };
    CHECK(nonzero(small) > nonzero(a), "a smaller range should cover more cells (%zu vs %zu)", nonzero(small), nonzero(a));
    ps.set_grid_range(0.0f, 0.0f);
    std::vector<float> back;
    CHECK(ps.build_density_grid(32, 32, 32, back) && back == b, "equal values should restore the bounds");
}

// 17. Wall boundary terms: closed forms against brute-force integration over the half-space.
static void test_wall_terms() {
    std::printf("wall boundary terms\n");
    const float h = 0.25f;
    const FluidDerived d = fluid_derive([&] { FluidSPHConfig c; c.support_radius = h; return c; }());
    CHECK(std::abs(fluid_wall_density_fraction(0.0f, h) - 0.5f) < 1e-5f, "fraction at the wall should be 1/2");
    CHECK(fluid_wall_density_fraction(h, h) < 1e-6f && fluid_wall_density_fraction(2 * h, h) < 1e-6f, "no wall beyond h");
    CHECK(std::abs(fluid_wall_force_factor(0.0f, h) - 1.5f / h) < 1e-4f, "force factor at the wall should be 1.5/h");
    CHECK(fluid_wall_force_factor(h, h) == 0.0f, "no wall force beyond h");
    float prev_f = 1e9f, prev_g = 1e9f; bool monotone = true;
    for (int i = 0; i <= 50; ++i) {
        const float x = h * i / 50.0f;
        const float f = fluid_wall_density_fraction(x, h), g = fluid_wall_force_factor(x, h);
        monotone &= f <= prev_f + 1e-6f && g <= prev_g + 1e-4f;
        prev_f = f; prev_g = g;
    }
    CHECK(monotone, "wall terms should fall off with distance");

    // Midpoint rule over the half-space z < -dist (dist = distance from the particle to the wall).
    double worst_f = 0.0, worst_g = 0.0;
    for (float dist : {0.0f, 0.03f, 0.08f, 0.15f, 0.22f}) {
        const int n = 90;
        const double cell = 2.0 * h / n;
        double sum_w = 0.0, sum_g = 0.0;
        for (int k = 0; k < n; ++k) for (int j = 0; j < n; ++j) for (int i = 0; i < n; ++i) {
            const double x = -h + (i + 0.5) * cell, y = -h + (j + 0.5) * cell, z = -h + (k + 0.5) * cell;
            if (z > -dist) continue;  // keep only the far side of the wall
            const double r2 = x * x + y * y + z * z;
            if (r2 >= double(h) * h) continue;
            const double r = std::sqrt(r2);
            sum_w += d.poly6 * std::pow(double(h) * h - r2, 3) * cell * cell * cell;
            sum_g += -d.spiky * (h - r) * (h - r) * (-z / r) * cell * cell * cell;  // normal component of |grad W|
        }
        worst_f = std::max(worst_f, std::abs(sum_w - fluid_wall_density_fraction(dist, h)));
        worst_g = std::max(worst_g, std::abs(sum_g - fluid_wall_force_factor(dist, h)) * h);
    }
    std::printf("  worst difference to numeric integration: density %.4f, force (x h) %.4f\n", worst_f, worst_g);
    CHECK(worst_f < 0.02, "density fraction disagrees with the integral by %.4f", worst_f);  // midpoint rule cuts the plane mid-cell
    CHECK(worst_g < 0.03, "force factor disagrees with the integral by %.4f", worst_g);

    // A settled pool on the floor must stay close to rest density and stay put. Without the
    // wall terms the same pool compresses against the plane and heats up.
    auto run = [](bool walls, double* speed, double* ratio) {
        FluidSPHConfig c; c.threads = 1; c.bounds_min = -0.9f; c.bounds_max = 0.9f; c.viscosity = 300.0f; c.wall_boundary = walls;
        auto s = make_cpu_fluid_solver(c);
        s->set_particles(lattice(14, c.particle_spacing, -0.89f));
        // the lattice is 14 tall as well as wide; cut it to four layers
        std::vector<FluidParticle> pool;
        for (const auto& p : s->particles()) if (p.py < -0.89f + 4 * c.particle_spacing - 1e-3f) pool.push_back(p);
        s->set_particles(pool);
        for (int f = 0; f < 150; ++f) s->step(1.0f / 120.0f);
        double ke = 0.0, y = 0.0;
        for (const auto& p : s->particles()) { ke += p.vx * p.vx + p.vy * p.vy + p.vz * p.vz; y += p.py; }
        *speed = std::sqrt(ke / s->particles().size());
        *ratio = (y / s->particles().size() + 0.9) / (0.5 * 4 * c.particle_spacing);  // mean height over half the layer stack
    };
    double v_on, v_off, h_on, h_off;
    run(true, &v_on, &h_on); run(false, &v_off, &h_off);
    std::printf("  pool after 1.25 s: rms speed %.3f / mean height %.3f (walls) vs %.3f / %.3f (plain clamp)\n", v_on, h_on, v_off, h_off);
    CHECK(v_on < 0.5, "pool with wall terms should be calm, rms speed %.3f", v_on);
    CHECK(h_on > 0.85 && h_on < 1.25, "pool should keep its height with wall terms (%.3f)", h_on);
}

// ---- rigid bodies -------------------------------------------------------------------------

static FluidBodyDesc body_box(float hx, float hy, float hz, float spacing, float x, float y, float z, float ratio) {
    FluidBodyDesc d; d.spacing = spacing; d.density_ratio = ratio; d.position = {x, y, z};
    const long nx = std::max(1L, std::lround(2 * hx / spacing)), ny = std::max(1L, std::lround(2 * hy / spacing)),
               nz = std::max(1L, std::lround(2 * hz / spacing));
    for (long k = 0; k < nz; ++k) for (long j = 0; j < ny; ++j) for (long i = 0; i < nx; ++i)
        d.samples.push_back({(i - 0.5f * (nx - 1)) * spacing, (j - 0.5f * (ny - 1)) * spacing, (k - 0.5f * (nz - 1)) * spacing});
    return d;
}
static FluidBodyDesc body_sphere(float r, float spacing, float x, float y, float z, float ratio) {
    FluidBodyDesc d = body_box(r, r, r, spacing, x, y, z, ratio);
    std::vector<FluidVec3> keep;
    for (const auto& s : d.samples) if (s.x * s.x + s.y * s.y + s.z * s.z <= r * r * 1.0001f) keep.push_back(s);
    d.samples = keep;
    return d;
}
// A solver with one far-away fluid particle, so a body can fly freely.
static std::unique_ptr<IFluidSolver> empty_world(FluidSPHConfig cfg = {}) {
    cfg.threads = 1;
    auto s = make_cpu_fluid_solver(cfg);
    s->set_particles({FluidParticle{-4.5f, -4.5f, -4.5f, 0, 0, 0, 0, 0}});
    return s;
}

// 18. Free flight: ballistic centre of mass, and a tumbling box keeps its angular momentum and energy.
static void test_body_free_flight() {
    std::printf("rigid body free flight\n");
    FluidSPHConfig cfg;
    auto s = empty_world(cfg);
    auto d = body_box(0.3f, 0.15f, 0.075f, 0.12f, 0.0f, 3.0f, 0.0f, 1.0f);
    d.velocity = {1.0f, 0.5f, 0.0f};
    CHECK(s->add_body(d), "add_body failed");
    for (int f = 0; f < 60; ++f) s->step(1.0f / 120.0f);
    const auto& b = s->bodies()[0];
    const float t = 0.5f;
    const float want_y = 3.0f + 0.5f * t - 0.5f * 9.81f * t * t, want_x = 1.0f * t;
    std::printf("  after 0.5 s: x %.4f (ballistic %.4f)  y %.4f (ballistic %.4f)\n", b.px, want_x, b.py, want_y);
    CHECK(std::abs(b.px - want_x) < 0.01f && std::abs(b.py - want_y) < 0.02f, "centre of mass is not ballistic");
    CHECK(std::abs(b.wx) + std::abs(b.wy) + std::abs(b.wz) < 1e-5f, "gravity must not spin a body");

    // Torque-free tumble about a skewed axis (intermediate axis theorem territory).
    cfg.gravity_y = 0.0f;
    auto t2 = empty_world(cfg);
    auto tumble = body_box(0.3f, 0.15f, 0.075f, 0.12f, 0.0f, 0.0f, 0.0f, 1.0f);
    tumble.omega = {0.3f, 4.0f, 0.2f};
    CHECK(t2->add_body(tumble), "add tumbling body failed");
    auto momentum = [&](double* L, double* ke) {
        const auto& st = t2->bodies()[0];
        const float m = t2->config().particle_mass > 0 ? t2->config().particle_mass
                        : t2->config().rest_density * t2->config().particle_spacing * t2->config().particle_spacing * t2->config().particle_spacing;
        double l[3] = {0, 0, 0}; *ke = 0.0;
        for (std::uint32_t i = 0; i < st.count; ++i) {
            const auto& p = t2->particles()[st.first + i];
            const double rx = p.px - st.px, ry = p.py - st.py, rz = p.pz - st.pz;
            const double vx = p.vx - st.vx, vy = p.vy - st.vy, vz = p.vz - st.vz;
            l[0] += m * (ry * vz - rz * vy); l[1] += m * (rz * vx - rx * vz); l[2] += m * (rx * vy - ry * vx);
            *ke += 0.5 * m * (vx * vx + vy * vy + vz * vz);
        }
        *L = std::sqrt(l[0] * l[0] + l[1] * l[1] + l[2] * l[2]);
    };
    double L0, E0, L1, E1;
    momentum(&L0, &E0);
    double min_wx = 1e9, max_wx = -1e9;
    for (int f = 0; f < 240; ++f) {
        t2->step(1.0f / 120.0f);
        min_wx = std::min<double>(min_wx, t2->bodies()[0].wx); max_wx = std::max<double>(max_wx, t2->bodies()[0].wx);
    }
    momentum(&L1, &E1);
    std::printf("  tumble over 2 s: |L| %.4f -> %.4f (%.2f%%), rotational energy %.4f -> %.4f (%.2f%%), w_x range %.2f .. %.2f\n",
                L0, L1, 100.0 * (L1 - L0) / L0, E0, E1, 100.0 * (E1 - E0) / E0, min_wx, max_wx);
    CHECK(std::abs(L1 - L0) / L0 < 0.01, "angular momentum drifted by %.2f%%", 100.0 * (L1 - L0) / L0);
    CHECK(std::abs(E1 - E0) / E0 < 0.03, "rotational energy drifted by %.2f%%", 100.0 * (E1 - E0) / E0);
    CHECK(max_wx - min_wx > 0.3, "the axis never precessed, so the rotation was not exercised");
}

// A pool with a settled free surface, shared by several tests. Returns the settled particles.
static std::vector<FluidParticle> settled_pool(const FluidSPHConfig& cfg, int side, int layers, int frames) {
    auto s = make_cpu_fluid_solver(cfg);
    std::vector<FluidParticle> v;
    for (int z = 0; z < side; ++z) for (int y = 0; y < layers; ++y) for (int x = 0; x < side; ++x)
        v.push_back({(x - 0.5f * (side - 1)) * cfg.particle_spacing, cfg.bounds_min + 0.01f + y * cfg.particle_spacing,
                     (z - 0.5f * (side - 1)) * cfg.particle_spacing, 0, 0, 0, 0, 0});
    s->set_particles(v);
    for (int f = 0; f < frames; ++f) s->step(1.0f / 60.0f);
    return s->particles();
}

// 19. Momentum: fluid + body together conserve momentum while nothing touches a wall.
static void test_body_momentum() {
    std::printf("rigid body momentum exchange\n");
    FluidSPHConfig cfg; cfg.threads = 1; cfg.gravity_y = 0.0f;
    auto s = make_cpu_fluid_solver(cfg);
    std::vector<FluidParticle> block;
    for (int k = 0; k < 11; ++k) for (int j = 0; j < 11; ++j) for (int i = 0; i < 11; ++i)
        block.push_back({(i - 5.0f) * 0.12f, (j - 5.0f) * 0.12f, (k - 5.0f) * 0.12f, 0, 0, 0, 0, 0});
    s->set_particles(block);
    auto d = body_sphere(0.24f, 0.12f, -1.4f, 0.0f, 0.0f, 2.0f);
    d.velocity = {3.0f, 0.0f, 0.0f};
    CHECK(s->add_body(d), "add_body failed");
    const float m = 1000.0f * 0.12f * 0.12f * 0.12f;
    auto total = [&](double* px) {
        const auto& b = s->bodies()[0];
        double sum[3] = {b.mass * b.vx, b.mass * b.vy, b.mass * b.vz};
        const std::size_t fluid = s->particles().size() - s->body_particle_count();
        for (std::size_t i = 0; i < fluid; ++i) {
            sum[0] += m * s->particles()[i].vx; sum[1] += m * s->particles()[i].vy; sum[2] += m * s->particles()[i].vz;
        }
        px[0] = sum[0]; px[1] = sum[1]; px[2] = sum[2];
    };
    double p0[3], p1[3];
    total(p0);
    double pushed = 0.0;
    for (int f = 0; f < 90; ++f) s->step(1.0f / 120.0f);
    total(p1);
    const auto& b = s->bodies()[0];
    for (std::size_t i = 0; i < s->particles().size() - s->body_particle_count(); ++i) pushed = std::max<double>(pushed, std::abs(s->particles()[i].vx));
    const double scale = b.mass * 3.0;
    std::printf("  body slowed from 3.00 to %.2f m/s, fastest fluid particle %.2f m/s, momentum drift %.3f%% of the body's\n",
                b.vx, pushed, 100.0 * std::abs(p1[0] - p0[0]) / scale);
    CHECK(b.vx < 2.8f, "the body should have been slowed by the fluid, vx = %.3f", b.vx);
    CHECK(pushed > 0.3, "the fluid should have been pushed by the body (%.3f)", pushed);
    CHECK(std::abs(p1[0] - p0[0]) < 0.01 * scale && std::abs(p1[1] - p0[1]) < 0.01 * scale && std::abs(p1[2] - p0[2]) < 0.01 * scale,
          "momentum not conserved: (%.3f %.3f %.3f) of %.3f", p1[0] - p0[0], p1[1] - p0[1], p1[2] - p0[2], scale);
}

// 20. Floating and sinking in a calm pool, and resting on the floor inside the walls.
static void test_body_buoyancy() {
    std::printf("rigid body buoyancy\n");
    FluidSPHConfig cfg; cfg.threads = 1; cfg.bounds_min = -0.9f; cfg.bounds_max = 0.9f; cfg.viscosity = 300.0f;
    const auto pool = settled_pool(cfg, 14, 10, 180);
    std::vector<float> ys;
    for (const auto& p : pool) ys.push_back(p.py);
    std::sort(ys.begin(), ys.end());
    const float surface = ys[ys.size() * 99 / 100];
    float rest_y[3];
    const float ratios[3] = {0.4f, 1.0f, 3.0f};
    bool inside = true, finite = true;
    double calm = 0.0;
    for (int r = 0; r < 3; ++r) {
        auto s = make_cpu_fluid_solver(cfg);
        s->set_particles(pool);
        CHECK(s->add_body(body_sphere(0.24f, 0.12f, 0.0f, 0.6f, 0.0f, ratios[r])), "add_body failed");
        for (int f = 0; f < 300; ++f) s->step(1.0f / 60.0f);
        const auto& b = s->bodies()[0];
        rest_y[r] = b.py;
        finite &= std::isfinite(b.px + b.py + b.pz + b.qw);
        for (std::uint32_t i = 0; i < b.count; ++i) {
            const auto& p = s->particles()[b.first + i];
            inside &= p.px >= -0.9f - 1e-4f && p.px <= 0.9f + 1e-4f && p.py >= -0.9f - 1e-4f && p.py <= 0.9f + 1e-4f &&
                      p.pz >= -0.9f - 1e-4f && p.pz <= 0.9f + 1e-4f;
        }
        calm = std::max<double>(calm, std::sqrt(b.wx * b.wx + b.wy * b.wy + b.wz * b.wz));
    }
    std::printf("  fluid surface %.3f; body centre after 5 s: ratio 0.4 -> %.3f, ratio 1 -> %.3f, ratio 3 -> %.3f\n",
                surface, rest_y[0], rest_y[1], rest_y[2]);
    CHECK(rest_y[0] > surface, "a light body should float with its centre above the surface (%.3f vs %.3f)", rest_y[0], surface);
    CHECK(rest_y[0] > rest_y[1] + 0.05f && rest_y[1] > rest_y[2] + 0.5f, "bodies should order by density");
    // A sphere of radius 0.24 on a 0.12 lattice reaches 0.18 from its centre to its lowest sample.
    CHECK(rest_y[2] < -0.6f && rest_y[2] > -0.9f + 0.17f, "a heavy body should rest on the floor, not inside it (%.3f)", rest_y[2]);
    CHECK(inside && finite, "a body left the box or went non-finite");
    CHECK(calm < 1.0, "a body resting in a calm pool should not spin (|w| %.2f)", calm);
}

// 21. Threads must not change a coupled simulation.
static void test_body_determinism() {
    std::printf("rigid body thread determinism\n");
    FluidSPHConfig cfg; cfg.bounds_min = -1.2f; cfg.bounds_max = 1.2f; cfg.viscosity = 100.0f;
    auto run = [&](unsigned threads) {
        FluidSPHConfig c = cfg; c.threads = threads;
        auto s = make_cpu_fluid_solver(c);
        std::vector<FluidParticle> v;
        for (int z = 0; z < 16; ++z) for (int y = 0; y < 8; ++y) for (int x = 0; x < 16; ++x)
            v.push_back({(x - 7.5f) * 0.12f, -1.19f + y * 0.12f, (z - 7.5f) * 0.12f, 0, 0, 0, 0, 0});
        s->set_particles(v);
        auto d = body_box(0.24f, 0.18f, 0.12f, 0.12f, 0.05f, 0.3f, 0.0f, 0.6f);
        d.omega = {0.0f, 1.0f, 0.5f};
        s->add_body(d);
        for (int f = 0; f < 40; ++f) s->step(1.0f / 60.0f);
        return std::make_pair(s->bodies()[0], s->particles());
    };
    const auto a = run(1), b = run(4);
    const bool same = std::memcmp(&a.first, &b.first, sizeof(FluidBodyState)) == 0 &&
                      std::memcmp(a.second.data(), b.second.data(), a.second.size() * sizeof(FluidParticle)) == 0;
    std::printf("  %zu particles, body y %.5f vs %.5f\n", a.second.size(), a.first.py, b.first.py);
    CHECK(a.second.size() > 2048, "need more than the parallel threshold of particles");
    CHECK(same, "1 thread and 4 threads gave different results");
}

// 22. API behaviour of bodies in ParticleSystem and the solver.
static void test_body_api() {
    std::printf("rigid body API\n");
    auto s = empty_world();
    FluidBodyDesc bad;
    CHECK(!s->add_body(bad), "an empty body must be rejected");
    auto nan = body_box(0.1f, 0.1f, 0.1f, 0.12f, 0, 0, 0, 1.0f); nan.position.x = std::nanf("");
    CHECK(!s->add_body(nan), "a NaN position must be rejected");
    auto sp = body_box(0.1f, 0.1f, 0.1f, 0.0f, 0, 0, 0, 1.0f);
    CHECK(!s->add_body(sp), "zero spacing must be rejected");
    CHECK(s->bodies().empty() && s->body_particle_count() == 0 && s->particles().size() == 1, "failed adds must change nothing");
    CHECK(s->add_body(body_sphere(0.24f, 0.12f, 0, 1, 0, 100.0f)), "a heavy body is clamped, not rejected");
    CHECK(s->add_body(body_box(0.12f, 0.12f, 0.12f, 0.12f, 1, 1, 0, 1.0f)), "second body");
    CHECK(s->bodies().size() == 2 && s->bodies()[1].first == s->bodies()[0].first + s->bodies()[0].count, "bodies must be contiguous");
    const float ratio20 = s->bodies()[0].mass / (s->bodies()[0].count * 1000.0f * 0.12f * 0.12f * 0.12f);
    CHECK(std::abs(ratio20 - kFluidMaxBodyRatio) < 1e-3f, "density ratio should clamp to %.0f, got %.3f", kFluidMaxBodyRatio, ratio20);
    s->clear_bodies();
    CHECK(s->bodies().empty() && s->particles().size() == 1 && s->body_particle_count() == 0, "clear_bodies must restore the fluid");
    s->add_body(body_sphere(0.24f, 0.12f, 0, 1, 0, 1.0f));
    s->set_particles({FluidParticle{0, 0, 0, 0, 0, 0, 0, 0}});
    CHECK(s->bodies().empty() && s->body_particle_count() == 0, "set_particles must drop bodies");

    ParticleSystem ps(1000);
    ps.set_object_count(10);
    ps.set_shape_count(2);
    CHECK(ps.add_body_sphere(0.24f, 0, 0, 0, 1.0f, 1), "sphere body");
    CHECK(!ps.add_body_sphere(0.24f, 0, 0, 0, 1.0f, 2), "a shape group that does not exist must be rejected");
    CHECK(!ps.add_body_sphere(-1.0f, 0, 0, 0, 1.0f) && !ps.add_body_box(0.1f, 0.0f, 0.1f, 0, 0, 0, 1.0f), "bad sizes must be rejected");
    CHECK(ps.add_body_box(0.3f, 0.12f, 0.18f, 2, 2, 2, 0.5f, 0), "box body");
    CHECK(ps.body_count() == 2 && ps.count() == 1000 && ps.positions().size() == 1000, "bodies must not appear in the particle output");
    ps.step(1.0f / 60.0f);
    CHECK(ps.positions().size() == 1000, "positions must stay fluid-only after a step");
    std::size_t objects = 0, bodies = 0;
    for (const auto& r : ps.render_state()) { objects += (r.flags & kFluidFlagObject) != 0; bodies += (r.flags & kFluidFlagBody) != 0; }
    CHECK(objects == 10 && bodies > 10, "body samples must not become object particles (objects %zu, body samples %zu)", objects, bodies);
    ps.set_object_count(20);  // re-lays objects, must leave body samples alone
    objects = 0; bodies = 0;
    for (const auto& r : ps.render_state()) { objects += (r.flags & kFluidFlagObject) != 0; bodies += (r.flags & kFluidFlagBody) != 0; }
    CHECK(objects == 20 && bodies > 10, "set_object_count disturbed the bodies (objects %zu, body samples %zu)", objects, bodies);
    std::vector<InstanceGroup> groups;
    ps.build_instances(groups);
    // 20 objects deal round-robin into 10 per shape; the box (shape 0) and sphere (shape 1) come after them.
    CHECK(groups.size() == 2 && groups[0].count() == 11 && groups[1].count() == 11,
          "instances: each shape should hold 10 objects and one body (%zu, %zu)", groups[0].count(), groups[1].count());
    CHECK(std::abs(groups[1].scale[3 * 10] - 0.24f) < 1e-6f && std::abs(groups[0].scale[3 * 10] - 0.3f) < 1e-6f &&
              std::abs(groups[0].scale[3 * 10 + 1] - 0.12f) < 1e-6f && std::abs(groups[0].scale[3 * 10 + 2] - 0.18f) < 1e-6f,
          "body instance scale is its radius / half extents");
#ifndef _WIN32  // on Windows the switch succeeds; gpu_tests covers that path
    std::string why;
    const FluidBodyState kept = ps.bodies()[0];
    CHECK(!ps.set_backend(FluidBackend::GpuD3D11, &why), "D3D11 must be unavailable off Windows");
    CHECK(ps.body_count() == 2 && std::memcmp(&kept, &ps.bodies()[0], sizeof kept) == 0 && ps.positions().size() == 1000,
          "a failed backend switch must leave the bodies alone");
#endif
    ps.clear_bodies();
    CHECK(ps.body_count() == 0 && ps.positions().size() == 1000, "clear_bodies");
    ps.add_body_sphere(0.24f, 0, 0, 0, 1.0f);
    ps.reset();
    CHECK(ps.body_count() == 0, "reset must clear bodies");

    // object_shapes keeps objects out of the groups reserved for bodies.
    ParticleSystem two(1000);
    two.set_object_count(10);
    two.set_shape_count(2);
    CHECK(two.set_param("object_shapes", 1.0f) && !two.set_param("object_shapes", -1.0f), "object_shapes param");
    two.add_body_sphere(0.24f, 0, 0, 0, 1.0f, 1);
    std::vector<InstanceGroup> g2;
    two.build_instances(g2);
    CHECK(g2.size() == 2 && g2[0].count() == 10 && g2[1].count() == 1 && g2[1].scale[0] > 0.0f,
          "all objects should be in group 0 and the sphere alone in group 1 (%zu, %zu)", g2[0].count(), g2[1].count());
}

// 23. A smaller container: reset must lay the lattice inside it.
static void test_small_container() {
    std::printf("small container\n");
    ParticleSystem ps(20000);
    ps.set_bounds(-2.5f, 2.5f);
    ps.reset();
    float lo = 1e9f, hi = -1e9f, xmax = 0.0f;
    for (const auto& p : ps.positions()) {
        lo = std::min(lo, p.y); hi = std::max(hi, p.y);
        xmax = std::max({xmax, std::abs(p.x), std::abs(p.z)});
    }
    std::printf("  20000 particles in a 5 m box: y %.2f .. %.2f, |x|,|z| up to %.2f\n", lo, hi, xmax);
    CHECK(lo >= -2.5f && hi <= 2.5f && xmax <= 2.5f, "lattice sticks out of the box");
    const float before_hi = hi;
    for (int f = 0; f < 3; ++f) ps.step(1.0f / 120.0f);
    float top = -1e9f;
    for (const auto& p : ps.positions()) top = std::max(top, p.y);
    CHECK(top < before_hi + 0.1f, "particles were pushed up by the ceiling (%.2f vs %.2f)", top, before_hi);
    // Default container: unchanged start height.
    ParticleSystem big(2744);
    float ymin = 1e9f;
    for (const auto& p : big.positions()) ymin = std::min(ymin, p.y);
    CHECK(std::abs(ymin - 1.0f) < 1e-5f, "default lattice should still start at y = 1 (%.3f)", ymin);
}

// kinetic energy left in a sheared block after a short run without gravity or walls nearby
static double sheared_energy(float flow_index, double* momentum) {
    FluidSPHConfig cfg;
    cfg.threads = 1; cfg.gravity_y = 0.0f; cfg.viscosity = 40.0f; cfg.flow_index = flow_index;
    cfg.visc_min = 0.1f; cfg.visc_max = 10.0f; cfg.max_substeps = 12;
    std::vector<FluidParticle> p;
    for (int k = 0; k < 10; ++k) for (int j = 0; j < 10; ++j) for (int i = 0; i < 10; ++i) {
        const float x = (i - 4.5f) * 0.12f, y = (j - 4.5f) * 0.12f, z = (k - 4.5f) * 0.12f;
        p.push_back({x, y, z, y > 0 ? 4.0f : -4.0f, 0, 0, 0, 0});
    }
    auto s = make_cpu_fluid_solver(cfg);
    s->set_particles(p);
    for (int f = 0; f < 6; ++f) s->step(1.0f / 120.0f);
    double e = 0.0, m = 0.0;
    for (const auto& q : s->particles()) { e += q.vx * q.vx + q.vy * q.vy + q.vz * q.vz; m += q.vx; }
    if (momentum) *momentum = m / s->particles().size();
    return e;
}

static void test_power_law() {
    std::printf("power-law viscosity\n");
    double mom = 0.0;
    const double thin = sheared_energy(0.4f, nullptr), plain = sheared_energy(1.0f, nullptr), thick = sheared_energy(2.2f, &mom);
    std::printf("  energy left in a shear layer: thinning %.0f, Newtonian %.0f, thickening %.0f\n", thin, plain, thick);
    CHECK(thin > plain * 1.02 && thick < plain * 0.98, "thinning must keep more shear energy than Newtonian, thickening less");
    CHECK(std::abs(mom) < 0.05 && std::isfinite(thick), "pair viscosity must conserve momentum (%.3f)", mom);
}

static void test_pour_and_stirrer() {
    std::printf("pour stream and stirrer\n");
    ParticleSystem ps(3000);
    ps.set_bounds(-2.0f, 2.0f);
    ps.set_param("viscosity", 100.0f);
    ps.set_pour({-1.0f, 1.2f, 0.0f}, {2.0f, 0.0f, 0.0f}, 0.2f);
    ps.step(1.0f / 60.0f);
    ps.step(1.0f / 60.0f);
    int near = 0;
    for (const auto& q : ps.positions()) near += std::abs(q.x + 0.95f) < 0.15f && std::abs(q.y - 1.2f) < 0.3f && std::abs(q.z) < 0.3f;
    CHECK(near >= 3 && ps.positions().size() == 3000, "particles must appear at the nozzle (%d)", near);
    ps.set_pour({0, 0, 0}, {0, 0, 0}, 0.0f);
    for (int f = 0; f < 30; ++f) ps.step(1.0f / 120.0f);
    int inside = 0;
    for (int f = 0; f < 40; ++f) {
        const float a = f * 0.05f;
        ps.set_stirrer(0.7f * std::cos(a), 0.7f * std::sin(a), 0.3f);
        ps.step(1.0f / 120.0f);
    }
    const float sx = 0.7f * std::cos(39 * 0.05f), sz = 0.7f * std::sin(39 * 0.05f);
    for (const auto& q : ps.positions()) inside += std::hypot(q.x - sx, q.z - sz) < 0.299f;
    CHECK(inside == 0, "%d particles left inside the stirring rod", inside);
    CHECK(ps.take_error().empty(), "unexpected error");
}

static void test_ghosts_and_well() {
    std::printf("hidden spheres and gravity well\n");
    ParticleSystem ps(3000);
    ps.set_bounds(-2.0f, 2.0f);
    ps.set_param("viscosity", 100.0f);
    for (int f = 0; f < 60; ++f) ps.step(0.02f);
    for (int f = 0; f < 60; ++f) { ps.set_ghost(3, {0.0f, -1.8f, 0.0f}, 0.5f); ps.step(0.02f); }
    int inside = 0;
    for (const auto& q : ps.positions()) inside += std::sqrt(q.x * q.x + (q.y + 1.8f) * (q.y + 1.8f) + q.z * q.z) < 0.499f;
    CHECK(inside == 0 && ps.stats().max_speed < 8.0f, "%d inside the hidden sphere, speed %.1f", inside, ps.stats().max_speed);
    ps.clear_ghosts();
    ps.set_tilt(0.0f, 0.0f, 0.001f);
    ps.set_well({0.0f, 0.5f, 0.0f}, 12.0f, 0.8f, 0.0f);
    for (int f = 0; f < 250; ++f) ps.step(0.02f);
    float mx = 0, my = 0, mz = 0;
    for (const auto& q : ps.positions()) { mx += q.x; my += q.y; mz += q.z; }
    mx /= 3000; my /= 3000; mz /= 3000;
    CHECK(std::abs(my - 0.5f) < 0.3f && std::abs(mx) < 0.3f && std::abs(mz) < 0.3f, "centre %.2f %.2f %.2f", mx, my, mz);
}

// Mean height of each phase's particles, read back through the instance output.
static std::vector<float> phase_heights(ParticleSystem& ps, std::uint32_t phases, std::vector<std::size_t>* counts = nullptr) {
    std::vector<InstanceGroup> groups;
    ps.build_instances(groups);
    std::vector<float> y(phases, 0.0f);
    for (std::uint32_t k = 0; k < phases; ++k) {
        for (std::size_t i = 0; i < groups[k].count(); ++i) y[k] += groups[k].position[3 * i + 1];
        y[k] /= static_cast<float>(groups[k].count());
        if (counts) counts->push_back(groups[k].count());
    }
    return y;
}

static void test_multifluid() {
    std::printf("multiple fluids\n");
    ParticleSystem ps(3000);
    ps.set_bounds(-1.5f, 1.5f);
    ps.set_param("substeps", 6.0f);
    ps.set_shape_count(3);
    ps.set_object_count(3000);
    ps.set_phase_count(3);
    ps.set_phase(0, 0.7f, 40.0f, 1.0f);   // light on the bottom, heavy on top: they must swap
    ps.set_phase(1, 1.0f, 40.0f, 0.6f);
    ps.set_phase(2, 1.6f, 120.0f, 1.0f);
    ps.set_fill(ParticleSystem::Fill::Layers);
    ps.reset();
    std::vector<std::size_t> counts;
    const auto before = phase_heights(ps, 3, &counts);
    CHECK(counts[0] == 1000 && counts[1] == 1000 && counts[2] == 1000, "shares %zu %zu %zu", counts[0], counts[1], counts[2]);
    CHECK(before[0] < before[1] && before[1] < before[2], "layers %.2f %.2f %.2f", before[0], before[1], before[2]);
    for (int f = 0; f < 600; ++f) ps.step(0.02f);
    const auto after = phase_heights(ps, 3);
    CHECK(after[2] < after[1] && after[1] < after[0], "heavy should sink: %.2f %.2f %.2f", after[0], after[1], after[2]);
    CHECK(ps.stats().max_speed < 10.0f && ps.take_error().empty(), "speed %.1f", ps.stats().max_speed);
    for (int f = 0; f < 9; ++f) {
        ps.set_fill(static_cast<ParticleSystem::Fill>(f));
        ps.reset();
        counts.clear();
        phase_heights(ps, 3, &counts);
        CHECK(counts[0] + counts[1] + counts[2] == 3000 && counts[0] > 500 && counts[1] > 500 && counts[2] > 500,
              "fill %d shares %zu %zu %zu", f, counts[0], counts[1], counts[2]);
    }
    ps.set_object_count(600);
    counts.clear();
    phase_heights(ps, 3, &counts);
    CHECK(counts[0] + counts[1] + counts[2] == 600, "objects");
    ps.set_phase_count(1);
    ps.set_shape_count(1);
    std::vector<InstanceGroup> one;
    ps.build_instances(one);
    CHECK(one.size() == 1 && one[0].count() == 600, "back to one fluid");
}

static void test_fluid_only_props() {
    FluidSPHConfig c;
    c.prop_count = 1;
    c.props[0].type = 1.0f + kPropFluidOnly;   // a box bodies ignore
    c.props[0].a = c.props[0].b = c.props[0].c = 0.3f;
    c = fluid_sanitize_config(c, c);
    float n[3];
    CHECK(fluid_prop_depth(c, 0, 0, 0, 0.05f, n) == 0.0f, "bodies must pass through a fluid-only part");
    FluidParticle p{};
    p.px = 0.1f;
    fluid_prop_push(c, p, 0.05f);
    CHECK(std::fabs(p.px) > 0.3f || std::fabs(p.py) > 0.3f || std::fabs(p.pz) > 0.3f, "fluid must still be pushed out (%f)", p.px);
}

static void test_object_bodies() {
    ParticleSystem p(3375);
    p.set_param("spacing", 0.12f);
    p.set_bounds(-1.6f, 1.6f);
    p.reset();
    for (int f = 0; f < 100; ++f) p.step(0.02f);
    std::vector<InstanceGroup> before;
    p.build_instances(before);
    FluidProp box;                       // a solid block whose origin is at its foot
    box.type = 1.0f; box.cy = 0.2f; box.a = box.b = box.c = 0.2f;
    CHECK(p.add_body_parts({box}, -0.6f, 0.6f, 0.0f, 0.4f, 7), "a light object body should be accepted");
    CHECK(p.add_body_parts({box}, 0.6f, 0.6f, 0.0f, 4.0f, 8), "a heavy object body should be accepted");
    const auto start = p.body_poses();
    CHECK(start.size() == 2 && std::fabs(start[0].x + 0.6f) < 0.01f && std::fabs(start[0].y - 0.6f) < 0.01f,
          "a new body's pose is where it was asked for (%f %f)", start.empty() ? 0.0f : start[0].x, start.empty() ? 0.0f : start[0].y);
    for (int f = 0; f < 250; ++f) p.step(0.02f);
    const auto after = p.body_poses();
    // the block's centre is 0.2 up its own y axis from the origin, whichever way it has tumbled
    auto centre = [](const ParticleSystem::BodyPose& b) { return b.y + 0.2f * (1.0f - 2.0f * (b.qx * b.qx + b.qz * b.qz)); };
    const float light = after.size() == 2 ? centre(after[0]) : 0.0f, heavy = after.size() == 2 ? centre(after[1]) : 0.0f;
    CHECK(light > heavy + 0.2f && heavy < -1.25f, "the light one should ride above the heavy one (%f %f)", light, heavy);
    std::vector<InstanceGroup> groups;
    p.build_instances(groups);
    CHECK(groups[0].count() == before[0].count(), "object bodies draw no instances of their own");
    p.remove_body(7);
    const auto left = p.body_poses();
    CHECK(left.size() == 1 && left[0].tag == 8 && std::fabs(left[0].y - after[1].y) < 0.02f, "removing one leaves the other in place");
    printf("object bodies: light centre %.2f, heavy centre %.2f\n", light, heavy);
}

static void test_vapour_has_no_surface() {
    ParticleSystem p(512);
    p.set_phase_count(4, 1);                       // everything is dealt to phase 0
    p.set_phase(3, 0.45f, 1.0f, 1.0f, -0.35f);
    std::vector<float> liquid, mixed;
    CHECK(p.build_density_grid(24, 24, 24, liquid), "grid should build");
    p.set_phase(0, 1.0f, 1.0f, 1.0f, -0.35f);      // now the dealt fluid is the rising one
    CHECK(p.build_density_grid(24, 24, 24, mixed), "grid should build");
    float a = 0.0f, b = 0.0f;
    for (float v : liquid) a += v;
    for (float v : mixed) b += v;
    CHECK(a > 1.0f && b == 0.0f, "rising fluid must be left out of the surface (liquid %f, rising %f)", a, b);
}

static void test_vapour_phase() {
    std::printf("vapour phase\n");
    ParticleSystem ps(3000);
    ps.set_bounds(-1.6f, 1.6f);
    ps.set_shape_count(4);
    ps.set_object_count(3000);
    ps.set_phase_count(4, 2);
    ps.set_phase(3, 0.45f, 1.0f, 1.0f, -0.35f);
    ps.reset();
    std::vector<InstanceGroup> g;
    ps.build_instances(g);
    std::size_t gas = 0;
    for (std::size_t i = 0; i < g.at(3).count(); ++i) gas += g[3].scale[3 * i] > 0.0f;
    CHECK(gas == 0, "the fill gave the vapour phase %zu particles", gas);
    ps.set_param("substeps", 6);
    ps.set_param("pour_phase", 3);
    ps.set_pour({0.0f, -0.5f, 0.0f}, {0.0f, 1.0f, 0.0f}, 0.25f);
    for (int f = 0; f < 60; ++f) ps.step(0.02f);
    ps.set_pour({0, 0, 0}, {0, 0, 0}, 0.0f);
    auto height = [&] {
        ps.build_instances(g);
        double y = 0; std::size_t n = 0;
        for (std::size_t i = 0; i < g[3].count(); ++i)
            if (g[3].scale[3 * i] > 0.0f) { y += g[3].position[3 * i + 1]; ++n; }
        return n ? y / n : -100.0;
    };
    for (int f = 0; f < 150; ++f) ps.step(0.02f);
    const double up = height();
    ps.set_phase(3, 1.2f, 1.0f, 1.0f, 1.0f);  // condense
    for (int f = 0; f < 150; ++f) ps.step(0.02f);
    const double down = height();
    std::printf("  vapour height %.2f, after condensing %.2f\n", up, down);
    CHECK(up > 0.3 && down < -0.8, "vapour should rise then fall: %.2f %.2f", up, down);
}

static void test_terrain() {
    std::printf("terrain\n");
    const auto ground = hollow_terrain();
    float n[3];
    FluidTerrain ramp;  // on a plane the distance is exact
    ramp.nx = ramp.nz = 3; ramp.step = 2.0f; ramp.x0 = ramp.z0 = -2.0f;
    for (int i = 0; i < 9; ++i) ramp.height.push_back(0.75f * (2.0f * (i % 3) - 2.0f));
    CHECK(std::abs(fluid_terrain_distance(ramp, 0.3f, 1.0f, -0.4f, n) - (1.0f - 0.225f) * 0.8f) < 1e-5f && std::abs(n[0] + 0.6f) < 1e-5f,
          "distance to a ramp");
    CHECK(!fluid_terrain_valid(FluidTerrain{}), "an empty terrain counts as valid");

    ParticleSystem ps(500);
    ps.set_param("viscosity", 60.0f);
    CHECK(ps.set_terrain(ground), "terrain refused");
    CHECK(ps.fill_pool(3.0f, 0.0f, -0.2f).particles == 0 && ps.count() == 500, "filled dry land");
    const auto pool = ps.fill_pool(-0.8f, 0.0f, -0.2f);
    CHECK(pool.particles > 1500 && !pool.overflow && ps.count() == pool.particles, "pool of %u", pool.particles);
    CHECK(ps.fill_pool(-0.8f, 0.0f, 3.0f).overflow, "an overflowing pool was not noticed");
    ps.fill_pool(-0.8f, 0.0f, -0.2f);
    auto mean = [&] { double y = 0; for (const auto& p : ps.positions()) y += p.y; return y / ps.count(); };
    const double before = mean();
    for (int f = 0; f < 480; ++f) ps.step(1.0f / 120.0f);
    int under = 0, out = 0;
    for (const auto& p : ps.positions()) {
        under += fluid_terrain_distance(*ground, p.x, p.y, p.z, n) < -0.01f;
        out += p.y > 0.2f || std::hypot(p.x, p.z) > 2.6f;
    }
    std::printf("  %u particles, mean height %.3f -> %.3f, under ground %d, left the pool %d, fastest %.3f\n", ps.count(), before, mean(), under, out,
                ps.stats().max_speed);
    CHECK(under == 0 && out == 0 && std::abs(mean() - before) < 0.03, "the hollow does not hold its pool");
    ps.reset();
    CHECK(std::abs(mean() - before) < 1e-4, "reset did not refill the pool");
    FluidProp post;  // a pool goes round what stands in it
    post.type = kPropCapsule; post.cx = -0.8f; post.a = 0.3f; post.b = 1.0f;
    ps.set_prop(0, post);
    const auto less = ps.fill_pool(-0.8f, 0.6f, -0.2f);
    int inside = 0;
    for (const auto& p : ps.positions()) inside += std::hypot(p.x + 0.8f, p.z) < 0.3f && std::abs(p.y) < 0.9f;
    ps.step(1.0f / 120.0f);
    CHECK(less.particles > 1500 && less.particles < pool.particles && inside == 0, "%d particles laid inside a post", inside);
    const float with_post = ps.stats().max_speed;
    ps.clear_props();
    ps.fill_pool(-0.8f, 0.6f, -0.2f);
    ps.step(1.0f / 120.0f);
    std::printf("  fastest after one step: %.2f round a post, %.2f without\n", with_post, ps.stats().max_speed);
    CHECK(with_post < 1.5f * ps.stats().max_speed + 0.5f, "the pool bursts out of the post at %.2f", with_post);
    ps.resize(300);
    CHECK(ps.count() == 300 && ps.positions().size() == 300, "resize after a pool");
}

static void test_surface_mesh() {
    std::printf("surface mesh\n");
    FluidSPHConfig cfg = hollow_config();
    auto p = hollow_pool(cfg, -0.2f);
    std::vector<FluidRenderState> r(p.size());
    std::vector<float> v;
    fluid_surface_mesh(p.data(), r.data(), p.size(), fluid_sanitize_config(cfg, cfg), v);
    // Every drawn vertex above ground belongs to the level top of the pool, faces up, and the shore reaches the land.
    double low = 1e9, high = -1e9, up = 0.0, reach = 0.0;
    int tops = 0, backwards = 0;
    for (std::size_t i = 0; i < v.size(); i += 36) {
        const float* a = &v[i]; const float* b = a + 12; const float* c = a + 24;
        const float ux = b[0] - a[0], uy = b[1] - a[1], uz = b[2] - a[2], wx = c[0] - a[0], wy = c[1] - a[1], wz = c[2] - a[2];
        const float fx = uy * wz - uz * wy, fy = uz * wx - ux * wz, fz = ux * wy - uy * wx;
        backwards += fx * (a[5] + b[5] + c[5]) + fy * (a[6] + b[6] + c[6]) + fz * (a[7] + b[7] + c[7]) < -1e-6f;
        for (const float* q : {a, b, c}) {
            float n[3];
            if (fluid_terrain_distance(*cfg.terrain, q[0], q[1], q[2], n) < 0.15f) { reach = std::max(reach, (double)std::hypot(q[0], q[2])); continue; }
            low = std::min(low, (double)q[1]); high = std::max(high, (double)q[1]); up += q[6]; ++tops;
        }
    }
    std::printf("  %zu triangles, top between %.3f and %.3f, faces up %.3f, reaches %.2f m out, backwards %d\n", v.size() / 36, low, high, up / tops, reach, backwards);
    CHECK(tops > 500 && high - low < 0.12 && std::abs(0.5 * (high + low) + 0.2) < 0.08, "the pool's top is not at its level");
    CHECK(up / tops > 0.97 && backwards == 0, "faces point the wrong way");
    CHECK(reach > 1.75, "the surface stops short of the shore");

    // Without ground the surface of a ball of fluid is closed: every edge is shared by two triangles, in opposite directions.
    cfg.terrain.reset();
    cfg.mesh.x0 = cfg.mesh.y0 = cfg.mesh.z0 = -1.5f; cfg.mesh.nx = cfg.mesh.ny = cfg.mesh.nz = 16;
    p.clear();
    for (int i = 0; i < 4096; ++i) {
        const FluidParticle q{(i % 16 - 7.5f) * 0.12f, (i / 16 % 16 - 7.5f) * 0.12f, (i / 256 - 7.5f) * 0.12f, 0, 0, 0, 0, 0};
        if (q.px * q.px + q.py * q.py + q.pz * q.pz < 0.7f) p.push_back(q);
    }
    r.assign(p.size(), {});
    fluid_surface_mesh(p.data(), r.data(), p.size(), fluid_sanitize_config(cfg, cfg), v);
    std::vector<std::array<float, 6>> edges;
    double volume = 0.0;
    for (std::size_t i = 0; i < v.size(); i += 36) {
        const float *a = &v[i], *b = a + 12, *c = a + 24;
        volume += (a[0] * (b[1] * c[2] - b[2] * c[1]) + a[1] * (b[2] * c[0] - b[0] * c[2]) + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6.0;
        for (const auto& e : {std::pair<const float*, const float*>{a, b}, {b, c}, {c, a}})
            edges.push_back({e.first[0], e.first[1], e.first[2], e.second[0], e.second[1], e.second[2]});
    }
    std::sort(edges.begin(), edges.end());
    int open = 0;
    for (const auto& e : edges) open += !std::binary_search(edges.begin(), edges.end(), std::array<float, 6>{e[3], e[4], e[5], e[0], e[1], e[2]});
    const double real = p.size() * 0.12 * 0.12 * 0.12;
    std::printf("  ball: %zu triangles, open edges %d, volume %.3f against %.3f\n", v.size() / 36, open, volume, real);
    CHECK(open == 0 && std::abs(volume / real - 1.0) < 0.15, "the surface leaks or is inside out");

    p.assign(1, FluidParticle{0.1f, 0.2f, 0.3f, 0, 0, 0, 0, 0}); r.assign(1, {});  // one lonely particle: a drop
    fluid_surface_mesh(p.data(), r.data(), 1, fluid_sanitize_config(cfg, cfg), v);
    CHECK(v.size() == 4 * 36, "a drop has %zu triangles", v.size() / 36);

    ParticleSystem ps(1000);  // through the front door
    FluidMeshSpec m; m.x0 = m.z0 = -1.5f; m.y0 = 0.5f; m.max_triangles = 5000;
    ps.set_mesh(m);
    ps.step(0.01f);
    CHECK(ps.download_mesh(v) && !v.empty(), "no mesh from ParticleSystem");
    CHECK(!ps.download_mesh(v), "the same mesh twice");
}

int main() {
    test_terrain();
    test_surface_mesh();
    test_lattice_rest_density();
    test_grid_matches_brute_force();
    test_thread_determinism();
    test_drop_stability();
    test_nan_recovery();
    test_config();
    test_backend_switching();
    test_spin_dynamics();
    test_spin_composition();
    test_render_state_api();
    test_angle_axis();
    test_object_layout();
    test_shape_transforms();
    test_offset_follows_spin();
    test_tilt();
    test_buoyancy();
    test_density_grid();
    test_wall_terms();
    test_body_free_flight();
    test_body_momentum();
    test_body_buoyancy();
    test_body_determinism();
    test_body_api();
    test_small_container();
    test_power_law();
    test_pour_and_stirrer();
    test_ghosts_and_well();
    test_multifluid();
    test_vapour_phase();
    test_vapour_has_no_surface();
    test_object_bodies();
    test_fluid_only_props();
    std::printf(g_failures ? "\n%d check(s) FAILED\n" : "\nall tests passed\n", g_failures);
    return g_failures ? 1 : 0;
}
