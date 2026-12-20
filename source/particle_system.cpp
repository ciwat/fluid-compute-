#include "particle_system.h"
#include <algorithm>
#include <cmath>
#include <vector>

ParticleSystem::ParticleSystem(std::uint32_t count) : solver_(FluidSPHConfig{}) {
    resize(count);
}

void ParticleSystem::resize(std::uint32_t count) {
    count = std::clamp<std::uint32_t>(count, 1, 1000000);
    solver_.set_particles(std::vector<FluidParticle>(count));
    reset();
}

void ParticleSystem::reset() {
    auto& particles = solver_.particles();
    const auto count = particles.size();
    const auto side = static_cast<std::uint32_t>(
        std::ceil(std::cbrt(static_cast<double>(count))));
    positions_.resize(count);

    for (std::size_t i = 0; i < count; ++i) {
        const auto ix = static_cast<std::uint32_t>(i % side);
        const auto iy = static_cast<std::uint32_t>((i / side) % side);
        const auto iz = static_cast<std::uint32_t>(i / (side * side));
        auto& p = particles[i];
        p.px = (static_cast<float>(ix) - 0.5f * static_cast<float>(side - 1)) * 0.12f;
        p.py = 1.0f + static_cast<float>(iy) * 0.12f;
        p.pz = (static_cast<float>(iz) - 0.5f * static_cast<float>(side - 1)) * 0.12f;
        p.vx = p.vy = p.vz = 0.0f;
        p.density = p.pressure = 0.0f;
        positions_[i] = {p.px, p.py, p.pz};
    }
}

void ParticleSystem::step(float dt) {
    solver_.step(dt);
    const auto& particles = solver_.particles();
    positions_.resize(particles.size());
    for (std::size_t i = 0; i < particles.size(); ++i)
        positions_[i] = {particles[i].px, particles[i].py, particles[i].pz};
}

void ParticleSystem::set_gravity(float x, float y, float z) {
    auto config = solver_.config();
    config.gravity_x = x; config.gravity_y = y; config.gravity_z = z;
    solver_.set_config(config);
}

void ParticleSystem::set_bounds(float minimum, float maximum) {
    if (minimum >= maximum) return;
    auto config = solver_.config();
    config.bounds_min = minimum; config.bounds_max = maximum;
    solver_.set_config(config);
}

std::uint32_t ParticleSystem::count() const noexcept {
    return static_cast<std::uint32_t>(solver_.particles().size());
}

const std::vector<FluidVec3>& ParticleSystem::positions() const noexcept {
    return positions_;
}
