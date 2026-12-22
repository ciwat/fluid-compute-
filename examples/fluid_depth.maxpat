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
   1140.0,
   760.0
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
      900,
      20
     ],
     "outlettype": [],
     "text": "fluid.compute phase 1+2: offscreen depth capture of particles and instanced objects, with a depth-source selector"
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
     "id": "c-run",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      50,
      52,
      120,
      20
     ],
     "outlettype": [],
     "text": "1. click to run"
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
     "outlettype": [
      ""
     ],
     "text": "qmetro 16"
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
     "outlettype": [
      ""
     ],
     "text": "loadbang"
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
      760,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "backend gpu, dt 0.02, param substeps 3, bounds -2.5 2.5, reset, objects 400, shapes 1, param viscosity 200., param object_scale 0.06, shape_offset 0 0. 0. 0., info"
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
     "outlettype": [
      "",
      "",
      "",
      "",
      "",
      ""
     ],
     "text": "fluid.compute 20000 fluid_positions"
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
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.matrix 3 float32 20000 1 @name fluid_positions @thru 0"
    }
   },
   {
    "box": {
     "id": "prt",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      560,
      240,
      80,
      22
     ],
     "outlettype": [
      ""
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
      560,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      "bang",
      ""
     ],
     "text": "jit.world fcd_world @enable 1 @floating 1 @size 960 540 @erase_color 0.04 0.05 0.07 1."
    }
   },
   {
    "box": {
     "id": "c-nodes",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      215,
      900,
      20
     ],
     "outlettype": [],
     "text": "Two offscreen float targets, 640x360 (1 render each): A = particle depth, B = object depth. Far value (100 m) is the clear colour."
    }
   },
   {
    "box": {
     "id": "nodeP",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 3,
     "patching_rect": [
      20,
      245,
      640,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      "",
      ""
     ],
     "text": "jit.gl.node fcd_world @name fcd_p @capture 1 @type float32 @adapt 0 @dim 640 360 @erase_color 100. 100. 100. 1. @depth_enable 1"
    }
   },
   {
    "box": {
     "id": "nodeO",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 3,
     "patching_rect": [
      20,
      400,
      640,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      "",
      ""
     ],
     "text": "jit.gl.node fcd_world @name fcd_o @capture 1 @type float32 @adapt 0 @dim 640 360 @erase_color 100. 100. 100. 1. @depth_enable 1"
    }
   },
   {
    "box": {
     "id": "shP",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      20,
      275,
      420,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.shader fcd_p @name fcd_sh_p @file fc_depth_points.jxs"
    }
   },
   {
    "box": {
     "id": "shO",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      20,
      430,
      420,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.shader fcd_o @name fcd_sh_o @file fc_depth_mesh.jxs"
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
      305,
      520,
      22
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.gl.mesh fcd_p @draw_mode points @point_mode user_shader @shader fcd_sh_p @depth_enable 1 @blend_enable 0"
    }
   },
   {
    "box": {
     "id": "camP",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      560,
      245,
      330,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.camera fcd_p @position 0. 0. 9. @lookat 0. -1. 0."
    }
   },
   {
    "box": {
     "id": "camO",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      560,
      400,
      330,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.camera fcd_o @position 0. 0. 9. @lookat 0. -1. 0."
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
      460,
      470,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.multiple fcd_o 3 @targetname duck @glparams position rotate scale"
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
      490,
      470,
      22
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.gl.gridshape fcd_o @name duck @shape cone @dim 16 16 @automatic 0 @shader fcd_sh_o"
    }
   },
   {
    "box": {
     "id": "c-cam",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      560,
      270,
      520,
      34
     ],
     "outlettype": [],
     "text": "Both cameras must have the same pose and fov. Send camera changes to both with the message boxes below."
    }
   },
   {
    "box": {
     "id": "cam-a",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      560,
      355,
      220,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "position 0. 0. 9., lookat 0. -1. 0."
    }
   },
   {
    "box": {
     "id": "cam-b",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      790,
      355,
      220,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "position 6. 3. 7., lookat 0. -1. 0."
    }
   },
   {
    "box": {
     "id": "c-comb",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      540,
      900,
      20
     ],
     "outlettype": [],
     "text": "Combine + select: inputs 0 = particle depth, 1 = object depth. Output r = chosen depth, g/b = per-source, a = hit. Then a debug view."
    }
   },
   {
    "box": {
     "id": "comb",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      20,
      570,
      640,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      ""
     ],
     "text": "jit.gl.slab fcd_world @file fc_depth_combine.jxs @inputs 2 @type float32 @adapt 0 @dim 640 360"
    }
   },
   {
    "box": {
     "id": "view",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      20,
      600,
      640,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      ""
     ],
     "text": "jit.gl.slab fcd_world @file fc_depth_view.jxs @inputs 1 @type float32 @adapt 0 @dim 640 360"
    }
   },
   {
    "box": {
     "id": "vp",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      20,
      630,
      420,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.videoplane fcd_world @scale 1.78 1. 1. @position 0. 0. 0."
    }
   },
   {
    "box": {
     "id": "c-sel",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      700,
      570,
      100,
      20
     ],
     "outlettype": [],
     "text": "Depth source:"
    }
   },
   {
    "box": {
     "id": "sel",
     "maxclass": "umenu",
     "numinlets": 1,
     "numoutlets": 3,
     "patching_rect": [
      700,
      595,
      120,
      22
     ],
     "outlettype": [
      "int",
      "",
      ""
     ],
     "items": [
      "particles",
      ",",
      "objects",
      ",",
      "combined"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "selm",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      700,
      625,
      120,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend param mode"
    }
   },
   {
    "box": {
     "id": "two",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      330,
      595,
      30,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "2"
    }
   },
   {
    "box": {
     "id": "nf",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      830,
      595,
      140,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param dnear 2., param dfar 14."
    }
   },
   {
    "box": {
     "id": "ds",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      830,
      625,
      130,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param pointsize 0.1"
    }
   },
   {
    "box": {
     "id": "c-note",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      670,
      900,
      34
     ],
     "outlettype": [],
     "text": "Switch the selector while running: particles only, objects only, nearest of both. Cyan = particle won, orange = object won. If the view is black see README (rectangle vs 2D sampler)."
    }
   },
   {
    "box": {
     "id": "xr0",
     "maxclass": "newobj",
     "text": "route jit_matrix",
     "patching_rect": [
      1150,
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
      1260,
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
      1150,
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
     "text": "prepend rotate_matrix",
     "patching_rect": [
      1260,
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
      1150,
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
     "text": "prepend scale_matrix",
     "patching_rect": [
      1260,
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
     "id": "quiet0",
     "maxclass": "newobj",
     "text": "route emitted",
     "patching_rect": [
      1710,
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
      "lb",
      0
     ],
     "destination": [
      "two",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "two",
      0
     ],
     "destination": [
      "sel",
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
      "nodeP",
      0
     ],
     "destination": [
      "comb",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "nodeO",
      0
     ],
     "destination": [
      "comb",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "comb",
      0
     ],
     "destination": [
      "view",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "view",
      0
     ],
     "destination": [
      "vp",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sel",
      0
     ],
     "destination": [
      "selm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "selm",
      0
     ],
     "destination": [
      "comb",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "nf",
      0
     ],
     "destination": [
      "view",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "ds",
      0
     ],
     "destination": [
      "shP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cam-a",
      0
     ],
     "destination": [
      "camP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cam-a",
      0
     ],
     "destination": [
      "camO",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cam-b",
      0
     ],
     "destination": [
      "camP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cam-b",
      0
     ],
     "destination": [
      "camO",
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
      "fc",
      2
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
      "mult",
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
