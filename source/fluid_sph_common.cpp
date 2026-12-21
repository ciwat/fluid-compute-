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
    out.spin_response = std::max(c.spin_response, 0.0f);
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

float fluid_wall_density_fraction(float d, float h) {
    const float x = std::clamp(d / h, 0.0f, 1.0f);
    const float x2 = x * x;
    const float p = x * (1.0f - x2 * (4.0f / 3.0f - x2 * (6.0f / 5.0f - x2 * (4.0f / 7.0f - x2 / 9.0f))));
    return std::max(0.5f - (315.0f / 256.0f) * p, 0.0f);
}

float fluid_wall_force_factor(float d, float h) {
    const float x = std::clamp(d / h, 0.0f, 1.0f);
    const float u = 1.0f - x;
    return 1.5f * u * u * u * u * (1.0f + 4.0f * x) / h;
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

void fluid_update_spin(FluidRenderState& rs, float tx, float ty, float tz, float response, float dt) {
    const float blend = std::min(1.0f, response * dt);
    rs.wx += (tx - rs.wx) * blend;
    rs.wy += (ty - rs.wy) * blend;
    rs.wz += (tz - rs.wz) * blend;

    const float wmag = std::sqrt(rs.wx * rs.wx + rs.wy * rs.wy + rs.wz * rs.wz);
    if (wmag > kFluidMaxSpin) {
        const float s = kFluidMaxSpin / wmag;
        rs.wx *= s; rs.wy *= s; rs.wz *= s;
    }
    const float w = std::min(wmag, kFluidMaxSpin);
    const float angle = w * dt;
    if (angle > 1.0e-8f) {
        const float half_angle = 0.5f * angle;
        const float k = std::sin(half_angle) / w;
        const float dx = rs.wx * k, dy = rs.wy * k, dz = rs.wz * k, dw = std::cos(half_angle);
        // q = dq * q (rotation by w about the world axes, applied after the current orientation)
        const float nx = dw * rs.qx + dx * rs.qw + dy * rs.qz - dz * rs.qy;
        const float ny = dw * rs.qy - dx * rs.qz + dy * rs.qw + dz * rs.qx;
        const float nz = dw * rs.qz + dx * rs.qy - dy * rs.qx + dz * rs.qw;
        const float nw = dw * rs.qw - dx * rs.qx - dy * rs.qy - dz * rs.qz;
        const float inv = 1.0f / std::sqrt(nx * nx + ny * ny + nz * nz + nw * nw);
        rs.qx = nx * inv; rs.qy = ny * inv; rs.qz = nz * inv; rs.qw = nw * inv;
    }
}

void fluid_quaternion_to_angle_axis(float qx, float qy, float qz, float qw, float out[4]) {
    // atan2 form: acos(w) and sqrt(1 - w^2) lose most of their float precision
    // for small rotations (w near 1), which is the common per-frame case.
    constexpr float kRadToDeg = 57.29577951308232f;
    const float sign = qw < 0.0f ? -1.0f : 1.0f;  // take the shorter rotation
    const float s = std::sqrt(qx * qx + qy * qy + qz * qz);
    out[0] = 0.0f; out[1] = 0.0f; out[2] = 0.0f; out[3] = 1.0f;
    if (s > 1.0e-12f) {
        out[0] = 2.0f * std::atan2(s, sign * qw) * kRadToDeg;
        out[1] = sign * qx / s; out[2] = sign * qy / s; out[3] = sign * qz / s;
    }
}
