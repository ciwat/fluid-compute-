cmake_minimum_required(VERSION 3.16)
project(fluid_compute_tests CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
find_package(Threads REQUIRED)

# Everything here builds without the Max SDK: only the pure C++ sources are used.
add_library(fluid_solver STATIC
    ../source/fluid_sph_solver.cpp
    ../source/fluid_sph_common.cpp
    ../source/fluid_density_grid.cpp
    ../source/fluid_terrain.cpp
    ../source/fluid_surface_mesh.cpp
    ../source/particle_system.cpp
    ../source/fluid_gpu_d3d11.cpp)   # compiles to a stub off Windows
target_include_directories(fluid_solver PUBLIC ../source)
target_link_libraries(fluid_solver PUBLIC Threads::Threads)
if(WIN32)
    target_link_libraries(fluid_solver PUBLIC d3d11 dxgi d3dcompiler)
endif()

enable_testing()

add_executable(solver_tests test_solver.cpp)
target_link_libraries(solver_tests PRIVATE fluid_solver)
add_test(NAME solver_tests COMMAND solver_tests)

# Runs source/fluid_kernels.hlsl on the CPU through a shim and compares it with
# the CPU solver: checks the GPU algorithm without needing a GPU.
add_executable(hlsl_emulation_tests test_hlsl_emulation.cpp)
target_include_directories(hlsl_emulation_tests PRIVATE .)
target_link_libraries(hlsl_emulation_tests PRIVATE fluid_solver)
add_test(NAME hlsl_emulation_tests COMMAND hlsl_emulation_tests)

if(WIN32)
    # Real D3D11 backend vs CPU. Uses WARP by default so it also runs on CI
    # machines without a GPU. Exit code 77 means "no device, skipped".
    add_executable(gpu_tests test_gpu_parity.cpp)
    target_link_libraries(gpu_tests PRIVATE fluid_solver)
    add_test(NAME gpu_tests COMMAND gpu_tests)
    set_tests_properties(gpu_tests PROPERTIES SKIP_RETURN_CODE 77)
endif()
