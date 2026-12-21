#include "fluid_sph_solver.h"
#include "fluid_sph_common.h"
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

int main() {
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
    std::printf(g_failures ? "\n%d check(s) FAILED\n" : "\nall tests passed\n", g_failures);
    return g_failures ? 1 : 0;
}
