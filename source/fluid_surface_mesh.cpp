#include "fluid_surface_mesh.h"
#include "fluid_sph_common.h"
#include <algorithm>
#include <cmath>

float fluid_lattice_norm(float spacing, float radius) {
    double sum = 0.0;
    const int reach = static_cast<int>(std::ceil(radius / spacing));
    for (int k = -reach; k <= reach; ++k)
        for (int j = -reach; j <= reach; ++j)
            for (int i = -reach; i <= reach; ++i) {
                const float q = 1.0f - spacing * spacing * static_cast<float>(i * i + j * j + k * k) / (radius * radius);
                if (q > 0.0f) sum += q * q * q;
            }
    return static_cast<float>(1.0 / sum);
}

std::uint32_t fluid_mesh_hidden_phases(const FluidSPHConfig& c) {
    std::uint32_t mask = 0;
    if (c.phase_count > 1)
        for (std::uint32_t k = 0; k < c.phase_count; ++k)
            if (c.phases[k].gravity < 0.0f) mask |= 1u << k;
    return mask;
}

namespace {

struct Field {
    const FluidSPHConfig& c;
    const FluidMeshSpec& m;
    std::vector<float> v;  // 4 per point
    std::size_t at(int i, int j, int k) const {
        return static_cast<std::size_t>(i) + static_cast<std::size_t>(m.nx) * (j + static_cast<std::size_t>(m.ny) * k);
    }
    const float* point(int i, int j, int k) const { return v.data() + 4 * at(i, j, k); }
    float total(int i, int j, int k) const { const float* p = point(i, j, k); return p[0] + p[1] + p[2] + p[3]; }
};

// Where on the page a share of 0 .. 1 at position x reads its colour. Never quite the edge, where the page would repeat.
float page_coordinate(const FluidMeshSpec& m, float share, float x) {
    const float t = x / m.grain_length;
    return 0.01f + m.grain + (0.98f - 2.0f * m.grain) * share + m.grain * (4.0f * std::abs(t - std::floor(t) - 0.5f) - 1.0f);
}

struct Vertex { float x, y, z, nx, ny, nz, u, v, glow; };

// The surface point of one cell: the middle of the points where the surface cuts its edges.
Vertex cell_vertex(const Field& f, int i, int j, int k) {
    float value[8], share[4] = {0, 0, 0, 0};
    for (int c = 0; c < 8; ++c) {
        const float* p = f.point(i + (c & 1), j + (c >> 1 & 1), k + (c >> 2 & 1));
        value[c] = p[0] + p[1] + p[2] + p[3];
        for (int a = 0; a < 4; ++a) share[a] += p[a];
    }
    float at[3] = {0, 0, 0};
    float cuts = 0.0f;
    for (int c = 0; c < 8; ++c)
        for (int a = 0; a < 3; ++a) {
            const int other = c | (1 << a);
            if (other == c || (value[c] >= f.m.iso) == (value[other] >= f.m.iso)) continue;
            const float t = (f.m.iso - value[c]) / (value[other] - value[c]);
            at[0] += static_cast<float>(c & 1); at[1] += static_cast<float>(c >> 1 & 1); at[2] += static_cast<float>(c >> 2 & 1);
            at[a] += t;
            cuts += 1.0f;
        }
    for (float& q : at) q /= std::max(cuts, 1.0f);
    float g[3] = {0, 0, 0};  // slope of the field there; the way out is downhill
    for (int c = 0; c < 8; ++c) {
        const float wx = (c & 1) ? at[0] : 1.0f - at[0], wy = (c & 2) ? at[1] : 1.0f - at[1], wz = (c & 4) ? at[2] : 1.0f - at[2];
        g[0] += ((c & 1) ? 1.0f : -1.0f) * wy * wz * value[c];
        g[1] += ((c & 2) ? 1.0f : -1.0f) * wx * wz * value[c];
        g[2] += ((c & 4) ? 1.0f : -1.0f) * wx * wy * value[c];
    }
    const float len = std::max(std::sqrt(g[0] * g[0] + g[1] * g[1] + g[2] * g[2]), 1.0e-9f);
    const float all = std::max(share[0] + share[1] + share[2] + share[3], 1.0e-9f);
    Vertex r;
    r.x = f.m.x0 + (static_cast<float>(i) + at[0]) * f.m.cell;
    r.y = f.m.y0 + (static_cast<float>(j) + at[1]) * f.m.cell;
    r.z = f.m.z0 + (static_cast<float>(k) + at[2]) * f.m.cell;
    r.nx = -g[0] / len; r.ny = -g[1] / len; r.nz = -g[2] / len;
    r.u = page_coordinate(f.m, (share[1] + share[3]) / all, r.x + 0.5f * r.y);
    r.v = page_coordinate(f.m, (share[2] + share[3]) / all, r.z + 0.5f * r.y);
    r.glow = (share[0] * f.m.glow[0] + share[1] * f.m.glow[1] + share[2] * f.m.glow[2] + share[3] * f.m.glow[3]) / all;
    return r;
}

void push(std::vector<float>& out, const Vertex& v) {
    out.insert(out.end(), {v.x, v.y, v.z, v.u, v.v, v.nx, v.ny, v.nz, v.glow, v.glow, v.glow, 0.0f});
}

}  // namespace

void fluid_surface_mesh(const FluidParticle* particles, const FluidRenderState* render, std::size_t count,
                        const FluidSPHConfig& c, std::vector<float>& out) {
    out.clear();
    const FluidMeshSpec& m = c.mesh;
    if (m.max_triangles == 0) return;
    const std::size_t cap = static_cast<std::size_t>(m.max_triangles) * 3 * kFluidMeshVertexFloats;
    const float radius = fluid_mesh_radius(c), norm = fluid_lattice_norm(c.particle_spacing, radius), inv_r2 = 1.0f / (radius * radius);
    const std::uint32_t hidden = fluid_mesh_hidden_phases(c);
    const bool phased = fluid_phased(c);
    const FluidTerrain* ground = c.terrain.get();
    Field f{c, m, std::vector<float>(4 * static_cast<std::size_t>(m.nx) * m.ny * m.nz, 0.0f)};
    auto phase_of = [&](std::size_t i) { return phased ? fluid_phase_of(render[i].flags) : 0u; };

    const int dim[3] = {m.nx, m.ny, m.nz};
    for (std::size_t n = 0; n < count; ++n) {
        const std::uint32_t phase = phase_of(n);
        if (hidden >> phase & 1u) continue;
        const float p[3] = {(particles[n].px - m.x0) / m.cell, (particles[n].py - m.y0) / m.cell, (particles[n].pz - m.z0) / m.cell};
        if (!std::isfinite(p[0] + p[1] + p[2])) continue;
        const float reach = radius / m.cell;
        int lo[3], hi[3];
        for (int a = 0; a < 3; ++a) {
            lo[a] = static_cast<int>(std::ceil(std::max(p[a] - reach, 0.0f)));
            hi[a] = static_cast<int>(std::floor(std::min(p[a] + reach, static_cast<float>(dim[a] - 1))));
        }
        for (int k = lo[2]; k <= hi[2]; ++k)
            for (int j = lo[1]; j <= hi[1]; ++j)
                for (int i = lo[0]; i <= hi[0]; ++i) {
                    const float dx = (static_cast<float>(i) - p[0]) * m.cell, dy = (static_cast<float>(j) - p[1]) * m.cell, dz = (static_cast<float>(k) - p[2]) * m.cell;
                    const float q = 1.0f - (dx * dx + dy * dy + dz * dz) * inv_r2;
                    if (q > 0.0f) f.v[4 * f.at(i, j, k) + phase] += q * q * q * norm;
                }
    }
    if (ground)
        for (int k = 0; k < m.nz; ++k)
            for (int j = 0; j < m.ny; ++j)
                for (int i = 0; i < m.nx; ++i) {
                    float nr[3];
                    const float d = fluid_terrain_distance(*ground, m.x0 + static_cast<float>(i) * m.cell, m.y0 + static_cast<float>(j) * m.cell,
                                                           m.z0 + static_cast<float>(k) * m.cell, nr);
                    const float open = d >= 0.0f ? 1.0f - fluid_wall_density_fraction(d, radius) : fluid_wall_density_fraction(-d, radius);
                    float* q = f.v.data() + 4 * f.at(i, j, k);
                    for (int a = 0; a < 4; ++a) q[a] /= std::max(open, 0.12f);
                }

    const int step[3][3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};
    for (int k = 0; k < m.nz; ++k)
        for (int j = 0; j < m.ny; ++j)
            for (int i = 0; i < m.nx; ++i) {
                const int p[3] = {i, j, k};
                const bool in = f.total(i, j, k) >= m.iso;
                for (int a = 0; a < 3; ++a) {
                    const int b = (a + 1) % 3, e = (a + 2) % 3;
                    if (p[a] + 1 >= dim[a] || p[b] < 1 || p[e] < 1 || p[b] + 1 >= dim[b] || p[e] + 1 >= dim[e]) continue;
                    if (in == (f.total(i + step[a][0], j + step[a][1], k + step[a][2]) >= m.iso)) continue;
                    const int* sb = step[b]; const int* se = step[e];
                    const Vertex v00 = cell_vertex(f, i - sb[0] - se[0], j - sb[1] - se[1], k - sb[2] - se[2]);
                    const Vertex v10 = cell_vertex(f, i - se[0], j - se[1], k - se[2]);
                    const Vertex v11 = cell_vertex(f, i, j, k);
                    const Vertex v01 = cell_vertex(f, i - sb[0], j - sb[1], k - sb[2]);
                    if (ground) {
                        float nr[3];
                        const float d = fluid_terrain_distance(*ground, 0.25f * (v00.x + v10.x + v11.x + v01.x),
                                                               0.25f * (v00.y + v10.y + v11.y + v01.y),
                                                               0.25f * (v00.z + v10.z + v11.z + v01.z), nr);
                        if (d < -0.8f * m.cell) continue;
                    }
                    if (out.size() + 6 * kFluidMeshVertexFloats > cap) return;
                    const Vertex& q1 = in ? v10 : v01;
                    const Vertex& q3 = in ? v01 : v10;
                    push(out, v00); push(out, q1); push(out, v11);
                    push(out, v00); push(out, v11); push(out, q3);
                }
            }

    if (m.drop <= 0.0f) return;
    const float size = m.drop * c.particle_spacing * 0.57735027f;
    static const float corner[4][3] = {{1, 1, 1}, {1, -1, -1}, {-1, 1, -1}, {-1, -1, 1}};
    static const int face[4][3] = {{0, 1, 2}, {0, 3, 1}, {0, 2, 3}, {1, 3, 2}};
    for (std::size_t n = 0; n < count; ++n) {
        const std::uint32_t phase = phase_of(n);
        if (hidden >> phase & 1u) continue;
        const FluidParticle& pt = particles[n];
        const float x = (pt.px - m.x0) / m.cell, y = (pt.py - m.y0) / m.cell, z = (pt.pz - m.z0) / m.cell;
        if (!(x >= 0.0f && y >= 0.0f && z >= 0.0f && x < static_cast<float>(m.nx - 1) && y < static_cast<float>(m.ny - 1) && z < static_cast<float>(m.nz - 1))) continue;
        const int i = static_cast<int>(x), j = static_cast<int>(y), k = static_cast<int>(z);
        const float u = x - static_cast<float>(i), v = y - static_cast<float>(j), w = z - static_cast<float>(k);
        float here = 0.0f;
        for (int q = 0; q < 8; ++q)
            here += f.total(i + (q & 1), j + (q >> 1 & 1), k + (q >> 2 & 1)) * ((q & 1) ? u : 1.0f - u) * ((q & 2) ? v : 1.0f - v) * ((q & 4) ? w : 1.0f - w);
        if (here >= kFluidMeshLonely) continue;
        if (out.size() + 12 * kFluidMeshVertexFloats > cap) return;
        Vertex t{};
        t.u = page_coordinate(m, (phase == 1 || phase == 3) ? 1.0f : 0.0f, pt.px + 0.5f * pt.py);
        t.v = page_coordinate(m, phase >= 2 ? 1.0f : 0.0f, pt.pz + 0.5f * pt.py);
        t.glow = m.glow[phase];
        for (const auto& tri : face) {
            float s[3] = {0, 0, 0};
            for (int q : tri) for (int a = 0; a < 3; ++a) s[a] += corner[q][a];
            const float inv = 1.0f / std::sqrt(s[0] * s[0] + s[1] * s[1] + s[2] * s[2]);
            t.nx = s[0] * inv; t.ny = s[1] * inv; t.nz = s[2] * inv;
            for (int q : tri) {
                t.x = pt.px + corner[q][0] * size; t.y = pt.py + corner[q][1] * size; t.z = pt.pz + corner[q][2] * size;
                push(out, t);
            }
        }
    }
}
