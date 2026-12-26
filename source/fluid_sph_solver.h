#pragma once
#include "fluid_terrain.h"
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
    kFluidFlagBody = 4u,     // sample particle of a rigid body (moved by the body, not integrated itself)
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

// ---- multiple fluids -------------------------------------------------------
// With phase_count > 1 every fluid particle belongs to a phase, held in bits 8-9 of its render
// flags. All particles keep the same mass for the density sum; a phase's density_ratio divides the
// pressure and viscosity forces its particles feel, so heavy phases sink and momentum is conserved.
constexpr int kFluidMaxPhases = 4;
constexpr std::uint32_t kFluidPhaseShift = 8;
constexpr std::uint32_t kFluidPhaseMask = 3u << kFluidPhaseShift;
struct FluidPhase {
    float density_ratio = 1.0f;  // 0.25 .. 4
    float viscosity = 50.0f;
    float flow_index = 1.0f;     // power law, as FluidSPHConfig::flow_index
    float gravity = 1.0f;        // -1 .. 2: share of gravity felt. Below 1 is also dragged, so a
                                 // negative value behaves like a vapour that drifts upward.
};

constexpr int kFluidMaxGhosts = 16;
struct FluidGhost { float x = 0, y = 0, z = 0, radius = 0, vx = 0, vy = 0, vz = 0, pad = 0; };

// ---- static props -----------------------------------------------------------
// Solid shapes that are placed in the tank and push the fluid and rigid bodies aside. They do not
// move under forces; they may spin (a mower blade, a water wheel) and may pull fluid toward them.
// 24 floats, read by the HLSL as gProps (keep the order).
enum FluidPropType { kPropSphere, kPropBox, kPropCapsule, kPropCone, kPropShell, kPropTorus, kPropBowl, kPropEllipsoid,
                     kPropTypeCount };
// Added to a prop's type: it moves the fluid but rigid bodies pass through it (the moving parts of a
// floating object, which would otherwise collide with their own hull).
constexpr int kPropFluidOnly = 8;
constexpr int fluid_prop_kind(float type) { return static_cast<int>(type) % kPropFluidOnly; }
struct FluidProp {
    float cx = 0, cy = 0, cz = 0, type = 0;          // centre, FluidPropType
    float qx = 0, qy = 0, qz = 0, qw = 1;            // local -> world
    float a = 0.5f, b = 0.5f, c = 0.5f, thick = 0;   // sizes (see fluid_prop_distance), wall half thickness
    float wx = 0, wy = 0, wz = 0, pull = 0;          // spin (rad/s, world), attraction (m/s^2)
    float ox = 0, oy = 0, oz = 0, swirl = 0;         // point the spin turns about, swirl of the attraction
    float vx = 0, vy = 0, vz = 0, bound = 0;         // velocity of the surface, bounding radius (set by the solver)
};
static_assert(sizeof(FluidProp) == 96, "HLSL reads props as 24 floats");
constexpr int kFluidMaxProps = 256;

// ---- surface mesh ------------------------------------------------------------
// See fluid_surface_mesh.h. The box holds nx * ny * nz sample points, `cell` apart, from (x0, y0, z0).
struct FluidMeshSpec {
    float x0 = 0.0f, y0 = 0.0f, z0 = 0.0f, cell = 0.25f;
    int nx = 24, ny = 24, nz = 24;
    std::uint32_t max_triangles = 0;    // 0 = no mesh. Triangles beyond this are left out
    float radius = 2.0f;                // kernel radius in particle spacings (kept within the support radius)
    float iso = 0.5f;                   // where between empty (0) and full (1) the surface lies
    float drop = 0.45f;                 // size of lone drops in particle spacings, 0 = none
    float glow[kFluidMaxPhases] = {0.0f, 0.0f, 0.0f, 0.0f};  // light each fluid gives off
    float grain = 0.0f;                 // 0 .. 0.2: how far the texture coordinate wanders about the mixture's place on the
    float grain_length = 1.0f;          // page, there and back within this length, so that one fluid shows a patch of texture
};
constexpr int kFluidMeshMaxDim = 128;
constexpr std::size_t kFluidMeshMaxPoints = 1u << 20;
constexpr std::uint32_t kFluidMeshMaxTriangles = 60000;
constexpr float kFluidMeshLonely = 0.3f;  // a particle where the field is below this is drawn as a drop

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
    // Walls act as if the space beyond them were filled with fluid at rest density: they add the
    // density and the pressure force that missing half-space would give. Without it, particles
    // resting on the floor read a low density, get no pressure, and the pool boils.
    bool wall_boundary = true;
    float spin_response = 8.0f;       // 1/s: how fast object particles adopt the flow's rotation; 0 = no spin

    // Non-Newtonian (power law): apparent viscosity = viscosity * (shear_rate / shear_ref)^(flow_index - 1),
    // with that factor held within [visc_min, visc_max]. flow_index 1 = Newtonian (the law is skipped),
    // below 1 thins under shear (paint), above 1 thickens (cornstarch and water).
    float flow_index = 1.0f;
    float shear_ref = 5.0f;           // 1/s: the shear rate at which the apparent viscosity equals `viscosity`
    float visc_min = 0.1f, visc_max = 10.0f;

    // Stirring rod: a vertical cylinder of radius stir_radius (0 = off) that pushes fluid aside.
    float stir_x = 0.0f, stir_z = 0.0f, stir_radius = 0.0f, stir_vx = 0.0f, stir_vz = 0.0f;

    // Hidden shapes: spheres that are not drawn but push fluid aside (radius 0 = off). Rigid bodies
    // pass through them.
    FluidGhost ghosts[kFluidMaxGhosts];

    // Gravity well: an extra pull of well_strength (m/s^2) toward a point, falling to zero within
    // well_radius of it. well_swirl (rad/s) turns the captured fluid about the vertical axis.
    float well_x = 0.0f, well_y = 0.0f, well_z = 0.0f, well_strength = 0.0f, well_radius = 1.0f, well_swirl = 0.0f;

    // Pour stream (emit_radius 0 = off). The particle count is fixed, so the stream takes fluid
    // particles from the pool in index order and relaunches them at the nozzle.
    float emit_x = 0.0f, emit_y = 0.0f, emit_z = 0.0f;
    float emit_vx = 0.0f, emit_vy = 0.0f, emit_vz = 0.0f, emit_radius = 0.0f;
    int emit_phase = -1;              // phase given to poured particles; -1 keeps their own

    std::uint32_t phase_count = 1;    // 1 = single fluid: `viscosity` and `flow_index` above apply
    FluidPhase phases[kFluidMaxPhases];
    float separation = 0.0f;          // extra pressure between unlike phases (0 .. 2): keeps them from mixing

    std::uint32_t prop_count = 0;     // static props in use
    FluidProp props[kFluidMaxProps];

    std::shared_ptr<const FluidTerrain> terrain;  // null = none. Shared and never changed: replace it to change the ground
    FluidMeshSpec mesh;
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
// ---- rigid bodies --------------------------------------------------------
// A body is a lattice of sample particles that takes part in the fluid's pressure
// and viscosity like any other particle. Instead of being integrated one by one, the
// forces on its samples are summed into one force and torque, and the body moves as
// a rigid object. Pair forces are symmetric, so the fluid pushes the body and the
// body pushes the fluid back with the same momentum.
struct FluidBodyDesc {
    std::vector<FluidVec3> samples;  // body-frame points; the solver recentres them on their centroid
    float spacing = 0.12f;           // lattice spacing the samples stand for: each owns spacing^3 of volume
    float density_ratio = 1.0f;      // body density / rest density (clamped to 0.1 .. 20); 1 = neutrally buoyant
    FluidVec3 position{0.0f, 0.0f, 0.0f};  // where the centroid starts
    FluidVec3 velocity{0.0f, 0.0f, 0.0f};
    FluidVec3 omega{0.0f, 0.0f, 0.0f};     // initial angular velocity, rad/s
    float qx = 0.0f, qy = 0.0f, qz = 0.0f, qw = 1.0f;  // initial orientation
};

struct FluidBodyState {
    float px = 0, py = 0, pz = 0;        // centre of mass
    float vx = 0, vy = 0, vz = 0;
    float qx = 0, qy = 0, qz = 0, qw = 1;
    float wx = 0, wy = 0, wz = 0;        // angular velocity, world frame
    float mass = 0;
    std::uint32_t first = 0, count = 0;  // this body's sample particles, user indices [first, first + count)
};

constexpr float kFluidMinBodyRatio = 0.1f;
constexpr float kFluidMaxBodyRatio = 20.0f;
constexpr std::uint32_t kFluidMaxBodySamples = 200000;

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

    // The surface mesh of the newest step that has finished (config().mesh.max_triangles > 0).
    // Returns false when there is nothing newer than the last call. A GPU mesh arrives a frame or two
    // late, so that nobody waits for it; `wait` waits for the latest step instead.
    virtual bool download_mesh(std::vector<float>& vertices, bool wait = false) = 0;
    virtual const char* backend_name() const noexcept = 0;
    virtual FluidStateView state() const noexcept = 0;
    // Non-empty once the backend has failed irrecoverably (for example a GPU
    // device loss). The caller should switch backends.
    virtual const char* last_error() const noexcept { return ""; }

    // Rigid bodies (CPU and D3D11 backends). add_body appends the body's samples after
    // the fluid particles and returns false if the backend cannot do it or the input is
    // invalid. set_particles() removes every body.
    virtual bool add_body(const FluidBodyDesc&) { return false; }
    virtual void clear_bodies() {}
    virtual const std::vector<FluidBodyState>& bodies() const noexcept {
        static const std::vector<FluidBodyState> none;
        return none;
    }
    // Particles that belong to bodies; they are the last entries of particles().
    virtual std::uint32_t body_particle_count() const noexcept { return 0; }
};

std::unique_ptr<IFluidSolver> make_cpu_fluid_solver(const FluidSPHConfig& config = {});
