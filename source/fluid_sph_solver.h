#pragma once
#include <cstdint>
#include <memory>
#include <vector>

struct FluidParticle {
    float px, py, pz;
    float vx, vy, vz;
    float density;
    float pressure;
};

struct FluidSPHConfig {
    float support_radius = 0.25f;     // kernel support h
    float rest_density = 1000.0f;
    float particle_spacing = 0.12f;   // lattice pitch used by reset() and auto-mass
    float particle_mass = 0.0f;       // <= 0 means auto: rest_density * spacing^3
    float sound_speed = 20.0f;        // numerical c; stiffness = rest_density * c^2.
                                      // Should be ~10x the peak fluid speed (see README).
    float viscosity = 0.05f;
    float gravity_x = 0.0f, gravity_y = -9.81f, gravity_z = 0.0f;
    float bounds_min = -5.0f, bounds_max = 5.0f;
    float restitution = 0.35f;
    float cfl = 0.4f;                 // substep dt <= cfl * h / (c + max_speed)
    std::uint32_t max_substeps = 4;   // upper bound on CFL substeps per step()
    std::uint32_t threads = 0;        // 0 = hardware concurrency (capped at 16)
    bool clamp_negative_pressure = true;
};

struct FluidStepStats {
    std::uint32_t substeps = 0;
    float dt_substep = 0.0f;
    float max_speed = 0.0f;           // after the last substep
    float mean_density_ratio = 0.0f;  // mean(rho) / rest_density, last substep
    float step_ms = 0.0f;             // wall time of the whole step()
};

// Backend seam: ParticleSystem only talks to this interface, so a GPU
// implementation can be dropped in behind make_*_fluid_solver() without
// touching the Max wrapper.
class IFluidSolver {
public:
    virtual ~IFluidSolver() = default;
    virtual void set_config(const FluidSPHConfig& config) = 0;
    virtual const FluidSPHConfig& config() const noexcept = 0;
    virtual void set_particles(std::vector<FluidParticle> particles) = 0;
    virtual const std::vector<FluidParticle>& particles() const noexcept = 0;
    virtual void step(float dt) = 0;
    virtual const FluidStepStats& stats() const noexcept = 0;
};

std::unique_ptr<IFluidSolver> make_cpu_fluid_solver(const FluidSPHConfig& config = {});
