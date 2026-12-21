#pragma once
// Config sanitising, derived kernel constants and substep planning shared by
// every solver backend, so CPU and GPU use identical numerics.
#include "fluid_sph_solver.h"
#include <cstddef>
#include <cstdint>

struct FluidDerived {
    float mass = 1.0f;
    float stiffness = 0.0f;  // rest_density * sound_speed^2
    float h2 = 0.0f;
    float inv_h = 0.0f;
    float poly6 = 0.0f;
    float spiky = 0.0f;      // negative: gradient points toward decreasing density
    float visc = 0.0f;
};

// Clamps every field to a sane range. Inverted bounds fall back to `previous`.
FluidSPHConfig fluid_sanitize_config(const FluidSPHConfig& requested, const FluidSPHConfig& previous);

// `config` must already be sanitised (particle_mass <= 0 means auto mass).
FluidDerived fluid_derive(const FluidSPHConfig& config);

constexpr float kFluidMaxStepDt = 0.02f;

// Splits one frame into CFL-limited substeps. Returns the substep count and
// writes the (clamped) frame dt split evenly into *sub_dt.
std::uint32_t fluid_plan_substeps(const FluidSPHConfig& config, float dt, float max_speed, float* sub_dt);

// Hash-grid bucket count: power of two >= n, within [1024, 2^22].
std::uint32_t fluid_table_size(std::size_t n);
