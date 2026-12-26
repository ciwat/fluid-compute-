// Runs the real HLSL kernel file on the CPU (via tests/hlsl_shim.h) and checks
// it against the CPU solver. Catches algorithm bugs in the GPU path without a GPU.
#include "hlsl_shim.h"
#include "../source/fluid_kernels.hlsl"

#include "fluid_sph_common.h"
#include "fluid_sph_solver.h"
#include "terrain_scene.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <random>
#include <vector>

static int g_failures = 0;
#define CHECK(cond, ...)                                                   \
    do {                                                                   \
        if (!(cond)) {                                                     \
            ++g_failures;                                                  \
            std::printf("  FAIL %s:%d  %s  ", __FILE__, __LINE__, #cond);  \
            std::printf(__VA_ARGS__);                                      \
            std::printf("\n");                                             \
        }                                                                  \
    } while (0)

static_assert(sizeof(Particle) == sizeof(FluidParticle), "HLSL Particle must match FluidParticle");
static_assert(sizeof(RenderState) == sizeof(FluidRenderState), "HLSL RenderState must match FluidRenderState");
static_assert(sizeof(Instance) == sizeof(FluidInstance), "HLSL Instance must match FluidInstance");

// Mirrors the host flow of the D3D11 backend, one dispatch at a time.
class EmulatedGpu {
public:
    explicit EmulatedGpu(const FluidSPHConfig& c) { configure(c); }

    void configure(const FluidSPHConfig& c) {
        cfg_ = fluid_sanitize_config(c, cfg_);
        d_ = fluid_derive(cfg_);
    }

    void upload(const std::vector<FluidParticle>& p, const std::vector<FluidRenderState>* render = nullptr) {
        n_ = p.size();
        r_.resize(n_);
        const std::vector<FluidRenderState> defaults(n_);
        std::memcpy(static_cast<void*>(r_.data()), (render ? render->data() : defaults.data()), n_ * sizeof(RenderState));
        inst_.assign(n_, Instance{});
        a_.resize(n_);
        b_.resize(n_);
        std::memcpy(a_.data(), p.data(), n_ * sizeof(Particle));
        table_ = fluid_table_size(n_);
        head_.assign(table_, -1);
        next_.assign(n_, -1);
        stats_.assign(4, 0);
        pos_.assign(3 * n_, 0.0f);
        max_speed_ = 0.0f;
        fluid_count_ = n_;
        bodies_ = 0;
        body_data_local_.clear();
        body_data_consts_.clear();
    }

    // Mirrors D3D11FluidSolver::add_body: samples appended after the particles, body state
    // in gStats from word 4, body-frame offsets and inertia in gBodyData.
    bool add_body(const FluidBodyDesc& d) {
        FluidBodyBuild built;
        if (!fluid_build_body(d, cfg_.rest_density, n_, built)) return false;
        const float index = static_cast<float>(bodies_);
        for (const FluidVec3& l : built.local) {
            FluidParticle p{};
            fluid_place_body_sample(built.state, l, p);
            Particle q; std::memcpy(&q, &p, sizeof q);
            a_.push_back(q);
            RenderState rs{}; FluidRenderState def{}; std::memcpy(&rs, &def, sizeof rs);
            rs.flags = kFluidFlagActive | kFluidFlagBody;
            r_.push_back(rs);
            body_data_local_.insert(body_data_local_.end(), {l.x, l.y, l.z, index});
        }
        body_data_consts_.insert(body_data_consts_.end(), built.inertia, built.inertia + 9);
        body_data_consts_.insert(body_data_consts_.end(), built.inv_inertia, built.inv_inertia + 9);
        stats_.resize(4 + 16 * (bodies_ + 1));
        std::memcpy(&stats_[4 + 16 * bodies_], &built.state, sizeof(FluidBodyState));
        ++bodies_;
        n_ = a_.size();
        b_.resize(n_);
        inst_.assign(n_, Instance{});
        table_ = fluid_table_size(n_);
        head_.assign(table_, -1);
        next_.assign(n_, -1);
        pos_.assign(3 * n_, 0.0f);
        return true;
    }

    FluidBodyState body(std::size_t b) const {
        FluidBodyState st; std::memcpy(&st, &stats_[4 + 16 * b], sizeof st); return st;
    }

    void step(float dt) {
        float sub_dt = 0.0f;
        const uint substeps = fluid_plan_substeps(cfg_, dt, max_speed_, &sub_dt);
        bind(sub_dt);
        const FluidEmitBatch batch = fluid_plan_emit(cfg_, dt, fluid_count_, emit_);
        gEmitFirst = batch.first; gEmitCount = batch.count; gEmitSeq = batch.sequence; gEmitDt = batch.dt;
        if (batch.count > 0) dispatch(CSEmit, batch.count);
        for (uint s = 0; s < substeps; ++s) {
            dispatch(CSClear, table_);
            dispatch(CSBuild, n_);
            dispatch(CSDensity, n_);
            dispatch(CSForce, n_);
            if (bodies_ > 0) {
                dispatch(CSBodyIntegrate, bodies_);
                dispatch(CSBodySamples, n_ - fluid_count_);
            }
        }
        dispatch(CSPack, n_);
        max_speed_ = asfloat(stats_[0]);
        mean_density_ratio_ = static_cast<float>(stats_[1]) / 64.0f / static_cast<float>(n_);
        substeps_ = substeps;
    }

    // The mesh dispatches of D3D11FluidSolver::build_mesh().
    std::vector<float> mesh() {
        bind(0.001f);
        const FluidMeshSpec& m = cfg_.mesh;
        gMeshX = m.x0; gMeshY = m.y0; gMeshZ = m.z0; gMeshCell = m.cell;
        gMeshNx = static_cast<uint>(m.nx); gMeshNy = static_cast<uint>(m.ny); gMeshNz = static_cast<uint>(m.nz);
        gMeshMaxTris = m.max_triangles;
        gMeshRadius = fluid_mesh_radius(cfg_); gMeshNorm = fluid_lattice_norm(cfg_.particle_spacing, gMeshRadius);
        gMeshIso = m.iso; gMeshDrop = m.drop * cfg_.particle_spacing * 0.57735027f;
        gMeshHidden = fluid_mesh_hidden_phases(cfg_); gMeshLonely = kFluidMeshLonely;
        gMeshGrain = m.grain; gMeshGrainLength = m.grain_length;
        gMeshGlow = {m.glow[0], m.glow[1], m.glow[2], m.glow[3]};
        const std::size_t points = static_cast<std::size_t>(m.nx) * m.ny * m.nz;
        std::vector<float4> field(points);
        std::vector<uint> out(kFluidMeshHeaderWords + 36 * m.max_triangles);
        gField = {field.data(), field.size()};
        gMesh = {out.data(), out.size()};
        dispatch(CSClear, table_);
        dispatch(CSBuild, n_);
        dispatch(CSField, points);
        dispatch(CSMesh, points);
        dispatch(CSDrops, fluid_count_);
        wanted_triangles = out[0];
        std::vector<float> v(36 * static_cast<std::size_t>(std::min(out[0], m.max_triangles)));
        if (!v.empty()) std::memcpy(v.data(), &out[kFluidMeshHeaderWords], v.size() * sizeof(float));
        return v;
    }
    uint wanted_triangles = 0;

    const std::vector<Particle>& particles() const { return a_; }
    float max_speed() const { return max_speed_; }
    float mean_density_ratio() const { return mean_density_ratio_; }
    uint substeps() const { return substeps_; }
    const std::vector<float>& packed_positions() const { return pos_; }
    const std::vector<RenderState>& render() const { return r_; }
    const std::vector<Instance>& instances() const { return inst_; }

private:
    template <class K>
    void dispatch(K kernel, std::size_t threads) {
        const std::size_t groups = (threads + GROUP_SIZE - 1) / GROUP_SIZE;
        for (std::size_t g = 0; g < groups; ++g)
            for (std::size_t t = 0; t < GROUP_SIZE; ++t)
                kernel(uint3{static_cast<uint>(g * GROUP_SIZE + t), 0, 0});
    }

    void bind(float dt) {
        gA = {a_.data(), a_.size()};
        gB = {b_.data(), b_.size()};
        gHead = {head_.data(), head_.size()};
        gNext = {next_.data(), next_.size()};
        gStats = {stats_.data(), stats_.size()};
        gPos = {pos_.data(), pos_.size()};
        gR = {r_.data(), r_.size()};
        gInst = {inst_.data(), inst_.size()};
        body_data_ = body_data_local_;
        body_data_.insert(body_data_.end(), body_data_consts_.begin(), body_data_consts_.end());
        gBodyData = {body_data_.data(), body_data_.size()};
        gFluidCount = static_cast<uint>(fluid_count_);
        gBodyCount = static_cast<uint>(bodies_);
        gSampleCount = static_cast<uint>(n_ - fluid_count_);
        gSpinResponse = cfg_.spin_response;
        gMaxSpin = kFluidMaxSpin;
        gH2 = d_.h2; gInvH = d_.inv_h; gH = cfg_.support_radius; gMass = d_.mass;
        gPoly6 = d_.poly6; gSpiky = d_.spiky; gVisc = d_.visc; gStiffness = d_.stiffness;
        gRest = cfg_.rest_density; gViscosity = cfg_.viscosity;
        gRestitution = cfg_.restitution; gVmax = cfg_.sound_speed;
        gGravX = cfg_.gravity_x; gGravY = cfg_.gravity_y; gGravZ = cfg_.gravity_z; gDt = dt;
        gBoundsMin = cfg_.bounds_min; gBoundsMax = cfg_.bounds_max;
        gCount = static_cast<uint>(n_);
        gTableSize = table_;
        gTableMask = table_ - 1;
        gFlags = (cfg_.clamp_negative_pressure ? 1u : 0u) | (cfg_.wall_boundary ? 2u : 0u) |
                 (fluid_particle_viscosity(cfg_) ? 4u : 0u) | (fluid_phased(cfg_) ? 8u : 0u) | (cfg_.terrain ? 16u : 0u);
        if (cfg_.terrain) {
            const FluidTerrain& t = *cfg_.terrain;
            gTerrain = {const_cast<float*>(t.height.data()), t.height.size()};
            gTerX = t.x0; gTerZ = t.z0; gTerStep = t.step;
            gTerNx = static_cast<uint>(t.nx); gTerNz = static_cast<uint>(t.nz);
        }
        gSeparation = cfg_.separation;
        gEmitPhase = cfg_.emit_phase < 0 ? 0xFFFFFFFFu : std::min(static_cast<uint>(cfg_.emit_phase), cfg_.phase_count - 1);
        for (int i = 0; i < kFluidMaxPhases; ++i)
            gPhase[i] = {cfg_.phases[i].density_ratio, cfg_.phases[i].viscosity, cfg_.phases[i].flow_index, cfg_.phases[i].gravity};
        gViscCap = fluid_viscosity_cap(cfg_, dt);
        gFlowIndex = cfg_.flow_index; gShearRef = cfg_.shear_ref; gViscMin = cfg_.visc_min; gViscMax = cfg_.visc_max;
        gStirX = cfg_.stir_x; gStirZ = cfg_.stir_z; gStirR = cfg_.stir_radius; gStirVx = cfg_.stir_vx; gStirVz = cfg_.stir_vz;
        gWellX = cfg_.well_x; gWellY = cfg_.well_y; gWellZ = cfg_.well_z;
        gWellStrength = cfg_.well_strength; gWellRadius = cfg_.well_radius; gWellSwirl = cfg_.well_swirl;
        gGhostCount = static_cast<uint>(fluid_ghost_count(cfg_));
        gPropCount = cfg_.prop_count;
        gPropMargin = 0.4f * cfg_.particle_spacing;
        gProps = {&cfg_.props[0].cx, kFluidMaxProps * sizeof(FluidProp) / sizeof(float)};
        for (int i = 0; i < kFluidMaxGhosts; ++i) {
            const FluidGhost& g = cfg_.ghosts[i];
            gGhostPos[i] = {g.x, g.y, g.z, g.radius};
            gGhostVel[i] = {g.vx, g.vy, g.vz, 0.0f};
        }
        gEmitX = cfg_.emit_x; gEmitY = cfg_.emit_y; gEmitZ = cfg_.emit_z;
        gEmitVx = cfg_.emit_vx; gEmitVy = cfg_.emit_vy; gEmitVz = cfg_.emit_vz; gEmitR = cfg_.emit_radius;
    }

    FluidSPHConfig cfg_{};
    FluidDerived d_{};
    std::size_t n_ = 0;
    uint table_ = 1024;
    std::vector<Particle> a_, b_;
    std::vector<int> head_, next_;
    std::vector<uint> stats_;
    std::vector<float> pos_;
    std::vector<RenderState> r_;
    std::vector<Instance> inst_;
    std::size_t fluid_count_ = 0, bodies_ = 0;
    std::vector<float> body_data_local_, body_data_consts_, body_data_;
    float max_speed_ = 0.0f, mean_density_ratio_ = 0.0f;
    uint substeps_ = 0;
    FluidEmitState emit_;
};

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

static double worst_density_error(const IFluidSolver& cpu, const EmulatedGpu& gpu) {
    double worst = 0.0;
    for (std::size_t i = 0; i < cpu.particles().size(); ++i) {
        const double a = cpu.particles()[i].density, b = gpu.particles()[i].density;
        worst = std::max(worst, std::abs(a - b) / std::max(a, 1e-9));
    }
    return worst;
}

// Density from the first substep must match the CPU solver, including with
// heavy hash collisions (random clouds) and on a regular lattice.
static void test_first_step_density() {
    std::printf("kernel density vs CPU solver\n");
    struct Case { const char* name; std::vector<FluidParticle> p; } cases[] = {
        {"lattice 13^3", lattice(13, 0.12f, 0.0f)},
        {"random 300", random_cloud(300, 1.5f, 7)},
        {"random 2500", random_cloud(2500, 1.5f, 8)},
    };
    for (auto& c : cases) {
        FluidSPHConfig cfg; cfg.threads = 1;
        auto cpu = make_cpu_fluid_solver(cfg);
        cpu->set_particles(c.p);
        cpu->step(1.0e-6f);
        EmulatedGpu gpu(cfg);
        gpu.upload(c.p);
        gpu.step(1.0e-6f);
        const double err = worst_density_error(*cpu, gpu);
        std::printf("  %-14s worst relative density error %.2e\n", c.name, err);
        CHECK(err < 1.0e-4, "%s: density error %.2e", c.name, err);
    }
}

// A short drop: positions and stats must track the CPU solver.
static void test_trajectory_parity() {
    std::printf("trajectory parity (40 frames)\n");
    FluidSPHConfig cfg; cfg.threads = 1;
    const auto init = lattice(10, cfg.particle_spacing, 0.5f);
    auto cpu = make_cpu_fluid_solver(cfg);
    cpu->set_particles(init);
    EmulatedGpu gpu(cfg);
    gpu.upload(init);
    for (int f = 0; f < 40; ++f) { cpu->step(1.0f / 120.0f); gpu.step(1.0f / 120.0f); }
    double worst = 0.0;
    for (std::size_t i = 0; i < init.size(); ++i) {
        const auto &c = cpu->particles()[i]; const auto& g = gpu.particles()[i];
        worst = std::max({worst, (double)std::abs(c.px - g.px), (double)std::abs(c.py - g.py), (double)std::abs(c.pz - g.pz)});
    }
    std::printf("  worst position difference %.2e, speed cpu %.3f gpu %.3f, substeps cpu %u gpu %u\n",
                worst, cpu->stats().max_speed, gpu.max_speed(), cpu->stats().substeps, gpu.substeps());
    CHECK(worst < 1.0e-3, "positions diverged by %.2e", worst);
    CHECK(std::abs(cpu->stats().max_speed - gpu.max_speed()) < 0.05f, "max speed mismatch");
    CHECK(cpu->stats().substeps == gpu.substeps(), "substep count mismatch");
    CHECK(std::abs(cpu->stats().mean_density_ratio - gpu.mean_density_ratio()) < 0.02f,
          "density ratio cpu %.3f gpu %.3f", cpu->stats().mean_density_ratio, gpu.mean_density_ratio());
}

// Packed xyz output must equal particle positions exactly.
static void test_pack() {
    std::printf("packed positions\n");
    FluidSPHConfig cfg;
    EmulatedGpu gpu(cfg);
    gpu.upload(lattice(8, 0.12f, 0.0f));
    gpu.step(1.0f / 120.0f);
    bool same = true;
    for (std::size_t i = 0; i < gpu.particles().size(); ++i)
        same &= gpu.packed_positions()[3 * i] == gpu.particles()[i].px &&
                gpu.packed_positions()[3 * i + 1] == gpu.particles()[i].py &&
                gpu.packed_positions()[3 * i + 2] == gpu.particles()[i].pz;
    CHECK(same, "packed positions differ from particle buffer");
}

static void test_nan_and_bounds() {
    std::printf("NaN recovery and bounds\n");
    FluidSPHConfig cfg;
    EmulatedGpu gpu(cfg);
    auto v = lattice(6, 0.12f, 0.0f);
    v[3].px = std::nanf("");
    v[7].vy = INFINITY;
    v[11].px = 50.0f;  // far outside the box
    gpu.upload(v);
    for (int i = 0; i < 10; ++i) gpu.step(1.0f / 120.0f);
    bool ok = true;
    for (const auto& p : gpu.particles())
        ok &= std::isfinite(p.px + p.py + p.pz + p.vx + p.vy + p.vz) && p.px >= -5.0f && p.px <= 5.0f &&
              p.py >= -5.0f && p.py <= 5.0f && p.pz >= -5.0f && p.pz <= 5.0f;
    CHECK(ok, "non-finite or out-of-bounds particle survived");
}

// A rigidly rotating cloud makes object particles spin. The GPU kernels must
// track the CPU solver's orientation and angular velocity.
static void test_spin_parity() {
    std::printf("spin parity (20 frames about Y, then 20 about X)\n");
    FluidSPHConfig cfg; cfg.threads = 1; cfg.gravity_y = 0.0f;
    const float omega = 2.0f;
    auto init = lattice(10, cfg.particle_spacing, 0.0f);
    for (auto& p : init) {  // solid-body rotation about +Y
        p.vx = omega * p.pz;
        p.vz = -omega * p.px;
    }
    std::vector<FluidRenderState> rs(init.size());
    for (std::size_t i = 0; i < rs.size(); ++i) {
        rs[i].flags = kFluidFlagActive | ((i % 3 != 0) ? kFluidFlagObject : 0u);  // a third are not objects
        rs[i].sx = 1.0f + 0.01f * static_cast<float>(i % 7);
        rs[i].shape = static_cast<std::uint32_t>(i % 3);
    }
    auto cpu = make_cpu_fluid_solver(cfg);
    cpu->set_particles(init);
    cpu->set_render_state(rs);
    EmulatedGpu gpu(cfg);
    gpu.upload(init, &rs);
    for (int f = 0; f < 20; ++f) { cpu->step(1.0f / 120.0f); gpu.step(1.0f / 120.0f); }

    double peak_wy_before = 0.0;
    for (const auto& r : cpu->render_state()) peak_wy_before = std::max(peak_wy_before, (double)std::abs(r.wy));

    // Switch the rotation axis from +Y to +X halfway. Rotations about one axis
    // commute, so only a changing axis exposes a wrong quaternion product order.
    {
        auto rotate_about_x = [omega](std::vector<FluidParticle> p) {
            for (auto& q : p) { q.vx = 0.0f; q.vy = -omega * q.pz; q.vz = omega * q.py; }
            return p;
        };
        const auto cpu_rs = cpu->render_state();
        std::vector<FluidParticle> cpu_p = cpu->particles();
        std::vector<FluidParticle> gpu_p(init.size());
        std::memcpy(static_cast<void*>(gpu_p.data()), gpu.particles().data(), gpu_p.size() * sizeof(FluidParticle));
        std::vector<FluidRenderState> gpu_rs(init.size());
        std::memcpy(static_cast<void*>(gpu_rs.data()), gpu.render().data(), gpu_rs.size() * sizeof(FluidRenderState));
        cpu->set_particles(rotate_about_x(cpu_p));
        cpu->set_render_state(cpu_rs);
        gpu.upload(rotate_about_x(gpu_p), &gpu_rs);
    }
    for (int f = 0; f < 20; ++f) { cpu->step(1.0f / 120.0f); gpu.step(1.0f / 120.0f); }

    double worst_q = 0.0, worst_w = 0.0, worst_static = 0.0, non_object_spin = 0.0, max_wx = 0.0;
    for (std::size_t i = 0; i < init.size(); ++i) {
        const auto& c = cpu->render_state()[i];
        const auto& g = gpu.render()[i];
        worst_q = std::max({worst_q, (double)std::abs(c.qx - g.qx), (double)std::abs(c.qy - g.qy),
                            (double)std::abs(c.qz - g.qz), (double)std::abs(c.qw - g.qw)});
        worst_w = std::max({worst_w, (double)std::abs(c.wx - g.wx), (double)std::abs(c.wy - g.wy), (double)std::abs(c.wz - g.wz)});
        max_wx = std::max(max_wx, (double)std::abs(c.wx));
        worst_static = std::max(worst_static, (double)std::abs(c.sx - g.sx) + (double)(c.shape != g.shape) + (double)(c.flags != g.flags));
        if (!(c.flags & kFluidFlagObject))
            non_object_spin = std::max(non_object_spin, (double)(std::abs(c.wy) + std::abs(g.wy) + std::abs(c.qy) + std::abs(g.qy) +
                                                                  std::abs(c.wx) + std::abs(g.wx) + std::abs(c.qx) + std::abs(g.qx)));
    }
    std::printf("  worst orientation diff %.2e, worst angular-velocity diff %.2e, peak |w_y| before switch %.2f, |w_x| after %.2f\n",
                worst_q, worst_w, peak_wy_before, max_wx);
    CHECK(peak_wy_before > 0.5 && max_wx > 0.5, "spin did not happen about both axes (y before switch %.3f, x after %.3f)",
          peak_wy_before, max_wx);
    CHECK(worst_q < 1.0e-4, "orientation diverged by %.2e", worst_q);
    CHECK(worst_w < 1.0e-2, "angular velocity diverged by %.2e", worst_w);
    CHECK(worst_static == 0.0, "scale/shape/flags changed");
    CHECK(non_object_spin == 0.0, "a non-object particle spun");
}

// The packed readback record must mirror particle + render state exactly.
static void test_instance_record() {
    std::printf("instance record\n");
    FluidSPHConfig cfg;
    auto init = lattice(7, 0.12f, 0.0f);
    std::vector<FluidRenderState> rs(init.size());
    for (std::size_t i = 0; i < rs.size(); ++i) {
        rs[i].sx = 0.5f + static_cast<float>(i % 5);
        rs[i].sy = 1.5f; rs[i].sz = 2.5f;
        rs[i].shape = static_cast<std::uint32_t>(i % 4);
        rs[i].flags = (i % 2) ? kFluidFlagActive | kFluidFlagObject : kFluidFlagActive;
    }
    EmulatedGpu gpu(cfg);
    gpu.upload(init, &rs);
    gpu.step(1.0f / 120.0f);
    bool same = true;
    for (std::size_t i = 0; i < init.size(); ++i) {
        const Particle& p = gpu.particles()[i];
        const RenderState& r = gpu.render()[i];
        const Instance& n = gpu.instances()[i];
        same &= n.px == p.px && n.py == p.py && n.pz == p.pz && n.qx == r.qx && n.qy == r.qy && n.qz == r.qz &&
                n.qw == r.qw && n.sx == r.sx && n.sy == r.sy && n.sz == r.sz && n.shape == r.shape && n.flags == r.flags;
    }
    CHECK(same, "instance record differs from particle/render state");
}

// Buoyant objects must follow the CPU solver: same pressure scaling in the HLSL kernel.
static void test_buoyancy_parity() {
    std::printf("buoyancy parity (20 frames, ratios 0.3 and 4)\n");
    FluidSPHConfig cfg; cfg.threads = 1;
    cfg.bounds_min = -0.9f; cfg.bounds_max = 0.9f;
    auto init = lattice(10, cfg.particle_spacing, -0.89f);
    std::vector<FluidRenderState> rs(init.size());
    for (std::size_t i = 0; i < rs.size(); ++i) {
        if (i % 4 == 0) { rs[i].flags = kFluidFlagActive | kFluidFlagObject; rs[i].density_ratio = (i % 8 == 0) ? 0.3f : 4.0f; }
    }
    auto cpu = make_cpu_fluid_solver(cfg);
    cpu->set_particles(init);
    cpu->set_render_state(rs);
    auto neutral = make_cpu_fluid_solver(cfg);  // same objects, ratio 1: shows the test can tell
    neutral->set_particles(init);
    auto rs1 = rs;
    for (auto& r : rs1) r.density_ratio = 1.0f;
    neutral->set_render_state(rs1);
    EmulatedGpu gpu(cfg);
    gpu.upload(init, &rs);
    // Buoyant objects erupt through the block, which amplifies rounding differences between
    // the two implementations exponentially; compare early, while the ratio effect is still
    // four to five orders of magnitude larger than the rounding noise.
    for (int f = 0; f < 20; ++f) { cpu->step(1.0f / 120.0f); neutral->step(1.0f / 120.0f); gpu.step(1.0f / 120.0f); }
    double worst = 0.0, effect = 0.0;
    for (std::size_t i = 0; i < init.size(); ++i) {
        const auto& c = cpu->particles()[i]; const auto& g = gpu.particles()[i];
        worst = std::max({worst, (double)std::abs(c.px - g.px), (double)std::abs(c.py - g.py), (double)std::abs(c.pz - g.pz)});
        effect = std::max(effect, (double)std::abs(c.py - neutral->particles()[i].py));
    }
    std::printf("  worst CPU/GPU position difference %.2e; ratio changes positions by up to %.3f\n", worst, effect);
    CHECK(effect > 0.05, "density ratio had no visible effect (%.4f), test is vacuous", effect);
    CHECK(worst < 1.0e-4, "buoyant objects diverged by %.2e", worst);
}

// Particles next to the walls: the boundary terms must match the CPU solver and must matter.
static void test_wall_parity() {
    std::printf("wall boundary parity (30 frames, pool on the floor)\n");
    FluidSPHConfig cfg; cfg.threads = 1;
    cfg.bounds_min = -0.9f; cfg.bounds_max = 0.9f; cfg.viscosity = 50.0f;
    const auto init = lattice(12, cfg.particle_spacing, -0.89f);
    auto cpu = make_cpu_fluid_solver(cfg);
    cpu->set_particles(init);
    auto cfg_off = cfg; cfg_off.wall_boundary = false;
    auto off = make_cpu_fluid_solver(cfg_off);
    off->set_particles(init);
    EmulatedGpu gpu(cfg);
    gpu.upload(init);
    for (int f = 0; f < 30; ++f) { cpu->step(1.0f / 120.0f); off->step(1.0f / 120.0f); gpu.step(1.0f / 120.0f); }
    double worst = 0.0, effect = 0.0;
    for (std::size_t i = 0; i < init.size(); ++i) {
        const auto& c = cpu->particles()[i]; const auto& g = gpu.particles()[i];
        worst = std::max({worst, (double)std::abs(c.px - g.px), (double)std::abs(c.py - g.py), (double)std::abs(c.pz - g.pz)});
        effect = std::max(effect, (double)std::abs(c.py - off->particles()[i].py));
    }
    std::printf("  worst CPU/GPU position difference %.2e; the wall terms move particles by up to %.3f\n", worst, effect);
    CHECK(effect > 0.01, "wall terms had no visible effect (%.4f), test is vacuous", effect);
    CHECK(worst < 1.0e-3, "wall boundary diverged by %.2e", worst);
}

// ---- rigid bodies ------------------------------------------------------------------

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
static double body_diff(const FluidBodyState& a, const FluidBodyState& b) {
    const float* x = &a.px; const float* y = &b.px;
    double worst = 0.0;
    for (int k = 0; k < 13; ++k) worst = std::max(worst, (double)std::abs(x[k] - y[k]));  // p, v, q, w
    return worst;
}

// Free flight and a torque-free tumble: no fluid touches the body, so the kernels' rigid-body
// integrator alone is compared with the CPU one (ballistic path, gyroscopic precession).
static void test_body_free_parity() {
    std::printf("rigid body free flight and tumble parity (2 s)\n");
    FluidSPHConfig cfg; cfg.threads = 1;
    const std::vector<FluidParticle> far = {FluidParticle{-4.5f, -4.5f, -4.5f, 0, 0, 0, 0, 0}};
    auto d = body_box(0.3f, 0.15f, 0.075f, 0.12f, 0.0f, 3.0f, 0.0f, 1.0f);
    d.velocity = {1.0f, 0.5f, 0.0f};
    d.omega = {0.3f, 4.0f, 0.2f};
    auto cpu = make_cpu_fluid_solver(cfg);
    cpu->set_particles(far);
    CHECK(cpu->add_body(d), "cpu add_body failed");
    EmulatedGpu gpu(cfg);
    gpu.upload(far);
    CHECK(gpu.add_body(d), "kernel add_body failed");
    double worst = 0.0, wmin = 1e9, wmax = -1e9;
    for (int f = 0; f < 240; ++f) {
        cpu->step(1.0f / 120.0f); gpu.step(1.0f / 120.0f);
        worst = std::max(worst, body_diff(cpu->bodies()[0], gpu.body(0)));
        wmin = std::min<double>(wmin, gpu.body(0).wx); wmax = std::max<double>(wmax, gpu.body(0).wx);
    }
    const FluidBodyState g = gpu.body(0);
    // samples must sit on the body: compare sample 0 with the placement helper
    FluidParticle want{};
    FluidBodyBuild built; fluid_build_body(d, cfg.rest_density, 1, built);
    fluid_place_body_sample(g, built.local[0], want);
    const Particle& s0 = gpu.particles()[1];
    const double place = std::max({std::abs(s0.px - want.px), std::abs(s0.py - want.py), std::abs(s0.vx - want.vx)});
    std::printf("  worst body state difference %.2e; w_x range %.2f .. %.2f; sample placement error %.1e\n", worst, wmin, wmax, place);
    CHECK(worst < 2.0e-3, "free body diverged by %.2e", worst);
    CHECK(wmax - wmin > 0.3, "the tumble never precessed, so the rotation was not exercised");
    CHECK(place < 1.0e-5, "samples were not placed on the body (%.2e)", place);
}

// A heavy and a light sphere dropped into a pool: the fluid forces, the force and torque
// sums and the two-way coupling must match the CPU solver, and the two bodies must part.
static void test_body_fluid_parity() {
    std::printf("rigid bodies in a pool, parity with the CPU solver (24 frames) and sink/float (1.5 s)\n");
    FluidSPHConfig cfg; cfg.threads = 1;
    cfg.bounds_min = -0.9f; cfg.bounds_max = 0.9f; cfg.viscosity = 100.0f;
    const auto init = lattice(12, cfg.particle_spacing, -0.89f);
    const auto heavy = body_sphere(0.18f, cfg.particle_spacing, -0.35f, 0.62f, 0.0f, 3.0f);
    const auto light = body_sphere(0.18f, cfg.particle_spacing, 0.35f, 0.62f, 0.1f, 0.3f);
    auto cpu = make_cpu_fluid_solver(cfg);
    cpu->set_particles(init);
    CHECK(cpu->add_body(heavy) && cpu->add_body(light), "cpu add_body failed");
    EmulatedGpu gpu(cfg);
    gpu.upload(init);
    CHECK(gpu.add_body(heavy) && gpu.add_body(light), "kernel add_body failed");
    // Splashes amplify rounding differences, so compare early, then check the physics alone.
    for (int f = 0; f < 24; ++f) { cpu->step(1.0f / 120.0f); gpu.step(1.0f / 120.0f); }
    double worst_body = std::max(body_diff(cpu->bodies()[0], gpu.body(0)), body_diff(cpu->bodies()[1], gpu.body(1)));
    double worst_fluid = 0.0;
    for (std::size_t i = 0; i < init.size(); ++i) {
        const auto& c = cpu->particles()[i]; const auto& g = gpu.particles()[i];
        worst_fluid = std::max({worst_fluid, (double)std::abs(c.px - g.px), (double)std::abs(c.py - g.py), (double)std::abs(c.pz - g.pz)});
    }
    // In free fall the bodies would move at -g t; the water must have slowed them by now.
    const double free_vy = -9.81 * 0.2;
    const double slowed = std::min(cpu->bodies()[0].vy, cpu->bodies()[1].vy) - free_vy;
    std::printf("  after 0.2 s: worst body state difference %.2e, worst fluid position difference %.2e; "
                "water slowed the bodies by at least %.2f m/s\n", worst_body, worst_fluid, slowed);
    CHECK(slowed > 0.3, "the bodies have not touched the water yet (%.3f), parity would be vacuous", slowed);
    CHECK(worst_body < 1.0e-3, "bodies diverged by %.2e", worst_body);
    CHECK(worst_fluid < 1.0e-3, "fluid diverged by %.2e", worst_fluid);
    for (int f = 0; f < 156; ++f) gpu.step(1.0f / 120.0f);
    const FluidBodyState h = gpu.body(0), l = gpu.body(1);
    double fluid_top = -1e9;
    for (std::size_t i = 0; i < init.size(); ++i) fluid_top = std::max<double>(fluid_top, gpu.particles()[i].py);
    std::printf("  kernels after 1.5 s: heavy y %.3f, light y %.3f\n", h.py, l.py);
    CHECK(h.py < l.py - 0.2f, "the heavy body should sit well below the light one (%.3f vs %.3f)", h.py, l.py);
    CHECK(h.py < -0.4f, "the heavy body should have sunk (%.3f)", h.py);
    CHECK(std::isfinite(h.px + h.py + h.pz + l.px + l.py + l.pz), "a body went non-finite");
}

static void test_new_forces_emulated() {
    std::printf("kernels: power law, pour and stirrer\n");
    for (float flow : {0.4f, 2.2f}) {
        FluidSPHConfig cfg; cfg.threads = 1; cfg.viscosity = 40.0f; cfg.flow_index = flow; cfg.max_substeps = 12;
        cfg.stir_radius = 0.2f; cfg.stir_x = 0.3f;
        cfg.emit_radius = 0.2f; cfg.emit_y = 1.8f; cfg.emit_vx = 2.0f;
        cfg.ghosts[0] = {-0.3f, 0.6f, 0.1f, 0.3f, 0.5f, 0.0f, 0.0f, 0.0f};
        cfg.ghosts[2] = {0.2f, 0.4f, -0.3f, 0.2f};
        cfg.well_y = 1.0f; cfg.well_strength = 6.0f; cfg.well_swirl = 1.0f;
        const auto init = lattice(10, cfg.particle_spacing, 0.3f);
        auto cpu = make_cpu_fluid_solver(cfg);
        cpu->set_particles(init);
        EmulatedGpu gpu(cfg);
        gpu.upload(init);
        for (int f = 0; f < 20; ++f) { cpu->step(1.0f / 120.0f); gpu.step(1.0f / 120.0f); }
        double worst = 0.0;
        for (std::size_t i = 0; i < init.size(); ++i) {
            const auto& c = cpu->particles()[i];
            const auto& g = gpu.particles()[i];
            worst = std::max({worst, (double)std::abs(c.px - g.px), (double)std::abs(c.py - g.py), (double)std::abs(c.pz - g.pz)});
        }
        std::printf("  flow index %.1f: worst position difference %.2e\n", flow, worst);
        if (!(worst < 5.0e-3)) { std::printf("  FAIL new forces diverged\n"); std::exit(1); }
    }
}

static void test_multifluid_parity() {
    std::printf("kernels: three fluids\n");
    FluidSPHConfig cfg; cfg.threads = 1; cfg.max_substeps = 8; cfg.separation = 0.5f;
    cfg.phase_count = 3; cfg.emit_phase = 2;
    cfg.phases[0] = {1.6f, 120.0f, 1.0f}; cfg.phases[1] = {1.0f, 40.0f, 0.5f}; cfg.phases[2] = {0.6f, 10.0f, 1.0f};
    cfg.emit_radius = 0.2f; cfg.emit_y = 1.8f; cfg.emit_vx = 2.0f;
    const auto init = lattice(10, cfg.particle_spacing, 0.3f);
    std::vector<FluidRenderState> render(init.size());
    for (std::size_t i = 0; i < render.size(); ++i) {
        const auto phase = static_cast<std::uint32_t>(i % 10 / 4);  // three side-by-side slabs
        render[i].flags = kFluidFlagActive | (phase << kFluidPhaseShift) | (i % 3 ? 0u : static_cast<std::uint32_t>(kFluidFlagObject));
        render[i].shape = phase;
    }
    cfg.phases[2].gravity = -0.35f;
    auto cpu = make_cpu_fluid_solver(cfg);
    cpu->set_particles(init);
    cpu->set_render_state(render);
    EmulatedGpu gpu(cfg);
    gpu.upload(init, &render);
    for (int f = 0; f < 20; ++f) { cpu->step(1.0f / 120.0f); gpu.step(1.0f / 120.0f); }
    double worst = 0.0;
    std::size_t tags = 0;
    for (std::size_t i = 0; i < init.size(); ++i) {
        const auto& c = cpu->particles()[i];
        const auto& g = gpu.particles()[i];
        worst = std::max({worst, (double)std::abs(c.px - g.px), (double)std::abs(c.py - g.py), (double)std::abs(c.pz - g.pz)});
        tags += cpu->render_state()[i].flags != gpu.render()[i].flags || cpu->render_state()[i].shape != gpu.render()[i].shape;
    }
    std::printf("  worst position difference %.2e, tag mismatches %zu\n", worst, tags);
    CHECK(worst < 5.0e-3 && tags == 0, "three fluids diverged");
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

static void test_props_emulated() {
    std::printf("kernels: static props\n");
    const FluidSPHConfig cfg = prop_scene();
    const auto init = lattice(10, cfg.particle_spacing, 0.15f);
    auto cpu = make_cpu_fluid_solver(cfg);
    cpu->set_particles(init);
    EmulatedGpu gpu(cfg);
    gpu.upload(init);
    for (int f = 0; f < 60; ++f) { cpu->step(1.0f / 120.0f); gpu.step(1.0f / 120.0f); }
    double worst = 0.0;
    std::vector<FluidVec3> pos;
    for (std::size_t i = 0; i < init.size(); ++i) {
        const auto& c = cpu->particles()[i];
        const auto& g = gpu.particles()[i];
        worst = std::max({worst, (double)std::abs(c.px - g.px), (double)std::abs(c.py - g.py), (double)std::abs(c.pz - g.pz)});
        pos.push_back({c.px, c.py, c.pz});
    }
    const int deep = inside_props(cfg, pos);
    std::printf("  worst position difference %.2e, particles deep inside a prop %d\n", worst, deep);
    CHECK(worst < 2.0e-2, "kernels diverged from the CPU over props");
    CHECK(deep < 5, "%d particles ended up inside props", deep);
}

static void test_terrain_parity() {
    std::printf("kernels: terrain\n");
    FluidSPHConfig cfg = hollow_config();
    const auto init = hollow_pool(cfg, -0.2f);
    auto cpu = make_cpu_fluid_solver(cfg);
    cpu->set_particles(init);
    EmulatedGpu gpu(cfg);
    gpu.upload(init);
    for (int f = 0; f < 40; ++f) { cpu->step(1.0f / 120.0f); gpu.step(1.0f / 120.0f); }
    double worst = 0.0;
    int under = 0;
    for (std::size_t i = 0; i < init.size(); ++i) {
        const auto& c = cpu->particles()[i]; const auto& g = gpu.particles()[i];
        worst = std::max({worst, (double)std::abs(c.px - g.px), (double)std::abs(c.py - g.py), (double)std::abs(c.pz - g.pz)});
        float n[3];
        under += fluid_terrain_distance(*cfg.terrain, g.px, g.py, g.pz, n) < -0.01f;
    }
    std::printf("  %zu particles, worst position difference %.2e, under ground %d\n", init.size(), worst, under);
    CHECK(worst < 2.0e-3, "terrain kernels diverged by %.2e", worst);
    CHECK(under == 0, "%d particles under ground", under);

    FluidBodyDesc body;  // a heavy box slides down the slope
    for (int i = 0; i < 27; ++i) body.samples.push_back({0.1f * (i % 3), 0.1f * ((i / 3) % 3), 0.1f * (i / 9)});
    body.spacing = 0.1f; body.density_ratio = 3.0f; body.position = {-1.6f, 0.2f, 0.4f};
    CHECK(cpu->add_body(body) && gpu.add_body(body), "add_body failed");
    for (int f = 0; f < 60; ++f) { cpu->step(1.0f / 120.0f); gpu.step(1.0f / 120.0f); }
    const auto a = cpu->bodies().at(0), b = gpu.body(0);
    const float ground = fluid_terrain_height(*cfg.terrain, b.px, b.pz);
    std::printf("  body cpu (%.3f %.3f %.3f) gpu (%.3f %.3f %.3f), ground there %.3f\n", a.px, a.py, a.pz, b.px, b.py, b.pz, ground);
    CHECK(std::abs(a.px - b.px) + std::abs(a.py - b.py) + std::abs(a.pz - b.pz) < 0.05f, "body on terrain differs");
    CHECK(b.py > ground, "body sank into the ground");
}

static void test_mesh_parity() {
    std::printf("kernels: surface mesh\n");
    for (int pass = 0; pass < 3; ++pass) {
        FluidSPHConfig cfg = hollow_config();
        auto p = hollow_pool(cfg, -0.2f);
        const auto r = two_fluids(p, cfg);
        if (pass == 1) cfg.phases[1].gravity = -0.5f;  // a vapour: no surface
        if (pass == 2) cfg.terrain.reset();
        EmulatedGpu gpu(cfg);
        gpu.upload(p, &r);
        std::vector<float> want;
        fluid_surface_mesh(p.data(), r.data(), p.size(), fluid_sanitize_config(cfg, cfg), want);
        const auto got = gpu.mesh();
        const int missing = unmatched_triangles(want, got, 2.0e-3f);
        std::printf("  case %d: cpu %zu triangles, kernels %zu, without a twin %d\n", pass, want.size() / 36, got.size() / 36, missing);
        CHECK(want.size() > 36 * 300 && want.size() == got.size(), "triangle counts differ");
        CHECK(missing <= static_cast<int>(want.size() / 36 / 200), "%d triangles differ", missing);
    }
    FluidSPHConfig cfg = hollow_config();
    const auto p = hollow_pool(cfg, -0.2f);
    cfg.mesh.max_triangles = 200;
    EmulatedGpu gpu(cfg);
    gpu.upload(p);
    CHECK(gpu.mesh().size() == 200 * 36 && gpu.wanted_triangles > 200, "limit not kept");  // the shim aborts on a write past the end
}

int main() {
    test_terrain_parity();
    test_mesh_parity();
    test_body_free_parity();
    test_body_fluid_parity();
    test_first_step_density();
    test_trajectory_parity();
    test_pack();
    test_spin_parity();
    test_buoyancy_parity();
    test_wall_parity();
    test_instance_record();
    test_nan_and_bounds();
    test_multifluid_parity();
    test_new_forces_emulated();
    test_props_emulated();
    std::printf(g_failures ? "\n%d check(s) FAILED\n" : "\nall HLSL emulation tests passed\n", g_failures);
    return g_failures ? 1 : 0;
}
