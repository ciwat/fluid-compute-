#include "particle_system.h"
#include "fluid_sph_common.h"
#include <algorithm>
#include <utility>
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
    pool_.clear();
    count_ = std::clamp<std::uint32_t>(count, 1, 1000000);
    reset();
}

void ParticleSystem::reset() {
    const std::size_t count = count_;
    const float spacing = solver_->config().particle_spacing;
    const auto side = static_cast<std::uint32_t>(
        std::ceil(std::cbrt(static_cast<double>(count))));

    // The lattice starts at y = 1 when it fits under the ceiling, otherwise as high as it can
    // while staying inside the box, so a small container never starts with particles outside it.
    const float height = static_cast<float>(side) * spacing;
    const float y0 = std::max(std::min(1.0f, solver_->config().bounds_max - height - 0.1f),
                              solver_->config().bounds_min + spacing);
    std::vector<FluidParticle> particles(count);
    positions_.resize(count);
    positions_stale_ = false;
    for (std::size_t i = 0; i < count; ++i) {
        const auto ix = static_cast<std::uint32_t>(i % side);
        const auto iy = static_cast<std::uint32_t>((i / side) % side);
        const auto iz = static_cast<std::uint32_t>(i / (static_cast<std::size_t>(side) * side));
        auto& p = particles[i];
        p.px = (static_cast<float>(ix) - 0.5f * static_cast<float>(side - 1)) * spacing;
        p.py = y0 + static_cast<float>(iy) * spacing;
        p.pz = (static_cast<float>(iz) - 0.5f * static_cast<float>(side - 1)) * spacing;
        if (i < pool_.size()) { p.px = pool_[i].x; p.py = pool_[i].y; p.pz = pool_[i].z; }
        p.vx = p.vy = p.vz = 0.0f;
        p.density = p.pressure = 0.0f;
        positions_[i] = {p.px, p.py, p.pz};
    }
    body_visuals_.clear();  // set_particles() drops the solver's bodies
    solver_->set_particles(std::move(particles));
    if (backend_ != FluidBackend::Cpu && solver_->last_error()[0] != '\0') {
        fall_back_to_cpu(solver_->last_error());  // the CPU backend is active afterwards, so this cannot recurse
        return;
    }
    std::vector<FluidRenderState> state(count_);  // fresh orientation, spin and scale
    deal_phases(state);
    apply_object_layout(state);
    solver_->set_render_state(std::move(state));
}

void ParticleSystem::apply_object_layout(std::vector<FluidRenderState>& state) const {
    const std::size_t n = std::min<std::size_t>(state.size(), count_);  // body samples come after the fluid
    const std::size_t objects = std::min<std::size_t>(object_count_, n);
    const std::uint32_t phases = solver_->config().phase_count;
    for (std::size_t i = 0; i < n; ++i) {
        const std::uint32_t phase = phases > 1 ? std::min(fluid_phase_of(state[i].flags), phases - 1) : 0;
        state[i].flags = kFluidFlagActive | (phase << kFluidPhaseShift);
        state[i].shape = phases > 1 ? std::min(phase, shape_count_ - 1) : 0;
        state[i].density_ratio = 1.0f;
    }
    for (std::size_t j = 0; j < objects; ++j) {
        const std::size_t i = j * n / objects;  // evenly spread, strictly increasing because objects <= n
        state[i].flags |= kFluidFlagObject;
        if (phases <= 1)
            state[i].shape = static_cast<std::uint32_t>(j % (object_shapes_ ? std::min(object_shapes_, shape_count_) : shape_count_));
        state[i].density_ratio = object_density_;
    }
}

void ParticleSystem::deal_phases(std::vector<FluidRenderState>& state) const {
    refresh_positions();
    std::uint32_t phases = solver_->config().phase_count;
    const std::size_t n = std::min({state.size(), positions_.size(), static_cast<std::size_t>(count_)});
    if (phases <= 1 || n == 0) return;
    if (dealt_phases_ > 0) phases = std::min(phases, dealt_phases_);
    float lo[3] = {1e9f, 1e9f, 1e9f}, hi[3] = {-1e9f, -1e9f, -1e9f};
    for (std::size_t i = 0; i < n; ++i) {
        const float p[3] = {positions_[i].x, positions_[i].y, positions_[i].z};
        for (int a = 0; a < 3; ++a) { lo[a] = std::min(lo[a], p[a]); hi[a] = std::max(hi[a], p[a]); }
    }
    const float cx = 0.5f * (lo[0] + hi[0]), cy = 0.5f * (lo[1] + hi[1]), cz = 0.5f * (lo[2] + hi[2]);
    constexpr float kStripe = 0.4f;  // width of stripes and checker cells, metres
    if (fill_ == Fill::Stripes || fill_ == Fill::Checker) {
        for (std::size_t i = 0; i < n; ++i) {
            auto cell = static_cast<std::uint32_t>((positions_[i].x - lo[0]) / kStripe);
            if (fill_ == Fill::Checker)
                cell += static_cast<std::uint32_t>((positions_[i].y - lo[1]) / kStripe)
                      + static_cast<std::uint32_t>((positions_[i].z - lo[2]) / kStripe);
            state[i].flags = (state[i].flags & ~kFluidPhaseMask) | ((cell % phases) << kFluidPhaseShift);
        }
        return;
    }
    std::vector<std::pair<float, std::size_t>> order(n);
    for (std::size_t i = 0; i < n; ++i) {
        const float x = positions_[i].x - cx, y = positions_[i].y - cy, z = positions_[i].z - cz;
        float key = 0.0f;
        switch (fill_) {
            case Fill::Layers:   key = y; break;
            case Fill::Columns:  key = x; break;
            case Fill::Core:     key = x * x + y * y + z * z; break;
            case Fill::Diagonal: key = x + y; break;
            case Fill::Slabs:    key = z; break;
            case Fill::Sectors:  key = std::atan2(z, x); break;
            default:             key = static_cast<float>((static_cast<std::uint32_t>(i) * 2654435761u) >> 8); break;
        }
        order[i] = {key, i};
    }
    std::sort(order.begin(), order.end());
    for (std::size_t r = 0; r < n; ++r) {
        auto& s = state[order[r].second];
        s.flags = (s.flags & ~kFluidPhaseMask) | (static_cast<std::uint32_t>(r * phases / n) << kFluidPhaseShift);
    }
}

void ParticleSystem::set_phase_count(std::uint32_t phases, std::uint32_t dealt) {
    dealt_phases_ = dealt;
    auto config = solver_->config();
    config.phase_count = std::clamp<std::uint32_t>(phases, 1, kFluidMaxPhases);
    solver_->set_config(config);
    set_fill(fill_);
}

bool ParticleSystem::set_phase(std::uint32_t phase, float density_ratio, float viscosity, float flow_index, float gravity) {
    if (phase >= static_cast<std::uint32_t>(kFluidMaxPhases) || !std::isfinite(density_ratio + viscosity + flow_index + gravity))
        return false;
    auto config = solver_->config();
    config.phases[phase] = {density_ratio, viscosity, flow_index, gravity};
    solver_->set_config(config);
    return true;
}

void ParticleSystem::set_fill(Fill fill) {
    fill_ = fill;
    auto state = solver_->render_state();
    deal_phases(state);
    apply_object_layout(state);
    solver_->set_render_state(std::move(state));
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
    const auto& states = solver_->bodies();
    for (std::size_t b = 0; b < states.size() && b < body_visuals_.size(); ++b) {
        const FluidBodyState& st = states[b];
        const BodyVisual& v = body_visuals_[b];
        if (v.hidden) continue;
        const std::uint32_t shape = std::min<std::uint32_t>(v.shape, shape_count_ - 1);
        InstanceGroup& g = groups[shape];
        float aa[4];
        fluid_quaternion_to_angle_axis(st.qx, st.qy, st.qz, st.qw, aa);
        const FluidVec3 ss = shape_scale_[shape];
        const float sx = v.sx * ss.x, sy = v.sy * ss.y, sz = v.sz * ss.z;
        const FluidVec3 o = shape_offset_[shape];
        float px = st.px, py = st.py, pz = st.pz;
        if (o.x != 0.0f || o.y != 0.0f || o.z != 0.0f) {
            const float vx = o.x * sx, vy = o.y * sy, vz = o.z * sz;
            const float ux = st.qx, uy = st.qy, uz = st.qz, w = st.qw;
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

bool ParticleSystem::add_body_samples(std::vector<FluidVec3> samples, float sx, float sy, float sz, float x, float y,
                                      float z, float density_ratio, std::uint32_t shape) {
    if (shape >= shape_count_ || samples.empty()) return false;
    FluidBodyDesc d;
    d.samples = std::move(samples);
    d.spacing = solver_->config().particle_spacing;
    d.density_ratio = density_ratio;
    d.position = {x, y, z};
    if (!solver_->add_body(d)) return false;
    body_visuals_.push_back({shape, sx, sy, sz, std::move(d)});
    return true;
}

// Lattice points at the particle spacing, centred on the origin, kept if keep(x, y, z) is true.
template <class Keep>
static std::vector<FluidVec3> lattice_samples(float hx, float hy, float hz, float spacing, Keep keep) {
    std::vector<FluidVec3> out;
    const auto axis_count = [spacing](float h) { return std::max(1L, std::lround(2.0f * h / spacing)); };  // whole cells, each owns spacing^3
    const long nx = axis_count(hx), ny = axis_count(hy), nz = axis_count(hz);
    if (nx * ny * nz > static_cast<long>(kFluidMaxBodySamples) * 4) return out;  // far too big, rejected below
    for (long k = 0; k < nz; ++k)
        for (long j = 0; j < ny; ++j)
            for (long i = 0; i < nx; ++i) {
                const float x = (static_cast<float>(i) - 0.5f * static_cast<float>(nx - 1)) * spacing;
                const float y = (static_cast<float>(j) - 0.5f * static_cast<float>(ny - 1)) * spacing;
                const float z = (static_cast<float>(k) - 0.5f * static_cast<float>(nz - 1)) * spacing;
                if (keep(x, y, z) && out.size() <= kFluidMaxBodySamples) out.push_back({x, y, z});
            }
    return out;
}

bool ParticleSystem::add_body_sphere(float radius, float x, float y, float z, float density_ratio, std::uint32_t shape) {
    if (!(radius > 0.0f) || !std::isfinite(radius + x + y + z + density_ratio)) return false;
    const float spacing = solver_->config().particle_spacing;
    auto samples = lattice_samples(radius, radius, radius, spacing, [radius](float a, float b, float c) {
        return a * a + b * b + c * c <= radius * radius * 1.0001f;
    });
    if (samples.empty() || samples.size() > kFluidMaxBodySamples) return false;
    return add_body_samples(std::move(samples), radius, radius, radius, x, y, z, density_ratio, shape);
}

bool ParticleSystem::add_body_box(float hx, float hy, float hz, float x, float y, float z, float density_ratio,
                                  std::uint32_t shape) {
    if (!(hx > 0.0f && hy > 0.0f && hz > 0.0f) || !std::isfinite(hx + hy + hz + x + y + z + density_ratio)) return false;
    const float spacing = solver_->config().particle_spacing;
    auto samples = lattice_samples(hx, hy, hz, spacing, [](float, float, float) { return true; });
    if (samples.empty() || samples.size() > kFluidMaxBodySamples) return false;
    return add_body_samples(std::move(samples), hx, hy, hz, x, y, z, density_ratio, shape);
}

bool ParticleSystem::add_body_parts(const std::vector<FluidProp>& parts, float x, float y, float z, float density_ratio,
                                    int tag) {
    if (parts.empty() || tag < 0 || !std::isfinite(x + y + z + density_ratio)) return false;
    const float spacing = solver_->config().particle_spacing;
    float lo[3] = {1e9f, 1e9f, 1e9f}, hi[3] = {-1e9f, -1e9f, -1e9f};
    for (const FluidProp& p : parts) {
        const float c[3] = {p.cx, p.cy, p.cz}, r = fluid_prop_bound(p);
        if (!std::isfinite(r + p.cx + p.cy + p.cz) || r > 12.0f) return false;
        for (int a = 0; a < 3; ++a) { lo[a] = std::min(lo[a], c[a] - r); hi[a] = std::max(hi[a], c[a] + r); }
    }
    // Lattice cells whose centre is inside a part, or close enough that thin walls still get samples.
    std::vector<FluidVec3> samples;
    const long first[3] = {std::lround(std::floor(lo[0] / spacing)), std::lround(std::floor(lo[1] / spacing)),
                           std::lround(std::floor(lo[2] / spacing))};
    const long last[3] = {std::lround(std::ceil(hi[0] / spacing)), std::lround(std::ceil(hi[1] / spacing)),
                          std::lround(std::ceil(hi[2] / spacing))};
    for (long k = first[2]; k <= last[2]; ++k)
        for (long j = first[1]; j <= last[1]; ++j)
            for (long i = first[0]; i <= last[0]; ++i) {
                const FluidVec3 at{(static_cast<float>(i) + 0.5f) * spacing, (static_cast<float>(j) + 0.5f) * spacing,
                                   (static_cast<float>(k) + 0.5f) * spacing};
                for (const FluidProp& p : parts)
                    if (fluid_prop_distance(p, at.x, at.y, at.z) <= 0.25f * spacing) { samples.push_back(at); break; }
                if (samples.size() > 12000) return false;  // far more than the box holds comfortably
            }
    if (samples.empty())
        for (const FluidProp& p : parts) samples.push_back({p.cx, p.cy, p.cz});
    FluidVec3 centre{0.0f, 0.0f, 0.0f};
    for (const FluidVec3& s : samples) { centre.x += s.x; centre.y += s.y; centre.z += s.z; }
    const float n = static_cast<float>(samples.size());
    centre = {centre.x / n, centre.y / n, centre.z / n};
    for (FluidVec3& s : samples) { s.x -= centre.x; s.y -= centre.y; s.z -= centre.z; }
    if (!add_body_samples(std::move(samples), 1.0f, 1.0f, 1.0f, x + centre.x, y + centre.y, z + centre.z, density_ratio, 0))
        return false;
    BodyVisual& v = body_visuals_.back();
    v.hidden = true; v.tag = tag; v.centre = centre;
    return true;
}

void ParticleSystem::remove_body(int tag) {
    const std::vector<FluidBodyState> states = solver_->bodies();
    std::vector<BodyVisual> keep;
    std::vector<FluidBodyState> at;
    bool found = false;
    for (std::size_t b = 0; b < states.size() && b < body_visuals_.size(); ++b) {
        if (body_visuals_[b].tag == tag && tag >= 0) found = true;
        else { keep.push_back(body_visuals_[b]); at.push_back(states[b]); }
    }
    if (!found) return;
    solver_->clear_bodies();
    body_visuals_.clear();
    for (std::size_t b = 0; b < keep.size(); ++b) {
        FluidBodyDesc d = keep[b].desc;
        const FluidBodyState& st = at[b];
        d.position = {st.px, st.py, st.pz};
        d.velocity = {st.vx, st.vy, st.vz};
        d.omega = {st.wx, st.wy, st.wz};
        d.qx = st.qx; d.qy = st.qy; d.qz = st.qz; d.qw = st.qw;
        if (solver_->add_body(d)) body_visuals_.push_back(keep[b]);
    }
    positions_stale_ = true;
}

std::vector<ParticleSystem::BodyPose> ParticleSystem::body_poses() const {
    std::vector<BodyPose> out;
    const auto& states = solver_->bodies();
    for (std::size_t b = 0; b < states.size() && b < body_visuals_.size(); ++b) {
        const BodyVisual& v = body_visuals_[b];
        if (v.tag < 0) continue;
        const FluidBodyState& st = states[b];
        const FluidVec3 o{-v.centre.x, -v.centre.y, -v.centre.z};
        const float ux = st.qx, uy = st.qy, uz = st.qz, w = st.qw;
        const float cx = uy * o.z - uz * o.y, cy = uz * o.x - ux * o.z, cz = ux * o.y - uy * o.x;
        const float dx = uy * cz - uz * cy, dy = uz * cx - ux * cz, dz = ux * cy - uy * cx;
        out.push_back({v.tag, st.px + o.x + 2.0f * (w * cx + dx), st.py + o.y + 2.0f * (w * cy + dy),
                       st.pz + o.z + 2.0f * (w * cz + dz), ux, uy, uz, w});
    }
    return out;
}

void ParticleSystem::clear_bodies() {
    solver_->clear_bodies();
    body_visuals_.clear();
    positions_stale_ = true;
}

void ParticleSystem::set_stirrer(float x, float z, float radius) {
    if (!std::isfinite(x + z + radius)) return;
    const bool was_on = solver_->config().stir_radius > 0.0f;
    stir_target_x_ = x; stir_target_z_ = z;
    auto config = solver_->config();
    if (!was_on || radius <= 0.0f) {  // appearing or vanishing: no velocity
        config.stir_x = x; config.stir_z = z; config.stir_vx = config.stir_vz = 0.0f;
    }
    config.stir_radius = std::max(radius, 0.0f);
    solver_->set_config(config);
}

void ParticleSystem::set_ghost(int index, const FluidVec3& at, float radius) {
    if (index < 0 || index >= kFluidMaxGhosts || !std::isfinite(at.x + at.y + at.z + radius)) return;
    auto config = solver_->config();
    FluidGhost& g = config.ghosts[index];
    FluidGhost& target = ghost_target_[index];
    target = FluidGhost{at.x, at.y, at.z, std::clamp(radius, 0.0f, 6.0f)};
    if (radius <= 0.0f) g = FluidGhost{};
    else if (g.radius <= 0.0f) g = FluidGhost{at.x, at.y, at.z, 1.0e-3f};
    solver_->set_config(config);
}

void ParticleSystem::clear_ghosts() {
    auto config = solver_->config();
    for (int i = 0; i < kFluidMaxGhosts; ++i) config.ghosts[i] = ghost_target_[i] = FluidGhost{};
    solver_->set_config(config);
}

bool ParticleSystem::set_terrain(std::shared_ptr<const FluidTerrain> terrain) {
    const bool ok = !terrain || fluid_terrain_valid(*terrain);
    auto config = solver_->config();
    config.terrain = ok ? std::move(terrain) : nullptr;
    solver_->set_config(config);
    return ok;
}

void ParticleSystem::set_mesh(const FluidMeshSpec& spec) {
    auto config = solver_->config();
    config.mesh = spec;
    solver_->set_config(config);
}

ParticleSystem::PoolFill ParticleSystem::fill_pool(float x, float z, float level) {
    PoolFill result;
    const FluidSPHConfig& c = solver_->config();
    if (!c.terrain || !std::isfinite(x + z + level)) return result;
    const FluidTerrain& t = *c.terrain;
    const float s = c.particle_spacing;
    // Columns one spacing apart, within the terrain and the box.
    const float lo_x = std::max(t.x0, c.bounds_min), hi_x = std::min(t.x0 + t.step * static_cast<float>(t.nx - 1), c.bounds_max);
    const float lo_z = std::max(t.z0, c.bounds_min), hi_z = std::min(t.z0 + t.step * static_cast<float>(t.nz - 1), c.bounds_max);
    if (!(hi_x > lo_x && hi_z > lo_z)) return result;
    const long nx = static_cast<long>((hi_x - lo_x) / s), nz = static_cast<long>((hi_z - lo_z) / s);
    if (nx < 1 || nz < 1 || nx > 4096 || nz > 4096) return result;
    std::vector<unsigned char> seen(static_cast<std::size_t>(nx) * nz, 0);
    auto ground = [&](long i, long k) {
        return fluid_terrain_height(t, lo_x + (static_cast<float>(i) + 0.5f) * s, lo_z + (static_cast<float>(k) + 0.5f) * s);
    };
    const long i0 = std::clamp(static_cast<long>((x - lo_x) / s), 0L, nx - 1), k0 = std::clamp(static_cast<long>((z - lo_z) / s), 0L, nz - 1);
    if (ground(i0, k0) >= level) return result;
    std::vector<std::pair<long, long>> open{{i0, k0}};
    seen[static_cast<std::size_t>(k0) * nx + i0] = 1;
    std::vector<FluidVec3> at;
    while (!open.empty()) {
        const auto [i, k] = open.back();
        open.pop_back();
        // From the surface down, so that the pool starts level. Every lattice point above ground counts, so the pool gets
        // the volume of the hollow; the lowest ones are lifted a little off the ground.
        const float floor = std::max(ground(i, k), c.bounds_min);
        for (float y = level - 0.5f * s; y >= floor; y -= s) {
            const FluidVec3 p{lo_x + (static_cast<float>(i) + 0.5f) * s, std::max(y, floor + 0.3f * s), lo_z + (static_cast<float>(k) + 0.5f) * s};
            bool solid = false;  // nothing inside the props, or it would burst out of them
            for (std::uint32_t q = 0; q < c.prop_count && !solid; ++q)
                solid = c.props[q].type < kPropTypeCount && fluid_prop_distance(c.props[q], p.x, p.y, p.z) < 0.3f * s;
            if (!solid) at.push_back(p);
        }
        if (at.size() > 1000000) return result;
        if (i == 0 || k == 0 || i == nx - 1 || k == nz - 1) result.overflow = true;
        const long next[4][2] = {{i - 1, k}, {i + 1, k}, {i, k - 1}, {i, k + 1}};
        for (const auto& q : next) {
            if (q[0] < 0 || q[1] < 0 || q[0] >= nx || q[1] >= nz) continue;
            unsigned char& mark = seen[static_cast<std::size_t>(q[1]) * nx + q[0]];
            if (mark || ground(q[0], q[1]) >= level) continue;
            mark = 1;
            open.push_back({q[0], q[1]});
        }
    }
    if (at.empty()) return result;
    pool_ = std::move(at);
    count_ = pool_.size();
    reset();
    result.particles = static_cast<std::uint32_t>(count_);
    return result;
}

void ParticleSystem::set_well(const FluidVec3& at, float strength, float radius, float swirl) {
    if (!std::isfinite(at.x + at.y + at.z + strength + radius + swirl)) return;
    auto config = solver_->config();
    config.well_x = at.x; config.well_y = at.y; config.well_z = at.z;
    config.well_strength = strength; config.well_radius = radius; config.well_swirl = swirl;
    solver_->set_config(config);
}

void ParticleSystem::set_pour(const FluidVec3& at, const FluidVec3& velocity, float radius) {
    if (!std::isfinite(at.x + at.y + at.z + velocity.x + velocity.y + velocity.z + radius)) return;
    auto config = solver_->config();
    config.emit_x = at.x; config.emit_y = at.y; config.emit_z = at.z;
    config.emit_vx = velocity.x; config.emit_vy = velocity.y; config.emit_vz = velocity.z;
    config.emit_radius = radius;
    solver_->set_config(config);
}

void ParticleSystem::set_prop(int index, const FluidProp& prop) {
    if (index < 0 || index >= kFluidMaxProps) return;
    const float* v = &prop.cx;
    for (std::size_t i = 0; i < sizeof(FluidProp) / sizeof(float); ++i)
        if (!std::isfinite(v[i])) return;
    auto config = solver_->config();
    FluidProp p = prop;
    const float q = std::sqrt(p.qx * p.qx + p.qy * p.qy + p.qz * p.qz + p.qw * p.qw);
    if (q > 1.0e-6f) { p.qx /= q; p.qy /= q; p.qz /= q; p.qw /= q; }
    else { p.qx = p.qy = p.qz = 0.0f; p.qw = 1.0f; }
    for (int i = static_cast<int>(config.prop_count); i < index; ++i) {  // unset slots in between are tiny and far away
        config.props[i] = FluidProp{};
        config.props[i].cy = -1.0e4f;
    }
    config.props[index] = p;
    config.prop_count = std::max<std::uint32_t>(config.prop_count, static_cast<std::uint32_t>(index) + 1);
    solver_->set_config(config);
}

void ParticleSystem::clear_props() {
    auto config = solver_->config();
    config.prop_count = 0;
    solver_->set_config(config);
}

// Spinning props turn about their pivot, one exact axis-angle step per frame.
static void turn_props(FluidSPHConfig& config, float dt) {
    for (std::uint32_t i = 0; i < config.prop_count; ++i) {
        FluidProp& p = config.props[i];
        const float w = std::sqrt(p.wx * p.wx + p.wy * p.wy + p.wz * p.wz);
        if (!(w > 0.0f)) continue;
        const float s = std::sin(0.5f * w * dt) / w, c = std::cos(0.5f * w * dt);
        const float dx = p.wx * s, dy = p.wy * s, dz = p.wz * s;
        const float nx = c * p.qx + dx * p.qw + dy * p.qz - dz * p.qy;
        const float ny = c * p.qy - dx * p.qz + dy * p.qw + dz * p.qx;
        const float nz = c * p.qz + dx * p.qy - dy * p.qx + dz * p.qw;
        const float nw = c * p.qw - dx * p.qx - dy * p.qy - dz * p.qz;
        const float inv = 1.0f / std::sqrt(nx * nx + ny * ny + nz * nz + nw * nw);
        p.qx = nx * inv; p.qy = ny * inv; p.qz = nz * inv; p.qw = nw * inv;
        const float rx = p.cx - p.ox, ry = p.cy - p.oy, rz = p.cz - p.oz;  // the centre orbits the pivot
        const float tx = 2.0f * (dy * rz - dz * ry), ty = 2.0f * (dz * rx - dx * rz), tz = 2.0f * (dx * ry - dy * rx);
        p.cx = p.ox + rx + c * tx + (dy * tz - dz * ty);
        p.cy = p.oy + ry + c * ty + (dz * tx - dx * tz);
        p.cz = p.oz + rz + c * tz + (dx * ty - dy * tx);
    }
}

void ParticleSystem::step(float dt) {
    if (dt > 0.0f && solver_->config().prop_count > 0) {
        auto config = solver_->config();
        turn_props(config, std::min(dt, kFluidMaxStepDt));
        solver_->set_config(config);
    }
    if (dt > 0.0f && fluid_ghost_count(solver_->config()) > 0) {
        auto config = solver_->config();
        const float frame = std::min(dt, kFluidMaxStepDt);
        for (int i = 0; i < kFluidMaxGhosts; ++i) {
            FluidGhost& g = config.ghosts[i];
            const FluidGhost& t = ghost_target_[i];
            if (g.radius <= 0.0f) continue;
            float v[3] = {(t.x - g.x) / frame, (t.y - g.y) / frame, (t.z - g.z) / frame};
            const float speed = std::sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);
            if (speed > 8.0f) for (float& c : v) c *= 8.0f / speed;  // a jump of the target becomes a quick glide
            g.vx = v[0]; g.vy = v[1]; g.vz = v[2];
            g.x += v[0] * frame; g.y += v[1] * frame; g.z += v[2] * frame;
            g.radius = std::min(t.radius, g.radius + 1.5f * frame);
        }
        solver_->set_config(config);
    }
    if (solver_->config().stir_radius > 0.0f && dt > 0.0f) {  // the rod moves to its latest target over this frame
        auto config = solver_->config();
        config.stir_vx = (stir_target_x_ - config.stir_x) / dt;
        config.stir_vz = (stir_target_z_ - config.stir_z) / dt;
        config.stir_x = stir_target_x_; config.stir_z = stir_target_z_;
        solver_->set_config(config);
    }
    solver_->step(dt);
    positions_stale_ = true;  // fetched when somebody asks, so a patch that only draws the mesh never waits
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

void ParticleSystem::refresh_positions() const {
    if (!positions_stale_) return;
    positions_stale_ = false;
    solver_->download_positions(positions_);
    if (positions_.size() > count_) positions_.resize(count_);  // rigid-body samples are not part of the particle output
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
    // Full readback from the old backend. Bodies are rebuilt in the new one from their
    // descriptions at their current state, so they carry on where they were.
    const std::vector<FluidBodyState> states = solver_->bodies();
    std::vector<FluidParticle> fluid = solver_->particles();
    std::vector<FluidRenderState> render = solver_->render_state();
    const std::size_t keep = fluid.size() - solver_->body_particle_count();
    fluid.resize(keep);
    render.resize(keep);
    next->set_particles(std::move(fluid));
    next->set_render_state(std::move(render));
    for (std::size_t b = 0; b < states.size() && b < body_visuals_.size(); ++b) {
        FluidBodyDesc d = body_visuals_[b].desc;
        const FluidBodyState& st = states[b];
        d.position = {st.px, st.py, st.pz};
        d.velocity = {st.vx, st.vy, st.vz};
        d.omega = {st.wx, st.wy, st.wz};
        d.qx = st.qx; d.qy = st.qy; d.qz = st.qz; d.qw = st.qw;
        if (!next->add_body(d) && next->last_error()[0] == '\0') {
            if (error) *error = "could not move a rigid body to the new backend";
            return false;
        }
    }
    if (next->last_error()[0] != '\0') {
        if (error) *error = next->last_error();
        return false;
    }
    solver_ = std::move(next);
    backend_ = backend;
    positions_stale_ = true;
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
    refresh_positions();
    FluidGridSpec spec;
    spec.nx = nx; spec.ny = ny; spec.nz = nz;
    const bool own = grid_hi_ > grid_lo_;
    spec.lo = own ? grid_lo_ : config().bounds_min;
    spec.hi = own ? grid_hi_ : config().bounds_max;
    spec.spacing = config().particle_spacing;
    spec.radius_factor = grid_radius_;

    // A fluid that rises (gravity below zero) is a vapour: it has no liquid surface.
    const FluidSPHConfig& cfg = config();
    std::uint32_t rising = 0;
    for (std::uint32_t k = 0; k < cfg.phase_count && k < kFluidMaxPhases; ++k)
        if (cfg.phase_count > 1 && cfg.phases[k].gravity < 0.0f) rising |= 1u << k;
    if (!rising) return fluid_density_grid(positions_.data(), positions_.size(), spec, out);

    std::vector<FluidInstance> instances;
    solver_->download_instances(instances);  // carries each particle's phase, current on either backend
    std::vector<FluidVec3> liquid;
    liquid.reserve(positions_.size());
    for (std::size_t i = 0; i < positions_.size(); ++i)
        if (i >= instances.size() || !(rising >> fluid_phase_of(instances[i].flags) & 1u)) liquid.push_back(positions_[i]);
    return fluid_density_grid(liquid.data(), liquid.size(), spec, out);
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
    if (name == "object_shapes") {  // how many shape groups the objects use; the rest are free for bodies
        if (value < 0.0f) return false;
        object_shapes_ = static_cast<std::uint32_t>(std::min(value, static_cast<float>(kMaxShapes)));
        auto state = solver_->render_state();
        apply_object_layout(state);
        solver_->set_render_state(std::move(state));
        return true;
    }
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
    else if (name == "wall_boundary") config.wall_boundary   = value != 0.0f;  // 0 = plain clamp at the box walls
    else if (name == "flow_index")   config.flow_index       = value;  // 1 Newtonian, < 1 thins, > 1 thickens
    else if (name == "shear_ref")    config.shear_ref        = value;
    else if (name == "visc_min")     config.visc_min         = value;
    else if (name == "visc_max")     config.visc_max         = value;
    else if (name == "separation")   config.separation       = value;
    else if (name == "pour_phase")   config.emit_phase       = static_cast<int>(value);
    else return false;
    solver_->set_config(config);
    return true;
}

std::uint32_t ParticleSystem::count() const noexcept {
    return static_cast<std::uint32_t>(count_);
}

const std::vector<FluidVec3>& ParticleSystem::positions() const noexcept {
    try { refresh_positions(); } catch (...) {}
    return positions_;
}
const FluidSPHConfig& ParticleSystem::config() const noexcept { return solver_->config(); }
const FluidStepStats& ParticleSystem::stats() const noexcept { return solver_->stats(); }
