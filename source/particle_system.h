#pragma once
#include "fluid_density_grid.h"
#include "fluid_gpu_d3d11.h"
#include "fluid_sph_solver.h"
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

enum class FluidBackend { Cpu, GpuD3D11 };

// One shape's worth of input for jit.gl.multiple, ready to copy into float32
// matrices with one cell per instance.
struct InstanceGroup {
    std::vector<float> position;  // 3 per instance
    std::vector<float> rotate;    // 4 per instance: angle in degrees, then axis x y z (Jitter's `rotate` format)
    std::vector<float> scale;     // 3 per instance
    std::size_t count() const { return position.size() / 3; }
};

class ParticleSystem {
public:
    explicit ParticleSystem(std::uint32_t count = 10000);
    void resize(std::uint32_t count);
    void reset();                       // re-lays the lattice using config.particle_spacing
    void step(float dt);
    void set_gravity(float x, float y, float z);
    // Tilts gravity as if the container were rotated, keeping its magnitude.
    // roll turns it toward +x, pitch toward +z (degrees); 0, 0 is straight down -y.
    // `g` is the magnitude; pass a value <= 0 to keep the current one.
    void set_tilt(float roll_degrees, float pitch_degrees, float g = 0.0f);
    void set_bounds(float minimum, float maximum);

    // Named scalar parameters (radius, rest_density, spacing, mass, sound_speed,
    // viscosity, restitution, cfl, substeps, threads). Returns false if unknown.
    bool set_param(const std::string& name, float value);

    // ---- object particles (drawn as instanced meshes) ----
    // `count` particles, spread evenly through the particle list, become
    // objects: they spin with the flow and appear in the instance output.
    // Their shape ids cycle through 0..shapes-1. Both calls also discard any
    // per-particle assign_shape() choices.
    void set_object_count(std::uint32_t count);
    void set_shape_count(std::uint32_t shapes);
    // Density of the objects relative to the fluid (1 = neutral, < 1 floats, > 1 sinks).
    // Applies to every object particle, including ones created later.
    void set_object_density(float ratio);
    float object_density() const noexcept { return object_density_; }
    bool assign_shape(std::uint32_t particle, std::uint32_t shape);  // false if out of range
    // Per-shape mesh correction, applied when instances are built (not to physics):
    // scale multiplies each instance's scale; offset is a pivot shift in the
    // mesh's local frame, so it turns with the instance. Both false if out of range.
    bool set_shape_scale(std::uint32_t shape, float x, float y, float z);
    bool set_shape_offset(std::uint32_t shape, float x, float y, float z);
    std::uint32_t object_count() const noexcept { return object_count_; }
    std::uint32_t shape_count() const noexcept { return shape_count_; }

    // Reads the current state and groups the object particles by shape.
    // Always returns shape_count() groups; an empty group holds one invisible
    // (zero-scale) instance because Jitter matrices cannot have zero cells.
    void build_instances(std::vector<InstanceGroup>& groups);

    // ---- multiple fluids ----
    // Layers bottom to top, columns -x to +x, mixed shuffled, core inside to outside, diagonal low-left to
    // high-right, slabs back to front, sectors pie slices round the centre; stripes and checker repeat.
    enum class Fill { Layers, Columns, Mixed, Core, Diagonal, Slabs, Sectors, Stripes, Checker };
    // 1..4 fluids, dealt equal shares of the particles by the current fill. With more than one,
    // objects are grouped by phase (shape index = phase), so set_shape_count() at least as high.
    // `dealt` limits how many of them the fill hands out (0 = all); the rest start empty and only
    // gain particles from the pour stream (param pour_phase).
    void set_phase_count(std::uint32_t phases, std::uint32_t dealt = 0);
    bool set_phase(std::uint32_t phase, float density_ratio, float viscosity, float flow_index, float gravity = 1.0f);
    void set_fill(Fill fill);                    // re-deals the particles where they are now

    // ---- tools ----
    // Vertical stirring rod at (x, z); its speed comes from how far it moved since the last step.
    void set_stirrer(float x, float z, float radius);
    // Hidden sphere `index`: moves to `at` over the next step; a new or growing one inflates
    // gently so it does not throw the fluid it appears in. radius <= 0 removes it at once.
    void set_ghost(int index, const FluidVec3& at, float radius);
    void clear_ghosts();
    void set_well(const FluidVec3& at, float strength, float radius, float swirl);
    // Static props (see FluidProp). `index` 0..95; the count covers every index set so far.
    void set_prop(int index, const FluidProp& prop);
    void clear_props();
    // Pour stream from `at` with `velocity`; radius 0 stops it.
    void set_pour(const FluidVec3& at, const FluidVec3& velocity, float radius);

    // ---- ground ----
    // Land that holds the fluid (see fluid_terrain.h). Null, or an invalid one, removes it; false if invalid.
    bool set_terrain(std::shared_ptr<const FluidTerrain> terrain);
    // Fills the hollow under (x, z) up to `level` with resting particles, `spacing` apart. This sets the
    // particle count, and reset() fills it again. `overflow`: the water reaches the edge of the terrain.
    struct PoolFill { std::uint32_t particles = 0; bool overflow = false; };
    PoolFill fill_pool(float x, float z, float level);  // 0 particles: nothing changed (dry there, or too many)
    void clear_pool() { pool_.clear(); }                // reset() lays the plain lattice again

    // ---- surface mesh ----  (see fluid_surface_mesh.h)
    void set_mesh(const FluidMeshSpec& spec);
    bool download_mesh(std::vector<float>& vertices, bool wait = false) { return solver_->download_mesh(vertices, wait); }

    // ---- surface field ----
    // Splats the current particles into an nx*ny*nz scalar field covering the
    // bounds cube (see fluid_density_grid.h): ~1 inside fluid, ~0.5 at the surface.
    // Returns false if the size is invalid. `grid_radius` (param) is the kernel size in spacings.
    bool build_density_grid(int nx, int ny, int nz, std::vector<float>& out) const;
    // Cube the grid covers. lo >= hi (the default) means the simulation bounds.
    void set_grid_range(float lo, float hi);

    // ---- rigid bodies (both backends) ----
    // A body is a sphere or box of sample particles that the fluid pushes and that pushes
    // the fluid back. `density_ratio` is body density / fluid density: below 1 it floats,
    // above 1 it sinks. `shape` picks which instance group (shapes N) draws it; the
    // instance scale is the radius (sphere) or half extents (box), so a mesh that is 1 unit
    // in radius or half extent fits, and shape_scale corrects other meshes. Returns false
    // if the size is invalid, the shape group does not exist, or the backend is not CPU.
    bool add_body_sphere(float radius, float x, float y, float z, float density_ratio, std::uint32_t shape = 0);
    bool add_body_box(float hx, float hy, float hz, float x, float y, float z, float density_ratio, std::uint32_t shape = 0);
    // A body in the form of the solid of `parts` (given about the object's own origin, which starts
    // at (x, y, z)). Nothing is drawn for it: the caller draws it from body_poses(), found by `tag`.
    bool add_body_parts(const std::vector<FluidProp>& parts, float x, float y, float z, float density_ratio, int tag);
    void remove_body(int tag);           // the other bodies carry on as they were
    struct BodyPose { int tag; float x, y, z, qx, qy, qz, qw; };  // where each tagged object's origin is now
    std::vector<BodyPose> body_poses() const;
    void clear_bodies();
    std::uint32_t body_count() const noexcept { return static_cast<std::uint32_t>(solver_->bodies().size()); }
    const std::vector<FluidBodyState>& bodies() const noexcept { return solver_->bodies(); }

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
    const std::vector<FluidRenderState>& render_state() const noexcept { return solver_->render_state(); }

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
    std::uint32_t object_count_ = 1000;
    std::uint32_t shape_count_ = 1;
    float object_scale_ = 1.0f;
    float object_density_ = 1.0f;
    float stir_target_x_ = 0.0f, stir_target_z_ = 0.0f;
    FluidGhost ghost_target_[kFluidMaxGhosts] = {};
    float grid_radius_ = 2.0f;
    std::uint32_t object_shapes_ = 0;  // objects deal round-robin into this many shape groups; 0 = all
    float grid_lo_ = 0.0f, grid_hi_ = 0.0f;
    static constexpr std::uint32_t kMaxShapes = 64;
    FluidVec3 shape_scale_[kMaxShapes];
    FluidVec3 shape_offset_[kMaxShapes];
    std::vector<FluidInstance> instances_;
    struct BodyVisual {
        std::uint32_t shape; float sx, sy, sz; FluidBodyDesc desc;
        bool hidden = false; int tag = -1; FluidVec3 centre{0.0f, 0.0f, 0.0f};  // centre of mass from the object's origin
    };  // desc: to rebuild on a backend switch
    std::vector<BodyVisual> body_visuals_;
    bool add_body_samples(std::vector<FluidVec3> samples, float sx, float sy, float sz, float x, float y, float z,
                          float density_ratio, std::uint32_t shape);
    void refresh_positions() const;   // reads them back if the solver has moved on; on the GPU this waits
    std::vector<FluidVec3> pool_;     // where fill_pool() put the particles

    void apply_object_layout(std::vector<FluidRenderState>& state) const;
    void deal_phases(std::vector<FluidRenderState>& state) const;
    Fill fill_ = Fill::Layers;
    std::uint32_t dealt_phases_ = 0;
    mutable std::vector<FluidVec3> positions_;
    mutable bool positions_stale_ = false;
};
