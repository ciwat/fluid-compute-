#pragma once
#include "fluid_sph_solver.h"
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

struct FluidVec3 { float x, y, z; };

class ParticleSystem {
public:
    explicit ParticleSystem(std::uint32_t count = 10000);
    void resize(std::uint32_t count);
    void reset();                       // re-lays the lattice using config.particle_spacing
    void step(float dt);
    void set_gravity(float x, float y, float z);
    void set_bounds(float minimum, float maximum);

    // Named scalar parameters (radius, rest_density, spacing, mass, sound_speed,
    // viscosity, restitution, cfl, substeps, threads). Returns false if unknown.
    bool set_param(const std::string& name, float value);

    std::uint32_t count() const noexcept;
    const std::vector<FluidVec3>& positions() const noexcept;
    const FluidSPHConfig& config() const noexcept;
    const FluidStepStats& stats() const noexcept;

private:
    std::unique_ptr<IFluidSolver> solver_;
    std::vector<FluidVec3> positions_;
};
