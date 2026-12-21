#include "fluid_density_grid.h"
#include <algorithm>
#include <cmath>

bool fluid_density_grid(const FluidVec3* positions, std::size_t count, const FluidGridSpec& spec,
                        std::vector<float>& out) {
    out.clear();
    const bool dims_ok = spec.nx >= kFluidGridMinDim && spec.ny >= kFluidGridMinDim && spec.nz >= kFluidGridMinDim &&
                         spec.nx <= kFluidGridMaxDim && spec.ny <= kFluidGridMaxDim && spec.nz <= kFluidGridMaxDim;
    if (!dims_ok || !(spec.hi > spec.lo) || !std::isfinite(spec.lo) || !std::isfinite(spec.hi) ||
        !(spec.spacing > 0.0f) || !std::isfinite(spec.spacing) || !(spec.radius_factor >= 1.0f) ||
        !std::isfinite(spec.radius_factor))
        return false;
    const std::size_t cells = static_cast<std::size_t>(spec.nx) * spec.ny * spec.nz;
    if (cells > kFluidGridMaxCells) return false;
    out.assign(cells, 0.0f);
    if (!positions || count == 0) return true;

    const float radius = spec.radius_factor * spec.spacing;
    const float inv_r2 = 1.0f / (radius * radius);
    auto weight = [inv_r2](float r2) {
        const float q = 1.0f - r2 * inv_r2;
        return q > 0.0f ? q * q * q : 0.0f;
    };

    // Normalisation: what a lattice node sees from the whole lattice around it.
    double lattice_sum = 0.0;
    const int reach = static_cast<int>(std::ceil(spec.radius_factor));
    for (int k = -reach; k <= reach; ++k)
        for (int j = -reach; j <= reach; ++j)
            for (int i = -reach; i <= reach; ++i) {
                const float r2 = spec.spacing * spec.spacing * static_cast<float>(i * i + j * j + k * k);
                lattice_sum += weight(r2);
            }
    const float norm = static_cast<float>(1.0 / lattice_sum);

    const float extent = spec.hi - spec.lo;
    const float cell[3] = {extent / spec.nx, extent / spec.ny, extent / spec.nz};
    const int dim[3] = {spec.nx, spec.ny, spec.nz};
    for (std::size_t n = 0; n < count; ++n) {
        const float p[3] = {positions[n].x, positions[n].y, positions[n].z};
        if (!std::isfinite(p[0]) || !std::isfinite(p[1]) || !std::isfinite(p[2])) continue;
        int first[3], last[3];
        bool outside = false;
        for (int a = 0; a < 3; ++a) {
            // Cell centres are at lo + (i + 0.5) * cell.
            const float lo_i = (p[a] - radius - spec.lo) / cell[a] - 0.5f;
            const float hi_i = (p[a] + radius - spec.lo) / cell[a] - 0.5f;
            first[a] = std::max(0, static_cast<int>(std::ceil(lo_i)));
            last[a] = std::min(dim[a] - 1, static_cast<int>(std::floor(hi_i)));
            if (first[a] > last[a]) outside = true;
        }
        if (outside) continue;
        for (int iz = first[2]; iz <= last[2]; ++iz) {
            const float dz = spec.lo + (iz + 0.5f) * cell[2] - p[2];
            for (int iy = first[1]; iy <= last[1]; ++iy) {
                const float dy = spec.lo + (iy + 0.5f) * cell[1] - p[1];
                float* row = out.data() + static_cast<std::size_t>(spec.nx) * (iy + static_cast<std::size_t>(spec.ny) * iz);
                for (int ix = first[0]; ix <= last[0]; ++ix) {
                    const float dx = spec.lo + (ix + 0.5f) * cell[0] - p[0];
                    row[ix] += weight(dx * dx + dy * dy + dz * dz) * norm;
                }
            }
        }
    }
    return true;
}
