# fluid-compute

Windows x64 Max 9 external prototype for particle integration and WCSPH fluid computation.

## Status

The solver is a **multi-threaded CPU** WCSPH implementation behind an `IFluidSolver` interface. It is not yet a GPU implementation; the interface is the seam where a GPU backend will plug in (see Roadmap). The Max external has only been syntax-checked against stub headers and CI-built, **not yet load-tested in Max 9**.

## Max object

```text
fluid.compute 10000 fluid_positions
```

Create a named output matrix with room for every particle. Either 1-D or 2-D works (2-D is filled row-major):

```text
jit.matrix 3 float32 10000 1 @name fluid_positions @thru 0
```

Connect the left outlet to `jit.gl.mesh fluid_world @draw_mode points @point_size 4`.

### Messages

| Message | Effect |
| --- | --- |
| `bang` / `step` | advance one frame (`dt`), then output the matrix |
| `init N` | resize to N particles (1 to 1,000,000) and re-lay the lattice |
| `reset` | re-lay the lattice, zero velocities |
| `matrix NAME` | set the output matrix (emits immediately if it already exists) |
| `emit` | write positions to the matrix again |
| `gravity X Y Z`, `bounds MIN MAX` | environment |
| `dt SECONDS` | frame time, clamped to 0 to 0.02 (default 1/120) |
| `param NAME VALUE` | tune the solver, see below |
| `info` | status outlet: `particle_count`, `substeps`, `max_speed`, `density_ratio`, `step_ms` |

### `param` names

| Name | Default | Meaning |
| --- | --- | --- |
| `radius` | 0.25 | kernel support radius h |
| `spacing` | 0.12 | lattice pitch for `reset`/`init`; also sets the auto mass (`reset` to apply) |
| `rest_density` | 1000 | target density |
| `mass` | 0 | per-particle mass; 0 or less means auto = `rest_density * spacing^3` |
| `sound_speed` | 20 | numerical speed of sound c; stiffness = `rest_density * c^2` |
| `viscosity` | 0.05 | viscosity coefficient |
| `restitution` | 0.35 | wall bounce |
| `cfl` | 0.4 | substep limit: `dt <= cfl * h / (c + max_speed)` |
| `substeps` | 4 | cap on substeps per frame |
| `threads` | 0 | 0 = auto (hardware concurrency, max 16) |

### Tuning `sound_speed`

WCSPH treats the fluid as slightly compressible, which only holds if `c` is well above the fastest flow (rule of thumb: about 10x). Higher `c` means less compressibility but a smaller stable timestep, so more substeps per frame. Watch `info`: if `substeps` sits at its cap, the CFL limit is not being met and the sim may get unstable; lower `c`, lower `dt`, or raise the cap. `density_ratio` is the mean density over rest density; free-surface particles have fewer neighbors, so values below 1 for splashy or thin fluid are normal.

## Solver

- Poly6 density kernel, Spiky pressure gradient, viscosity Laplacian kernel, linear equation of state with negative pressure clamped (no cohesion).
- Uniform grid via counting sort on a hashed cell key; particles are processed in cell order for cache locality, and results are scattered back to user order so matrix indices stay stable.
- Grid built once per substep; density, force and integration passes run in parallel and are deterministic regardless of thread count.
- Velocity is clamped to `sound_speed` as a safety net; non-finite particle state is reset instead of poisoning the sim.
- Box collisions only; no boundary particles yet.

## Tests

The solver builds without the Max SDK:

```text
cmake -S tests -B build-tests -DCMAKE_BUILD_TYPE=Release
cmake --build build-tests
ctest --test-dir build-tests --output-on-failure
```

They cover rest density of the initial lattice, grid neighbor search against brute force, 1-thread vs 4-thread bit-identical results, drop stability, NaN recovery and config handling.

## Build

A GitHub Actions workflow runs the solver tests on Ubuntu, then builds the Max external on Windows 2022 against Cycling '74 `max-sdk` using Visual Studio 2022 and uploads `fluid.compute.mxe64`. `max-sdk` and `max-sdk-base` are pinned by commit SHA (bump `MAX_SDK_SHA` / `MAX_SDK_BASE_SHA` in the workflow to upgrade). A successful CI compile does not replace a runtime load/render test in Max 9.

## Roadmap

1. Runtime test in Max 9 (load, matrix output, `jit.gl.mesh` rendering).
2. GPU backend implementing `IFluidSolver`: the sorted-cell grid maps directly to a GPU counting/radix sort, and the SoA-friendly passes map to compute kernels.
3. Keep particle buffers on the GPU for rendering, which needs GL context sharing with Jitter. Until then, a GPU solver with readback into the matrix keeps the current interface.
4. Boundary particles and better free-surface handling.
