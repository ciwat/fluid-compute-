#include "fluid_terrain.h"
#include <algorithm>
#include <cmath>

bool fluid_terrain_valid(const FluidTerrain& t) {
    if (t.nx < 2 || t.nz < 2 || t.nx > kFluidTerrainMaxDim || t.nz > kFluidTerrainMaxDim) return false;
    if (!(t.step > 0.0f) || !std::isfinite(t.step + t.x0 + t.z0)) return false;
    if (t.height.size() != static_cast<std::size_t>(t.nx) * static_cast<std::size_t>(t.nz)) return false;
    return std::all_of(t.height.begin(), t.height.end(), [](float h) { return std::isfinite(h); });
}

static float sample(const FluidTerrain& t, float x, float z, float& gx, float& gz) {
    const float u = std::clamp((x - t.x0) / t.step, 0.0f, static_cast<float>(t.nx - 1));
    const float v = std::clamp((z - t.z0) / t.step, 0.0f, static_cast<float>(t.nz - 1));
    const int i = std::min(static_cast<int>(u), t.nx - 2), j = std::min(static_cast<int>(v), t.nz - 2);
    const float a = u - static_cast<float>(i), b = v - static_cast<float>(j);
    const float* q = t.height.data() + static_cast<std::size_t>(j) * t.nx + i;
    const float h00 = q[0], h10 = q[1], h01 = q[t.nx], h11 = q[t.nx + 1];
    gx = ((h10 - h00) * (1.0f - b) + (h11 - h01) * b) / t.step;
    gz = ((h01 - h00) * (1.0f - a) + (h11 - h10) * a) / t.step;
    return (h00 * (1.0f - a) + h10 * a) * (1.0f - b) + (h01 * (1.0f - a) + h11 * a) * b;
}

float fluid_terrain_height(const FluidTerrain& t, float x, float z) {
    float gx, gz;
    return sample(t, x, z, gx, gz);
}

float fluid_terrain_distance(const FluidTerrain& t, float x, float y, float z, float n[3]) {
    float gx, gz;
    const float rise = y - sample(t, x, z, gx, gz);
    const float inv = 1.0f / std::sqrt(1.0f + gx * gx + gz * gz);
    n[0] = -gx * inv; n[1] = inv; n[2] = -gz * inv;
    return rise * inv;
}
