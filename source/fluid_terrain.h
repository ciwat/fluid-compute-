#pragma once
#include <vector>

// Ground of any shape: a height for every point of a level grid, read bilinearly. The fluid and the
// rigid bodies rest on it the way they rest on the walls of the box, so a pool can fill a hollow and
// its shore follows the land. Beyond the edge the last height carries on.
struct FluidTerrain {
    int nx = 0, nz = 0;             // samples along x and z, 2 .. kFluidTerrainMaxDim each
    float x0 = 0.0f, z0 = 0.0f;     // world position of sample (0, 0)
    float step = 1.0f;              // distance between samples
    std::vector<float> height;      // height[ix + nx * iz]
};
constexpr int kFluidTerrainMaxDim = 1024;

bool fluid_terrain_valid(const FluidTerrain& t);
float fluid_terrain_height(const FluidTerrain& t, float x, float z);
// Distance from a point to the ground, measured along the slope's own normal (negative below it).
// Exact on a plane, close on gentle ground, too short where the ground bends within that distance.
// The HLSL repeats this math (TerrainDistance).
float fluid_terrain_distance(const FluidTerrain& t, float x, float y, float z, float out_normal[3]);
