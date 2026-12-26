#pragma once
// A round hollow with a ridge across it, shared by the three test programs.
#include "fluid_sph_common.h"
#include "fluid_surface_mesh.h"
#include "particle_system.h"
#include <algorithm>
#include <array>
#include <cmath>
#include <memory>
#include <vector>

inline std::shared_ptr<FluidTerrain> hollow_terrain() {
    auto t = std::make_shared<FluidTerrain>();
    t->nx = 33; t->nz = 29; t->step = 0.2f; t->x0 = -3.2f; t->z0 = -2.8f;
    for (int k = 0; k < t->nz; ++k)
        for (int i = 0; i < t->nx; ++i) {
            const float x = t->x0 + 0.2f * i, z = t->z0 + 0.2f * k;
            t->height.push_back(0.22f * (x * x + z * z) - 1.0f + 0.25f * std::exp(-4.0f * (x - 0.3f) * (x - 0.3f)));
        }
    return t;
}

inline FluidMeshSpec hollow_mesh() {
    FluidMeshSpec m;
    m.x0 = -2.4f; m.y0 = -1.3f; m.z0 = -2.4f; m.cell = 0.2f; m.nx = 25; m.ny = 14; m.nz = 25; m.max_triangles = 8000;
    m.glow[1] = 0.5f; m.grain = 0.08f; m.grain_length = 0.9f;
    return m;
}

inline FluidSPHConfig hollow_config() {
    FluidSPHConfig c;
    c.threads = 1; c.viscosity = 60.0f;
    c.terrain = hollow_terrain();
    c.mesh = hollow_mesh();
    return c;
}

// Resting particles up to `level`, as ParticleSystem::fill_pool() lays them.
inline std::vector<FluidParticle> hollow_pool(const FluidSPHConfig& c, float level) {
    ParticleSystem ps(1);
    ps.set_param("spacing", c.particle_spacing);
    ps.set_terrain(c.terrain);
    ps.fill_pool(-0.8f, 0.0f, level);
    std::vector<FluidParticle> out;
    for (const FluidVec3& p : ps.positions()) out.push_back({p.x, p.y, p.z, 0, 0, 0, 0, 0});
    return out;
}

// Two fluids side by side, and a few particles thrown up as drops.
inline std::vector<FluidRenderState> two_fluids(std::vector<FluidParticle>& p, FluidSPHConfig& c) {
    c.phase_count = 2;
    c.phases[0].viscosity = 60.0f; c.phases[1].viscosity = 200.0f; c.phases[1].density_ratio = 1.4f;
    std::vector<FluidRenderState> r(p.size());
    for (std::size_t i = 0; i < p.size(); ++i) {
        if (p[i].px > 0.0f) r[i].flags |= 1u << kFluidPhaseShift;
        if (i % 97 == 0) { p[i].py += 0.9f; p[i].vy = 1.0f; }
    }
    return r;
}

// Triangles as sortable rows, so meshes that list them in different orders can be compared.
using Triangle = std::array<float, 36>;
inline std::vector<Triangle> sorted_triangles(const std::vector<float>& v) {
    std::vector<Triangle> t(v.size() / 36);
    for (std::size_t i = 0; i < t.size(); ++i) std::copy(v.begin() + 36 * i, v.begin() + 36 * (i + 1), t[i].begin());
    auto key = [](const Triangle& a) {
        const float x = a[0] + a[12] + a[24], y = a[1] + a[13] + a[25], z = a[2] + a[14] + a[26];
        return std::array<long, 3>{std::lround(x * 200.0f), std::lround(y * 200.0f), std::lround(z * 200.0f)};
    };
    std::sort(t.begin(), t.end(), [&](const Triangle& a, const Triangle& b) { return key(a) < key(b); });
    return t;
}

// How many triangles of a have no twin in b (every number within `eps`).
inline int unmatched_triangles(const std::vector<float>& a, const std::vector<float>& b, float eps) {
    const auto s = sorted_triangles(a), t = sorted_triangles(b);
    std::vector<char> used(t.size(), 0);
    int missing = 0;
    for (const Triangle& p : s) {
        bool found = false;
        const float x = p[0] + p[12] + p[24];
        auto from = std::lower_bound(t.begin(), t.end(), x - 0.02f, [](const Triangle& q, float v) { return q[0] + q[12] + q[24] < v; });
        for (auto q = from; q != t.end() && (*q)[0] + (*q)[12] + (*q)[24] < x + 0.03f && !found; ++q) {
            char& mark = used[static_cast<std::size_t>(q - t.begin())];
            if (mark) continue;
            float worst = 0.0f;
            for (int k = 0; k < 36; ++k) worst = std::max(worst, std::abs(p[k] - (*q)[k]));
            if (worst < eps) { mark = 1; found = true; }
        }
        missing += !found;
    }
    return missing;
}
