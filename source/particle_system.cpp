#include "particle_system.h"
#include <algorithm>
#include <cmath>
#include <vector>

ParticleSystem::ParticleSystem(std::uint32_t count) : solver_(make_cpu_fluid_solver()) {
    resize(count);
}

void ParticleSystem::resize(std::uint32_t count) {
    count_ = std::clamp<std::uint32_t>(count, 1, 1000000);
    reset();
}

void ParticleSystem::reset() {
    const std::size_t count = count_;
    const float spacing = solver_->config().particle_spacing;
    const auto side = static_cast<std::uint32_t>(
        std::ceil(std::cbrt(static_cast<double>(count))));

    std::vector<FluidParticle> particles(count);
    positions_.resize(count);
    for (std::size_t i = 0; i < count; ++i) {
        const auto ix = static_cast<std::uint32_t>(i % side);
        const auto iy = static_cast<std::uint32_t>((i / side) % side);
        const auto iz = static_cast<std::uint32_t>(i / (static_cast<std::size_t>(side) * side));
        auto& p = particles[i];
        p.px = (static_cast<float>(ix) - 0.5f * static_cast<float>(side - 1)) * spacing;
        p.py = 1.0f + static_cast<float>(iy) * spacing;
        p.pz = (static_cast<float>(iz) - 0.5f * static_cast<float>(side - 1)) * spacing;
        p.vx = p.vy = p.vz = 0.0f;
        p.density = p.pressure = 0.0f;
        positions_[i] = {p.px, p.py, p.pz};
    }
    solver_->set_particles(std::move(particles));
    if (backend_ != FluidBackend::Cpu && solver_->last_error()[0] != '\0')
        fall_back_to_cpu(solver_->last_error());  // the CPU backend is active afterwards, so this cannot recurse
}

void ParticleSystem::step(float dt) {
    solver_->step(dt);
    solver_->download_positions(positions_);
    if (backend_ != FluidBackend::Cpu && solver_->last_error()[0] != '\0')
        fall_back_to_cpu(solver_->last_error());
}

void ParticleSystem::fall_back_to_cpu(const std::string& reason) {
    // After a device failure the GPU state cannot be trusted or read, so the
    // simulation restarts from the initial lattice on the CPU.
    const FluidSPHConfig config = solver_->config();
    solver_ = make_cpu_fluid_solver(config);
    backend_ = FluidBackend::Cpu;
    pending_error_ = "GPU backend failed (" + reason + "); fell back to CPU and reset the particles";
    reset();
}

bool ParticleSystem::set_backend(FluidBackend backend, std::string* error) {
    if (backend == backend_) return true;
    const FluidSPHConfig config = solver_->config();
    std::unique_ptr<IFluidSolver> next;
    std::string why;
    if (backend == FluidBackend::GpuD3D11) {
        next = make_d3d11_fluid_solver(config, gpu_options_, &why);
    } else {
        next = make_cpu_fluid_solver(config);
    }
    if (!next) {
        if (error) *error = why;
        return false;
    }
    next->set_particles(solver_->particles());  // full readback from the old backend
    if (next->last_error()[0] != '\0') {
        if (error) *error = next->last_error();
        return false;
    }
    solver_ = std::move(next);
    backend_ = backend;
    solver_->download_positions(positions_);
    return true;
}

std::string ParticleSystem::take_error() {
    std::string out;
    out.swap(pending_error_);
    return out;
}

void ParticleSystem::set_gravity(float x, float y, float z) {
    auto config = solver_->config();
    config.gravity_x = x; config.gravity_y = y; config.gravity_z = z;
    solver_->set_config(config);
}

void ParticleSystem::set_bounds(float minimum, float maximum) {
    if (!(minimum < maximum)) return;
    auto config = solver_->config();
    config.bounds_min = minimum; config.bounds_max = maximum;
    solver_->set_config(config);
}

bool ParticleSystem::set_param(const std::string& name, float value) {
    if (!std::isfinite(value)) return false;
    auto config = solver_->config();
    if      (name == "radius")       config.support_radius   = value;
    else if (name == "rest_density") config.rest_density     = value;
    else if (name == "spacing")      config.particle_spacing = value;  // call `reset` to re-lay the lattice
    else if (name == "mass")         config.particle_mass    = value;  // <= 0 restores auto mass
    else if (name == "sound_speed")  config.sound_speed      = value;
    else if (name == "viscosity")    config.viscosity        = value;
    else if (name == "restitution")  config.restitution      = value;
    else if (name == "cfl")          config.cfl              = value;
    else if (name == "substeps")     config.max_substeps     = static_cast<std::uint32_t>(std::max(value, 1.0f));
    else if (name == "threads")      config.threads          = static_cast<std::uint32_t>(std::max(value, 0.0f));
    else return false;
    solver_->set_config(config);
    return true;
}

std::uint32_t ParticleSystem::count() const noexcept {
    return static_cast<std::uint32_t>(count_);
}

const std::vector<FluidVec3>& ParticleSystem::positions() const noexcept { return positions_; }
const FluidSPHConfig& ParticleSystem::config() const noexcept { return solver_->config(); }
const FluidStepStats& ParticleSystem::stats() const noexcept { return solver_->stats(); }
