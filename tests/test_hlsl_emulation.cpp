// Runs the real HLSL kernel file on the CPU (via tests/hlsl_shim.h) and checks
// it against the CPU solver. Catches algorithm bugs in the GPU path without a GPU.
#include "hlsl_shim.h"
#include "../source/fluid_kernels.hlsl"

#include "fluid_sph_common.h"
#include "fluid_sph_solver.h"

#include <cstdio>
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

// Mirrors the host flow of the D3D11 backend, one dispatch at a time.
class EmulatedGpu {
public:
    explicit EmulatedGpu(const FluidSPHConfig& c) { configure(c); }

    void configure(const FluidSPHConfig& c) {
        cfg_ = fluid_sanitize_config(c, cfg_);
        d_ = fluid_derive(cfg_);
    }

    void upload(const std::vector<FluidParticle>& p) {
        n_ = p.size();
        a_.resize(n_);
        b_.resize(n_);
        std::memcpy(a_.data(), p.data(), n_ * sizeof(Particle));
        table_ = fluid_table_size(n_);
        head_.assign(table_, -1);
        next_.assign(n_, -1);
        stats_.assign(4, 0);
        pos_.assign(3 * n_, 0.0f);
        max_speed_ = 0.0f;
    }

    void step(float dt) {
        float sub_dt = 0.0f;
        const uint substeps = fluid_plan_substeps(cfg_, dt, max_speed_, &sub_dt);
        bind(sub_dt);
        for (uint s = 0; s < substeps; ++s) {
            dispatch(CSClear, table_);
            dispatch(CSBuild, n_);
            dispatch(CSDensity, n_);
            dispatch(CSForce, n_);
        }
        dispatch(CSPack, n_);
        max_speed_ = asfloat(stats_[0]);
        mean_density_ratio_ = static_cast<float>(stats_[1]) / 64.0f / static_cast<float>(n_);
        substeps_ = substeps;
    }

    const std::vector<Particle>& particles() const { return a_; }
    float max_speed() const { return max_speed_; }
    float mean_density_ratio() const { return mean_density_ratio_; }
    uint substeps() const { return substeps_; }
    const std::vector<float>& packed_positions() const { return pos_; }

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
        gH2 = d_.h2; gInvH = d_.inv_h; gH = cfg_.support_radius; gMass = d_.mass;
        gPoly6 = d_.poly6; gSpiky = d_.spiky; gVisc = d_.visc; gStiffness = d_.stiffness;
        gRest = cfg_.rest_density; gViscosity = cfg_.viscosity;
        gRestitution = cfg_.restitution; gVmax = cfg_.sound_speed;
        gGravX = cfg_.gravity_x; gGravY = cfg_.gravity_y; gGravZ = cfg_.gravity_z; gDt = dt;
        gBoundsMin = cfg_.bounds_min; gBoundsMax = cfg_.bounds_max;
        gCount = static_cast<uint>(n_);
        gTableSize = table_;
        gTableMask = table_ - 1;
        gClampNegPressure = cfg_.clamp_negative_pressure ? 1u : 0u;
    }

    FluidSPHConfig cfg_{};
    FluidDerived d_{};
    std::size_t n_ = 0;
    uint table_ = 1024;
    std::vector<Particle> a_, b_;
    std::vector<int> head_, next_;
    std::vector<uint> stats_;
    std::vector<float> pos_;
    float max_speed_ = 0.0f, mean_density_ratio_ = 0.0f;
    uint substeps_ = 0;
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

int main() {
    test_first_step_density();
    test_trajectory_parity();
    test_pack();
    test_nan_and_bounds();
    std::printf(g_failures ? "\n%d check(s) FAILED\n" : "\nall HLSL emulation tests passed\n", g_failures);
    return g_failures ? 1 : 0;
}
