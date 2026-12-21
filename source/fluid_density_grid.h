#pragma once
#include "fluid_sph_solver.h"
#include <cstddef>
#include <vector>

// Scalar field for surface extraction (jit.gl.isosurf and friends).
//
// Every particle is splatted into a regular grid with a compact kernel
// w(r) = (1 - (r/R)^2)^3, R = radius_factor * spacing, normalised so that a
// cubic lattice of the given spacing reads 1.0. So the field is about 1 inside
// fluid at rest density, 0 in empty space and about 0.5 on the free surface,
// which makes an iso level of 0.5 the natural choice.
//
// The grid covers the cube [lo, hi]^3. Cell (ix, iy, iz) is stored at index
// ix + nx * (iy + ny * iz) and sampled at its centre.
struct FluidGridSpec {
    int nx = 32, ny = 32, nz = 32;
    float lo = -5.0f, hi = 5.0f;
    float spacing = 0.12f;        // particle spacing of the lattice that should read 1.0
    float radius_factor = 2.0f;   // kernel radius in spacings; larger = smoother, slower
};

constexpr int kFluidGridMinDim = 2;
constexpr int kFluidGridMaxDim = 256;
constexpr std::size_t kFluidGridMaxCells = 16u * 1024u * 1024u;

// Returns false (and leaves `out` empty) if the spec is invalid. Particles with
// non-finite positions are skipped; particles outside the cube still contribute
// to the cells their kernel reaches.
bool fluid_density_grid(const FluidVec3* positions, std::size_t count, const FluidGridSpec& spec,
                        std::vector<float>& out);
