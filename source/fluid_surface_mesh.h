#pragma once
#include "fluid_sph_solver.h"
#include <cstddef>
#include <vector>

// Triangles of the fluid's surface, ready to draw.
//
// A density field is laid over a box of sample points (one value per fluid, so the surface knows
// what it is made of), then turned into a mesh by surface nets: one vertex in every cell the surface
// passes through, one pair of triangles for every grid edge it crosses. Near the terrain the field is
// divided by the share of the kernel that lies above ground, so the surface runs on into the slope and
// the terrain hides its edge. Faces well below the ground are left out. Particles too lonely to form a
// surface become small tetrahedra.
//
// 12 floats a vertex, 3 vertices a triangle:
//   position 3, texture coordinate 2, normal 3, light 4
// The texture coordinate is the mixture: u = share of fluid 1 (+ fluid 3), v = share of fluid 2 (+ fluid 3),
// a place on a colour chart. Light r = g = b is the glow of the fluids there, a is 0.
//
// This is the CPU version. CSField, CSMesh and CSDrops in fluid_kernels.hlsl repeat it; tests compare them.
constexpr std::size_t kFluidMeshVertexFloats = 12;
constexpr std::size_t kFluidMeshHeaderWords = 12;   // before the first vertex in the GPU buffer; word 0 counts triangles

void fluid_surface_mesh(const FluidParticle* particles, const FluidRenderState* render, std::size_t fluid_count,
                        const FluidSPHConfig& config, std::vector<float>& vertices);

// 1 / (what a point of the resting lattice sees with this kernel radius), so the field reads 1 inside fluid.
float fluid_lattice_norm(float spacing, float radius);
// Bit k set: fluid k has no surface, because it rises like a vapour.
std::uint32_t fluid_mesh_hidden_phases(const FluidSPHConfig& config);
