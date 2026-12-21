#pragma once
#include "fluid_sph_solver.h"
#include <memory>
#include <string>

struct D3D11SolverOptions {
    bool use_warp = false;       // Microsoft's software device: for CI and machines without a GPU
    bool prefer_nvidia = true;   // choose an NVIDIA adapter when several are present
};

// Returns nullptr and fills *error if no usable D3D11 compute device exists
// (or on non-Windows builds, where this backend is compiled out).
std::unique_ptr<IFluidSolver> make_d3d11_fluid_solver(const FluidSPHConfig& config,
                                                      const D3D11SolverOptions& options,
                                                      std::string* error);
