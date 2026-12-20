#pragma once
#include <cstdint>
#include <vector>

struct FluidParticle {
    float px, py, pz;
    float vx, vy, vz;
    float density;
    float pressure;
};

struct FluidSPHConfig {
    float support_radius = 0.25f;
    float rest_density = 1000.0f;
    float particle_mass = 1.0f;
    float pressure_stiffness = 2000.0f;
    float viscosity = 0.05f;
    float gravity_x = 0.0f, gravity_y = -9.81f, gravity_z = 0.0f;
    float bounds_min = -5.0f, bounds_max = 5.0f;
    float restitution = 0.35f;
    bool clamp_negative_pressure = true;
};

class FluidSPHSolver {
public:
    explicit FluidSPHSolver(const FluidSPHConfig& config = {});
    void set_config(const FluidSPHConfig& config);
    const FluidSPHConfig& config() const noexcept;
    void set_particles(const std::vector<FluidParticle>& particles);
    std::vector<FluidParticle>& particles() noexcept;
    const std::vector<FluidParticle>& particles() const noexcept;
    void step(float dt);
private:
    FluidSPHConfig config_;
    std::vector<FluidParticle> particles_;
    void compute_density_pressure();
    void compute_forces_and_integrate(float dt);
};
