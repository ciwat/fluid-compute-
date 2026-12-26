#pragma once
// Minimal HLSL-to-C++ shim so source/fluid_kernels.hlsl can run on the CPU in
// tests. Kernels execute serially, one thread id at a time. That checks the
// algorithm (grid build, de-duplication, ping-pong buffers, integration) but
// not GPU scheduling or memory-ordering behaviour.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>

typedef std::uint32_t uint;
struct uint3 { uint x, y, z; };
struct float4 { float x, y, z, w; };

using std::abs;
using std::floor;
using std::isfinite;
using std::sin;
using std::cos;
using std::sqrt;

template <class T> T clamp(T v, T lo, T hi) { return v < lo ? lo : (v > hi ? hi : v); }
template <class T> T min(T a, T b) { return a < b ? a : b; }
template <class T> T max(T a, T b) { return a > b ? a : b; }

inline uint asuint(float f) { uint u; std::memcpy(&u, &f, sizeof u); return u; }
inline float asfloat(uint u) { float f; std::memcpy(&f, &u, sizeof f); return f; }

inline void InterlockedExchange(int& dest, int value, int& original) { original = dest; dest = value; }
inline void InterlockedMax(uint& dest, uint value) { if (value > dest) dest = value; }
inline void InterlockedAdd(uint& dest, uint value) { dest += value; }
inline void InterlockedAdd(uint& dest, uint value, uint& original) { original = dest; dest += value; }

// Bounds-checked: an out-of-range index in a kernel aborts the test loudly.
template <class T>
struct RWStructuredBuffer {
    T* data = nullptr;
    std::size_t size = 0;
    T& operator[](long long i) {
        if (i < 0 || static_cast<std::size_t>(i) >= size) {
            std::fprintf(stderr, "HLSL shim: buffer index %lld out of range (size %zu)\n", i, size);
            std::abort();
        }
        return data[i];
    }
};

// Read-only buffers (t registers) behave the same on the CPU.
template <class T>
using StructuredBuffer = RWStructuredBuffer<T>;
