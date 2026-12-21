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
   1000.0,
   520.0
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
      420,
      22
     ],
     "text": "objects 1000, shapes 1, param object_scale 0.06, shape_offset 0 0. 0. 0., info",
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
     "numoutlets": 5,
     "patching_rect": [
      20,
      160,
      520,
      22
     ],
     "text": "fluid.compute 10000 fluid_positions",
     "outlettype": [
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
     "text": "outlets: all particles | instance position | instance rotate | instance scale | status"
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
     "text": "jit.matrix 3 float32 10000 1 @name fluid_positions @thru 0",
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
     "text": "jit.gl.multiple fluid_world @targetname duck @glparams position rotate scale",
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
      46
     ],
     "text": "For ducks: replace the gridshape with [jit.gl.model fluid_world @name duck @file duck.obj @automatic 0] and tune param object_scale and shape_offset 0 x y z so the mesh's pivot sits at the particle. The cone tip shows the spin."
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
     "text": "jit.gl.camera fluid_world @position 0. 0. 15. @lookat 0. -1. 0.",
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
      425,
      820,
      46
     ],
     "text": "Several shapes: send 'shapes N'. The three instance outlets then prefix each matrix with its shape index, so put [route 0 1 2 ...] after each and feed one jit.gl.multiple (with its own @targetname) per shape."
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
      1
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
      "mult",
      1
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
      "mult",
      2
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
      "prt",
      0
     ]
    }
   }
  ]
 }
}