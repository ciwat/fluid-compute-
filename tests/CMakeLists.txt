cmake_minimum_required(VERSION 3.16)
project(fluid_compute_tests CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
find_package(Threads REQUIRED)

# Solver tests build without the Max SDK: only the pure C++ sources are used.
add_executable(solver_tests
    test_solver.cpp
    ../source/fluid_sph_solver.cpp
    ../source/particle_system.cpp)
target_include_directories(solver_tests PRIVATE ../source)
target_link_libraries(solver_tests PRIVATE Threads::Threads)

enable_testing()
add_test(NAME solver_tests COMMAND solver_tests)
