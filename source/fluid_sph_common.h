#pragma once
// Config sanitising, derived kernel constants and substep planning shared by
// every solver backend, so CPU and GPU use identical numerics.
#include "fluid_sph_solver.h"
#include <cstddef>
#include <cstdint>
#include <vector>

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
constexpr float kFluidMaxSpin = 50.0f;  // rad/s safety clamp on object spin
// Object density ratio is clamped to this range (the HLSL uses the same literals).
constexpr float kFluidMinDensityRatio = 0.05f;
constexpr float kFluidMaxDensityRatio = 20.0f;

// Wall boundary terms (see FluidSPHConfig::wall_boundary). For a particle at distance d from a
// flat wall, both integrate a kernel over the half-space beyond the wall. The HLSL repeats
// these formulas; tests keep them in step.
//   density fraction: integral of poly6 over the half-space, 0.5 at the wall, 0 at d >= h
//   force factor:     integral of the spiky gradient along the wall normal, 1.5/h at the wall, 0 at d >= h
float fluid_wall_density_fraction(float d, float h);
float fluid_wall_force_factor(float d, float h);
//   drag factor:      integral of the viscosity kernel, 7.5/h^2 at the wall, 0 at d >= h. Times viscosity / density
//                     it is how fast fluid at rest beyond the wall slows the particle (1/s). Used on terrain,
//                     where without it pressure errors on slopes keep the fluid simmering.
float fluid_wall_drag_factor(float d, float h);

// Kernel radius of the surface mesh in metres. The GPU looks for particles in neighbouring hash cells, one support radius wide.
inline float fluid_mesh_radius(const FluidSPHConfig& c) {
    const float r = c.mesh.radius * c.particle_spacing;
    return r < c.support_radius ? r : c.support_radius;
}

// Moves angular velocity toward `target` (rad/s) at `response` per second, clamps
// it, and rotates the orientation by it over dt (exact axis-angle step).
// The GPU kernel repeats this math in fluid_kernels.hlsl; tests keep them in step.
void fluid_update_spin(FluidRenderState& rs, float target_x, float target_y, float target_z,
                       float response, float dt);

// Splits one frame into CFL-limited substeps. Returns the substep count and
// writes the (clamped) frame dt split evenly into *sub_dt.
std::uint32_t fluid_plan_substeps(const FluidSPHConfig& config, float dt, float max_speed, float* sub_dt);

// Hash-grid bucket count: power of two >= n, within [1024, 2^22].
std::uint32_t fluid_table_size(std::size_t n);

// Converts a unit quaternion to Jitter's `rotate` format: angle in degrees plus
// an axis, taking the shorter rotation (angle in [0, 180]). The identity maps to
// angle 0 about (0, 0, 1), matching Jitter's default. out = {angle, x, y, z}.
void fluid_quaternion_to_angle_axis(float qx, float qy, float qz, float qw, float out[4]);

// Rigid-body setup shared by every backend: validates the description, recentres the
// samples on their centroid, computes mass and inertia (body frame) and the initial
// state. `first` is the index the body's first sample will get. False on invalid input.
struct FluidBodyBuild {
    std::vector<FluidVec3> local;  // samples about the centre of mass, body frame
    float inertia[9] = {};         // row-major, body frame
    float inv_inertia[9] = {};
    FluidBodyState state;
};
bool fluid_build_body(const FluidBodyDesc& desc, float rest_density, std::size_t first, FluidBodyBuild& out);

// World position and velocity of one body sample (density and pressure untouched).
// The HLSL kernel CSBodySamples repeats this math.
void fluid_place_body_sample(const FluidBodyState& st, const FluidVec3& local, FluidParticle& p);

// ---- non-Newtonian viscosity (the HLSL repeats this math) ------------------
inline bool fluid_non_newtonian(const FluidSPHConfig& c) { return c.flow_index != 1.0f && c.viscosity > 0.0f; }
inline bool fluid_phased(const FluidSPHConfig& c) { return c.phase_count > 1; }
inline std::uint32_t fluid_phase_of(std::uint32_t flags) { return (flags & kFluidPhaseMask) >> kFluidPhaseShift; }
// Viscosity is carried per particle for power-law fluids and for multiple fluids.
inline bool fluid_particle_viscosity(const FluidSPHConfig& c) { return fluid_phased(c) || fluid_non_newtonian(c); }
// Largest viscosity the explicit integrator stays well inside stability with, for this substep.
float fluid_viscosity_cap(const FluidSPHConfig& config, float sub_dt);

// ---- pour stream ------------------------------------------------------------
// Which particles to relaunch this frame: `count` fluid indices starting at `first` (wrapping).
struct FluidEmitState { float pending = 0.0f; std::uint32_t cursor = 0, sequence = 0; };
struct FluidEmitBatch { std::uint32_t first = 0, count = 0, sequence = 0; float dt = 0.0f; };
FluidEmitBatch fluid_plan_emit(const FluidSPHConfig& config, float frame_dt, std::size_t fluid_count, FluidEmitState& state);
// Position and velocity of the k-th particle of a batch (CSEmit repeats this).
void fluid_emit_particle(const FluidSPHConfig& config, const FluidEmitBatch& batch, std::uint32_t k, FluidParticle& p);

// ---- gravity well and hidden shapes (the HLSL repeats this math) --------------
// Adds the well's acceleration for a fluid particle to (ax, ay, az).
void fluid_well_accel(const FluidSPHConfig& config, const FluidParticle& p, float& ax, float& ay, float& az);
// Moves a particle out of every hidden sphere and removes its inward speed relative to it.
void fluid_ghost_push(const FluidSPHConfig& config, FluidParticle& p);
int fluid_ghost_count(const FluidSPHConfig& config);  // highest sphere in use + 1

// ---- static props (the HLSL repeats this math) --------------------------------
// Signed distance from a world point to the prop's surface (negative inside).
float fluid_prop_distance(const FluidProp& prop, float x, float y, float z);
// Radius of a sphere about the centre that holds the whole prop.
float fluid_prop_bound(const FluidProp& prop);
// Pushes a particle out of every prop (keeping `margin` off the surface) and removes its speed into it.
void fluid_prop_push(const FluidSPHConfig& config, FluidParticle& p, float margin);
// Adds the pull and swirl of attracting props to (ax, ay, az).
void fluid_prop_accel(const FluidSPHConfig& config, const FluidParticle& p, float& ax, float& ay, float& az);
// Pushes a particle out of the ground and bounces the speed it had into it.
void fluid_terrain_push(const FluidSPHConfig& config, FluidParticle& p);
// Depth (0 = not touching) of a point inside any prop or below ground, and the way out.
float fluid_prop_depth(const FluidSPHConfig& config, float x, float y, float z, float margin, float out_normal[3]);
