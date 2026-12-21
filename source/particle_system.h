#pragma once
#include "fluid_gpu_d3d11.h"
#include "fluid_sph_solver.h"
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

enum class FluidBackend { Cpu, GpuD3D11 };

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

    // Switches solver, carrying particles over. On failure the current backend
    // stays active, *error says why, and false is returned.
    bool set_backend(FluidBackend backend, std::string* error = nullptr);
    FluidBackend backend() const noexcept { return backend_; }
    const char* backend_name() const noexcept { return solver_->backend_name(); }
    D3D11SolverOptions& gpu_options() noexcept { return gpu_options_; }

    // Returns and clears a pending message (for example a GPU failure that
    // caused a fallback to CPU). Empty when there is nothing to report.
    std::string take_error();

    FluidStateView state() const noexcept { return solver_->state(); }

    std::uint32_t count() const noexcept;
    const std::vector<FluidVec3>& positions() const noexcept;
    const FluidSPHConfig& config() const noexcept;
    const FluidStepStats& stats() const noexcept;

private:
    void fall_back_to_cpu(const std::string& reason);

    std::unique_ptr<IFluidSolver> solver_;
    FluidBackend backend_ = FluidBackend::Cpu;
    D3D11SolverOptions gpu_options_{};
    std::string pending_error_;
    std::size_t count_ = 0;
    std::vector<FluidVec3> positions_;
};
