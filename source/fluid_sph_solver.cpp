#include "fluid_sph_solver.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <unordered_map>
#include <vector>

namespace {
constexpr float kPi = 3.14159265358979323846f;
struct Cell {
    int x, y, z;
    bool operator==(const Cell& b) const noexcept { return x == b.x && y == b.y && z == b.z; }
};
struct CellHash {
    std::size_t operator()(const Cell& c) const noexcept {
        const auto hx = static_cast<std::size_t>(static_cast<std::uint32_t>(c.x)) * 73856093u;
        const auto hy = static_cast<std::size_t>(static_cast<std::uint32_t>(c.y)) * 19349663u;
        const auto hz = static_cast<std::size_t>(static_cast<std::uint32_t>(c.z)) * 83492791u;
        return hx ^ hy ^ hz;
    }
};
using Grid = std::unordered_map<Cell, std::vector<std::size_t>, CellHash>;
Cell cell_for(const FluidParticle& p, float h) {
    return {static_cast<int>(std::floor(p.px / h)),
            static_cast<int>(std::floor(p.py / h)),
            static_cast<int>(std::floor(p.pz / h))};
}
float length2(float x, float y, float z) { return x*x + y*y + z*z; }
float poly6(float r2, float h) {
    if (r2 >= h*h) return 0.0f;
    const float h9 = std::pow(h, 9.0f);
    const float q = h*h - r2;
    return (315.0f / (64.0f*kPi*h9)) * q*q*q;
}
void spiky_gradient(float rx, float ry, float rz, float d, float h,
                    float& gx, float& gy, float& gz) {
    if (d <= 1.0e-6f || d >= h) { gx = gy = gz = 0.0f; return; }
    const float h6 = std::pow(h, 6.0f);
    const float s = (-45.0f / (kPi*h6)) * (h-d)*(h-d) / d;
    gx = s*rx; gy = s*ry; gz = s*rz;
}
float viscosity_laplacian(float d, float h) {
    if (d >= h) return 0.0f;
    return (45.0f / (kPi*std::pow(h, 6.0f))) * (h-d);
}
Grid build_grid(const std::vector<FluidParticle>& ps, float h) {
    Grid grid; grid.reserve(ps.size()*2);
    for (std::size_t i=0; i<ps.size(); ++i) grid[cell_for(ps[i],h)].push_back(i);
    return grid;
}
template<class Fn>
void neighbors(const std::vector<FluidParticle>& ps, const Grid& grid,
               std::size_t i, float h, Fn&& fn) {
    const Cell b = cell_for(ps[i],h);
    for (int z=-1; z<=1; ++z) for (int y=-1; y<=1; ++y) for (int x=-1; x<=1; ++x) {
        const auto it = grid.find({b.x+x,b.y+y,b.z+z});
        if (it != grid.end()) for (auto j : it->second) fn(j);
    }
}
}

FluidSPHSolver::FluidSPHSolver(const FluidSPHConfig& c) { set_config(c); }
void FluidSPHSolver::set_config(const FluidSPHConfig& c) {
    config_ = c;
    config_.support_radius = std::max(c.support_radius, 1.0e-4f);
    config_.rest_density = std::max(c.rest_density, 1.0e-4f);
    config_.particle_mass = std::max(c.particle_mass, 1.0e-8f);
    config_.pressure_stiffness = std::max(c.pressure_stiffness, 0.0f);
    config_.viscosity = std::max(c.viscosity, 0.0f);
    config_.restitution = std::clamp(c.restitution, 0.0f, 1.0f);
}
const FluidSPHConfig& FluidSPHSolver::config() const noexcept { return config_; }
void FluidSPHSolver::set_particles(const std::vector<FluidParticle>& p) { particles_ = p; }
std::vector<FluidParticle>& FluidSPHSolver::particles() noexcept { return particles_; }
const std::vector<FluidParticle>& FluidSPHSolver::particles() const noexcept { return particles_; }
void FluidSPHSolver::step(float dt) {
    if (particles_.empty()) return;
    dt = std::clamp(dt, 0.0f, 0.01f);
    if (dt <= 0.0f) return;
    compute_density_pressure();
    compute_forces_and_integrate(dt);
}
void FluidSPHSolver::compute_density_pressure() {
    const float h=config_.support_radius, mass=config_.particle_mass;
    const Grid grid=build_grid(particles_,h);
    for (std::size_t i=0; i<particles_.size(); ++i) {
        const auto& pi=particles_[i]; float rho=0.0f;
        neighbors(particles_,grid,i,h,[&](std::size_t j) {
            const auto& pj=particles_[j];
            const float dx=pi.px-pj.px, dy=pi.py-pj.py, dz=pi.pz-pj.pz;
            const float r2=length2(dx,dy,dz);
            if (r2<h*h) rho += mass*poly6(r2,h);
        });
        rho=std::max(rho,config_.rest_density*1.0e-4f);
        particles_[i].density=rho;
        float pressure=config_.pressure_stiffness*(rho/config_.rest_density-1.0f);
        if (config_.clamp_negative_pressure) pressure=std::max(pressure,0.0f);
        particles_[i].pressure=pressure;
    }
}
void FluidSPHSolver::compute_forces_and_integrate(float dt) {
    const float h=config_.support_radius, mass=config_.particle_mass;
    const Grid grid=build_grid(particles_,h);
    std::vector<std::array<float,3>> accel(particles_.size());
    for (std::size_t i=0; i<particles_.size(); ++i) {
        const auto& pi=particles_[i];
        float ax=config_.gravity_x, ay=config_.gravity_y, az=config_.gravity_z;
        const float rhoi=std::max(pi.density,1.0e-6f);
        const float pi_term=pi.pressure/(rhoi*rhoi);
        neighbors(particles_,grid,i,h,[&](std::size_t j) {
            if (j==i) return;
            const auto& pj=particles_[j];
            const float rx=pi.px-pj.px, ry=pi.py-pj.py, rz=pi.pz-pj.pz;
            const float r2=length2(rx,ry,rz);
            if (r2<=1.0e-12f || r2>=h*h) return;
            const float d=std::sqrt(r2), rhoj=std::max(pj.density,1.0e-6f);
            float gx,gy,gz; spiky_gradient(rx,ry,rz,d,h,gx,gy,gz);
            const float pressure_scale=-mass*(pi_term+pj.pressure/(rhoj*rhoj));
            ax += pressure_scale*gx; ay += pressure_scale*gy; az += pressure_scale*gz;
            const float visc=config_.viscosity*mass*viscosity_laplacian(d,h)/(rhoj*rhoi);
            ax += visc*(pj.vx-pi.vx); ay += visc*(pj.vy-pi.vy); az += visc*(pj.vz-pi.vz);
        });
        accel[i]={ax,ay,az};
    }
    for (std::size_t i=0; i<particles_.size(); ++i) {
        auto& p=particles_[i]; const auto& a=accel[i];
        p.vx += a[0]*dt; p.vy += a[1]*dt; p.vz += a[2]*dt;
        p.px += p.vx*dt; p.py += p.vy*dt; p.pz += p.vz*dt;
        float* pos[3]={&p.px,&p.py,&p.pz};
        float* vel[3]={&p.vx,&p.vy,&p.vz};
        for (int axis=0; axis<3; ++axis) {
            if (*pos[axis]<config_.bounds_min) {
                *pos[axis]=config_.bounds_min; *vel[axis]=std::abs(*vel[axis])*config_.restitution;
            } else if (*pos[axis]>config_.bounds_max) {
                *pos[axis]=config_.bounds_max; *vel[axis]=-std::abs(*vel[axis])*config_.restitution;
            }
        }
    }
}
