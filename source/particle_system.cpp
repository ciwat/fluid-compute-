#include "particle_system.h"
#include <algorithm>
#include <cmath>
#include <vector>

ParticleSystem::ParticleSystem(std::uint32_t count) : solver_(make_cpu_fluid_solver()) {
    resize(count);
}

void ParticleSystem::resize(std::uint32_t count) {
    count = std::clamp<std::uint32_t>(count, 1, 1000000);
    solver_->set_particles(std::vector<FluidParticle>(count));
    reset();
}

void ParticleSystem::reset() {
    const std::size_t count = solver_->particles().size();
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
}

void ParticleSystem::step(float dt) {
    solver_->step(dt);
    const auto& particles = solver_->particles();
    positions_.resize(particles.size());
    for (std::size_t i = 0; i < particles.size(); ++i)
        positions_[i] = {particles[i].px, particles[i].py, particles[i].pz};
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
    return static_cast<std::uint32_t>(solver_->particles().size());
}

const std::vector<FluidVec3>& ParticleSystem::positions() const noexcept { return positions_; }
const FluidSPHConfig& ParticleSystem::config() const noexcept { return solver_->config(); }
const FluidStepStats& ParticleSystem::stats() const noexcept { return solver_->stats(); }
