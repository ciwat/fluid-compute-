#include "particle_system.h"
#include "fluid_sph_common.h"
#include <algorithm>
#include <cmath>
#include <vector>

ParticleSystem::ParticleSystem(std::uint32_t count) : solver_(make_cpu_fluid_solver()) {
    for (std::uint32_t k = 0; k < kMaxShapes; ++k) {
        shape_scale_[k] = {1.0f, 1.0f, 1.0f};
        shape_offset_[k] = {0.0f, 0.0f, 0.0f};
    }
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
    if (backend_ != FluidBackend::Cpu && solver_->last_error()[0] != '\0') {
        fall_back_to_cpu(solver_->last_error());  // the CPU backend is active afterwards, so this cannot recurse
        return;
    }
    std::vector<FluidRenderState> state(count_);  // fresh orientation, spin and scale
    apply_object_layout(state);
    solver_->set_render_state(std::move(state));
}

void ParticleSystem::apply_object_layout(std::vector<FluidRenderState>& state) const {
    const std::size_t n = state.size();
    const std::size_t objects = std::min<std::size_t>(object_count_, n);
    for (auto& s : state) { s.flags = kFluidFlagActive; s.shape = 0; s.density_ratio = 1.0f; }
    for (std::size_t j = 0; j < objects; ++j) {
        const std::size_t i = j * n / objects;  // evenly spread, strictly increasing because objects <= n
        state[i].flags = kFluidFlagActive | kFluidFlagObject;
        state[i].shape = static_cast<std::uint32_t>(j % shape_count_);
        state[i].density_ratio = object_density_;
    }
}

void ParticleSystem::set_object_count(std::uint32_t count) {
    object_count_ = std::min<std::uint32_t>(count, 1000000);
    auto state = solver_->render_state();  // keep orientation and spin of particles that stay objects
    apply_object_layout(state);
    solver_->set_render_state(std::move(state));
}

void ParticleSystem::set_shape_count(std::uint32_t shapes) {
    shape_count_ = std::clamp<std::uint32_t>(shapes, 1, kMaxShapes);
    auto state = solver_->render_state();
    apply_object_layout(state);
    solver_->set_render_state(std::move(state));
}

bool ParticleSystem::assign_shape(std::uint32_t particle, std::uint32_t shape) {
    if (particle >= count_ || shape >= shape_count_) return false;
    auto state = solver_->render_state();
    state[particle].shape = shape;
    solver_->set_render_state(std::move(state));
    return true;
}

bool ParticleSystem::set_shape_scale(std::uint32_t shape, float x, float y, float z) {
    if (shape >= kMaxShapes || !std::isfinite(x + y + z)) return false;
    shape_scale_[shape] = {std::max(x, 0.0f), std::max(y, 0.0f), std::max(z, 0.0f)};
    return true;
}

bool ParticleSystem::set_shape_offset(std::uint32_t shape, float x, float y, float z) {
    if (shape >= kMaxShapes || !std::isfinite(x + y + z)) return false;
    shape_offset_[shape] = {x, y, z};
    return true;
}

void ParticleSystem::build_instances(std::vector<InstanceGroup>& groups) {
    solver_->download_instances(instances_);
    groups.assign(shape_count_, InstanceGroup{});
    for (const FluidInstance& in : instances_) {
        if (!(in.flags & kFluidFlagObject)) continue;
        const std::uint32_t shape = std::min<std::uint32_t>(in.shape, shape_count_ - 1);
        InstanceGroup& g = groups[shape];
        float aa[4];
        fluid_quaternion_to_angle_axis(in.qx, in.qy, in.qz, in.qw, aa);
        const FluidVec3 ss = shape_scale_[shape];
        const float sx = in.sx * object_scale_ * ss.x, sy = in.sy * object_scale_ * ss.y, sz = in.sz * object_scale_ * ss.z;

        // Jitter draws position * rotate * scale * mesh, so a pivot offset o in mesh
        // units lands at p + R(S o). Rotate S o by the quaternion: v + 2w(u x v) + 2u x (u x v).
        const FluidVec3 o = shape_offset_[shape];
        float px = in.px, py = in.py, pz = in.pz;
        if (o.x != 0.0f || o.y != 0.0f || o.z != 0.0f) {
            const float vx = o.x * sx, vy = o.y * sy, vz = o.z * sz;
            const float ux = in.qx, uy = in.qy, uz = in.qz, w = in.qw;
            const float cx = uy * vz - uz * vy, cy = uz * vx - ux * vz, cz = ux * vy - uy * vx;
            const float dx = uy * cz - uz * cy, dy = uz * cx - ux * cz, dz = ux * cy - uy * cx;
            px += vx + 2.0f * (w * cx + dx);
            py += vy + 2.0f * (w * cy + dy);
            pz += vz + 2.0f * (w * cz + dz);
        }
        g.position.insert(g.position.end(), {px, py, pz});
        g.rotate.insert(g.rotate.end(), {aa[0], aa[1], aa[2], aa[3]});
        g.scale.insert(g.scale.end(), {sx, sy, sz});
    }
    for (InstanceGroup& g : groups) {
        if (g.count() == 0) {
            g.position = {0.0f, 0.0f, 0.0f};
            g.rotate = {0.0f, 0.0f, 0.0f, 1.0f};
            g.scale = {0.0f, 0.0f, 0.0f};
        }
    }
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
    next->set_render_state(solver_->render_state());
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

void ParticleSystem::set_tilt(float roll_degrees, float pitch_degrees, float g) {
    if (!std::isfinite(roll_degrees) || !std::isfinite(pitch_degrees)) return;
    auto config = solver_->config();
    if (!(g > 0.0f)) {
        g = std::sqrt(config.gravity_x * config.gravity_x + config.gravity_y * config.gravity_y +
                      config.gravity_z * config.gravity_z);
    }
    constexpr float kDeg = 0.017453292519943295f;
    const float r = roll_degrees * kDeg, p = pitch_degrees * kDeg;
    config.gravity_x = g * std::sin(r) * std::cos(p);
    config.gravity_y = -g * std::cos(r) * std::cos(p);
    config.gravity_z = g * std::sin(p);
    solver_->set_config(config);
}

void ParticleSystem::set_object_density(float ratio) {
    if (!std::isfinite(ratio)) return;
    object_density_ = std::clamp(ratio, kFluidMinDensityRatio, kFluidMaxDensityRatio);
    auto state = solver_->render_state();
    for (auto& s : state)
        if (s.flags & kFluidFlagObject) s.density_ratio = object_density_;
    solver_->set_render_state(std::move(state));
}

void ParticleSystem::set_grid_range(float lo, float hi) {
    if (!std::isfinite(lo) || !std::isfinite(hi)) return;
    grid_lo_ = lo; grid_hi_ = hi;
}

bool ParticleSystem::build_density_grid(int nx, int ny, int nz, std::vector<float>& out) const {
    FluidGridSpec spec;
    spec.nx = nx; spec.ny = ny; spec.nz = nz;
    const bool own = grid_hi_ > grid_lo_;
    spec.lo = own ? grid_lo_ : config().bounds_min;
    spec.hi = own ? grid_hi_ : config().bounds_max;
    spec.spacing = config().particle_spacing;
    spec.radius_factor = grid_radius_;
    return fluid_density_grid(positions_.data(), positions_.size(), spec, out);
}

void ParticleSystem::set_bounds(float minimum, float maximum) {
    if (!(minimum < maximum)) return;
    auto config = solver_->config();
    config.bounds_min = minimum; config.bounds_max = maximum;
    solver_->set_config(config);
}

bool ParticleSystem::set_param(const std::string& name, float value) {
    if (!std::isfinite(value)) return false;
    if (name == "object_scale") { object_scale_ = std::max(value, 0.0f); return true; }
    if (name == "object_density") { set_object_density(value); return true; }
    if (name == "grid_radius") { if (value < 1.0f) return false; grid_radius_ = value; return true; }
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
    else if (name == "spin_response") config.spin_response   = value;  // 0 turns object spin off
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
