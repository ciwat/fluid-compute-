{
 "patcher": {
  "fileversion": 1,
  "appversion": {
   "major": 9,
   "minor": 0,
   "revision": 0,
   "architecture": "x64",
   "modernui": 1
  },
  "classnamespace": "box",
  "rect": [
   80.0,
   80.0,
   1100.0,
   900.0
  ],
  "boxes": [
   {
    "box": {
     "id": "title",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      15,
      620,
      20
     ],
     "text": "fluid.compute: particle fluid with instanced objects (phase 1 prototype)"
    }
   },
   {
    "box": {
     "id": "c-run",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      60,
      52,
      260,
      20
     ],
     "text": "1. click to run the simulation"
    }
   },
   {
    "box": {
     "id": "tog",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      20,
      50,
      24,
      24
     ],
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "qm",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      20,
      85,
      80,
      22
     ],
     "text": "qmetro 16",
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "lb",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      320,
      50,
      60,
      22
     ],
     "text": "loadbang",
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "setup",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      320,
      80,
      700,
      22
     ],
     "text": "bounds -2.5 2.5, reset, objects 1000, shapes 2, param object_shapes 1, param viscosity 200., param object_scale 0.06, shape_offset 0 0. 0. 0., gridsize 48 48 48, info",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "m-reset",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      130,
      85,
      40,
      22
     ],
     "text": "reset",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "m-gpu",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      180,
      85,
      80,
      22
     ],
     "text": "backend gpu",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "m-cpu",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      265,
      85,
      80,
      22
     ],
     "text": "backend cpu",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "m-info",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      350,
      115,
      35,
      22
     ],
     "text": "info",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "m-spin",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      395,
      115,
      160,
      22
     ],
     "text": "param spin_response 8.",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "fc",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 6,
     "patching_rect": [
      20,
      160,
      520,
      22
     ],
     "text": "fluid.compute 20000 fluid_positions",
     "outlettype": [
      "",
      "",
      "",
      "",
      "",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "c-outs",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      185,
      620,
      20
     ],
     "text": "outlets: all particles | instance position | instance rotate | instance scale | density grid (grid 1) | status"
    }
   },
   {
    "box": {
     "id": "mat",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      560,
      160,
      330,
      22
     ],
     "text": "jit.matrix 3 float32 20000 1 @name fluid_positions @thru 0",
     "outlettype": [
      "jit_matrix",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "c-mat",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      560,
      185,
      330,
      32
     ],
     "text": "target for the all-particles output (left outlet); its size must be at least the particle count"
    }
   },
   {
    "box": {
     "id": "mesh",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      20,
      240,
      420,
      22
     ],
     "text": "jit.gl.mesh fluid_world @draw_mode points @point_size 2 @color 0.35 0.55 1. 0.5 @blend_enable 1 @depth_enable 0",
     "outlettype": [
      "jit_matrix",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "mult",
     "maxclass": "newobj",
     "numinlets": 3,
     "numoutlets": 2,
     "patching_rect": [
      20,
      300,
      470,
      22
     ],
     "text": "jit.gl.multiple fluid_world 3 @targetname duck @glparams position rotate scale",
     "outlettype": [
      "",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "shape",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      20,
      340,
      470,
      22
     ],
     "text": "jit.gl.gridshape fluid_world @name duck @shape cone @dim 16 16 @automatic 0 @color 1. 0.82 0.1 1. @lighting_enable 1",
     "outlettype": [
      "jit_matrix",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "c-shape",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      365,
      640,
      60
     ],
     "text": "Cone = shape \"duck\" (its tip shows the spin). To use a model instead, load a file into the jit.gl.model below (e.g. drop one on it) and click [targetname duck_model]; click [targetname duck] to go back. Then tune param object_scale and shape_offset 0 x y z so the mesh pivots about its centre. Whether jit.gl.multiple accepts a jit.gl.model target is not documented; if it does not, use the model's own geometry through a jit.gl.mesh instead."
    }
   },
   {
    "box": {
     "id": "prt",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      560,
      240,
      80,
      22
     ],
     "text": "print fluid"
    }
   },
   {
    "box": {
     "id": "world",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 3,
     "patching_rect": [
      560,
      300,
      420,
      22
     ],
     "text": "jit.world fluid_world @enable 1 @floating 1 @size 1280 720 @erase_color 0.04 0.05 0.07 1.",
     "outlettype": [
      "jit_gl_texture",
      "bang",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "cam",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      560,
      330,
      330,
      22
     ],
     "text": "jit.gl.camera fluid_world @position 0. 0. 9. @lookat 0. -1. 0.",
     "outlettype": [
      "",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "c-multi",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      430,
      820,
      34
     ],
     "text": "Shapes: the instance outlets prefix each matrix with its shape index, so [route 0 1] feeds one jit.gl.multiple per shape. Shape 0 is the cone objects and shape 1 the rigid bodies (param object_shapes 1 keeps objects out of shape 1). More shapes: send \"shapes N\"."
    }
   },
   {
    "box": {
     "id": "c-ctl",
     "maxclass": "comment",
     "patching_rect": [
      20,
      495,
      260,
      20
     ],
     "text": "2. Gravity, tilt and buoyancy",
     "numinlets": 1,
     "numoutlets": 0
    }
   },
   {
    "box": {
     "id": "roll",
     "maxclass": "flonum",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "patching_rect": [
      20,
      520,
      60,
      22
     ],
     "minimum": -180.0,
     "maximum": 180.0
    }
   },
   {
    "box": {
     "id": "pitch",
     "maxclass": "flonum",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      "bang"
     ],
     "patching_rect": [
      90,
      520,
      60,
      22
     ],
     "minimum": -90.0,
     "maximum": 90.0
    }
   },
   {
    "box": {
     "id": "c-tilt",
     "maxclass": "comment",
     "patching_rect": [
      160,
      520,
      380,
      20
     ],
     "text": "roll / pitch (degrees): tilts gravity like a rotated container",
     "numinlets": 1,
     "numoutlets": 0
    }
   },
   {
    "box": {
     "id": "pak",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      20,
      550,
      70,
      22
     ],
     "text": "pak 0. 0."
    }
   },
   {
    "box": {
     "id": "ptilt",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ],
     "patching_rect": [
      20,
      580,
      90,
      22
     ],
     "text": "prepend tilt"
    }
   },
   {
    "box": {
     "id": "g-down",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      20,
      615,
      120,
      22
     ],
     "text": "gravity 0. -9.8 0.",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "g-zero",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      150,
      615,
      110,
      22
     ],
     "text": "gravity 0. 0. 0.",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "c-buoy",
     "maxclass": "comment",
     "patching_rect": [
      270,
      570,
      420,
      20
     ],
     "text": "object density relative to the fluid: below 1 floats, above 1 sinks",
     "numinlets": 1,
     "numoutlets": 0
    }
   },
   {
    "box": {
     "id": "d-light",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      270,
      595,
      160,
      22
     ],
     "text": "param object_density 0.4",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "d-neutral",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      440,
      595,
      150,
      22
     ],
     "text": "param object_density 1.",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "d-heavy",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      600,
      595,
      150,
      22
     ],
     "text": "param object_density 3.",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "c-surf",
     "maxclass": "comment",
     "patching_rect": [
      560,
      495,
      520,
      20
     ],
     "text": "3. Surface: density field into jit.gl.isosurf (about 1 inside fluid, 0.5 at the surface)",
     "numinlets": 1,
     "numoutlets": 0
    }
   },
   {
    "box": {
     "id": "grid-on",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      560,
      520,
      50,
      22
     ],
     "text": "grid 1",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "grid-off",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      615,
      520,
      50,
      22
     ],
     "text": "grid 0",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "grid-size",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      670,
      520,
      120,
      22
     ],
     "text": "gridsize 48 48 48",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "iso",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      ""
     ],
     "patching_rect": [
      560,
      550,
      640,
      22
     ],
     "text": "jit.gl.isosurf fluid_world @dim 48 48 48 @isolevel 0.5 @scale 5. 5. 5. @color 0.3 0.6 1. 1. @lighting_enable 1"
    }
   },
   {
    "box": {
     "id": "c-iso",
     "maxclass": "comment",
     "patching_rect": [
      560,
      580,
      520,
      48
     ],
     "text": "The grid covers the bounds cube (-2.5 to 2.5 here, 5 wide). @scale 5 matches it to jit.gl.isosurf, which appears to draw about 1 unit wide, so use the bounds width as @scale. Cells are 5 / 48 = 0.10 against a particle spacing of 0.12. gridrange LO HI covers a smaller cube. 20000 particles are comfortable on the GPU backend: click backend gpu.",
     "numinlets": 1,
     "numoutlets": 0
    }
   },
   {
    "box": {
     "id": "model",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "patching_rect": [
      20,
      660,
      420,
      22
     ],
     "text": "jit.gl.model fluid_world @name duck_model @automatic 0 @lighting_enable 1"
    }
   },
   {
    "box": {
     "id": "t-duck",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      460,
      660,
      110,
      22
     ],
     "text": "targetname duck",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "t-model",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      660,
      150,
      22
     ],
     "text": "targetname duck_model",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "r-pos",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 3,
     "outlettype": [
      "",
      "",
      ""
     ],
     "patching_rect": [
      20,
      268,
      90,
      22
     ],
     "text": "route 0 1"
    }
   },
   {
    "box": {
     "id": "r-rot",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 3,
     "outlettype": [
      "",
      "",
      ""
     ],
     "patching_rect": [
      130,
      268,
      90,
      22
     ],
     "text": "route 0 1"
    }
   },
   {
    "box": {
     "id": "r-scl",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 3,
     "outlettype": [
      "",
      "",
      ""
     ],
     "patching_rect": [
      240,
      268,
      90,
      22
     ],
     "text": "route 0 1"
    }
   },
   {
    "box": {
     "id": "c-body",
     "maxclass": "comment",
     "patching_rect": [
      20,
      690,
      900,
      34
     ],
     "text": "4. Rigid bodies: the fluid pushes them and they push back. Ratio = body density / fluid density (below 1 floats, above 1 sinks). Sizes are radius / half extents; bodies run on the gpu and cpu backends. If a sphere looks too big or small, tune shape_scale 1 X Y Z.",
     "numinlets": 1,
     "numoutlets": 0
    }
   },
   {
    "box": {
     "id": "b-light",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      20,
      730,
      230,
      22
     ],
     "text": "body sphere 0.3 0. 1.8 0. 0.4 1",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "b-heavy",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      260,
      730,
      230,
      22
     ],
     "text": "body sphere 0.3 0.8 1.8 0. 3. 1",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "b-box",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      500,
      730,
      260,
      22
     ],
     "text": "body box 0.3 0.2 0.15 0. 1.8 0.8 0.6 1",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "b-clear",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      770,
      730,
      90,
      22
     ],
     "text": "clearbodies",
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "mult2",
     "maxclass": "newobj",
     "numinlets": 3,
     "numoutlets": 2,
     "outlettype": [
      "",
      ""
     ],
     "patching_rect": [
      20,
      775,
      520,
      22
     ],
     "text": "jit.gl.multiple fluid_world 3 @targetname body @glparams position rotate scale"
    }
   },
   {
    "box": {
     "id": "bodyshape",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "patching_rect": [
      20,
      810,
      640,
      22
     ],
     "text": "jit.gl.gridshape fluid_world @name body @shape sphere @dim 24 24 @automatic 0 @color 1. 0.5 0.1 1. @lighting_enable 1"
    }
   },
   {
    "box": {
     "id": "xr0",
     "maxclass": "newobj",
     "text": "route jit_matrix",
     "patching_rect": [
      1230,
      20,
      100,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "xp0",
     "maxclass": "newobj",
     "text": "prepend position_matrix",
     "patching_rect": [
      1340,
      20,
      140,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "xr1",
     "maxclass": "newobj",
     "text": "route jit_matrix",
     "patching_rect": [
      1230,
      46,
      100,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "xp1",
     "maxclass": "newobj",
     "text": "prepend position_matrix",
     "patching_rect": [
      1340,
      46,
      140,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "xr2",
     "maxclass": "newobj",
     "text": "route jit_matrix",
     "patching_rect": [
      1230,
      72,
      100,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "xp2",
     "maxclass": "newobj",
     "text": "prepend rotate_matrix",
     "patching_rect": [
      1340,
      72,
      140,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "xr3",
     "maxclass": "newobj",
     "text": "route jit_matrix",
     "patching_rect": [
      1230,
      98,
      100,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "xp3",
     "maxclass": "newobj",
     "text": "prepend rotate_matrix",
     "patching_rect": [
      1340,
      98,
      140,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "xr4",
     "maxclass": "newobj",
     "text": "route jit_matrix",
     "patching_rect": [
      1230,
      124,
      100,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "xp4",
     "maxclass": "newobj",
     "text": "prepend scale_matrix",
     "patching_rect": [
      1340,
      124,
      140,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "xr5",
     "maxclass": "newobj",
     "text": "route jit_matrix",
     "patching_rect": [
      1230,
      150,
      100,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "xp5",
     "maxclass": "newobj",
     "text": "prepend scale_matrix",
     "patching_rect": [
      1340,
      150,
      140,
      22
     ],
     "numinlets": 1,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "quiet0",
     "maxclass": "newobj",
     "text": "route emitted",
     "patching_rect": [
      1790,
      20,
      90,
      22
     ],
     "numinlets": 1,
     "numoutlets": 2,
     "outlettype": [
      "",
      ""
     ]
    }
   }
  ],
  "lines": [
   {
    "patchline": {
     "source": [
      "tog",
      0
     ],
     "destination": [
      "qm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "qm",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lb",
      0
     ],
     "destination": [
      "setup",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "setup",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "m-reset",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "m-gpu",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "m-cpu",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "m-info",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "m-spin",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "fc",
      0
     ],
     "destination": [
      "mesh",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "fc",
      4
     ],
     "destination": [
      "iso",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "roll",
      0
     ],
     "destination": [
      "pak",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "pitch",
      0
     ],
     "destination": [
      "pak",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "pak",
      0
     ],
     "destination": [
      "ptilt",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "ptilt",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "g-down",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "g-zero",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "d-light",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "d-neutral",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "d-heavy",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "grid-on",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "grid-off",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "grid-size",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "t-duck",
      0
     ],
     "destination": [
      "mult",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "t-model",
      0
     ],
     "destination": [
      "mult",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "fc",
      1
     ],
     "destination": [
      "r-pos",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "fc",
      2
     ],
     "destination": [
      "r-rot",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "fc",
      3
     ],
     "destination": [
      "r-scl",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "b-light",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "b-heavy",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "b-box",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "b-clear",
      0
     ],
     "destination": [
      "fc",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "r-pos",
      0
     ],
     "destination": [
      "xr0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xr0",
      0
     ],
     "destination": [
      "xp0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xp0",
      0
     ],
     "destination": [
      "mult",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "r-pos",
      1
     ],
     "destination": [
      "xr1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xr1",
      0
     ],
     "destination": [
      "xp1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xp1",
      0
     ],
     "destination": [
      "mult2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "r-rot",
      0
     ],
     "destination": [
      "xr2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xr2",
      0
     ],
     "destination": [
      "xp2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xp2",
      0
     ],
     "destination": [
      "mult",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "r-rot",
      1
     ],
     "destination": [
      "xr3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xr3",
      0
     ],
     "destination": [
      "xp3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xp3",
      0
     ],
     "destination": [
      "mult2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "r-scl",
      0
     ],
     "destination": [
      "xr4",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xr4",
      0
     ],
     "destination": [
      "xp4",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xp4",
      0
     ],
     "destination": [
      "mult",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "r-scl",
      1
     ],
     "destination": [
      "xr5",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xr5",
      0
     ],
     "destination": [
      "xp5",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xp5",
      0
     ],
     "destination": [
      "mult2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "fc",
      5
     ],
     "destination": [
      "quiet0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "quiet0",
      1
     ],
     "destination": [
      "prt",
      0
     ]
    }
   }
  ]
 }
}
