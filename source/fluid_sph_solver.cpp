#include "fluid_sph_solver.h"
#include "fluid_sph_common.h"
#include "fluid_surface_mesh.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstddef>
#include <thread>

namespace {

constexpr std::size_t kMinParallel = 2048;
constexpr unsigned kMaxThreads = 16;

// fn(begin, end, chunk_index). Falls back to running inline if a thread
// cannot be created, so a failure never loses work.
template <class Fn>
void parallel_for(std::size_t n, unsigned threads, Fn&& fn) {
    if (threads <= 1 || n < kMinParallel) {
        fn(std::size_t{0}, n, 0u);
        return;
    }
    const std::size_t per = (n + threads - 1) / threads;
    std::vector<std::thread> workers;
    workers.reserve(threads - 1);
    for (unsigned c = 1; c < threads; ++c) {
        const std::size_t b = std::min(n, per * c);
        const std::size_t e = std::min(n, b + per);
        if (b >= e) break;
        try {
            workers.emplace_back([&fn, b, e, c] { fn(b, e, c); });
        } catch (...) {
            fn(b, e, c);
        }
    }
    fn(std::size_t{0}, std::min(n, per), 0u);
    for (auto& w : workers) w.join();
}

constexpr std::uint32_t kNoBody = 0xFFFFFFFFu;

struct Mat3 { float m[9]; };  // row-major

Mat3 mat_from_quat(float x, float y, float z, float w) {
    return {{1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w),
             2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w),
             2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)}};
}
Mat3 mat_mul(const Mat3& a, const Mat3& b) {
    Mat3 r;
    for (int i = 0; i < 3; ++i)
        for (int j = 0; j < 3; ++j)
            r.m[3 * i + j] = a.m[3 * i] * b.m[j] + a.m[3 * i + 1] * b.m[3 + j] + a.m[3 * i + 2] * b.m[6 + j];
    return r;
}
Mat3 mat_transpose(const Mat3& a) {
    return {{a.m[0], a.m[3], a.m[6], a.m[1], a.m[4], a.m[7], a.m[2], a.m[5], a.m[8]}};
}
FluidVec3 mat_apply(const Mat3& a, const FluidVec3& v) {
    return {a.m[0] * v.x + a.m[1] * v.y + a.m[2] * v.z, a.m[3] * v.x + a.m[4] * v.y + a.m[5] * v.z,
            a.m[6] * v.x + a.m[7] * v.y + a.m[8] * v.z};
}
struct Body {
    std::vector<FluidVec3> local;  // samples about the centre of mass, body frame
    Mat3 inertia{};                // body frame
    Mat3 inv_inertia{};
};

class CpuFluidSolver final : public IFluidSolver {
public:
    explicit CpuFluidSolver(const FluidSPHConfig& c) { set_config(c); }

    void set_config(const FluidSPHConfig& c) override {
        config_ = fluid_sanitize_config(c, config_);
        d_ = fluid_derive(config_);
    }

    const FluidSPHConfig& config() const noexcept override { return config_; }

    void set_particles(std::vector<FluidParticle> p) override {
        particles_ = std::move(p);
        bodies_.clear();
        body_states_.clear();
        body_of_.clear();
        fluid_count_ = particles_.size();
        render_.assign(particles_.size(), FluidRenderState{});
        max_speed_ = 0.0f;
        stats_ = FluidStepStats{};
        mesh_due_ = true;
    }

    const std::vector<FluidParticle>& particles() const noexcept override { return particles_; }
    const FluidStepStats& stats() const noexcept override { return stats_; }
    const char* backend_name() const noexcept override { return "cpu"; }
    FluidStateView state() const noexcept override {
        return {FluidStateKind::CpuArray, static_cast<std::uint32_t>(particles_.size()),
                static_cast<std::uint32_t>(sizeof(FluidParticle)), particles_.data(), nullptr};
    }

    void set_render_state(std::vector<FluidRenderState> state) override {
        if (state.size() == particles_.size()) render_ = std::move(state);
    }
    const std::vector<FluidRenderState>& render_state() const noexcept override { return render_; }

    void download_instances(std::vector<FluidInstance>& out) override {
        out.resize(particles_.size());
        for (std::size_t i = 0; i < particles_.size(); ++i) {
            const auto& p = particles_[i];
            const auto& r = render_[i];
            out[i] = {p.px, p.py, p.pz, r.qx, r.qy, r.qz, r.qw, r.sx, r.sy, r.sz, r.shape, r.flags};
        }
    }

    void download_positions(std::vector<FluidVec3>& out) override {
        out.resize(particles_.size());
        for (std::size_t i = 0; i < particles_.size(); ++i)
            out[i] = {particles_[i].px, particles_[i].py, particles_[i].pz};
    }

    bool download_mesh(std::vector<float>& vertices, bool) override {
        if (config_.mesh.max_triangles == 0 || !mesh_due_) return false;
        fluid_surface_mesh(particles_.data(), render_.data(), fluid_count_, config_, vertices);
        mesh_due_ = false;
        return true;
    }

    // ---- rigid bodies ----
    bool add_body(const FluidBodyDesc& d) override {
        if (particles_.size() + d.samples.size() > 4000000) return false;
        FluidBodyBuild built;
        if (!fluid_build_body(d, config_.rest_density, particles_.size(), built)) return false;
        Body body;
        body.local = std::move(built.local);
        for (int i = 0; i < 9; ++i) { body.inertia.m[i] = built.inertia[i]; body.inv_inertia.m[i] = built.inv_inertia[i]; }
        const FluidBodyState st = built.state;
        const std::size_t n = body.local.size();

        if (body_of_.size() != particles_.size()) body_of_.assign(particles_.size(), kNoBody);
        const auto index = static_cast<std::uint32_t>(bodies_.size());
        particles_.resize(particles_.size() + n);
        render_.resize(particles_.size());
        body_of_.resize(particles_.size(), index);
        for (std::size_t i = 0; i < n; ++i) render_[st.first + i].flags = kFluidFlagActive | kFluidFlagBody;
        bodies_.push_back(std::move(body));
        body_states_.push_back(st);
        write_body_samples(index);
        return true;
    }

    void clear_bodies() override {
        particles_.resize(fluid_count_);
        render_.resize(fluid_count_);
        body_of_.clear();
        bodies_.clear();
        body_states_.clear();
    }
    const std::vector<FluidBodyState>& bodies() const noexcept override { return body_states_; }
    std::uint32_t body_particle_count() const noexcept override {
        return static_cast<std::uint32_t>(particles_.size() - fluid_count_);
    }

    void step(float dt) override {
        if (particles_.empty() || !(dt > 0.0f)) return;
        const auto t0 = std::chrono::steady_clock::now();
        mesh_due_ = true;

        float sub_dt = 0.0f;
        const std::uint32_t substeps = fluid_plan_substeps(config_, dt, max_speed_, &sub_dt);
        const FluidEmitBatch batch = fluid_plan_emit(config_, dt, particles_.size() - body_particle_count(), emit_);
        for (std::uint32_t k = 0; k < batch.count; ++k) {
            const std::size_t i = (batch.first + k) % (particles_.size() - body_particle_count());
            fluid_emit_particle(config_, batch, k, particles_[i]);
            if (fluid_phased(config_) && config_.emit_phase >= 0) {
                const auto phase = std::min<std::uint32_t>(static_cast<std::uint32_t>(config_.emit_phase), config_.phase_count - 1);
                render_[i].flags = (render_[i].flags & ~kFluidPhaseMask) | (phase << kFluidPhaseShift);
                render_[i].shape = phase;
            }
        }
        for (std::uint32_t s = 0; s < substeps; ++s) substep(sub_dt);

        stats_.substeps = substeps;
        stats_.dt_substep = sub_dt;
        stats_.step_ms = std::chrono::duration<float, std::milli>(
                             std::chrono::steady_clock::now() - t0).count();
    }

private:
    struct Partial { float max_speed = 0.0f; double density_sum = 0.0; };

    unsigned thread_count() const {
        unsigned t = config_.threads ? config_.threads : std::thread::hardware_concurrency();
        return std::clamp(t, 1u, kMaxThreads);
    }

    static int cell_coord(float v, float inv_h) noexcept {
        return static_cast<int>(std::clamp(std::floor(v * inv_h), -1.0e6f, 1.0e6f));
    }

    std::uint32_t hash_cell(int x, int y, int z) const noexcept {
        std::uint32_t h = (static_cast<std::uint32_t>(x) * 73856093u) ^
                          (static_cast<std::uint32_t>(y) * 19349663u) ^
                          (static_cast<std::uint32_t>(z) * 83492791u);
        h ^= h >> 15;
        return h & mask_;
    }

    // Sorted-cell uniform grid: particles are counting-sorted by hashed cell
    // key into sorted_, and cell_start_ gives each bucket's range. Hash
    // collisions only add extra candidates (filtered by the distance test);
    // for_neighbors() de-duplicates buckets so nothing is counted twice.
    void build_grid() {
        const std::size_t n = particles_.size();
        for (auto& p : particles_) {
            if (!std::isfinite(p.px + p.py + p.pz + p.vx + p.vy + p.vz)) {
                const float mid = 0.5f * (config_.bounds_min + config_.bounds_max);
                p = FluidParticle{mid, mid, mid, 0, 0, 0, 0, 0};
            }
        }
        const std::size_t table = fluid_table_size(n);
        mask_ = static_cast<std::uint32_t>(table - 1);

        keys_.resize(n);
        cell_start_.assign(table + 1, 0u);
        for (std::size_t i = 0; i < n; ++i) {
            const auto& p = particles_[i];
            const auto key = hash_cell(cell_coord(p.px, d_.inv_h), cell_coord(p.py, d_.inv_h),
                                       cell_coord(p.pz, d_.inv_h));
            keys_[i] = key;
            ++cell_start_[key + 1];
        }
        for (std::size_t k = 0; k < table; ++k) cell_start_[k + 1] += cell_start_[k];
        cursor_.assign(cell_start_.begin(), cell_start_.end() - 1);

        order_.resize(n);
        sorted_.resize(n);
        for (std::size_t i = 0; i < n; ++i) order_[cursor_[keys_[i]]++] = static_cast<std::uint32_t>(i);
        for (std::size_t k = 0; k < n; ++k) sorted_[k] = particles_[order_[k]];
    }

    template <class Fn>
    void for_neighbors(const FluidParticle& p, Fn&& fn) const {
        const int cx = cell_coord(p.px, d_.inv_h);
        const int cy = cell_coord(p.py, d_.inv_h);
        const int cz = cell_coord(p.pz, d_.inv_h);
        std::uint32_t seen[27];
        int count = 0;
        for (int dz = -1; dz <= 1; ++dz)
            for (int dy = -1; dy <= 1; ++dy)
                for (int dx = -1; dx <= 1; ++dx) {
                    const std::uint32_t key = hash_cell(cx + dx, cy + dy, cz + dz);
                    bool dup = false;
                    for (int s = 0; s < count; ++s) {
                        if (seen[s] == key) { dup = true; break; }
                    }
                    if (dup) continue;
                    seen[count++] = key;
                    for (std::uint32_t j = cell_start_[key]; j < cell_start_[key + 1]; ++j) fn(j);
                }
    }

    void substep(float dt) {
        const std::size_t n = particles_.size();
        const unsigned threads = thread_count();
        const float h = config_.support_radius;
        const float mass = d_.mass;
        const float rest = config_.rest_density;

        build_grid();

        // Pass 1: density + pressure (and, for a power-law fluid, each particle's apparent viscosity).
        mu_.assign(fluid_particle_viscosity(config_) ? n : 0, 0.0f);
        const bool phased = fluid_phased(config_);
        const float mu_cap = fluid_viscosity_cap(config_, dt);
        parallel_for(n, threads, [&](std::size_t b, std::size_t e, unsigned) {
            for (std::size_t k = b; k < e; ++k) {
                const FluidParticle& pi = sorted_[k];
                float sum = 0.0f;
                for_neighbors(pi, [&](std::uint32_t j) {
                    const FluidParticle& pj = sorted_[j];
                    const float dx = pi.px - pj.px, dy = pi.py - pj.py, dz = pi.pz - pj.pz;
                    const float r2 = dx * dx + dy * dy + dz * dz;
                    if (r2 < d_.h2) {
                        const float q = d_.h2 - r2;
                        sum += q * q * q;
                    }
                });
                float rho_sum = sum * mass * d_.poly6;
                if (config_.wall_boundary) {
                    const float pos[3] = {pi.px, pi.py, pi.pz};
                    for (int a = 0; a < 3; ++a) {
                        const float dlo = pos[a] - config_.bounds_min, dhi = config_.bounds_max - pos[a];
                        if (dlo < h) rho_sum += rest * fluid_wall_density_fraction(dlo, h);
                        if (dhi < h) rho_sum += rest * fluid_wall_density_fraction(dhi, h);
                    }
                    if (config_.terrain) {
                        float nr[3];
                        const float d = fluid_terrain_distance(*config_.terrain, pi.px, pi.py, pi.pz, nr);
                        if (d < h) rho_sum += rest * fluid_wall_density_fraction(d, h);
                    }
                }
                const float rho = std::max(rho_sum, rest * 1.0e-4f);
                float pressure = d_.stiffness * (rho / rest - 1.0f);
                if (config_.clamp_negative_pressure) pressure = std::max(pressure, 0.0f);
                sorted_[k].density = rho;
                sorted_[k].pressure = pressure;
                if (!mu_.empty()) {
                    const FluidPhase* ph = phased ? &config_.phases[fluid_phase_of(render_[order_[k]].flags)] : nullptr;
                    const float base = ph ? ph->viscosity : config_.viscosity;
                    const float index = ph ? ph->flow_index : config_.flow_index;
                    const float cap = ph ? mu_cap * ph->density_ratio : mu_cap;
                    if (index == 1.0f) { mu_[k] = std::min(base, cap); continue; }
                    // shear rate sqrt(2 D:D), D the symmetric part of grad v = sum (m / rho0) (v_j - v_i) grad W
                    float g[9] = {};
                    for_neighbors(pi, [&](std::uint32_t j) {
                        const FluidParticle& pj = sorted_[j];
                        const float r[3] = {pi.px - pj.px, pi.py - pj.py, pi.pz - pj.pz};
                        const float r2 = r[0] * r[0] + r[1] * r[1] + r[2] * r[2];
                        if (r2 <= 1.0e-12f || r2 >= d_.h2) return;
                        const float d = std::sqrt(r2);
                        const float grad = d_.spiky * (h - d) * (h - d) / d * (mass / rest);
                        const float dv[3] = {pj.vx - pi.vx, pj.vy - pi.vy, pj.vz - pi.vz};
                        for (int a = 0; a < 3; ++a)
                            for (int c = 0; c < 3; ++c) g[3 * a + c] += dv[a] * (grad * r[c]);
                    });
                    const float xy = g[1] + g[3], xz = g[2] + g[6], yz = g[5] + g[7];
                    const float shear = std::sqrt(2.0f * (g[0] * g[0] + g[4] * g[4] + g[8] * g[8]) + xy * xy + xz * xz + yz * yz);
                    const float factor = std::clamp(std::pow(std::max(shear, 1.0e-3f) / config_.shear_ref, index - 1.0f),
                                                    config_.visc_min, config_.visc_max);
                    mu_[k] = std::min(base * factor, cap);
                }
            }
        });

        // Pass 2: pressure + viscosity + gravity accelerations.
        accel_.resize(n * 3);
        curl_.resize(n * 3);
        parallel_for(n, threads, [&](std::size_t b, std::size_t e, unsigned) {
            for (std::size_t k = b; k < e; ++k) {
                const FluidParticle& pi = sorted_[k];
                const bool is_body = !bodies_.empty() && body_of_[order_[k]] != kNoBody;
                float ax = is_body ? 0.0f : config_.gravity_x, ay = is_body ? 0.0f : config_.gravity_y,
                      az = is_body ? 0.0f : config_.gravity_z;  // a body feels gravity as a whole, not per sample
                const FluidRenderState& rs = render_[order_[k]];
                const bool is_object = (rs.flags & kFluidFlagObject) != 0u;
                const bool spin = config_.spin_response > 0.0f && is_object;
                // Buoyancy: pressure acceleration of an object scales as 1/(density ratio).
                // With several fluids the phase's ratio applies instead, to pressure and viscosity alike.
                const bool mixed = phased && !is_body;
                const std::uint32_t phase = fluid_phase_of(rs.flags);
                const float pmul = mixed ? 1.0f / config_.phases[phase].density_ratio
                    : is_object ? 1.0f / std::clamp(rs.density_ratio, kFluidMinDensityRatio, kFluidMaxDensityRatio) : 1.0f;
                const float vmul = mixed ? pmul : 1.0f;
                if (mixed) {
                    const float g = config_.phases[phase].gravity;
                    ax *= g; ay *= g; az *= g;
                    if (g < 1.0f) {  // the less a fluid weighs, the more the still air drags it
                        const float drag = 1.5f * (1.0f - g);
                        ax -= drag * pi.vx; ay -= drag * pi.vy; az -= drag * pi.vz;
                    }
                }
                float curl_x = 0.0f, curl_y = 0.0f, curl_z = 0.0f;
                const float rhoi = std::max(pi.density, 1.0e-6f);
                const float pi_term = pi.pressure / (rhoi * rhoi);
                for_neighbors(pi, [&](std::uint32_t j) {
                    if (j == k) return;
                    const FluidParticle& pj = sorted_[j];
                    const float rx = pi.px - pj.px, ry = pi.py - pj.py, rz = pi.pz - pj.pz;
                    const float r2 = rx * rx + ry * ry + rz * rz;
                    if (r2 <= 1.0e-12f || r2 >= d_.h2) return;
                    const float d = std::sqrt(r2);
                    const float rhoj = std::max(pj.density, 1.0e-6f);
                    const float grad = d_.spiky * (h - d) * (h - d) / d;
                    float pscale = -mass * (pi_term + pj.pressure / (rhoj * rhoj)) * grad * pmul;
                    if (mixed) {
                        const std::uint32_t other = render_[order_[j]].flags;
                        if (!(other & kFluidFlagBody) && fluid_phase_of(other) != phase) pscale *= 1.0f + config_.separation;
                    }
                    ax += pscale * rx; ay += pscale * ry; az += pscale * rz;
                    if (spin) {  // curl v = (1/rho) sum m (v_i - v_j) x grad W
                        const float gx = grad * rx, gy = grad * ry, gz = grad * rz;
                        const float dvx = pi.vx - pj.vx, dvy = pi.vy - pj.vy, dvz = pi.vz - pj.vz;
                        curl_x += dvy * gz - dvz * gy;
                        curl_y += dvz * gx - dvx * gz;
                        curl_z += dvx * gy - dvy * gx;
                    }
                    // average of the pair's viscosities, so the force stays symmetric
                    const float mu = mu_.empty() ? config_.viscosity : 0.5f * (mu_[k] + mu_[j]);
                    const float visc = mu * mass * d_.visc * (h - d) / (rhoj * rhoi) * vmul;
                    ax += visc * (pj.vx - pi.vx);
                    ay += visc * (pj.vy - pi.vy);
                    az += visc * (pj.vz - pi.vz);
                });
                if (config_.wall_boundary && config_.terrain) {
                    float nr[3];
                    const float d = fluid_terrain_distance(*config_.terrain, pi.px, pi.py, pi.pz, nr);
                    if (d < h) {
                        const float grip = (mu_.empty() ? config_.viscosity : mu_[k]) / rhoi * fluid_wall_drag_factor(d, h) * vmul;
                        ax -= grip * pi.vx; ay -= grip * pi.vy; az -= grip * pi.vz;
                    }
                }
                if (config_.wall_boundary && pi.pressure > 0.0f) {
                    // Pressure of the virtual fluid beyond each wall, mirrored from this particle.
                    const float pf = rest * (pi.pressure / (rhoi * rhoi) + pi.pressure / (rest * rest)) * vmul;
                    const float pos[3] = {pi.px, pi.py, pi.pz};
                    float* acc[3] = {&ax, &ay, &az};
                    for (int a = 0; a < 3; ++a) {
                        const float dlo = pos[a] - config_.bounds_min, dhi = config_.bounds_max - pos[a];
                        if (dlo < h) *acc[a] += pf * fluid_wall_force_factor(dlo, h);
                        if (dhi < h) *acc[a] -= pf * fluid_wall_force_factor(dhi, h);
                    }
                    if (config_.terrain) {
                        float nr[3];
                        const float d = fluid_terrain_distance(*config_.terrain, pi.px, pi.py, pi.pz, nr);
                        if (d < h) for (int a = 0; a < 3; ++a) *acc[a] += pf * fluid_wall_force_factor(d, h) * nr[a];
                    }
                }
                accel_[3 * k] = ax; accel_[3 * k + 1] = ay; accel_[3 * k + 2] = az;
                if (spin) {
                    const float scale = mass / rhoi;
                    curl_[3 * k] = curl_x * scale; curl_[3 * k + 1] = curl_y * scale; curl_[3 * k + 2] = curl_z * scale;
                }
            }
        });

        // Pass 3: integrate, collide with the box, scatter back to user order.
        partials_.assign(threads, Partial{});
        if (!bodies_.empty()) body_acc_.assign(3 * n, 0.0f);
        const float vmax = config_.sound_speed;  // safety clamp on |v|
        parallel_for(n, threads, [&](std::size_t b, std::size_t e, unsigned c) {
            Partial local;
            for (std::size_t k = b; k < e; ++k) {
                FluidParticle p = sorted_[k];
                if (!bodies_.empty() && body_of_[order_[k]] != kNoBody) {
                    // Body sample: keep its fluid acceleration for the rigid-body step and
                    // leave position and velocity to the body.
                    const std::size_t u = order_[k];
                    body_acc_[3 * u] = accel_[3 * k]; body_acc_[3 * u + 1] = accel_[3 * k + 1]; body_acc_[3 * u + 2] = accel_[3 * k + 2];
                    local.max_speed = std::max(local.max_speed, std::min(std::sqrt(p.vx * p.vx + p.vy * p.vy + p.vz * p.vz), vmax));
                    local.density_sum += p.density;
                    particles_[u] = p;
                    continue;
                }
                float ax = accel_[3 * k], ay = accel_[3 * k + 1], az = accel_[3 * k + 2];
                fluid_well_accel(config_, p, ax, ay, az);
                fluid_prop_accel(config_, p, ax, ay, az);
                p.vx += ax * dt; p.vy += ay * dt; p.vz += az * dt;
                const float speed = std::sqrt(p.vx * p.vx + p.vy * p.vy + p.vz * p.vz);
                if (speed > vmax) {
                    const float s = vmax / speed;
                    p.vx *= s; p.vy *= s; p.vz *= s;
                }
                p.px += p.vx * dt; p.py += p.vy * dt; p.pz += p.vz * dt;
                fluid_ghost_push(config_, p);
                if (config_.stir_radius > 0.0f) {  // push out of the rod and take on its speed along the normal
                    const float dx = p.px - config_.stir_x, dz = p.pz - config_.stir_z;
                    const float d2 = dx * dx + dz * dz, r = config_.stir_radius;
                    if (d2 < r * r) {
                        const float d = std::sqrt(d2);
                        const float nx = d > 1.0e-6f ? dx / d : 1.0f, nz = d > 1.0e-6f ? dz / d : 0.0f;
                        p.px = config_.stir_x + nx * r; p.pz = config_.stir_z + nz * r;
                        const float vn = (p.vx - config_.stir_vx) * nx + (p.vz - config_.stir_vz) * nz;
                        if (vn < 0.0f) { p.vx -= vn * nx; p.vz -= vn * nz; }
                    }
                }
                if (config_.prop_count > 0) fluid_prop_push(config_, p, 0.4f * config_.particle_spacing);
                fluid_terrain_push(config_, p);
                float* pos[3] = {&p.px, &p.py, &p.pz};
                float* vel[3] = {&p.vx, &p.vy, &p.vz};
                for (int axis = 0; axis < 3; ++axis) {
                    if (*pos[axis] < config_.bounds_min) {
                        *pos[axis] = config_.bounds_min;
                        *vel[axis] = std::abs(*vel[axis]) * config_.restitution;
                    } else if (*pos[axis] > config_.bounds_max) {
                        *pos[axis] = config_.bounds_max;
                        *vel[axis] = -std::abs(*vel[axis]) * config_.restitution;
                    }
                }
                FluidRenderState& rs = render_[order_[k]];
                if (config_.spin_response > 0.0f && (rs.flags & kFluidFlagObject) != 0u)
                    fluid_update_spin(rs, 0.5f * curl_[3 * k], 0.5f * curl_[3 * k + 1], 0.5f * curl_[3 * k + 2],
                                      config_.spin_response, dt);  // omega = curl(v) / 2 for a body carried by the flow
                local.max_speed = std::max(local.max_speed, std::min(speed, vmax));
                local.density_sum += p.density;
                particles_[order_[k]] = p;
            }
            partials_[c] = local;
        });

        if (!bodies_.empty()) integrate_bodies(dt);

        float max_speed = 0.0f;
        double density_sum = 0.0;
        for (const auto& pt : partials_) {  // fixed order => deterministic
            max_speed = std::max(max_speed, pt.max_speed);
            density_sum += pt.density_sum;
        }
        max_speed_ = max_speed;
        stats_.max_speed = max_speed;
        stats_.mean_density_ratio = static_cast<float>(density_sum / static_cast<double>(n) / rest);
    }

    // Places a body's sample particles from its current state.
    void write_body_samples(std::size_t b) {
        const FluidBodyState& st = body_states_[b];
        const Mat3 R = mat_from_quat(st.qx, st.qy, st.qz, st.qw);
        const auto& local = bodies_[b].local;
        for (std::size_t i = 0; i < local.size(); ++i) {
            const FluidVec3 r = mat_apply(R, local[i]);
            FluidParticle& p = particles_[st.first + i];
            p.px = st.px + r.x; p.py = st.py + r.y; p.pz = st.pz + r.z;
            p.vx = st.vx + st.wy * r.z - st.wz * r.y;
            p.vy = st.vy + st.wz * r.x - st.wx * r.z;
            p.vz = st.vz + st.wx * r.y - st.wy * r.x;
        }
    }

    // One rigid-body step from the fluid forces gathered in body_acc_ (acceleration of each
    // sample from pressure and viscosity only; gravity acts on the body as a whole).
    void integrate_bodies(float dt) {
        const float m = d_.mass;
        const float vmax_w = kFluidMaxSpin;
        for (std::size_t b = 0; b < bodies_.size(); ++b) {
            FluidBodyState& st = body_states_[b];
            const Body& body = bodies_[b];
            const Mat3 R = mat_from_quat(st.qx, st.qy, st.qz, st.qw);
            double fx = 0, fy = 0, fz = 0, tx = 0, ty = 0, tz = 0;
            for (std::size_t i = 0; i < body.local.size(); ++i) {  // fixed order => deterministic
                const std::size_t u = st.first + i;
                const FluidVec3 r = mat_apply(R, body.local[i]);
                const double ax = double(m) * body_acc_[3 * u], ay = double(m) * body_acc_[3 * u + 1], az = double(m) * body_acc_[3 * u + 2];
                fx += ax; fy += ay; fz += az;
                tx += r.y * az - r.z * ay; ty += r.z * ax - r.x * az; tz += r.x * ay - r.y * ax;
            }
            const float inv_mass = 1.0f / st.mass;
            st.vx += (config_.gravity_x + static_cast<float>(fx) * inv_mass) * dt;
            st.vy += (config_.gravity_y + static_cast<float>(fy) * inv_mass) * dt;
            st.vz += (config_.gravity_z + static_cast<float>(fz) * inv_mass) * dt;

            const Mat3 Rt = mat_transpose(R);
            const Mat3 Iw = mat_mul(mat_mul(R, body.inertia), Rt);
            const Mat3 Iinv = mat_mul(mat_mul(R, body.inv_inertia), Rt);
            const FluidVec3 w{st.wx, st.wy, st.wz};
            const FluidVec3 Iww = mat_apply(Iw, w);
            const FluidVec3 gyro{w.y * Iww.z - w.z * Iww.y, w.z * Iww.x - w.x * Iww.z, w.x * Iww.y - w.y * Iww.x};
            const FluidVec3 alpha = mat_apply(Iinv, {static_cast<float>(tx) - gyro.x, static_cast<float>(ty) - gyro.y,
                                                      static_cast<float>(tz) - gyro.z});
            st.wx += alpha.x * dt; st.wy += alpha.y * dt; st.wz += alpha.z * dt;
            const float wlen = std::sqrt(st.wx * st.wx + st.wy * st.wy + st.wz * st.wz);
            if (wlen > vmax_w) { const float s = vmax_w / wlen; st.wx *= s; st.wy *= s; st.wz *= s; }

            st.px += st.vx * dt; st.py += st.vy * dt; st.pz += st.vz * dt;
            const float angle = wlen > 0.0f ? std::min(wlen, vmax_w) * dt : 0.0f;
            if (angle > 0.0f) {  // q = dq * q, an exact axis-angle step
                const float s = std::sin(0.5f * angle) / std::max(wlen, 1.0e-12f), c = std::cos(0.5f * angle);
                const float dx = st.wx * s, dy = st.wy * s, dz = st.wz * s;
                const float nx = c * st.qx + dx * st.qw + dy * st.qz - dz * st.qy;
                const float ny = c * st.qy - dx * st.qz + dy * st.qw + dz * st.qx;
                const float nz = c * st.qz + dx * st.qy - dy * st.qx + dz * st.qw;
                const float nw = c * st.qw - dx * st.qx - dy * st.qy - dz * st.qz;
                const float inv = 1.0f / std::sqrt(nx * nx + ny * ny + nz * nz + nw * nw);
                st.qx = nx * inv; st.qy = ny * inv; st.qz = nz * inv; st.qw = nw * inv;
            }

            // Keep every sample inside the box: shift the whole body, bounce its velocity.
            const Mat3 R2 = mat_from_quat(st.qx, st.qy, st.qz, st.qw);
            float lo[3] = {1e30f, 1e30f, 1e30f}, hi[3] = {-1e30f, -1e30f, -1e30f};
            for (const auto& l : body.local) {
                const FluidVec3 r = mat_apply(R2, l);
                lo[0] = std::min(lo[0], r.x); hi[0] = std::max(hi[0], r.x);
                lo[1] = std::min(lo[1], r.y); hi[1] = std::max(hi[1], r.y);
                lo[2] = std::min(lo[2], r.z); hi[2] = std::max(hi[2], r.z);
            }
            float* pos[3] = {&st.px, &st.py, &st.pz};
            float* vel[3] = {&st.vx, &st.vy, &st.vz};
            bool contact = false;
            for (int a = 0; a < 3; ++a) {
                if (*pos[a] + lo[a] < config_.bounds_min) {
                    *pos[a] = config_.bounds_min - lo[a];
                    if (*vel[a] < 0.0f) *vel[a] = -*vel[a] * config_.restitution;
                    contact = true;
                } else if (*pos[a] + hi[a] > config_.bounds_max) {
                    *pos[a] = config_.bounds_max - hi[a];
                    if (*vel[a] > 0.0f) *vel[a] = -*vel[a] * config_.restitution;
                    contact = true;
                }
            }
            if (contact) { st.wx *= 0.95f; st.wy *= 0.95f; st.wz *= 0.95f; }  // crude wall friction on spin

            if (config_.prop_count > 0 || config_.terrain) {  // shift the body out by its deepest sample, bounce its velocity
                float depth = 0.0f, n[3] = {0.0f, 1.0f, 0.0f};
                for (const auto& l : body.local) {
                    const FluidVec3 r = mat_apply(R2, l);
                    float m3[3] = {0.0f, 1.0f, 0.0f};
                    const float d = fluid_prop_depth(config_, st.px + r.x, st.py + r.y, st.pz + r.z, 0.4f * config_.particle_spacing, m3);
                    if (d > depth) { depth = d; n[0] = m3[0]; n[1] = m3[1]; n[2] = m3[2]; }
                }
                if (depth > 0.0f) {
                    st.px += n[0] * depth; st.py += n[1] * depth; st.pz += n[2] * depth;
                    const float vn = st.vx * n[0] + st.vy * n[1] + st.vz * n[2];
                    if (vn < 0.0f) {
                        const float k = (1.0f + config_.restitution) * vn;
                        st.vx -= k * n[0]; st.vy -= k * n[1]; st.vz -= k * n[2];
                    }
                    st.wx *= 0.95f; st.wy *= 0.95f; st.wz *= 0.95f;
                }
            }

            const float finite = st.px + st.py + st.pz + st.vx + st.vy + st.vz + st.wx + st.wy + st.wz + st.qx + st.qy + st.qz + st.qw;
            if (!std::isfinite(finite)) {  // a diverged body restarts at rest in the middle of the box
                const float mid = 0.5f * (config_.bounds_min + config_.bounds_max);
                st.px = st.py = st.pz = mid;
                st.vx = st.vy = st.vz = st.wx = st.wy = st.wz = 0.0f;
                st.qx = st.qy = st.qz = 0.0f; st.qw = 1.0f;
            }
            write_body_samples(b);
        }
    }

    FluidSPHConfig config_{};
    FluidDerived d_{};
    std::vector<FluidParticle> particles_;
    std::vector<FluidParticle> sorted_;
    std::vector<std::uint32_t> keys_, order_, cell_start_, cursor_;
    std::vector<float> mu_;  // apparent viscosity per sorted particle; empty when Newtonian
    FluidEmitState emit_;
    std::vector<float> accel_, curl_;
    std::vector<FluidRenderState> render_;
    std::vector<Body> bodies_;
    std::vector<FluidBodyState> body_states_;
    std::vector<std::uint32_t> body_of_;  // per user particle: owning body, or kNoBody (empty when there are no bodies)
    std::vector<float> body_acc_;         // per user particle: fluid acceleration of body samples
    std::size_t fluid_count_ = 0;         // particles before the first body sample
    std::vector<Partial> partials_;
    std::uint32_t mask_ = 1023;
    float max_speed_ = 0.0f;
    FluidStepStats stats_{};
    bool mesh_due_ = true;  // stepped, or changed, since the last download_mesh()
};

}  // namespace

std::unique_ptr<IFluidSolver> make_cpu_fluid_solver(const FluidSPHConfig& config) {
    return std::make_unique<CpuFluidSolver>(config);
}
