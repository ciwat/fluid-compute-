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
   60.0,
   60.0,
   1480.0,
   830.0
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
      10,
      1000,
      20
     ],
     "outlettype": [],
     "text": "fluid.compute phases 3+4: screen-space fluid (smoothed depth, normals, Fresnel, absorption) with thickness, objects composited by depth"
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
      40,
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
      42,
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
      70,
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
      330,
      40,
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
      330,
      70,
      760,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "backend gpu, dt 0.02, param substeps 3, bounds -2.5 2.5, reset, objects 300, shapes 1, param viscosity 200., param object_scale 0.06, shape_offset 0 0. 0. 0., info"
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
      105,
      420,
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
     "text": "fluid.compute 20000 fluid_positions_ssf"
    }
   },
   {
    "box": {
     "id": "mat",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      460,
      105,
      330,
      22
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.matrix 3 float32 20000 1 @name fluid_positions_ssf @thru 0"
    }
   },
   {
    "box": {
     "id": "prt",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      800,
      105,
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
      900,
      105,
      560,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      "bang",
      ""
     ],
     "text": "jit.world fcs_world @enable 1 @floating 1 @size 960 540 @erase_color 0.04 0.05 0.07 1."
    }
   },
   {
    "box": {
     "id": "c-n",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      145,
      700,
      20
     ],
     "outlettype": [],
     "text": "Offscreen float targets: P = particle depth, O = object depth, T = thickness (half size)."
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
      170,
      560,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      "",
      ""
     ],
     "text": "jit.gl.node fcs_world @name fcs_p @capture 1 @type float32 @adapt 0 @dim 640 360 @erase_color 100. 100. 100. 1. @depth_enable 1"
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
      330,
      560,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      "",
      ""
     ],
     "text": "jit.gl.node fcs_world @name fcs_o @capture 1 @type float32 @adapt 0 @dim 640 360 @erase_color 100. 100. 100. 1. @depth_enable 1"
    }
   },
   {
    "box": {
     "id": "nodeT",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 3,
     "patching_rect": [
      20,
      460,
      560,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      "",
      ""
     ],
     "text": "jit.gl.node fcs_world @name fcs_t @capture 1 @type float32 @adapt 0 @dim 320 180 @erase_color 0. 0. 0. 0. @depth_enable 0"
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
      198,
      380,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.shader fcs_p @name fcs_sh_p @file fc_depth_points.jxs"
    }
   },
   {
    "box": {
     "id": "meshP",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      20,
      226,
      560,
      22
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.gl.mesh fcs_p @draw_mode points @point_mode user_shader @shader fcs_sh_p @depth_enable 1 @blend_enable 0"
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
      358,
      380,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.shader fcs_o @name fcs_sh_o @file fc_depth_mesh.jxs"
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
      386,
      470,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.multiple fcs_o 3 @targetname duck @glparams position rotate scale"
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
      414,
      560,
      22
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.gl.gridshape fcs_o @name duck @shape cone @dim 16 16 @automatic 0 @shader fcs_sh_o"
    }
   },
   {
    "box": {
     "id": "shT",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      20,
      488,
      380,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.shader fcs_t @name fcs_sh_t @file fc_thick_points.jxs"
    }
   },
   {
    "box": {
     "id": "meshT",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      20,
      516,
      600,
      22
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.gl.mesh fcs_t @draw_mode points @point_mode user_shader @shader fcs_sh_t @depth_enable 0 @blend_enable 1 @blend_mode 1 1"
    }
   },
   {
    "box": {
     "id": "camP",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      600,
      170,
      330,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.camera fcs_p @position 0. 0. 9. @lookat 0. -1. 0."
    }
   },
   {
    "box": {
     "id": "camO",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      600,
      330,
      330,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.camera fcs_o @position 0. 0. 9. @lookat 0. -1. 0."
    }
   },
   {
    "box": {
     "id": "camT",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      600,
      460,
      330,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.camera fcs_t @position 0. 0. 9. @lookat 0. -1. 0."
    }
   },
   {
    "box": {
     "id": "c-cam",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      940,
      170,
      420,
      34
     ],
     "outlettype": [],
     "text": "All three cameras share one pose and the default 45 degree lens (the shaders assume it)."
    }
   },
   {
    "box": {
     "id": "cam-a",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      940,
      215,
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
      1170,
      215,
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
     "id": "c-s",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      560,
      900,
      20
     ],
     "outlettype": [],
     "text": "Particle depth: bilateral blur H then V. Thickness: plain Gaussian (dsigma 1000) H then V. Then combine with object depth and shade."
    }
   },
   {
    "box": {
     "id": "bhP",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      20,
      590,
      560,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      ""
     ],
     "text": "jit.gl.slab fcs_world @file fc_ssf_blur_h.jxs @inputs 1 @type float32 @adapt 0 @dim 640 360"
    }
   },
   {
    "box": {
     "id": "bvP",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      20,
      620,
      560,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      ""
     ],
     "text": "jit.gl.slab fcs_world @file fc_ssf_blur_v.jxs @inputs 1 @type float32 @adapt 0 @dim 640 360"
    }
   },
   {
    "box": {
     "id": "bhT",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      620,
      590,
      560,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      ""
     ],
     "text": "jit.gl.slab fcs_world @file fc_ssf_blur_h.jxs @inputs 1 @type float32 @adapt 0 @dim 320 180"
    }
   },
   {
    "box": {
     "id": "bvT",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      620,
      620,
      560,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      ""
     ],
     "text": "jit.gl.slab fcs_world @file fc_ssf_blur_v.jxs @inputs 1 @type float32 @adapt 0 @dim 320 180"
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
      655,
      560,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      ""
     ],
     "text": "jit.gl.slab fcs_world @file fc_depth_combine.jxs @inputs 2 @type float32 @adapt 0 @dim 640 360"
    }
   },
   {
    "box": {
     "id": "shade",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      20,
      690,
      560,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      ""
     ],
     "text": "jit.gl.slab fcs_world @file fc_ssf_shade.jxs @inputs 2 @type float32 @adapt 0 @dim 640 360"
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
      725,
      420,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.videoplane fcs_world @transform_reset 2 @depth_enable 0 @blend_enable 1 @layer 10"
    }
   },
   {
    "box": {
     "id": "c-ctl",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      620,
      655,
      300,
      20
     ],
     "outlettype": [],
     "text": "2. Controls (all optional)"
    }
   },
   {
    "box": {
     "id": "viewm",
     "maxclass": "umenu",
     "numinlets": 1,
     "numoutlets": 3,
     "patching_rect": [
      620,
      680,
      120,
      22
     ],
     "outlettype": [
      "int",
      "",
      ""
     ],
     "items": [
      "shaded",
      ",",
      "depth",
      ",",
      "normals",
      ",",
      "thickness"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "viewp",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      620,
      710,
      120,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend param view"
    }
   },
   {
    "box": {
     "id": "srcm",
     "maxclass": "umenu",
     "numinlets": 1,
     "numoutlets": 3,
     "patching_rect": [
      760,
      680,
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
     "id": "srcp",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      760,
      710,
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
      900,
      680,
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
     "id": "sig",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      940,
      680,
      220,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param dsigma 1000., param dstep 3."
    }
   },
   {
    "box": {
     "id": "psz",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      620,
      745,
      140,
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
     "id": "tsz",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      770,
      745,
      140,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param pointsize 0.14"
    }
   },
   {
    "box": {
     "id": "abs",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      920,
      745,
      200,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param absorb 1.2, param thickmax 2."
    }
   },
   {
    "box": {
     "id": "flip",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1130,
      745,
      100,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param flipy 1"
    }
   },
   {
    "box": {
     "id": "flip0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1240,
      745,
      100,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param flipy 0"
    }
   },
   {
    "box": {
     "id": "bl1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      620,
      780,
      100,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param dstep 1."
    }
   },
   {
    "box": {
     "id": "bl3",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      730,
      780,
      100,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param dstep 3."
    }
   },
   {
    "box": {
     "id": "ds2",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      840,
      780,
      120,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param dsigma 0.3"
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
      760,
      580,
      34
     ],
     "outlettype": [],
     "text": "Doc: README 'Screen-space fluid'. Not run in Max; see the checklist there if the surface is black, flat or inverted."
    }
   },
   {
    "box": {
     "id": "xr0",
     "maxclass": "newobj",
     "text": "route jit_matrix",
     "patching_rect": [
      1490,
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
      1600,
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
      1490,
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
      1600,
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
      1490,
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
      1600,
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
      2050,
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
      "meshP",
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
      "meshT",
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
      "bhP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "bhP",
      0
     ],
     "destination": [
      "bvP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "bvP",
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
      "nodeT",
      0
     ],
     "destination": [
      "bhT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "bhT",
      0
     ],
     "destination": [
      "bvT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "bvT",
      0
     ],
     "destination": [
      "shade",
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
      "shade",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "shade",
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
      "viewm",
      0
     ],
     "destination": [
      "viewp",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "viewp",
      0
     ],
     "destination": [
      "shade",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "srcm",
      0
     ],
     "destination": [
      "srcp",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "srcp",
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
      "two",
      0
     ],
     "destination": [
      "srcm",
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
      "sig",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sig",
      0
     ],
     "destination": [
      "bhT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sig",
      0
     ],
     "destination": [
      "bvT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "psz",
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
      "tsz",
      0
     ],
     "destination": [
      "shT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "abs",
      0
     ],
     "destination": [
      "shade",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "flip",
      0
     ],
     "destination": [
      "shade",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "flip0",
      0
     ],
     "destination": [
      "shade",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "bl1",
      0
     ],
     "destination": [
      "bhP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "bl1",
      0
     ],
     "destination": [
      "bvP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "bl3",
      0
     ],
     "destination": [
      "bhP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "bl3",
      0
     ],
     "destination": [
      "bvP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "ds2",
      0
     ],
     "destination": [
      "bhP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "ds2",
      0
     ],
     "destination": [
      "bvP",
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
      "cam-a",
      0
     ],
     "destination": [
      "camT",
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
      "cam-b",
      0
     ],
     "destination": [
      "camT",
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
