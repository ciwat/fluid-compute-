#include "fluid_sph_common.h"
#include <algorithm>
#include <cmath>

namespace { constexpr double kPi = 3.14159265358979323846; }

FluidSPHConfig fluid_sanitize_config(const FluidSPHConfig& c, const FluidSPHConfig& previous) {
    FluidSPHConfig out = c;
    out.support_radius = std::max(c.support_radius, 1.0e-4f);
    out.rest_density = std::max(c.rest_density, 1.0e-4f);
    out.particle_spacing = std::max(c.particle_spacing, 1.0e-4f);
    out.sound_speed = std::max(c.sound_speed, 1.0e-3f);
    out.viscosity = std::max(c.viscosity, 0.0f);
    out.restitution = std::clamp(c.restitution, 0.0f, 1.0f);
    out.cfl = std::clamp(c.cfl, 0.05f, 1.0f);
    out.max_substeps = std::clamp<std::uint32_t>(c.max_substeps, 1, 32);
    out.threads = std::min<std::uint32_t>(c.threads, 16);
    if (!(c.bounds_min < c.bounds_max)) {
        out.bounds_min = previous.bounds_min;
        out.bounds_max = previous.bounds_max;
    }
    return out;
}

FluidDerived fluid_derive(const FluidSPHConfig& config) {
    FluidDerived d;
    const double h = config.support_radius;
    const double h6 = h * h * h * h * h * h;
    d.h2 = static_cast<float>(h * h);
    d.inv_h = static_cast<float>(1.0 / h);
    d.poly6 = static_cast<float>(315.0 / (64.0 * kPi * h6 * h * h * h));
    d.spiky = static_cast<float>(-45.0 / (kPi * h6));
    d.visc = static_cast<float>(45.0 / (kPi * h6));
    const double spacing = config.particle_spacing;
    d.mass = config.particle_mass > 0.0f
                 ? std::max(config.particle_mass, 1.0e-8f)
                 : static_cast<float>(config.rest_density * spacing * spacing * spacing);
    d.stiffness = config.rest_density * config.sound_speed * config.sound_speed;
    return d;
}

std::uint32_t fluid_plan_substeps(const FluidSPHConfig& config, float dt, float max_speed, float* sub_dt) {
    dt = std::min(dt, kFluidMaxStepDt);
    const float dt_cfl = config.cfl * config.support_radius / (config.sound_speed + max_speed);
    const auto wanted = static_cast<std::uint32_t>(std::ceil(dt / dt_cfl));
    const std::uint32_t substeps = std::clamp<std::uint32_t>(wanted, 1, config.max_substeps);
    *sub_dt = dt / static_cast<float>(substeps);
    return substeps;
}

std::uint32_t fluid_table_size(std::size_t n) {
    std::size_t table = 1024;
    while (table < n && table < (std::size_t{1} << 22)) table <<= 1;
    return static_cast<std::uint32_t>(table);
}
