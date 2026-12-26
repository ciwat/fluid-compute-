# fluid-compute

Windows x64 Max 9 external prototype for particle integration and WCSPH fluid computation.

## Status

Two interchangeable WCSPH backends sit behind the `IFluidSolver` interface:

- **cpu**: multi-threaded reference implementation (default).
- **gpu**: Direct3D 11 compute (Windows, tuned for NVIDIA). Positions are read back to the CPU every frame to fill the Jitter matrix. See `docs/GPU_ARCHITECTURE.md` for what is and is not zero-copy.

Neither the Max external nor the GPU backend has been load-tested in Max 9 or on a physical GPU yet. The GPU kernels are checked three ways: run on the CPU through a shim and compared with the CPU solver, compiled with Microsoft's `dxc`, and exercised end to end on WARP (software D3D11) in CI.

## Max object

```text
fluid.compute 10000 fluid_positions
```

Open `examples/fluid_objects.maxpat` for a working setup: a particle cloud plus 1,000 instanced objects that spin with the flow.

### Outlets (left to right)

| Outlet | Output |
| --- | --- |
| 0 | `jit_matrix NAME`: all particle positions, written into your named matrix (see below) |
| 1 | instance positions for `jit.gl.multiple` |
| 2 | instance rotations: 4-plane float32, angle in degrees then axis (Jitter's `rotate` format) |
| 3 | instance scales |
| 4 | `jit_matrix NAME`: density field for a surface mesher, when `grid 1` (see Surface field) |
| 5 | status messages |
| 6 | `jit_matrix NAME`: the fluid's surface as triangles for `jit.gl.mesh`, when `mesh 1` (see Terrain and surface mesh) |

Outlets 1 to 3 send matrices the object owns and names itself, so you do not create them. Wire them to `jit.gl.multiple ... @glparams position rotate scale` (inlets 0, 1, 2). With one shape each outlet sends `jit_matrix NAME`; with `shapes N` each sends `K jit_matrix NAME` for K = 0..N-1, so put `[route 0 1 2 ...]` after each outlet and give every shape its own `jit.gl.multiple`. An empty shape group sends a single zero-scale instance, because a Jitter matrix cannot have zero cells.

For the all-particles output, create a matrix with room for every particle. Either 1-D or 2-D works (2-D is filled row-major), or send `matrix none` to switch it off:

```text
jit.matrix 3 float32 10000 1 @name fluid_positions @thru 0
```

### Messages

| Message | Effect |
| --- | --- |
| `bang` / `step` | advance one frame (`dt`), then output the matrix |
| `init N` | resize to N particles (1 to 1,000,000) and re-lay the lattice |
| `reset` | re-lay the lattice, zero velocities |
| `matrix NAME` / `matrix none` | set or switch off the all-particles matrix |
| `instances 0` / `instances 1` | switch the instance outlets off or on (on by default) |
| `objects N` | how many particles are drawn as objects, spread evenly through the particle list (default 1000) |
| `shapes N` | number of shape groups, 1 to 64; objects are dealt round-robin into them |
| `assignshape PARTICLE SHAPE` | move one particle to a shape group (reset by `objects`, `shapes`, `init`, `reset`) |
| `shape_scale SHAPE X Y Z` | per-shape scale correction for the mesh |
| `shape_offset SHAPE X Y Z` | per-shape pivot offset in mesh units; it turns with the instance |
| `emit` | write positions to the matrix again |
| `gravity X Y Z`, `bounds MIN MAX` | environment |
| `tilt ROLL PITCH [G]` | turn gravity as if the container were rotated, in degrees: roll toward +x, pitch toward +z, `0 0` is straight down. `G` sets the strength; without it the current strength is kept |
| `body sphere R X Y Z RATIO [SHAPE]` | add a rigid sphere (radius R, centre X Y Z) to the fluid; see Rigid bodies |
| `body box HX HY HZ X Y Z RATIO [SHAPE]` | add a rigid box (half extents HX HY HZ) |
| `clearbodies` | remove every body |
| `grid 0` / `grid 1` | switch the density-field outlet off (default) or on |
| `gridsize NX NY NZ` | density-field resolution, 2 to 256 per axis (default 32 32 32) |
| `gridrange LO HI` | cube the density field covers; equal values (the default) follow `bounds` |
| `terrain MATRIX X0 Z0 STEP` / `terrain off` | uneven ground, copied from a 2D one-plane float32 matrix of heights |
| `pool X Z LEVEL` / `pool off` | replace the particles by still fluid in the hollow around X Z, filled up to LEVEL |
| `mesh 0` / `mesh 1` | switch the surface mesh off (default) or on |
| `meshbox X0 Y0 Z0 CELL NX NY NZ [MAX]` | where the surface is looked for, the cell size, and the most triangles (default 8000) |
| `meshshape RADIUS ISO DROP` | smoothing radius in spacings (2), level of the surface (0.5), size of lone drops (0.45) |
| `meshgrain AMOUNT LENGTH` | lets the texture coordinate wander by AMOUNT (0 to 0.2) there and back within LENGTH, so that a pure fluid shows a patch of texture instead of one flat colour |
| `glow G0 [G1 G2 G3]` | light each fluid adds to its own surface |
| `bench N` | run N steps, waiting for the GPU each time; status outlet: `bench_ms`, the mean |
| `dt SECONDS` | frame time, clamped to 0 to 0.02 (default 1/120) |
| `backend cpu` / `backend gpu` | switch solver, keeping particles. `gpu` that cannot start reports the reason and stays on the current backend |
| `param NAME VALUE` | tune the solver, see below |
| `info` | status outlet: `backend`, `particle_count`, `objects`, `shapes`, `substeps`, `max_speed`, `density_ratio`, `step_ms` |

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
| `spin_response` | 8 | 1/s: how quickly objects pick up the flow's rotation; 0 stops spinning |
| `object_scale` | 1 | global scale for every instance |
| `object_density` | 1 | object density relative to the fluid, 0.05 to 20: below 1 floats, above 1 sinks |
| `object_shapes` | 0 | objects deal round-robin into this many shape groups (0 = all), leaving the rest for bodies |
| `wall_boundary` | 1 | 0 = plain clamp at the box walls instead of the wall terms (see Walls) |
| `grid_radius` | 2 | density-field kernel radius in particle spacings (1 or more); larger is smoother |

### GPU backend notes

- Picks an NVIDIA adapter when several are present, otherwise the first hardware adapter.
- If the device fails while running, the object reports it, falls back to the CPU backend and **resets the particles** (GPU state cannot be trusted after a device loss).
- `threads` is ignored on the GPU. `max_speed` and `density_ratio` arrive one frame late (read without stalling), so substep choices can lag a frame.
- Neighbor-cell order is not deterministic on the GPU (atomic list building), so results match the CPU to rounding but are not bit-identical run to run.
- `step_ms` on the GPU is the time from submitting a frame to having its positions back on the CPU.
- Up to 4,000,000 particles are accepted; the Max object itself limits `init` to 1,000,000.

### Object particles

Object particles are ordinary fluid particles with extra render state: orientation (quaternion), angular velocity, scale, shape id and flags. That state lives in a separate buffer, so it never affects the physics, and it is reset by `init` and `reset`.

- **Spin:** each object's angular velocity relaxes toward half the local flow vorticity (curl of velocity), which is how a small body carried by the flow rotates. `spin_response` sets how fast it follows; spin is capped at 50 rad/s.
- **Buoyancy:** `object_density` is the objects' density divided by the fluid's. An object feels the fluid's pressure force over its own density, so its pressure acceleration is divided by that ratio while gravity is not: at 0.4 an object rises, at 3 it sinks, at 1 it moves with the fluid. Viscosity is unchanged, so a heavy object is still dragged by the flow. All objects share one ratio for now; the render state stores one per particle, so per-object values only need an API.
- **Tilt:** `tilt` changes the gravity vector instead of rotating the box. In the container's frame the two are the same, but the walls stay axis-aligned.
- **Instance transform:** Jitter applies position, then rotate, then scale. An instance's scale is particle scale x `object_scale` x `shape_scale`. A `shape_offset` is in mesh units, is scaled and rotated with the instance, then added to the position, so a mesh whose origin is not at its centre still pivots about the particle.
- **Cost:** building instances reads every particle's 48-byte record each frame (about 480 KB at 10,000 particles on the GPU backend, on top of the 120 KB position readback). Send `instances 0` when you only need the particle matrix.

### Rigid bodies

`body sphere` and `body box` add a rigid body that floats, sinks, bobs and tumbles in the fluid. A body is a lattice of sample particles at the particle spacing that takes part in the fluid's pressure and viscosity like any other particle. The forces on its samples are added up into one force and torque, and the body moves as one rigid object (Newton-Euler). Because every pair force is equal and opposite, the fluid pushes the body and the body pushes the fluid back with the same momentum: a test checks that fluid and body together conserve momentum (it allows 1% drift and measures under 0.001%).

- **RATIO** is the body's density divided by the fluid's rest density, 0.1 to 20. Below 1 it floats with part of its volume above the surface; above 1 it sinks. In the test pool a 0.4 sphere rode with its centre about 0.09 above the surface (less of it submerged than the ratio alone predicts, because the free surface of this fluid is soft), a ratio-1 sphere sat at the surface, and a ratio-3 sphere rested on the floor.
- **Size and mesh:** a sphere's instance scale is its radius and a box's is its half extents, so a mesh that is 1 unit in radius or half extent fits. Use `shape_scale` for other meshes. The mesh is only a picture of the sphere or box: the collision shape stays a sphere or a box.
- **Shape group:** the optional SHAPE picks which instance group draws the body. Send `shapes 2` and `param object_shapes 1` to keep objects in group 0 and bodies in group 1.
- **Walls:** bodies are kept inside the box by shifting the whole body, with `restitution` bounce and a little spin damping on contact. Resting contact with the floor is crude: a body does not roll or settle onto a flat face.
- **Backends:** bodies run on both backends. On the GPU, `CSForce` keeps each sample's fluid acceleration, `CSBodyIntegrate` (one thread per body, samples summed in a fixed order) does the same Newton-Euler step and wall handling as the CPU, and `CSBodySamples` puts the samples back on their bodies. All of it stays on the GPU between substeps: the body states (64 bytes each) ride on the per-frame stats readback. `backend gpu` / `backend cpu` carry bodies across at their current position, velocity, spin and orientation. Adding or clearing a body on the GPU reads back and re-uploads every particle once, which is a short hitch, not a per-frame cost.
- **Limits:** `init` and `reset` remove all bodies. A body's lattice is whole cells of the particle spacing, so sizes are rounded to that grid. Each body is integrated by one GPU thread that loops over its samples twice per substep, so a very large body (thousands of samples) costs more than many small ones.

### Walls and viscosity

By default the box walls act as if the space beyond them were filled with fluid at rest density (`wall_boundary 1`): they add the density and the pressure force that missing half-space would give, in closed form. Without this a particle on the floor reads a low density, gets no pressure, and the pool compresses against the wall and boils. In a test pool the plain clamp squashed four layers to a third of their height in 1.25 s, while the wall terms kept 89%.

Calming a pool also needs far more viscosity than the default of 0.05: the damping per second scales with it, and at 0.05 sound waves and sloshing barely die out. A 1.8 m test tank settles within a second at `param viscosity 300`; the example uses 200. Lower values give a livelier, splashier fluid.

### Surface field

With `grid 1` the solver splats the particles into a 3D, one-plane float32 matrix covering the `bounds` cube and sends `jit_matrix NAME` from outlet 4 every frame. The field is about 1.0 inside fluid at rest density, 0 in empty space and about 0.5 on the free surface (the 0.5 contour sits about half a particle spacing outside the outermost particles), so use an iso level of 0.5. Cell (x, y, z) is stored with x fastest. The splat runs on the CPU from the position readback, in one thread.

Keep the cell size near the particle spacing (the covered cube divided by `gridsize`; the example's 5 / 48 = 0.10 is close to the spacing of 0.12). In the example, `@scale 5` on `jit.gl.isosurf` fits the example's 5-wide cube (a 10-wide cube needed `@scale 10`), so `jit.gl.isosurf` appears to draw about 1 unit wide: use the cube's width as `@scale`. The example runs 20,000 particles in a 5 m box; use `backend gpu` for speed. Cycling '74's documentation for that object does not say what volume input it accepts, so that connection is untested. If it cannot take the matrix, the field is still a plain matrix for any other mesher.

### Depth capture and depth-source selector (brief phases 1 and 2)

`examples/fluid_depth.maxpat` (shaders in `examples/shaders/`, generated by `tools/gen_depth_example.py`; the meshes need `@point_mode user_shader` so the shader's `gl_PointSize` is honoured) renders the particles and the instanced objects into two offscreen float32 targets (640x360) with `jit.gl.node @capture 1`. The particle depth comes from `jit.gl.mesh` points and the object depth from `jit.gl.multiple` instances, both drawn with a shader that writes view-space distance in metres into the red channel (the clear colour of 100 m means empty). `fc_depth_combine.jxs` is the selector: `param mode 0` = particles, `1` = objects, `2` = combined (the nearer one per pixel). Its output holds the chosen depth in r, the per-source depths in g and b and a hit flag in a. `fc_depth_view.jxs` turns that into a debug picture (brighter = nearer; cyan = particle won, orange = object won) shown on a `jit.gl.videoplane`. This is the input a screen-space fluid kernel (phase 3) would read.

**Untested in Max 9** (no Max in the build environment; the shaders were only checked for XML structure and matching parameter names, not compiled). Points to check if something looks wrong:

- Black debug view: the capture textures may be 2D, not rectangle. Set `RECT = False` in `tools/gen_depth_example.py`, run it and reload the patch.
- Both cameras (`fcd_p`, `fcd_o`) must share one pose and a 45 degree lens; the point size in `fc_depth_points.jxs` assumes 45 degrees. Use the two camera message boxes to change both.
- Particles missing or one pixel wide: the meshes use `@point_mode user_shader` (the documented way to let a vertex shader set `gl_PointSize`); if the points are still tiny, size comes from the mesh's `@point_size`.
- Whether a `jit.gl.camera` named after a `jit.gl.node` renders that node's contents, and whether the capture textures keep float32 values, are assumptions from the documentation.
- Point depth is the sphere's front surface (with a matching `gl_FragDepth`, switchable with `param fragdepth 0`).

### Screen-space fluid (brief phases 3 and 4)

`examples/fluid_ssf.maxpat` builds on the depth capture: particle depth (sphere surface) goes through a 5-tap bilateral blur, horizontal then vertical (`fc_ssf_blur_h/v.jxs`, taps are skipped across depth steps larger than `dsigma` and across empty pixels), then is combined with the object depth by the selector (`param mode`). A third capture target (320x180) renders every particle additively as its sphere chord length (`fc_thick_points.jxs`, `blend_mode 1 1`), which is Gaussian-blurred (`dsigma 1000` turns the depth gating off). `fc_ssf_shade.jxs` then reconstructs view-space positions from the depth, takes normals from the smaller one-sided difference (falling back across silhouettes, `jump`), and shades: Beer-Lambert absorption of the thickness (`absorb`, `absorbcol`) over the background colour, Fresnel (Schlick) blend with a two-colour sky, Blinn specular. Objects keep sharp depth and get plain diffuse shading. The `view` menu shows shaded, depth, normals or thickness, which is the quickest way to find which stage is wrong.

What it does not do yet: refract a real scene (the refracted term is the `bg` colour, no scene capture), occlude thickness behind objects, or upsample with depth awareness (the result is 640x360 stretched on a videoplane). The shading assumes the default 45 degree camera and a 16:9 view (`tanhalf`, `aspect`); the sky reflection assumes a level camera.

**Untested in Max 9.** `tools/ssf_math_check.py` mirrors the normal and blur formulas in numpy on a synthetic sphere (mean normal error about 1 degree; a y-mirrored version fails at 47 degrees, so the check is sensitive), but the GLSL itself has never been compiled. If something is off:

- `view` = depth shows nothing: the capture or combine stage is wrong (see the depth example notes above).
- Normals look lit from below or inverted: `param flipy 1`.
- Thickness black: check the third mesh's `@blend_mode 1 1` and that `fcs_t` really renders (a float target should not clamp the additive sum).
- Noisy or blocky surface: raise `dstep` (tap spacing, pixels) or `dsigma`, or add a second blur pair. With 20,000 particles in a 5 m box the particles are sparse; a smaller container or more particles gives a continuous surface.

### Scene tester

`examples/fluid_scene_tester.maxpat` (generated by `tools/gen_scenes_example.py`) is the main visual test bed. One camera pose is shared by the visible world and the three offscreen captures (the camera message boxes move all four). It draws:

- **Surface:** the density grid as a `jit.gl.isosurf` mesh, with the screen-space fluid of `fluid_ssf.maxpat` blended over it as a see-through layer (`param alphaout 1` on the shade slab; `fluidalpha` sets how much it covers). Either layer has its own toggle; `param alphaout 0` gives the opaque SSF picture.
- **Floating objects** (shape group 0) as instanced rubber ducks from `duck.dae`, which must be in the Max search path. `jit.gl.model` scales the file to -1..1 (`@normalize 1`), so `param object_scale` sets the duck size (0.18 here). `[targetname cone_vis]` swaps in cones to check the instancing if the model does not show.
- **Rigid bodies** as wireframes: sphere bodies in shape group 1, box bodies in group 2 (`body box ... RATIO 2`). They are drawn last without depth test, so they are visible through the fluid; `depth_enable 1` hides the parts behind the isosurface.

Ducks and bodies are also drawn, solid and with the depth shader, into the object depth target, so the SSF layer leaves them uncovered where they are in front of the fluid.

A panel of one-click scenes sets everything up and plays timed follow-ups: setup, still pool, the pool without wall terms, a tilt surge, a heavy / a light sphere and a mixed set of bodies dropped into a settled pool, a splashy low-viscosity run and a duck pond. A new click cancels pending timers; a toggle polls `info` every 2 s. All scenes run on the GPU backend. All `.jxs` files must sit next to the patch.

Why the earlier render patches never showed cones: the instances were only drawn into the hidden depth target, never into the visible world, and at `object_scale 0.06` a cone is about 12 pixels across. The depth shader was also set only on the gridshape; `jit.gl.multiple` has its own `shader` and `poly_mode` attributes, so the tester sets them on the multiples. Whether `jit.gl.multiple` can instance a `jit.gl.model`, and whether a model honours `@shader` in the depth pass, are not documented; untested in Max.

### Tuning `sound_speed`

WCSPH treats the fluid as slightly compressible, which only holds if `c` is well above the fastest flow (rule of thumb: about 10x). Higher `c` means less compressibility but a smaller stable timestep, so more substeps per frame. Watch `info`: if `substeps` sits at its cap, the CFL limit is not being met and the sim may get unstable; lower `c`, lower `dt`, or raise the cap. `density_ratio` is the mean density over rest density; free-surface particles have fewer neighbors, so values below 1 for splashy or thin fluid are normal.

Per-fluid gravity: `phase INDEX RATIO VISCOSITY FLOW GRAVITY` (GRAVITY -1..2, default 1; below 1 is also
dragged, negative rises like a vapour). `phases N DEALT` makes `fill` hand out only the first DEALT of N.

Static props (TYPE + 8 moves the fluid but lets rigid bodies through): `prim INDEX TYPE x y z qx qy qz qw a b c thick spin(3) pivot(3) pull swirl vel(3)` places one
of up to 256 solid shapes (sphere, box, capsule, cone, shell, torus, bowl, ellipsoid) that push fluid and
bodies aside on both backends; `prim off` removes them all.

## Solver

- Poly6 density kernel, Spiky pressure gradient, viscosity Laplacian kernel, linear equation of state with negative pressure clamped (no cohesion).
- Uniform grid via counting sort on a hashed cell key; particles are processed in cell order for cache locality, and results are scattered back to user order so matrix indices stay stable.
- Grid built once per substep; density, force and integration passes run in parallel and are deterministic regardless of thread count.
- Velocity is clamped to `sound_speed` as a safety net; non-finite particle state is reset instead of poisoning the sim.
- Box collisions only; no boundary particles yet.

## Terrain and surface mesh

`terrain` gives the fluid a floor of any height-map shape instead of the box: hollows, slopes, craters, river beds.
Cell (i, k) of the matrix is the height at (X0 + i STEP, Z0 + k STEP), in the fluid's own units. Beyond its edge the
ground continues at the edge's height. Overhangs are not possible (use `prim` for those).

- The ground pushes back like the walls do (density and force of the missing half of the kernel, along the slope), and
  also holds on to the fluid, so a pool comes to rest. Rigid bodies collide with it too.
- `pool X Z LEVEL` fills the hollow from (X, Z) outwards, except where a `prim` stands. The status outlet answers `pool PARTICLES OVERFLOW`;
  OVERFLOW 1 means the fluid reaches the edge of the terrain at that level. `reset` fills the pool again.
- Hollows with slopes below about 45 degrees work best. A cell of ground should not be smaller than a particle's
  spacing: finer detail is not felt.

`mesh 1` turns the particles into one surface of triangles (surface nets), so nothing has to be drawn as an object. With
`backend gpu` this happens in three compute passes, and only the finished triangles are copied to the CPU, one or two
frames later, without waiting. Positions are then only copied if something asks for them, so also send `matrix none`
and `instances 0`.

Each vertex has 12 planes: position (3), texture coordinate (2), normal (3), colour (4). The texture coordinate is the
mixture at that point (u = share of fluid 1 + share of fluid 3, v = share of fluid 2 + share of fluid 3), so a
picture with one fluid's colour in each corner colours every blend. Colour is the glow. Fluids whose gravity is below 0
(vapours) get no surface. Lone particles become small tetrahedra. The matrix keeps its size while the number of triangles
varies; the unused ones have no area. The status outlet says `triangles N`.

## Tests

The solver builds without the Max SDK:

```text
cmake -S tests -B build-tests -DCMAKE_BUILD_TYPE=Release
cmake --build build-tests
ctest --test-dir build-tests --output-on-failure
```

`solver_tests` cover rest density of the initial lattice, grid neighbor search against brute force, 1-thread vs 4-thread bit-identical results, drop stability, NaN recovery, config handling, backend switching, spin sign and size against a rigidly rotating lattice, quaternion composition order, angle/axis conversion, object layout and shape groups, and shape offsets following each instance's rotation.

`solver_tests` also cover gravity tilt (direction, strength, sloshing), buoyancy (light objects rise, heavy ones sink, ratio 1 changes nothing) and the density field (interior value, surface position, voxel aliasing, memory layout, bad input).

Rigid-body tests cover ballistic flight, a torque-free tumble (angular momentum and energy), momentum conserved between fluid and body, floating and sinking in a settled pool, thread determinism, and the API. Wall tests check the closed-form wall terms against numeric integration and compare a settled pool with and without them.

`hlsl_emulation_tests` run the real `source/fluid_kernels.hlsl` on the CPU through `tests/hlsl_shim.h` and compare density, trajectories, stats, object spin (including a change of rotation axis), buoyant objects, the wall terms and instance records with the CPU solver (no GPU needed).

Terrain tests check the distance to a slope, that a hollow holds its pool level, and refilling. Mesh tests check that the surface is closed, faces outwards, sits at the pool's level and reaches the shore, and that the kernels give the same triangles as the CPU.

`gpu_tests` also runs on Linux without a GPU: cross-compile it (`python3 -m ziglang c++ -target x86_64-windows-gnu`), and run it in Wine with DXVK's `d3d11.dll` and `dxgi.dll`, Microsoft's `d3dcompiler_47.dll` and Mesa's software Vulkan driver.

On Windows, `gpu_tests` runs the real D3D11 backend against the CPU solver. It uses WARP by default; pass `--hardware` to use the GPU, and set `REQUIRE_GPU=1` to make a missing device a failure instead of a skip.

After editing `fluid_kernels.hlsl`, regenerate the embedded copy: `python3 tools/embed_hlsl.py` (CI fails if it is stale).

## Build

A GitHub Actions workflow runs the portable tests on Ubuntu (also checking the generated HLSL header and compiling every kernel with `dxc`), the GPU tests on a Windows runner via WARP, then builds the Max external on Windows 2022 against Cycling '74 `max-sdk` using Visual Studio 2022 and uploads `fluid.compute.mxe64`. `max-sdk` and `max-sdk-base` are pinned by commit SHA (bump `MAX_SDK_SHA` / `MAX_SDK_BASE_SHA` in the workflow to upgrade). A successful CI compile does not replace a runtime load/render test in Max 9.

## Roadmap

1. Runtime test in Max 9 (load, matrix output, `jit.gl.mesh` rendering) and a run of `gpu_tests --hardware` on the target GPU.
2. Phases 1 and 2 (offscreen depth capture and depth-source selector): `examples/fluid_depth.maxpat` is written, awaiting a test in Max. Phases 3 and 4 (screen-space fluid kernel and thickness) are in `examples/fluid_ssf.maxpat`, also awaiting a Max test. Next: phase 5, then the GPU-authoritative solver.
3. Keep particle buffers on the GPU for rendering. This needs a verified way to share resources with Jitter's GL context, which is the open question in `docs/GPU_ARCHITECTURE.md`.
4. Coarse occupancy field and radial influence for rendering.
5. Boundary particles and better free-surface handling.
6. Rigid bodies: done on both backends. Still open: bodies that rest and roll properly on the floor, and body-body collisions (bodies only meet through the fluid between them).
7. Surface mesh: done on both backends (`mesh 1`), awaiting a test in Max.

## Instancing check and threading

`examples/instancing_test.maxpat` draws three static cones (or ducks) through `jit.gl.multiple` with no
fluid involved. Instance matrices go to its left inlet as `position_matrix`, `rotate_matrix` and
`scale_matrix` messages (`tools/patch_fixes.py`); it has only two inlets unless its second argument says
otherwise. `fluid.compute` runs every message on Max's main thread, because the solver is single-threaded.

## Power-law fluids, pouring, stirring and the moving camera

| Message | Effect |
| --- | --- |
| `param flow_index N` | 1 = Newtonian; below 1 thins under shear (paint); above 1 thickens (oobleck) |
| `param shear_ref S` | shear rate (1/s) at which the apparent viscosity equals `viscosity` (default 5) |
| `param visc_min A`, `param visc_max B` | limits on the multiplier applied to `viscosity` (default 0.1, 10) |
| `pour X Y Z VX VY VZ RADIUS` / `pour off` | stream from a nozzle. The particle count is fixed, so particles are taken from the pool in index order |
| `stirrer X Z RADIUS` / `stirrer off` | vertical rod that pushes fluid; send its new position every frame. Rigid bodies pass through it |

A thickening fluid needs short substeps: the solver raises the substep count up to `param substeps`, and
caps the apparent viscosity at what the substep can integrate stably. This is a viscosity model only, so
oobleck resists and drags but does not jam into a true solid.

`examples/fluid_play.maxpat` has scenes, looks and camera moves. `examples/fc_director.js` (keep it next
to the patch) drives the orbit / path camera, rod and rocking, and passes the camera axes to
`fc_ssf_shade.jxs` so normals, reflections and light stay correct as the camera moves.

## Hidden shapes and the gravity well

| Message | Effect |
| --- | --- |
| `ghost I X Y Z R` / `ghost I off` / `ghost off` | invisible sphere I (0-15). It glides to a new position, and a new one inflates gently |
| `well X Y Z STRENGTH RADIUS [SWIRL]` / `well off` | extra pull toward a point, with mild drag; SWIRL turns the fluid about the vertical axis |

Rigid bodies ignore both. For weightlessness use `tilt 0. 0. 0.001` (a magnitude of 0 keeps the current one).
`examples/fluid_ideas.maxpat` collects scenes built on these. The solver caps `dt` at 0.02; the example
scenes use `dt 0.02` with 3 substeps (more for paint and oobleck).

## Particle models (scene tester, play and ideas patches)

`models 1000 / 4000 / all 20000` draw that many fluid particles as the loaded model and hide the surface
layers; `fluid back` returns to 40 floating models. `material_mode 1` shows the model's own colors,
`material_mode 0` a flat tint.

`targetname duck_morph` switches to a blendable copy (`examples/fc_morph.js`): `shape` 0 is a sphere and 1 the
model; `texture` 0 is flat yellow and 1 the image loaded with `load texture image`.

## Multiple fluids (`examples/fluid_multi.maxpat`)

Up to four fluids in one box (the patch uses three), each with its own particle model.

- `phases N` - number of fluids, dealt equal shares of the particles
- `phase I DENSITY VISCOSITY [FLOW]` - per fluid: density ratio 0.25-4 (higher sinks), viscosity, power-law flow index
- `fill layers | columns | mixed | core | diagonal | slabs | sectors | stripes | checker` - how the particles are dealt
- `param separation S` - 0-2, extra pressure between unlike fluids
- `param pour_phase I` - which fluid `pour` emits (-1 keeps each particle's own)

With more than one fluid, the instance outlets are grouped by fluid (`route 0 1 2`). This is an approximation:
all particles weigh the same in the density sum, and the density ratio scales the forces each one feels.

Looks and liquid surfaces (same patch): each fluid has red, green, blue, opacity, metalness, roughness and glow.
They drive a `jit.gl.pbr` material on its models and, when `liquid` is ticked, a screen-space surface
(`examples/shaders/fc_multi_surface.jxs`). The surface pass shows the nearest fluid and, if that one is
see-through, the next one behind it.

## Combination scenes (`examples/fluid_combo.maxpat`)

The multiple-fluid patch plus the stirring rod, camera director, hidden shapes, gravity changes, rigid bodies and
pouring: nine one-click scenes, with the XY "hidden hand", stirring and camera buttons usable on top of any of them.
Generated by `tools/gen_combo_example.py`; needs `fc_director.js` next to it.

Isosurface (`fluid_multi` and `fluid_combo`): `show` turns on the density grid and mesh; blend mode (normal, add,
screen, multiply, soft add), opacity, level, color (or copied from a fluid), depth test and wireframe.

## Scene builder (`examples/fluid_builder.maxpat`)

Opens as a single panel. Needs the current external (for the nine fill patterns) and, next to the
patch, `fc_builder.js`, `fc_director.js`, `fc_compounds.json`, the shaders and `duck.dae`.

- **Fluids:** one to three, each with a compound, look, model and liquid-surface toggle. `invent`
  makes a new compound that is not on the list (marked `*`). Numbers can be edited by hand.
- **Movement:** agitator, force, gravity, pour, bodies and camera, chosen independently. The stir
  rod, dancer, rocking and camera come from `fc_director.js`; the rest are in `fc_builder.js`.
- **Rolls:** everything, movement, looks, or any single choice. Rolling never picks `my model`.
- **Scenes:** ten built in. Type a name and press `save as` to keep your own in `fc_scenes.json`;
  `delete` removes the saved scene you last recalled.

Compounds are listed in `docs/COMPOUNDS.md`. Regenerate with `tools/gen_compounds.py`, then
`tools/gen_builder_example.py`.

**Timeline.** Choose a time, a change (pour, agitator, force, gravity, bodies, camera, isosurface,
re-deal, or a fluid's compound or look) and `add`; `add now` uses the current clock. With `record`
on, panel choices are written as events instead of changing the scene. `loop every` restarts the
scene after that many seconds (0 = never). A restart puts everything back to the scene as set up.
`roll timeline` makes a 40 second sequence. Five built-in scenes come with one.

**Camera.** Distance, height, angle, spin, aim height, lens and shake, or drag in the pad.
`glide s` is how long a change of view takes. The preset menu includes moving shots (dolly in,
pull back, crane up, vertigo). `this view` in the timeline stores the camera as it is now.

**Object dropper.** Pick an object, set x, z, lift above the floor, size, turn, tip and roll (or drag
in the x/z pad), and press `DROP`; `fall in` lets it drop from above. The fluid and rigid bodies
collide with it. Lawnmower, gravity crystal, water wheel, egg beater and windmill have turning parts
(`spin x` sets the speed, 0 stops them); the crystal also pulls fluid toward it; the tear duct drips
and the nose sneezes while no pour is running. `load model` takes your own GLB or OBJ (no Draco or meshopt compression, up to 300000 triangles, textures from GLB only). Its triangles are drawn
and up to 48 boxes around its surface collide. Objects are saved with the scene and can be dropped or
removed from the timeline. Limit 24 objects, 256 parts. Needs the external with the `prim` message and
`fc_props.js` next to the patch. In liquid-surface mode objects are drawn over the liquid, so lower
`object opacity` to see what is under it.

## Dissolving objects (scene builder)

Pick a dropped object under `placed`, then:

- `melt`: it slumps and shrinks while pouring out as fluid A, B or C (`melt into`).
- `evaporate`: it shrinks in place and gives off a light vapour that rises.
- `condense`: the vapour takes on weight and rains back down.

`over (s)` sets how long it takes and `particles` how much it releases. The particle count is fixed, so
released particles are taken from those already in the scene. All three can be recorded on the timeline.
Only dropped objects dissolve; the floating rigid bodies do not. The vapour is left out of the surface
render until it condenses.

### Physical objects, textures, the hand

- `physical`: the next object dropped (or the selected one, with `move to these values`) is a rigid body.
  It falls, floats or sinks by `weight` (under 1 floats), and is pushed by the fluid and the hand.
  Spinning parts keep turning and stir the fluid while the body floats. Emitters stop dripping, and melting
  or evaporating it fixes it in place. Needs the newest external; an older one is told apart by its `poses`
  reply, and then floating objects keep still.
- Stirring is one way: blades push the fluid but do not propel or counter-turn the body, and they pass
  through other floating and static objects. The still parts of an object form its body; egg beater, water
  wheel and gravity crystal have none, so they float on a small hidden core along the axle.
- Textures: a GLB's base colour image (PNG or JPEG) is copied to `fc_texture_<name>` beside the patch and
  drawn on the model. One texture per model. `flip texture` turns it over if it lands upside down.
- `PARTICLE OPACITY`: one slider each for fluids A, B, C (models and liquid surface) and the vapour.
- The hand is sent every frame on its own ghost (index 1), so restarts, agitator changes and timeline
  events no longer switch it off. It stays on until `hand off`, and its pad covers the container.

## Wide limits

Sliders and number boxes accept much more than the presets use: object size 0.1 to 5, body weight 0.1 to 20,
lens 5 to 150 degrees, liquid detail 0.25 to 3, melt amount 1 to 8000, density 0.1 to 10, flow index 0.05
to 8, viscosity to 10000, gravity -4 to 4, separation to 6, well strength -400 to 400. Extreme fluid
settings are kept stable by taking more substeps (up to 24 in the builder), which costs frame rate. If the
picture boils or the frame rate drops, bring the last change back.

## Screen shape (fluid_multi, fluid_combo, fluid_builder)

The `SCREEN` menu sets `jit.world` and the liquid surface buffers together: widescreen, 1080 x 1920 and
4:5 portrait, square, 4:3, 16:10, monitor and ultrawide, `custom`, or `follow window` (drag the window and
the buffers follow). The output keeps its full size while the window is scaled to `window max h`.
`liquid detail` trades sharpness for speed. In fluid_combo and fluid_builder the camera moves back on
narrow screens so the container stays in frame. Needs `fc_screen.js` beside the patch.
