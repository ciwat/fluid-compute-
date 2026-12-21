# GPU architecture: how the D3D11 backend maps to the design brief

This records what is built, what is deliberately not built yet, and what must be
verified in Max 9 before the zero-readback goal can be promised.

## What exists today

| Brief component | Status | Where |
| --- | --- | --- |
| `GpuParticleState` | Built. Simulation state (position, velocity, density, pressure) is a 32-byte `FluidParticle`; render state (orientation quaternion, angular velocity, scale, shape ID, flags) is a separate 48-byte `FluidRenderState` buffer, so SPH kernels only touch it for object particles. Stable particle index throughout. | `fluid_sph_solver.h`; `gA`/`gB`/`gR` in `fluid_kernels.hlsl` |
| Rotational dynamics | Built. Object particles relax their angular velocity toward half the SPH vorticity estimate and integrate orientation with an exact axis-angle step. | `CSForce`, `fluid_update_spin` |
| `GpuInstanceBuilder` (prototype) | Built on the CPU side of the readback: one 48-byte `FluidInstance` per particle, grouped by shape, with per-shape scale and pivot offset, output as `jit.gl.multiple` matrices. | `CSPack`, `ParticleSystem::build_instances`, wrapper outlets 1 to 3 |
| `GpuSpatialIndex` | Built, but as a hashed linked list (atomic exchange), not sorted ranges. Physics-only. | `CSClear`/`CSBuild` |
| `GpuSPHSolver` | Built: density, pressure, viscosity, gravity, box boundaries, CFL substeps. No rotational dynamics. | `CSDensity`/`CSForce` |
| Opaque state interface | Built: `IFluidSolver::state()` returns a `FluidStateView` (CPU array or `ID3D11Buffer*` plus its device). The CPU backend remains the reference and diagnostic path. | `fluid_sph_solver.h` |
| `GpuOccupancyField`, `GpuRadialField` | Not built. | |
| Shape library, depth passes, screen-space kernel | Not built. These are Jitter-side (patch) work; `examples/fluid_objects.maxpat` is the starting point. | |

The GPU backend currently reads positions back to the CPU each frame
(`download_positions`, 12 bytes per particle: 120 KB at 10,000 particles).
This is deliberate: see "Why readback is acceptable for phases 1 to 5".

## Why D3D11 and not OpenGL compute (Route A)

The Max documentation found while preparing this shows glcore shaders written
as `#version 330 core` vertex/fragment/geometry programs. No compute-shader
support in `jit.gl.shader` is documented. Compute shaders need OpenGL 4.3, so
Route A should be treated as unavailable until a test in a real Jitter context
proves otherwise. The D3D11 backend is therefore the brief's Route B.

## Route B: what is known and what is not

Known (from the WGL_NV_DX_interop2 specification):

- `ID3D11Buffer` can be registered with `wglDXRegisterObjectNV` using type
  `NONE`, and the resulting GL buffer can be attached to a buffer texture via
  `glTexBuffer`. The D3D11 buffer must be `D3D11_USAGE_DEFAULT`.
- 2D textures register as `GL_TEXTURE_2D` / `GL_TEXTURE_RECTANGLE` / `GL_RENDERBUFFER`.

Not known, and must be tested on the actual machine (GTX 1660, current driver):

1. Whether the driver accepts a D3D11 **buffer** registration. One NVIDIA
   forum report states only 2D D3D11 textures were accepted; another reports
   interop2 failing on current NVIDIA drivers in a framebuffer case. If buffer
   registration fails, the fallback is to write instance data into a 2D
   `RGBA32F` texture and register that instead.
2. What GL version and extensions the Max 9 glcore context actually has.
3. Whether an external can obtain a current GL context on the right thread.
   A plain Max external is not called with a GL context current; a Jitter
   `ob3d`-derived object is, inside its draw callback.
4. **How to hand a GL object created by the external to Jitter** (for example
   as the source of a `jit.gl.buffer` or `jit.gl.texture`), or how to read a
   Jitter-owned GL buffer from the external. This is the real crux, and it is
   independent of which compute API is used. No documented API for it was found.
5. Synchronisation between D3D11 writes and GL reads (`wglDXLockObjectsNV` /
   `wglDXUnlockObjectsNV`, plus a D3D11 flush).
6. Both APIs must run on the same GPU (the interop fails across adapters).

## Why readback is acceptable for phases 1 to 5

The brief's phases 1 to 5 use `jit.gl.multiple`, whose instance data comes from
CPU Jitter matrices, so those phases need positions (and later orientation and
scale) on the CPU anyway. At the brief's own test size the cost is small:

| Particles | Positions only (12 B) | Position + quaternion + scale (44 B) |
| --- | --- | --- |
| 10,000 | 120 KB / frame | 440 KB / frame |
| 100,000 | 1.2 MB / frame | 4.4 MB / frame |

These are payload sizes, not measured transfer times; the blocking `Map` also
waits for the GPU to finish the frame. Measure with the `step_ms` value from
`info` before relying on it above ~100k particles.

So the plan is: use the GPU solver with readback now, and treat zero-readback as
phase 6, gated on the spike below.

## Proposed spike (phase 0, before phase 6)

A small Jitter `ob3d`-based probe, run on the target machine, that reports:

- `GL_VERSION`, `GL_RENDERER`, and whether `WGL_NV_DX_interop2` and
  `GL_ARB_compute_shader` are present in the Jitter context;
- whether `wglDXRegisterObjectNV` succeeds for (a) a D3D11 structured/raw
  buffer and (b) an `RGBA32F` 2D texture;
- whether the registered GL object can be bound inside a Jitter draw and read
  from a shader, and whether Jitter provides any way to adopt it.

The outcome decides between: interop with a D3D11 buffer, interop with a 2D
texture, or staying on readback.

## Next implementation steps

1. Done: render state in a separate buffer; instance matrices for `jit.gl.multiple`.
2. Phases 1 and 2 in Max: written as `examples/fluid_depth.maxpat` (two `jit.gl.node @capture 1` float targets, depth shaders, `jit.gl.slab` selector). Not yet run in Max.
3. Phases 3 and 4: written as `examples/fluid_ssf.maxpat` (bilateral blur, normals, Fresnel, absorption, thickness target). Not yet run in Max.
4. Rigid bodies on the GPU: done (CSBodyIntegrate / CSBodySamples; body states in gStats, read-only body data in an SRV because all eight UAV slots are taken). No per-substep CPU round trip.
5. Coarse occupancy field: a count per coarse cell via atomic add, on its own
   grid, independent of the physics grid (phase 5).
6. Replace the linked-list grid with sorted cell ranges if profiling shows
   neighbor traversal is the bottleneck.
