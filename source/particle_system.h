#pragma once
#include "fluid_sph_solver.h"
#include <cstdint>
#include <vector>

struct FluidVec3 { float x, y, z; };

class ParticleSystem {
public:
    explicit ParticleSystem(std::uint32_t count = 10000);
    void resize(std::uint32_t count);
    void reset();
    void step(float dt);
    void set_gravity(float x, float y, float z);
    void set_bounds(float minimum, float maximum);
    std::uint32_t count() const noexcept;
    const std::vector<FluidVec3>& positions() const noexcept;
private:
    FluidSPHSolver solver_;
    std::vector<FluidVec3> positions_;
};
