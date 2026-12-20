#include "fluid_sph_solver.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstddef>
#include <thread>

namespace {

constexpr float kPi = 3.14159265358979323846f;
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

class CpuFluidSolver final : public IFluidSolver {
public:
    explicit CpuFluidSolver(const FluidSPHConfig& c) { set_config(c); }

    void set_config(const FluidSPHConfig& c) override {
        const FluidSPHConfig previous = config_;
        config_ = c;
        config_.support_radius = std::max(c.support_radius, 1.0e-4f);
        config_.rest_density = std::max(c.rest_density, 1.0e-4f);
        config_.particle_spacing = std::max(c.particle_spacing, 1.0e-4f);
        config_.sound_speed = std::max(c.sound_speed, 1.0e-3f);
        config_.viscosity = std::max(c.viscosity, 0.0f);
        config_.restitution = std::clamp(c.restitution, 0.0f, 1.0f);
        config_.cfl = std::clamp(c.cfl, 0.05f, 1.0f);
        config_.max_substeps = std::clamp<std::uint32_t>(c.max_substeps, 1, 32);
        config_.threads = std::min<std::uint32_t>(c.threads, kMaxThreads);
        if (!(c.bounds_min < c.bounds_max)) {
            config_.bounds_min = previous.bounds_min;
            config_.bounds_max = previous.bounds_max;
        }

        const double h = config_.support_radius;
        const double h6 = h * h * h * h * h * h;
        d_.h2 = static_cast<float>(h * h);
        d_.inv_h = static_cast<float>(1.0 / h);
        d_.poly6 = static_cast<float>(315.0 / (64.0 * kPi * h6 * h * h * h));
        d_.spiky = static_cast<float>(-45.0 / (kPi * h6));
        d_.visc = static_cast<float>(45.0 / (kPi * h6));
        const double spacing = config_.particle_spacing;
        d_.mass = c.particle_mass > 0.0f
                      ? std::max(c.particle_mass, 1.0e-8f)
                      : static_cast<float>(config_.rest_density * spacing * spacing * spacing);
        d_.stiffness = config_.rest_density * config_.sound_speed * config_.sound_speed;
    }

    const FluidSPHConfig& config() const noexcept override { return config_; }

    void set_particles(std::vector<FluidParticle> p) override {
        particles_ = std::move(p);
        max_speed_ = 0.0f;
        stats_ = FluidStepStats{};
    }

    const std::vector<FluidParticle>& particles() const noexcept override { return particles_; }
    const FluidStepStats& stats() const noexcept override { return stats_; }

    void step(float dt) override {
        if (particles_.empty() || !(dt > 0.0f)) return;
        dt = std::min(dt, 0.02f);
        const auto t0 = std::chrono::steady_clock::now();

        const float dt_cfl = config_.cfl * config_.support_radius /
                             (config_.sound_speed + max_speed_);
        const auto wanted = static_cast<std::uint32_t>(std::ceil(dt / dt_cfl));
        const std::uint32_t substeps = std::clamp<std::uint32_t>(wanted, 1, config_.max_substeps);
        const float sub_dt = dt / static_cast<float>(substeps);
        for (std::uint32_t s = 0; s < substeps; ++s) substep(sub_dt);

        stats_.substeps = substeps;
        stats_.dt_substep = sub_dt;
        stats_.step_ms = std::chrono::duration<float, std::milli>(
                             std::chrono::steady_clock::now() - t0).count();
    }

private:
    struct Derived {
        float mass = 1.0f, stiffness = 0.0f, h2 = 0.0f, inv_h = 0.0f;
        float poly6 = 0.0f, spiky = 0.0f, visc = 0.0f;
    };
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
        std::size_t table = 1024;
        while (table < n && table < (std::size_t{1} << 22)) table <<= 1;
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

        // Pass 1: density + pressure (reads positions only).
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
                const float rho = std::max(sum * mass * d_.poly6, rest * 1.0e-4f);
                float pressure = d_.stiffness * (rho / rest - 1.0f);
                if (config_.clamp_negative_pressure) pressure = std::max(pressure, 0.0f);
                sorted_[k].density = rho;
                sorted_[k].pressure = pressure;
            }
        });

        // Pass 2: pressure + viscosity + gravity accelerations.
        accel_.resize(n * 3);
        parallel_for(n, threads, [&](std::size_t b, std::size_t e, unsigned) {
            for (std::size_t k = b; k < e; ++k) {
                const FluidParticle& pi = sorted_[k];
                float ax = config_.gravity_x, ay = config_.gravity_y, az = config_.gravity_z;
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
                    const float pscale = -mass * (pi_term + pj.pressure / (rhoj * rhoj)) * grad;
                    ax += pscale * rx; ay += pscale * ry; az += pscale * rz;
                    const float visc = config_.viscosity * mass * d_.visc * (h - d) / (rhoj * rhoi);
                    ax += visc * (pj.vx - pi.vx);
                    ay += visc * (pj.vy - pi.vy);
                    az += visc * (pj.vz - pi.vz);
                });
                accel_[3 * k] = ax; accel_[3 * k + 1] = ay; accel_[3 * k + 2] = az;
            }
        });

        // Pass 3: integrate, collide with the box, scatter back to user order.
        partials_.assign(threads, Partial{});
        const float vmax = config_.sound_speed;  // safety clamp on |v|
        parallel_for(n, threads, [&](std::size_t b, std::size_t e, unsigned c) {
            Partial local;
            for (std::size_t k = b; k < e; ++k) {
                FluidParticle p = sorted_[k];
                p.vx += accel_[3 * k] * dt; p.vy += accel_[3 * k + 1] * dt; p.vz += accel_[3 * k + 2] * dt;
                const float speed = std::sqrt(p.vx * p.vx + p.vy * p.vy + p.vz * p.vz);
                if (speed > vmax) {
                    const float s = vmax / speed;
                    p.vx *= s; p.vy *= s; p.vz *= s;
                }
                p.px += p.vx * dt; p.py += p.vy * dt; p.pz += p.vz * dt;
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
                local.max_speed = std::max(local.max_speed, std::min(speed, vmax));
                local.density_sum += p.density;
                particles_[order_[k]] = p;
            }
            partials_[c] = local;
        });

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

    FluidSPHConfig config_{};
    Derived d_{};
    std::vector<FluidParticle> particles_;
    std::vector<FluidParticle> sorted_;
    std::vector<std::uint32_t> keys_, order_, cell_start_, cursor_;
    std::vector<float> accel_;
    std::vector<Partial> partials_;
    std::uint32_t mask_ = 1023;
    float max_speed_ = 0.0f;
    FluidStepStats stats_{};
};

}  // namespace

std::unique_ptr<IFluidSolver> make_cpu_fluid_solver(const FluidSPHConfig& config) {
    return std::make_unique<CpuFluidSolver>(config);
}
