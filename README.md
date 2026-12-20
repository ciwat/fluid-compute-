# fluid-compute

Windows x64 Max 9 external prototype for particle integration and WCSPH fluid computation.

## Status

The initial implementation is a CPU WCSPH reference solver integrated into a Max external. It is not yet a GPU compute implementation. The first milestone is to verify compilation, Max message handling, and named Jitter matrix output. GPU compute and OpenGL context sharing are later milestones.

## Max object

```text
fluid.compute 10000 fluid_positions
```

Create a named output matrix with at least as many cells as particles:

```text
jit.matrix 3 float32 10000 1 @name fluid_positions @thru 0
```

Connect the external's left outlet to `jit.gl.mesh fluid_world @draw_mode points @point_size 4`.

Messages: `bang` / `step`, `init N`, `reset`, `matrix NAME`, `emit`, `gravity X Y Z`, `dt SECONDS`, `bounds MIN MAX`, and `info`.

## Build

A Windows 2022 GitHub Actions workflow builds against Cycling '74 max-sdk using Visual Studio 2022 and uploads `fluid.compute.mxe64` as an artifact. A successful CI compile does not replace a runtime load/render test in Max 9.

## Solver

The WCSPH reference uses a uniform spatial hash, Poly6 density kernel, Spiky pressure gradient, linear equation of state, and Newtonian viscosity approximation. Initial parameters are provisional and need calibration.
