#pragma once
#include <cstdint>
#include <memory>
#include <vector>

struct FluidParticle {
    float px, py, pz;
    float vx, vy, vz;
    float density;
    float pressure;
};

struct FluidVec3 { float x, y, z; };

enum : std::uint32_t {
    kFluidFlagActive = 1u,   // particle takes part in the simulation
    kFluidFlagObject = 2u,   // particle is drawn as an instanced object (and spins with the flow)
};

// Per-particle state used only for rendering instanced objects. Kept apart from
// FluidParticle so the SPH kernels never touch it unless a particle is an object.
// 52 bytes; layout must match RenderState in fluid_kernels.hlsl.
struct FluidRenderState {
    float qx = 0.0f, qy = 0.0f, qz = 0.0f, qw = 1.0f;   // orientation, unit quaternion
    float wx = 0.0f, wy = 0.0f, wz = 0.0f;              // angular velocity, rad/s, world frame
    std::uint32_t flags = kFluidFlagActive;
    float sx = 1.0f, sy = 1.0f, sz = 1.0f;              // visual scale
    std::uint32_t shape = 0;                            // which shape/mesh group
    // Object density / fluid density. 1 = neutrally buoyant (default), < 1 floats,
    // > 1 sinks. Scales the pressure acceleration an object particle feels.
    float density_ratio = 1.0f;
};

// One readback record per particle: everything a renderer needs. 48 bytes.
struct FluidInstance {
    float px, py, pz;
    float qx, qy, qz, qw;
    float sx, sy, sz;
    std::uint32_t shape;
    std::uint32_t flags;
};

struct FluidSPHConfig {
    float support_radius = 0.25f;     // kernel support h
    float rest_density = 1000.0f;
    float particle_spacing = 0.12f;   // lattice pitch used by reset() and auto-mass
    float particle_mass = 0.0f;       // <= 0 means auto: rest_density * spacing^3
    float sound_speed = 20.0f;        // numerical c; stiffness = rest_density * c^2.
                                      // Should be ~10x the peak fluid speed (see README).
    float viscosity = 0.05f;
    float gravity_x = 0.0f, gravity_y = -9.81f, gravity_z = 0.0f;
    float bounds_min = -5.0f, bounds_max = 5.0f;
    float restitution = 0.35f;
    float cfl = 0.4f;                 // substep dt <= cfl * h / (c + max_speed)
    std::uint32_t max_substeps = 4;   // upper bound on CFL substeps per step()
    std::uint32_t threads = 0;        // 0 = hardware concurrency (capped at 16)
    bool clamp_negative_pressure = true;
    float spin_response = 8.0f;       // 1/s: how fast object particles adopt the flow's rotation; 0 = no spin
};

struct FluidStepStats {
    std::uint32_t substeps = 0;
    float dt_substep = 0.0f;
    float max_speed = 0.0f;           // after the last substep
    float mean_density_ratio = 0.0f;  // mean(rho) / rest_density, last substep
    float step_ms = 0.0f;             // wall time of the whole step()
};

// Opaque view of the authoritative particle state, so a consumer never has to
// reconstruct it from a CPU array. Layout of one particle is FluidParticle
// (32 bytes). Only valid until the next step()/set_particles()/backend switch.
enum class FluidStateKind { None, CpuArray, D3D11Buffer };
struct FluidStateView {
    FluidStateKind kind = FluidStateKind::None;
    std::uint32_t count = 0;
    std::uint32_t stride_bytes = 0;
    const void* data = nullptr;  // CpuArray: const FluidParticle*   D3D11Buffer: ID3D11Buffer*
    void* device = nullptr;      // D3D11Buffer: ID3D11Device* that owns the buffer
};

// Backend seam: ParticleSystem only talks to this interface, so a GPU
// implementation can be dropped in behind make_*_fluid_solver() without
// touching the Max wrapper.
class IFluidSolver {
public:
    virtual ~IFluidSolver() = default;
    virtual void set_config(const FluidSPHConfig& config) = 0;
    virtual const FluidSPHConfig& config() const noexcept = 0;
    virtual void set_particles(std::vector<FluidParticle> particles) = 0;
    virtual const std::vector<FluidParticle>& particles() const noexcept = 0;
    virtual void step(float dt) = 0;
    virtual const FluidStepStats& stats() const noexcept = 0;

    // Copies current positions in user order. This is the cheap per-frame path:
    // a GPU backend reads back just xyz, not whole particles.
    virtual void download_positions(std::vector<FluidVec3>& out) = 0;

    // Per-particle render state. set_render_state() ignores a vector whose size
    // differs from the particle count. set_particles() resets it to defaults.
    // render_state() is a slow path on the GPU (full readback).
    virtual void set_render_state(std::vector<FluidRenderState> state) = 0;
    virtual const std::vector<FluidRenderState>& render_state() const noexcept = 0;
    // Position + orientation + scale + shape + flags for every particle, in user order.
    virtual void download_instances(std::vector<FluidInstance>& out) = 0;
    virtual const char* backend_name() const noexcept = 0;
    virtual FluidStateView state() const noexcept = 0;
    // Non-empty once the backend has failed irrecoverably (for example a GPU
    // device loss). The caller should switch backends.
    virtual const char* last_error() const noexcept { return ""; }
};

std::unique_ptr<IFluidSolver> make_cpu_fluid_solver(const FluidSPHConfig& config = {});
