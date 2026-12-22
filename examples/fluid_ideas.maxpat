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
   40.0,
   40.0,
   1500.0,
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
      10,
      1000,
      20
     ],
     "outlettype": [],
     "text": "fluid.compute ideas: objects you only see through what they do to the fluid"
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
     "text": "backend gpu, dt 0.02, param substeps 3, bounds -2.5 2.5, reset, objects 40, shapes 3, param object_shapes 1, param object_density 0.5, param viscosity 200., param object_scale 0.18, shape_offset 0 0. 0. 0., grid 1, gridsize 48 48 48, info"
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
     "text": "jit.gl.multiple fcs_o @targetname duck_depth @glparams position rotate scale @shader fcs_sh_o"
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
     "text": "jit.gl.model fcs_o @name duck_depth @automatic 0 @material_mode 0 @shader fcs_sh_o"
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
     "text": "jit.gl.camera fcs_p @position 0. 0. 9. @lookat 0. -1. 0. @tripod 1 @locklook 1"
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
     "text": "jit.gl.camera fcs_o @position 0. 0. 9. @lookat 0. -1. 0. @tripod 1 @locklook 1"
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
     "text": "jit.gl.camera fcs_t @position 0. 0. 9. @lookat 0. -1. 0. @tripod 1 @locklook 1"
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
     "id": "camW",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      1170,
      245,
      300,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.camera fcs_world @position 0. 0. 9. @lookat 0. -1. 0. @tripod 1 @locklook 1"
    }
   },
   {
    "box": {
     "id": "c-inst",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      805,
      1100,
      20
     ],
     "outlettype": [],
     "text": "Instances by shape group: 0 = floating objects (ducks), 1 = sphere bodies, 2 = box bodies. Each group is drawn twice: visibly in the world and into the object depth target."
    }
   },
   {
    "box": {
     "id": "rpos",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 4,
     "patching_rect": [
      20,
      830,
      90,
      22
     ],
     "outlettype": [
      "",
      "",
      "",
      ""
     ],
     "text": "route 0 1 2"
    }
   },
   {
    "box": {
     "id": "rrot",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 4,
     "patching_rect": [
      130,
      830,
      90,
      22
     ],
     "outlettype": [
      "",
      "",
      "",
      ""
     ],
     "text": "route 0 1 2"
    }
   },
   {
    "box": {
     "id": "rscl",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 4,
     "patching_rect": [
      240,
      830,
      90,
      22
     ],
     "outlettype": [
      "",
      "",
      "",
      ""
     ],
     "text": "route 0 1 2"
    }
   },
   {
    "box": {
     "id": "duckM",
     "maxclass": "newobj",
     "numinlets": 3,
     "numoutlets": 2,
     "patching_rect": [
      20,
      860,
      430,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.multiple fcs_world @targetname duck_vis @glparams position rotate scale"
    }
   },
   {
    "box": {
     "id": "duckV",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      460,
      860,
      470,
      22
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.gl.model fcs_world @name duck_vis @automatic 0 @lighting_enable 1 @color 1. 0.85 0.15 1."
    }
   },
   {
    "box": {
     "id": "duckR",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      940,
      860,
      90,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "read duck.dae"
    }
   },
   {
    "box": {
     "id": "coneV",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      1130,
      860,
      340,
      22
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.gl.gridshape fcs_world @name cone_vis @shape cone @dim 16 16 @automatic 0 @lighting_enable 1 @color 1. 0.85 0.15 1."
    }
   },
   {
    "box": {
     "id": "depthR",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1035,
      860,
      90,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "read duck.dae"
    }
   },
   {
    "box": {
     "id": "t-duck",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      20,
      886,
      130,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "targetname duck_vis"
    }
   },
   {
    "box": {
     "id": "t-cone",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      160,
      886,
      130,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "targetname cone_vis"
    }
   },
   {
    "box": {
     "id": "c-duck",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      300,
      886,
      1170,
      34
     ],
     "outlettype": [],
     "text": "duck.dae must be in the Max search path (or next to this patch). jit.gl.model scales it to -1..1 (@normalize 1); size it with param object_scale. If ducks do not show, click [targetname cone_vis] to test the instancing with cones."
    }
   },
   {
    "box": {
     "id": "bsM",
     "maxclass": "newobj",
     "numinlets": 3,
     "numoutlets": 2,
     "patching_rect": [
      20,
      930,
      560,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.multiple fcs_world @targetname bsphere_vis @glparams position rotate scale @poly_mode 1 1 @lighting_enable 0 @depth_enable 0 @layer 20"
    }
   },
   {
    "box": {
     "id": "bsV",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      590,
      930,
      620,
      22
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.gl.gridshape fcs_world @name bsphere_vis @shape sphere @dim 20 14 @automatic 0 @poly_mode 1 1 @lighting_enable 0 @depth_enable 0 @layer 20 @color 1. 0.45 0.1 1."
    }
   },
   {
    "box": {
     "id": "bbM",
     "maxclass": "newobj",
     "numinlets": 3,
     "numoutlets": 2,
     "patching_rect": [
      20,
      958,
      560,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.multiple fcs_world @targetname bbox_vis @glparams position rotate scale @poly_mode 1 1 @lighting_enable 0 @depth_enable 0 @layer 20"
    }
   },
   {
    "box": {
     "id": "bbV",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      590,
      958,
      620,
      22
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.gl.gridshape fcs_world @name bbox_vis @shape cube @dim 4 4 @automatic 0 @poly_mode 1 1 @lighting_enable 0 @depth_enable 0 @layer 20 @color 0.3 1. 0.4 1."
    }
   },
   {
    "box": {
     "id": "bsD",
     "maxclass": "newobj",
     "numinlets": 3,
     "numoutlets": 2,
     "patching_rect": [
      20,
      986,
      560,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.multiple fcs_o @targetname bsphere_d @glparams position rotate scale @shader fcs_sh_o"
    }
   },
   {
    "box": {
     "id": "bsDs",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      590,
      986,
      620,
      22
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.gl.gridshape fcs_o @name bsphere_d @shape sphere @dim 20 14 @automatic 0 @shader fcs_sh_o"
    }
   },
   {
    "box": {
     "id": "bbD",
     "maxclass": "newobj",
     "numinlets": 3,
     "numoutlets": 2,
     "patching_rect": [
      20,
      1014,
      560,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.multiple fcs_o @targetname bbox_d @glparams position rotate scale @shader fcs_sh_o"
    }
   },
   {
    "box": {
     "id": "bbDs",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      590,
      1014,
      620,
      22
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.gl.gridshape fcs_o @name bbox_d @shape cube @dim 4 4 @automatic 0 @shader fcs_sh_o"
    }
   },
   {
    "box": {
     "id": "wfx",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      20,
      1046,
      100,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "depth_enable 1"
    }
   },
   {
    "box": {
     "id": "wfx0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      130,
      1046,
      100,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "depth_enable 0"
    }
   },
   {
    "box": {
     "id": "c-wf",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      240,
      1046,
      700,
      20
     ],
     "outlettype": [],
     "text": "Wireframes ignore depth by default (always visible); depth_enable 1 hides the parts behind the isosurface."
    }
   },
   {
    "box": {
     "id": "c-mlook",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      1082,
      900,
      20
     ],
     "outlettype": [],
     "text": "Model look (off until [new model look] is clicked; reopen the patch to turn it off). texture: 0 flat tint, 1 the model's image (load it with [texture image]). shape: 0 droplet, 1 the model. [load model] swaps in your own file."
    }
   },
   {
    "box": {
     "id": "shLook",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      20,
      1107,
      400,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.shader fcs_world @name fcs_sh_look @file fc_model_look.jxs"
    }
   },
   {
    "box": {
     "id": "shMD",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      430,
      1107,
      370,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.shader fcs_o @name fcs_sh_md @file fc_model_depth.jxs"
    }
   },
   {
    "box": {
     "id": "mtex",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      810,
      1107,
      330,
      22
     ],
     "outlettype": [
      "jit_gl_texture",
      ""
     ],
     "text": "jit.gl.texture fcs_world @name fcs_model_tex @rectangle 0"
    }
   },
   {
    "box": {
     "id": "c-tm",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      1137,
      55,
      20
     ],
     "outlettype": [],
     "text": "texture"
    }
   },
   {
    "box": {
     "id": "tm",
     "maxclass": "flonum",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      80,
      1137,
      50,
      22
     ],
     "outlettype": [
      "",
      "bang"
     ],
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "tmP",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      135,
      1137,
      130,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend param texmix"
    }
   },
   {
    "box": {
     "id": "c-sm",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      275,
      1137,
      45,
      20
     ],
     "outlettype": [],
     "text": "shape"
    }
   },
   {
    "box": {
     "id": "sm",
     "maxclass": "flonum",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      325,
      1137,
      50,
      22
     ],
     "outlettype": [
      "",
      "bang"
     ],
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "smP",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      380,
      1137,
      150,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend param shapemix"
    }
   },
   {
    "box": {
     "id": "sm1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      535,
      1137,
      30,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1."
    }
   },
   {
    "box": {
     "id": "imgB",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      1137,
      40,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "bang"
    }
   },
   {
    "box": {
     "id": "c-img",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      625,
      1137,
      90,
      20
     ],
     "outlettype": [],
     "text": "texture image"
    }
   },
   {
    "box": {
     "id": "imgD",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      720,
      1137,
      75,
      22
     ],
     "outlettype": [
      "",
      "bang"
     ],
     "text": "opendialog"
    }
   },
   {
    "box": {
     "id": "imgR",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      800,
      1137,
      85,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend read"
    }
   },
   {
    "box": {
     "id": "imgA",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      895,
      1137,
      140,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "texture fcs_model_tex"
    }
   },
   {
    "box": {
     "id": "mdlB",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1050,
      1137,
      40,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "bang"
    }
   },
   {
    "box": {
     "id": "c-mdl",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1095,
      1137,
      75,
      20
     ],
     "outlettype": [],
     "text": "load model"
    }
   },
   {
    "box": {
     "id": "mdlD",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      1175,
      1137,
      75,
      22
     ],
     "outlettype": [
      "",
      "bang"
     ],
     "text": "opendialog"
    }
   },
   {
    "box": {
     "id": "mdlR",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      1255,
      1137,
      85,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend read"
    }
   },
   {
    "box": {
     "id": "imgT",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      1350,
      1137,
      45,
      22
     ],
     "outlettype": [
      "bang",
      ""
     ],
     "text": "t b s"
    }
   },
   {
    "box": {
     "id": "lookOn",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1420,
      1107,
      40,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "bang"
    }
   },
   {
    "box": {
     "id": "c-on",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1465,
      1107,
      100,
      20
     ],
     "outlettype": [],
     "text": "new model look"
    }
   },
   {
    "box": {
     "id": "lookT",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      1420,
      1137,
      45,
      22
     ],
     "outlettype": [
      "bang",
      "bang"
     ],
     "text": "t b b"
    }
   },
   {
    "box": {
     "id": "lookV",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1475,
      1137,
      130,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "shader fcs_sh_look"
    }
   },
   {
    "box": {
     "id": "lookD",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1615,
      1137,
      130,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "shader fcs_sh_md"
    }
   },
   {
    "box": {
     "id": "c-chk",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      1173,
      900,
      20
     ],
     "outlettype": [],
     "text": "Check the models: [models only] hides the fluid and enlarges them. The buttons to the right set how many particles are drawn as the model; the rest are fluid."
    }
   },
   {
    "box": {
     "id": "only",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      20,
      1198,
      90,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "models only"
    }
   },
   {
    "box": {
     "id": "back",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      120,
      1198,
      80,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "fluid back"
    }
   },
   {
    "box": {
     "id": "onlyT",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 3,
     "patching_rect": [
      20,
      1228,
      60,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang"
     ],
     "text": "t b b b"
    }
   },
   {
    "box": {
     "id": "backT",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 3,
     "patching_rect": [
      120,
      1228,
      60,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang"
     ],
     "text": "t b b b"
    }
   },
   {
    "box": {
     "id": "big",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      210,
      1228,
      150,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param object_scale 0.5"
    }
   },
   {
    "box": {
     "id": "small",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      370,
      1228,
      160,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param object_scale 0.18"
    }
   },
   {
    "box": {
     "id": "off0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      540,
      1228,
      24,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "0"
    }
   },
   {
    "box": {
     "id": "on1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      570,
      1228,
      24,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "cnt0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      240,
      1198,
      240,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "objects 40, param object_scale 0.18"
    }
   },
   {
    "box": {
     "id": "cnt1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      490,
      1198,
      240,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "objects 400, param object_scale 0.12"
    }
   },
   {
    "box": {
     "id": "cnt2",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      740,
      1198,
      240,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "objects 2000, param object_scale 0.08"
    }
   },
   {
    "box": {
     "id": "c-iso",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      1268,
      1100,
      20
     ],
     "outlettype": [],
     "text": "Surface: the isosurface mesh (density grid, outlet 4) with the screen-space fluid blended over it. Toggle either; fluidalpha sets how much the SSF layer covers the mesh."
    }
   },
   {
    "box": {
     "id": "iso",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      20,
      1293,
      640,
      22
     ],
     "outlettype": [
      "",
      ""
     ],
     "text": "jit.gl.isosurf fcs_world @dim 48 48 48 @isolevel 0.5 @scale 5. 5. 5. @color 0.2 0.45 0.85 1. @lighting_enable 1"
    }
   },
   {
    "box": {
     "id": "isoT",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      20,
      1321,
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
     "id": "isoP",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      50,
      1321,
      100,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend enable"
    }
   },
   {
    "box": {
     "id": "c-isoT",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      155,
      1321,
      80,
      20
     ],
     "outlettype": [],
     "text": "isosurface"
    }
   },
   {
    "box": {
     "id": "vpT",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      240,
      1321,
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
     "id": "vpP",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      270,
      1321,
      100,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend enable"
    }
   },
   {
    "box": {
     "id": "c-vpT",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      375,
      1321,
      70,
      20
     ],
     "outlettype": [],
     "text": "SSF layer"
    }
   },
   {
    "box": {
     "id": "fa",
     "maxclass": "flonum",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      460,
      1321,
      50,
      22
     ],
     "outlettype": [
      "",
      "bang"
     ],
     "minimum": 0.0,
     "maximum": 1.0
    }
   },
   {
    "box": {
     "id": "faP",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      515,
      1321,
      160,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend param fluidalpha"
    }
   },
   {
    "box": {
     "id": "ovl1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      690,
      1321,
      110,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param alphaout 1"
    }
   },
   {
    "box": {
     "id": "ovl0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      810,
      1321,
      110,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param alphaout 0"
    }
   },
   {
    "box": {
     "id": "c-ovl",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      930,
      1321,
      260,
      20
     ],
     "outlettype": [],
     "text": "alphaout 0 = opaque SSF (as fluid_ssf)"
    }
   },
   {
    "box": {
     "id": "one",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1200,
      1321,
      24,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "fa0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1230,
      1321,
      40,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "0.75"
    }
   },
   {
    "box": {
     "id": "c-dir",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      1375,
      900,
      20
     ],
     "outlettype": [],
     "text": "Director (fc_director.js, next to this patch): camera, stirring rod and rocking. It runs before every simulation step."
    }
   },
   {
    "box": {
     "id": "tbb",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      20,
      1400,
      50,
      22
     ],
     "outlettype": [
      "bang",
      "bang"
     ],
     "text": "t b b"
    }
   },
   {
    "box": {
     "id": "dir",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 5,
     "patching_rect": [
      90,
      1400,
      130,
      22
     ],
     "outlettype": [
      "",
      "",
      "",
      "",
      ""
     ],
     "text": "js fc_director.js"
    }
   },
   {
    "box": {
     "id": "rod",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      240,
      1400,
      620,
      22
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.gl.gridshape fcs_world @shape cylinder @dim 24 4 @automatic 0 @rotatexyz 0. 0. 90. @scale 2.5 0.3 0.3 @enable 0 @lighting_enable 1 @color 0.8 0.8 0.85 1."
    }
   },
   {
    "box": {
     "id": "rodD",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      880,
      1400,
      560,
      22
     ],
     "outlettype": [
      "jit_matrix",
      ""
     ],
     "text": "jit.gl.gridshape fcs_o @shape cylinder @dim 24 4 @automatic 0 @rotatexyz 0. 0. 90. @scale 2.5 0.3 0.3 @enable 0 @shader fcs_sh_o"
    }
   },
   {
    "box": {
     "id": "c-cam2",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      1436,
      60,
      20
     ],
     "outlettype": [],
     "text": "Camera"
    }
   },
   {
    "box": {
     "id": "cm0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      90,
      1436,
      80,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "cam static"
    }
   },
   {
    "box": {
     "id": "cm1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      180,
      1436,
      120,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "cam orbit 15 9 1"
    }
   },
   {
    "box": {
     "id": "cm2",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      310,
      1436,
      120,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "cam orbit 40 8 4"
    }
   },
   {
    "box": {
     "id": "cm3",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      440,
      1436,
      80,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "cam path 4"
    }
   },
   {
    "box": {
     "id": "cm4",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      530,
      1436,
      90,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "cam path 1.5"
    }
   },
   {
    "box": {
     "id": "cm5",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      630,
      1436,
      100,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "aim 0. -1. 0."
    }
   },
   {
    "box": {
     "id": "cm6",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      740,
      1436,
      100,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "aim 0. -2. 0."
    }
   },
   {
    "box": {
     "id": "rodup",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      870,
      1436,
      130,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "rotatexyz 0. 0. 0."
    }
   },
   {
    "box": {
     "id": "c-rodup",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1010,
      1436,
      180,
      20
     ],
     "outlettype": [],
     "text": "click if the rod lies flat"
    }
   },
   {
    "box": {
     "id": "c-look",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      1472,
      60,
      20
     ],
     "outlettype": [],
     "text": "Looks"
    }
   },
   {
    "box": {
     "id": "lr",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      90,
      1472,
      70,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "r fcs_look"
    }
   },
   {
    "box": {
     "id": "lsel",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 5,
     "patching_rect": [
      170,
      1472,
      220,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang",
      "bang",
      ""
     ],
     "text": "route water paint oobleck lava"
    }
   },
   {
    "box": {
     "id": "lb0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      20,
      1502,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "water"
    }
   },
   {
    "box": {
     "id": "ls0",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      90,
      1502,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "lk0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      170,
      1502,
      720,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param watercol 0.04 0.22 0.36, param absorbcol 0.55 0.15 0.06, param skyzen 0.35 0.55 0.85, param skyhor 0.75 0.85 0.95, param shininess 60."
    }
   },
   {
    "box": {
     "id": "li0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      900,
      1502,
      200,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "color 0.2 0.45 0.85 1."
    }
   },
   {
    "box": {
     "id": "lw0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1110,
      1502,
      220,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "erase_color 0.04 0.05 0.07 1."
    }
   },
   {
    "box": {
     "id": "lb1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      20,
      1530,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "paint"
    }
   },
   {
    "box": {
     "id": "ls1",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      90,
      1530,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "lk1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      170,
      1530,
      720,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param watercol 0.75 0.08 0.3, param absorbcol 0.05 0.9 0.5, param skyzen 0.9 0.6 0.65, param skyhor 1. 0.85 0.85, param shininess 120."
    }
   },
   {
    "box": {
     "id": "li1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      900,
      1530,
      200,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "color 0.8 0.12 0.35 1."
    }
   },
   {
    "box": {
     "id": "lw1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1110,
      1530,
      220,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "erase_color 0.93 0.91 0.86 1."
    }
   },
   {
    "box": {
     "id": "lb2",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      20,
      1558,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "oobleck"
    }
   },
   {
    "box": {
     "id": "ls2",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      90,
      1558,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "lk2",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      170,
      1558,
      720,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param watercol 0.55 0.6 0.42, param absorbcol 0.3 0.25 0.45, param skyzen 0.6 0.65 0.55, param skyhor 0.92 0.92 0.85, param shininess 20."
    }
   },
   {
    "box": {
     "id": "li2",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      900,
      1558,
      200,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "color 0.72 0.74 0.55 1."
    }
   },
   {
    "box": {
     "id": "lw2",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1110,
      1558,
      220,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "erase_color 0.08 0.08 0.09 1."
    }
   },
   {
    "box": {
     "id": "lb3",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      20,
      1586,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "lava"
    }
   },
   {
    "box": {
     "id": "ls3",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      90,
      1586,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "lk3",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      170,
      1586,
      720,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param watercol 1. 0.28 0.02, param absorbcol 0.05 0.6 1.2, param skyzen 0.35 0.05 0.02, param skyhor 1. 0.55 0.1, param shininess 25."
    }
   },
   {
    "box": {
     "id": "li3",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      900,
      1586,
      200,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "color 0.9 0.22 0.02 1."
    }
   },
   {
    "box": {
     "id": "lw3",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1110,
      1586,
      220,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "erase_color 0.02 0.01 0.01 1."
    }
   },
   {
    "box": {
     "id": "looks",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1080,
      1609,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "h-c",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      1661,
      620,
      20
     ],
     "outlettype": [],
     "text": "Your hand: drag in the pad to move a hidden sphere, the slider raises and lowers it. hand off removes it."
    }
   },
   {
    "box": {
     "id": "pad",
     "maxclass": "pictslider",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      20,
      1686,
      120,
      120
     ],
     "outlettype": [
      "int",
      "int"
     ]
    }
   },
   {
    "box": {
     "id": "lift",
     "maxclass": "slider",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      150,
      1686,
      20,
      120
     ],
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "h-pack",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      180,
      1686,
      70,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "pack 0 0"
    }
   },
   {
    "box": {
     "id": "h-hand",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      180,
      1716,
      90,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend hand"
    }
   },
   {
    "box": {
     "id": "h-lift",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      180,
      1746,
      90,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "prepend lift"
    }
   },
   {
    "box": {
     "id": "h-off",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      180,
      1776,
      70,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "hand off"
    }
   },
   {
    "box": {
     "id": "sc-h",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      1826,
      900,
      20
     ],
     "outlettype": [],
     "text": "Scenes: click a button. Each one resets the fluid, sets the camera and tools, and picks a look. [stop] cancels pending timers."
    }
   },
   {
    "box": {
     "id": "stopm",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      940,
      1826,
      40,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "stop"
    }
   },
   {
    "box": {
     "id": "stops",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      990,
      1826,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_stop"
    }
   },
   {
    "box": {
     "id": "stopr",
     "maxclass": "newobj",
     "numinlets": 0,
     "numoutlets": 1,
     "patching_rect": [
      1070,
      1826,
      70,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "r fcs_stop"
    }
   },
   {
    "box": {
     "id": "sc0-l",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      1856,
      250,
      22
     ],
     "outlettype": [],
     "text": "1. poltergeist (hidden rod, wake only)"
    }
   },
   {
    "box": {
     "id": "sc0-b",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      275,
      1856,
      24,
      24
     ],
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "sc0-t",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 4,
     "patching_rect": [
      310,
      1856,
      100,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang",
      "bang"
     ],
     "text": "t b b b b "
    }
   },
   {
    "box": {
     "id": "sc0-s",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      1856,
      380,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "stir off, rock off, dance off, hand off, breathe off, level 0.5, cam static, aim 0. -1. 0., stir 0.35 1.3 1.2 1, cam orbit 8 8 4, level 0.9"
    }
   },
   {
    "box": {
     "id": "sc0-k",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      810,
      1856,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "water"
    }
   },
   {
    "box": {
     "id": "sc0-ks",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      880,
      1856,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "sc0-m",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      1882,
      900,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "backend gpu, clearbodies, pour off, ghost off, well off, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.02, param substeps 3, param wall_boundary 1, param flow_index 1., param visc_min 0.1, param visc_max 10., param shear_ref 5., grid 1, param viscosity 200., reset"
    }
   },
   {
    "box": {
     "id": "sc1-l",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      1918,
      250,
      22
     ],
     "outlettype": [],
     "text": "2. breathing skin"
    }
   },
   {
    "box": {
     "id": "sc1-b",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      275,
      1918,
      24,
      24
     ],
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "sc1-t",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 4,
     "patching_rect": [
      310,
      1918,
      100,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang",
      "bang"
     ],
     "text": "t b b b b "
    }
   },
   {
    "box": {
     "id": "sc1-s",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      1918,
      380,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "stir off, rock off, dance off, hand off, breathe off, level 0.5, cam static, aim 0. -1. 0., breathe 0.3 1. 6, cam orbit 6 9 2"
    }
   },
   {
    "box": {
     "id": "sc1-k",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      810,
      1918,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "water"
    }
   },
   {
    "box": {
     "id": "sc1-ks",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      880,
      1918,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "sc1-m",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      1944,
      900,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "backend gpu, clearbodies, pour off, ghost off, well off, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.02, param substeps 3, param wall_boundary 1, param flow_index 1., param visc_min 0.1, param visc_max 10., param shear_ref 5., grid 1, param viscosity 20., reset"
    }
   },
   {
    "box": {
     "id": "sc2-l",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      1980,
      250,
      22
     ],
     "outlettype": [],
     "text": "3. weightless paint"
    }
   },
   {
    "box": {
     "id": "sc2-b",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      275,
      1980,
      24,
      24
     ],
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "sc2-t",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 6,
     "patching_rect": [
      310,
      1980,
      100,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang",
      "bang",
      "bang",
      "bang"
     ],
     "text": "t b b b b b b "
    }
   },
   {
    "box": {
     "id": "sc2-s",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      1980,
      380,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "stir off, rock off, dance off, hand off, breathe off, level 0.5, cam static, aim 0. -1. 0., stir 0.3 0.8 1.5, cam orbit 14 9 1"
    }
   },
   {
    "box": {
     "id": "sc2-k",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      810,
      1980,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "paint"
    }
   },
   {
    "box": {
     "id": "sc2-ks",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      880,
      1980,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "sc2-m",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2006,
      900,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "backend gpu, clearbodies, pour off, ghost off, well off, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.02, param substeps 3, param wall_boundary 1, param flow_index 1., param visc_min 0.1, param visc_max 10., param shear_ref 5., grid 1, param viscosity 150., param flow_index 0.4, param visc_min 0.05, param visc_max 4., param substeps 6, reset"
    }
   },
   {
    "box": {
     "id": "sc2-d0",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2032,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 4000"
    }
   },
   {
    "box": {
     "id": "sc2-q0",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2032,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc2-f0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2032,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "tilt 180. 0. 4."
    }
   },
   {
    "box": {
     "id": "sc2-d1",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2058,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 4800"
    }
   },
   {
    "box": {
     "id": "sc2-q1",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2058,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc2-f1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2058,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "tilt 0. 0. 0.001"
    }
   },
   {
    "box": {
     "id": "sc3-l",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      2094,
      250,
      22
     ],
     "outlettype": [],
     "text": "4. ceiling fall"
    }
   },
   {
    "box": {
     "id": "sc3-b",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      275,
      2094,
      24,
      24
     ],
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "sc3-t",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 10,
     "patching_rect": [
      310,
      2094,
      100,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang",
      "bang",
      "bang",
      "bang",
      "bang",
      "bang",
      "bang",
      "bang"
     ],
     "text": "t b b b b b b b b b b "
    }
   },
   {
    "box": {
     "id": "sc3-s",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2094,
      380,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "stir off, rock off, dance off, hand off, breathe off, level 0.5, cam static, aim 0. -1. 0., cam orbit 8 10 1, aim 0. 0. 0."
    }
   },
   {
    "box": {
     "id": "sc3-k",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      810,
      2094,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "water"
    }
   },
   {
    "box": {
     "id": "sc3-ks",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      880,
      2094,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "sc3-m",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2120,
      900,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "backend gpu, clearbodies, pour off, ghost off, well off, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.02, param substeps 3, param wall_boundary 1, param flow_index 1., param visc_min 0.1, param visc_max 10., param shear_ref 5., grid 1, param viscosity 20., reset"
    }
   },
   {
    "box": {
     "id": "sc3-d0",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2146,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 4000"
    }
   },
   {
    "box": {
     "id": "sc3-q0",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2146,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc3-f0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2146,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "tilt 180. 0. 9.81"
    }
   },
   {
    "box": {
     "id": "sc3-d1",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2172,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 5600"
    }
   },
   {
    "box": {
     "id": "sc3-q1",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2172,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc3-f1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2172,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "tilt 0. 0. 9.81"
    }
   },
   {
    "box": {
     "id": "sc3-d2",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2198,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 8000"
    }
   },
   {
    "box": {
     "id": "sc3-q2",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2198,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc3-f2",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2198,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "tilt 180. 0. 9.81"
    }
   },
   {
    "box": {
     "id": "sc3-d3",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2224,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 9200"
    }
   },
   {
    "box": {
     "id": "sc3-q3",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2224,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc3-f3",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2224,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "tilt 0. 0. 9.81"
    }
   },
   {
    "box": {
     "id": "sc3-d4",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2250,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 11000"
    }
   },
   {
    "box": {
     "id": "sc3-q4",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2250,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc3-f4",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2250,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "tilt 180. 0. 9.81"
    }
   },
   {
    "box": {
     "id": "sc3-d5",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2276,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 13500"
    }
   },
   {
    "box": {
     "id": "sc3-q5",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2276,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc3-f5",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2276,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "tilt 0. 0. 9.81"
    }
   },
   {
    "box": {
     "id": "sc4-l",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      2312,
      250,
      22
     ],
     "outlettype": [],
     "text": "5. mood change: paint to oobleck and back"
    }
   },
   {
    "box": {
     "id": "sc4-b",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      275,
      2312,
      24,
      24
     ],
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "sc4-t",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 8,
     "patching_rect": [
      310,
      2312,
      100,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang",
      "bang",
      "bang",
      "bang",
      "bang",
      "bang"
     ],
     "text": "t b b b b b b b b "
    }
   },
   {
    "box": {
     "id": "sc4-s",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2312,
      380,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "stir off, rock off, dance off, hand off, breathe off, level 0.5, cam static, aim 0. -1. 0., stir 0.3 1.2 1.5"
    }
   },
   {
    "box": {
     "id": "sc4-k",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      810,
      2312,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "paint"
    }
   },
   {
    "box": {
     "id": "sc4-ks",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      880,
      2312,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "sc4-m",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2338,
      900,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "backend gpu, clearbodies, pour off, ghost off, well off, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.02, param substeps 3, param wall_boundary 1, param flow_index 1., param visc_min 0.1, param visc_max 10., param shear_ref 5., grid 1, param viscosity 150., param flow_index 0.4, param visc_min 0.05, param visc_max 4., param substeps 6, reset"
    }
   },
   {
    "box": {
     "id": "sc4-d0",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2364,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 8000"
    }
   },
   {
    "box": {
     "id": "sc4-q0",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2364,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc4-f0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2364,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param viscosity 30., param flow_index 2.2, param visc_min 1., param visc_max 40., param substeps 12"
    }
   },
   {
    "box": {
     "id": "sc4-d1",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2390,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 8000"
    }
   },
   {
    "box": {
     "id": "sc4-q1",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2390,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc4-f1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2390,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "oobleck"
    }
   },
   {
    "box": {
     "id": "sc4-d2",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2416,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 16000"
    }
   },
   {
    "box": {
     "id": "sc4-q2",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2416,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc4-f2",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2416,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "param viscosity 150., param flow_index 0.4, param visc_min 0.05, param visc_max 4., param substeps 6, param shear_ref 5."
    }
   },
   {
    "box": {
     "id": "sc4-d3",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2442,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 16000"
    }
   },
   {
    "box": {
     "id": "sc4-q3",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2442,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc4-f3",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2442,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "paint"
    }
   },
   {
    "box": {
     "id": "sc5-l",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      2478,
      250,
      22
     ],
     "outlettype": [],
     "text": "6. hidden dome under a fountain"
    }
   },
   {
    "box": {
     "id": "sc5-b",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      275,
      2478,
      24,
      24
     ],
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "sc5-t",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 6,
     "patching_rect": [
      310,
      2478,
      100,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang",
      "bang",
      "bang",
      "bang"
     ],
     "text": "t b b b b b b "
    }
   },
   {
    "box": {
     "id": "sc5-s",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2478,
      380,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "stir off, rock off, dance off, hand off, breathe off, level 0.5, cam static, aim 0. -1. 0., cam orbit 10 8 3"
    }
   },
   {
    "box": {
     "id": "sc5-k",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      810,
      2478,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "water"
    }
   },
   {
    "box": {
     "id": "sc5-ks",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      880,
      2478,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "sc5-m",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2504,
      900,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "backend gpu, clearbodies, pour off, ghost off, well off, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.02, param substeps 3, param wall_boundary 1, param flow_index 1., param visc_min 0.1, param visc_max 10., param shear_ref 5., grid 1, param viscosity 200., reset"
    }
   },
   {
    "box": {
     "id": "sc5-d0",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2530,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 100"
    }
   },
   {
    "box": {
     "id": "sc5-q0",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2530,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc5-f0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2530,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "ghost 0 0.00 -0.70 0.00 0.80"
    }
   },
   {
    "box": {
     "id": "sc5-d1",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2556,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 5000"
    }
   },
   {
    "box": {
     "id": "sc5-q1",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2556,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc5-f1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2556,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "pour 0. 2. 0. 0. -3. 0. 0.25"
    }
   },
   {
    "box": {
     "id": "sc6-l",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      2592,
      250,
      22
     ],
     "outlettype": [],
     "text": "7. hidden spiral cascade"
    }
   },
   {
    "box": {
     "id": "sc6-b",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      275,
      2592,
      24,
      24
     ],
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "sc6-t",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 6,
     "patching_rect": [
      310,
      2592,
      100,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang",
      "bang",
      "bang",
      "bang"
     ],
     "text": "t b b b b b b "
    }
   },
   {
    "box": {
     "id": "sc6-s",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2592,
      380,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "stir off, rock off, dance off, hand off, breathe off, level 0.5, cam static, aim 0. -1. 0., cam orbit 9 9 3, aim 0. -0.5 0."
    }
   },
   {
    "box": {
     "id": "sc6-k",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      810,
      2592,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "lava"
    }
   },
   {
    "box": {
     "id": "sc6-ks",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      880,
      2592,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "sc6-m",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2618,
      900,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "backend gpu, clearbodies, pour off, ghost off, well off, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.02, param substeps 3, param wall_boundary 1, param flow_index 1., param visc_min 0.1, param visc_max 10., param shear_ref 5., grid 1, param viscosity 150., param flow_index 0.4, param visc_min 0.05, param visc_max 4., param substeps 6, reset"
    }
   },
   {
    "box": {
     "id": "sc6-d0",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2644,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 100"
    }
   },
   {
    "box": {
     "id": "sc6-q0",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2644,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc6-f0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2644,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "ghost 0 1.10 0.90 0.00 0.42, ghost 1 0.77 0.62 0.79 0.42, ghost 2 -0.03 0.34 1.10 0.42, ghost 3 -0.81 0.06 0.74 0.42, ghost 4 -1.10 -0.22 -0.06 0.42, ghost 5 -0.72 -0.50 -0.83 0.42, ghost 6 0.10 -0.78 -1.10 0.42, ghost 7 0.85 -1.06 -0.69 0.42"
    }
   },
   {
    "box": {
     "id": "sc6-d1",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2670,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 4000"
    }
   },
   {
    "box": {
     "id": "sc6-q1",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2670,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc6-f1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2670,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "pour 1.6 1.9 -0.6 -1.2 -0.5 1.3 0.22"
    }
   },
   {
    "box": {
     "id": "sc7-l",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      2706,
      250,
      22
     ],
     "outlettype": [],
     "text": "8. standing ring, breathing surface"
    }
   },
   {
    "box": {
     "id": "sc7-b",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      275,
      2706,
      24,
      24
     ],
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "sc7-t",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 5,
     "patching_rect": [
      310,
      2706,
      100,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang",
      "bang",
      "bang"
     ],
     "text": "t b b b b b "
    }
   },
   {
    "box": {
     "id": "sc7-s",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2706,
      380,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "stir off, rock off, dance off, hand off, breathe off, level 0.5, cam static, aim 0. -1. 0., breathe 0.4 0.9 5, cam path 5"
    }
   },
   {
    "box": {
     "id": "sc7-k",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      810,
      2706,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "water"
    }
   },
   {
    "box": {
     "id": "sc7-ks",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      880,
      2706,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "sc7-m",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2732,
      900,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "backend gpu, clearbodies, pour off, ghost off, well off, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.02, param substeps 3, param wall_boundary 1, param flow_index 1., param visc_min 0.1, param visc_max 10., param shear_ref 5., grid 1, param viscosity 20., reset"
    }
   },
   {
    "box": {
     "id": "sc7-d0",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2758,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 100"
    }
   },
   {
    "box": {
     "id": "sc7-q0",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      2758,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc7-f0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      2758,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "ghost 0 1.40 -1.20 0.00 0.35, ghost 1 0.99 -1.20 0.99 0.35, ghost 2 0.00 -1.20 1.40 0.35, ghost 3 -0.99 -1.20 0.99 0.35, ghost 4 -1.40 -1.20 0.00 0.35, ghost 5 -0.99 -1.20 -0.99 0.35, ghost 6 -0.00 -1.20 -1.40 0.35, ghost 7 0.99 -1.20 -0.99 0.35"
    }
   },
   {
    "box": {
     "id": "sc8-l",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      2794,
      250,
      22
     ],
     "outlettype": [],
     "text": "9. ghost dancer"
    }
   },
   {
    "box": {
     "id": "sc8-b",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      275,
      2794,
      24,
      24
     ],
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "sc8-t",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 4,
     "patching_rect": [
      310,
      2794,
      100,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang",
      "bang"
     ],
     "text": "t b b b b "
    }
   },
   {
    "box": {
     "id": "sc8-s",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2794,
      380,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "stir off, rock off, dance off, hand off, breathe off, level 0.5, cam static, aim 0. -1. 0., dance 1.4 0.9 -1.2, cam orbit 7 8 3"
    }
   },
   {
    "box": {
     "id": "sc8-k",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      810,
      2794,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "water"
    }
   },
   {
    "box": {
     "id": "sc8-ks",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      880,
      2794,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "sc8-m",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2820,
      900,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "backend gpu, clearbodies, pour off, ghost off, well off, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.02, param substeps 3, param wall_boundary 1, param flow_index 1., param visc_min 0.1, param visc_max 10., param shear_ref 5., grid 1, param viscosity 200., reset"
    }
   },
   {
    "box": {
     "id": "sc9-l",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      2856,
      250,
      22
     ],
     "outlettype": [],
     "text": "10. your hand (use the pad)"
    }
   },
   {
    "box": {
     "id": "sc9-b",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      275,
      2856,
      24,
      24
     ],
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "sc9-t",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 4,
     "patching_rect": [
      310,
      2856,
      100,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang",
      "bang"
     ],
     "text": "t b b b b "
    }
   },
   {
    "box": {
     "id": "sc9-s",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2856,
      380,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "stir off, rock off, dance off, hand off, breathe off, level 0.5, cam static, aim 0. -1. 0., cam static, level 0.7"
    }
   },
   {
    "box": {
     "id": "sc9-k",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      810,
      2856,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "oobleck"
    }
   },
   {
    "box": {
     "id": "sc9-ks",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      880,
      2856,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "sc9-m",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2882,
      900,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "backend gpu, clearbodies, pour off, ghost off, well off, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.02, param substeps 3, param wall_boundary 1, param flow_index 1., param visc_min 0.1, param visc_max 10., param shear_ref 5., grid 1, param viscosity 200., reset"
    }
   },
   {
    "box": {
     "id": "sc10-l",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      2918,
      250,
      22
     ],
     "outlettype": [],
     "text": "11. gravity well: planet"
    }
   },
   {
    "box": {
     "id": "sc10-b",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      275,
      2918,
      24,
      24
     ],
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "sc10-t",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 4,
     "patching_rect": [
      310,
      2918,
      100,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang",
      "bang"
     ],
     "text": "t b b b b "
    }
   },
   {
    "box": {
     "id": "sc10-s",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2918,
      380,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "stir off, rock off, dance off, hand off, breathe off, level 0.5, cam static, aim 0. -1. 0., cam orbit 10 10 2, aim 0. 0. 0."
    }
   },
   {
    "box": {
     "id": "sc10-k",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      810,
      2918,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "lava"
    }
   },
   {
    "box": {
     "id": "sc10-ks",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      880,
      2918,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "sc10-m",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2944,
      900,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "backend gpu, clearbodies, pour off, ghost off, well off, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.02, param substeps 3, param wall_boundary 1, param flow_index 1., param visc_min 0.1, param visc_max 10., param shear_ref 5., grid 1, param viscosity 200., tilt 0. 0. 0.001, well 0. 0. 0. 12. 1. 1.2, reset"
    }
   },
   {
    "box": {
     "id": "sc11-l",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      20,
      2980,
      250,
      22
     ],
     "outlettype": [],
     "text": "12. planet falls and reforms"
    }
   },
   {
    "box": {
     "id": "sc11-b",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      275,
      2980,
      24,
      24
     ],
     "outlettype": [
      "bang"
     ]
    }
   },
   {
    "box": {
     "id": "sc11-t",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 6,
     "patching_rect": [
      310,
      2980,
      100,
      22
     ],
     "outlettype": [
      "bang",
      "bang",
      "bang",
      "bang",
      "bang",
      "bang"
     ],
     "text": "t b b b b b b "
    }
   },
   {
    "box": {
     "id": "sc11-s",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      2980,
      380,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "stir off, rock off, dance off, hand off, breathe off, level 0.5, cam static, aim 0. -1. 0., cam path 5, aim 0. 0. 0."
    }
   },
   {
    "box": {
     "id": "sc11-k",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      810,
      2980,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "water"
    }
   },
   {
    "box": {
     "id": "sc11-ks",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      880,
      2980,
      70,
      22
     ],
     "outlettype": [],
     "text": "s fcs_look"
    }
   },
   {
    "box": {
     "id": "sc11-m",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      3006,
      900,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "backend gpu, clearbodies, pour off, ghost off, well off, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.02, param substeps 3, param wall_boundary 1, param flow_index 1., param visc_min 0.1, param visc_max 10., param shear_ref 5., grid 1, param viscosity 20., tilt 0. 0. 0.001, well 0. 0. 0. 12. 1. 0.6, reset"
    }
   },
   {
    "box": {
     "id": "sc11-d0",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      3032,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 9000"
    }
   },
   {
    "box": {
     "id": "sc11-q0",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      3032,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc11-f0",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      3032,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "well off, tilt 0. 0. 9.81"
    }
   },
   {
    "box": {
     "id": "sc11-d1",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      420,
      3058,
      80,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "delay 13000"
    }
   },
   {
    "box": {
     "id": "sc11-q1",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      510,
      3058,
      60,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "deferlow"
    }
   },
   {
    "box": {
     "id": "sc11-f1",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      580,
      3058,
      740,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "tilt 0. 0. 0.001, well 0. 0. 0. 14. 1. 0.6"
    }
   },
   {
    "box": {
     "id": "xr0",
     "maxclass": "newobj",
     "text": "route jit_matrix",
     "patching_rect": [
      1775,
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
      1885,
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
      1775,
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
      1885,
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
      1775,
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
     "text": "prepend position_matrix",
     "patching_rect": [
      1885,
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
      1775,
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
      1885,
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
      1775,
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
     "text": "prepend rotate_matrix",
     "patching_rect": [
      1885,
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
      1775,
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
     "text": "prepend rotate_matrix",
     "patching_rect": [
      1885,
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
     "id": "xr6",
     "maxclass": "newobj",
     "text": "route jit_matrix",
     "patching_rect": [
      1775,
      176,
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
     "id": "xp6",
     "maxclass": "newobj",
     "text": "prepend scale_matrix",
     "patching_rect": [
      1885,
      176,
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
     "id": "xr7",
     "maxclass": "newobj",
     "text": "route jit_matrix",
     "patching_rect": [
      1775,
      202,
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
     "id": "xp7",
     "maxclass": "newobj",
     "text": "prepend scale_matrix",
     "patching_rect": [
      1885,
      202,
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
     "id": "xr8",
     "maxclass": "newobj",
     "text": "route jit_matrix",
     "patching_rect": [
      1775,
      228,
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
     "id": "xp8",
     "maxclass": "newobj",
     "text": "prepend scale_matrix",
     "patching_rect": [
      1885,
      228,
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
      2335,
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
      "fc",
      1
     ],
     "destination": [
      "rpos",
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
      "rrot",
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
      "rscl",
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
      "duckM",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "t-cone",
      0
     ],
     "destination": [
      "duckM",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "duckR",
      0
     ],
     "destination": [
      "duckV",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "depthR",
      0
     ],
     "destination": [
      "shape",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "wfx",
      0
     ],
     "destination": [
      "bsM",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "wfx0",
      0
     ],
     "destination": [
      "bsM",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "wfx",
      0
     ],
     "destination": [
      "bbM",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "wfx0",
      0
     ],
     "destination": [
      "bbM",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "wfx",
      0
     ],
     "destination": [
      "bsV",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "wfx0",
      0
     ],
     "destination": [
      "bsV",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "wfx",
      0
     ],
     "destination": [
      "bbV",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "wfx0",
      0
     ],
     "destination": [
      "bbV",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "tm",
      0
     ],
     "destination": [
      "tmP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "tmP",
      0
     ],
     "destination": [
      "shLook",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sm",
      0
     ],
     "destination": [
      "smP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "smP",
      0
     ],
     "destination": [
      "shLook",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "smP",
      0
     ],
     "destination": [
      "shMD",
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
      "sm1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sm1",
      0
     ],
     "destination": [
      "sm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "imgB",
      0
     ],
     "destination": [
      "imgD",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "imgR",
      0
     ],
     "destination": [
      "mtex",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "imgA",
      0
     ],
     "destination": [
      "duckV",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "imgA",
      0
     ],
     "destination": [
      "duckM",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "imgD",
      0
     ],
     "destination": [
      "imgT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "imgT",
      1
     ],
     "destination": [
      "imgR",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "imgT",
      0
     ],
     "destination": [
      "imgA",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "mdlB",
      0
     ],
     "destination": [
      "mdlD",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "mdlD",
      0
     ],
     "destination": [
      "mdlR",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "mdlR",
      0
     ],
     "destination": [
      "duckV",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "mdlR",
      0
     ],
     "destination": [
      "shape",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lookOn",
      0
     ],
     "destination": [
      "lookT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lookT",
      0
     ],
     "destination": [
      "lookV",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lookT",
      1
     ],
     "destination": [
      "lookD",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lookV",
      0
     ],
     "destination": [
      "duckM",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lookV",
      0
     ],
     "destination": [
      "duckV",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lookD",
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
      "lookD",
      0
     ],
     "destination": [
      "shape",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "only",
      0
     ],
     "destination": [
      "onlyT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "onlyT",
      0
     ],
     "destination": [
      "off0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "onlyT",
      2
     ],
     "destination": [
      "big",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "back",
      0
     ],
     "destination": [
      "backT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "backT",
      0
     ],
     "destination": [
      "on1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "backT",
      2
     ],
     "destination": [
      "small",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "big",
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
      "small",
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
      "off0",
      0
     ],
     "destination": [
      "isoT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "off0",
      0
     ],
     "destination": [
      "vpT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "on1",
      0
     ],
     "destination": [
      "isoT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "on1",
      0
     ],
     "destination": [
      "vpT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cnt0",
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
      "cnt1",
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
      "cnt2",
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
      "isoT",
      0
     ],
     "destination": [
      "isoP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "isoP",
      0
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
      "vpT",
      0
     ],
     "destination": [
      "vpP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "vpP",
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
      "fa",
      0
     ],
     "destination": [
      "faP",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "faP",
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
      "ovl1",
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
      "ovl0",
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
      "lb",
      0
     ],
     "destination": [
      "ovl1",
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
      "one",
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
      "fa0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "one",
      0
     ],
     "destination": [
      "isoT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "one",
      0
     ],
     "destination": [
      "vpT",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "fa0",
      0
     ],
     "destination": [
      "fa",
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
      "duckR",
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
      "depthR",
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
      "tbb",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "tbb",
      1
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "tbb",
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
      "dir",
      0
     ],
     "destination": [
      "camW",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "dir",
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
      "dir",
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
      "dir",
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
      "dir",
      1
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
      "dir",
      2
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
      "dir",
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
      "dir",
      3
     ],
     "destination": [
      "rod",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "dir",
      3
     ],
     "destination": [
      "rodD",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cm0",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cm1",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cm2",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cm3",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cm4",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cm5",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "cm6",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rodup",
      0
     ],
     "destination": [
      "rod",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rodup",
      0
     ],
     "destination": [
      "rodD",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lr",
      0
     ],
     "destination": [
      "lsel",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lb0",
      0
     ],
     "destination": [
      "ls0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lsel",
      0
     ],
     "destination": [
      "lk0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lk0",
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
      "lsel",
      0
     ],
     "destination": [
      "li0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "li0",
      0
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
      "lsel",
      0
     ],
     "destination": [
      "lw0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lw0",
      0
     ],
     "destination": [
      "world",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lb1",
      0
     ],
     "destination": [
      "ls1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lsel",
      1
     ],
     "destination": [
      "lk1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lk1",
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
      "lsel",
      1
     ],
     "destination": [
      "li1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "li1",
      0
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
      "lsel",
      1
     ],
     "destination": [
      "lw1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lw1",
      0
     ],
     "destination": [
      "world",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lb2",
      0
     ],
     "destination": [
      "ls2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lsel",
      2
     ],
     "destination": [
      "lk2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lk2",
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
      "lsel",
      2
     ],
     "destination": [
      "li2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "li2",
      0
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
      "lsel",
      2
     ],
     "destination": [
      "lw2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lw2",
      0
     ],
     "destination": [
      "world",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lb3",
      0
     ],
     "destination": [
      "ls3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lsel",
      3
     ],
     "destination": [
      "lk3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lk3",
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
      "lsel",
      3
     ],
     "destination": [
      "li3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "li3",
      0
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
      "lsel",
      3
     ],
     "destination": [
      "lw3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lw3",
      0
     ],
     "destination": [
      "world",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "pad",
      0
     ],
     "destination": [
      "h-pack",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "pad",
      1
     ],
     "destination": [
      "h-pack",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "h-pack",
      0
     ],
     "destination": [
      "h-hand",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "lift",
      0
     ],
     "destination": [
      "h-lift",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "h-hand",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "h-lift",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "h-off",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopm",
      0
     ],
     "destination": [
      "stops",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc0-b",
      0
     ],
     "destination": [
      "sc0-t",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc0-t",
      3
     ],
     "destination": [
      "stopm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc0-t",
      2
     ],
     "destination": [
      "sc0-s",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc0-s",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc0-t",
      1
     ],
     "destination": [
      "sc0-k",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc0-k",
      0
     ],
     "destination": [
      "sc0-ks",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc0-t",
      0
     ],
     "destination": [
      "sc0-m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc0-m",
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
      "sc1-b",
      0
     ],
     "destination": [
      "sc1-t",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc1-t",
      3
     ],
     "destination": [
      "stopm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc1-t",
      2
     ],
     "destination": [
      "sc1-s",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc1-s",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc1-t",
      1
     ],
     "destination": [
      "sc1-k",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc1-k",
      0
     ],
     "destination": [
      "sc1-ks",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc1-t",
      0
     ],
     "destination": [
      "sc1-m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc1-m",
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
      "sc2-b",
      0
     ],
     "destination": [
      "sc2-t",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc2-t",
      5
     ],
     "destination": [
      "stopm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc2-t",
      4
     ],
     "destination": [
      "sc2-s",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc2-s",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc2-t",
      3
     ],
     "destination": [
      "sc2-k",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc2-k",
      0
     ],
     "destination": [
      "sc2-ks",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc2-t",
      2
     ],
     "destination": [
      "sc2-m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc2-m",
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
      "sc2-t",
      0
     ],
     "destination": [
      "sc2-d0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc2-d0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc2-d0",
      0
     ],
     "destination": [
      "sc2-q0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc2-q0",
      0
     ],
     "destination": [
      "sc2-f0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc2-f0",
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
      "sc2-t",
      1
     ],
     "destination": [
      "sc2-d1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc2-d1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc2-d1",
      0
     ],
     "destination": [
      "sc2-q1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc2-q1",
      0
     ],
     "destination": [
      "sc2-f1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc2-f1",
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
      "sc3-b",
      0
     ],
     "destination": [
      "sc3-t",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-t",
      9
     ],
     "destination": [
      "stopm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-t",
      8
     ],
     "destination": [
      "sc3-s",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-s",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-t",
      7
     ],
     "destination": [
      "sc3-k",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-k",
      0
     ],
     "destination": [
      "sc3-ks",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-t",
      6
     ],
     "destination": [
      "sc3-m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-m",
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
      "sc3-t",
      0
     ],
     "destination": [
      "sc3-d0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc3-d0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-d0",
      0
     ],
     "destination": [
      "sc3-q0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-q0",
      0
     ],
     "destination": [
      "sc3-f0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-f0",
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
      "sc3-t",
      1
     ],
     "destination": [
      "sc3-d1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc3-d1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-d1",
      0
     ],
     "destination": [
      "sc3-q1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-q1",
      0
     ],
     "destination": [
      "sc3-f1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-f1",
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
      "sc3-t",
      2
     ],
     "destination": [
      "sc3-d2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc3-d2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-d2",
      0
     ],
     "destination": [
      "sc3-q2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-q2",
      0
     ],
     "destination": [
      "sc3-f2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-f2",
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
      "sc3-t",
      3
     ],
     "destination": [
      "sc3-d3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc3-d3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-d3",
      0
     ],
     "destination": [
      "sc3-q3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-q3",
      0
     ],
     "destination": [
      "sc3-f3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-f3",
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
      "sc3-t",
      4
     ],
     "destination": [
      "sc3-d4",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc3-d4",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-d4",
      0
     ],
     "destination": [
      "sc3-q4",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-q4",
      0
     ],
     "destination": [
      "sc3-f4",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-f4",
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
      "sc3-t",
      5
     ],
     "destination": [
      "sc3-d5",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc3-d5",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-d5",
      0
     ],
     "destination": [
      "sc3-q5",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-q5",
      0
     ],
     "destination": [
      "sc3-f5",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc3-f5",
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
      "sc4-b",
      0
     ],
     "destination": [
      "sc4-t",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-t",
      7
     ],
     "destination": [
      "stopm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-t",
      6
     ],
     "destination": [
      "sc4-s",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-s",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-t",
      5
     ],
     "destination": [
      "sc4-k",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-k",
      0
     ],
     "destination": [
      "sc4-ks",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-t",
      4
     ],
     "destination": [
      "sc4-m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-m",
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
      "sc4-t",
      0
     ],
     "destination": [
      "sc4-d0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc4-d0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-d0",
      0
     ],
     "destination": [
      "sc4-q0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-q0",
      0
     ],
     "destination": [
      "sc4-f0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-f0",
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
      "sc4-t",
      1
     ],
     "destination": [
      "sc4-d1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc4-d1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-d1",
      0
     ],
     "destination": [
      "sc4-q1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-q1",
      0
     ],
     "destination": [
      "sc4-f1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-f1",
      0
     ],
     "destination": [
      "looks",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-t",
      2
     ],
     "destination": [
      "sc4-d2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc4-d2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-d2",
      0
     ],
     "destination": [
      "sc4-q2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-q2",
      0
     ],
     "destination": [
      "sc4-f2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-f2",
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
      "sc4-t",
      3
     ],
     "destination": [
      "sc4-d3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc4-d3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-d3",
      0
     ],
     "destination": [
      "sc4-q3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-q3",
      0
     ],
     "destination": [
      "sc4-f3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc4-f3",
      0
     ],
     "destination": [
      "looks",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc5-b",
      0
     ],
     "destination": [
      "sc5-t",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc5-t",
      5
     ],
     "destination": [
      "stopm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc5-t",
      4
     ],
     "destination": [
      "sc5-s",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc5-s",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc5-t",
      3
     ],
     "destination": [
      "sc5-k",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc5-k",
      0
     ],
     "destination": [
      "sc5-ks",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc5-t",
      2
     ],
     "destination": [
      "sc5-m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc5-m",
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
      "sc5-t",
      0
     ],
     "destination": [
      "sc5-d0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc5-d0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc5-d0",
      0
     ],
     "destination": [
      "sc5-q0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc5-q0",
      0
     ],
     "destination": [
      "sc5-f0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc5-f0",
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
      "sc5-t",
      1
     ],
     "destination": [
      "sc5-d1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc5-d1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc5-d1",
      0
     ],
     "destination": [
      "sc5-q1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc5-q1",
      0
     ],
     "destination": [
      "sc5-f1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc5-f1",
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
      "sc6-b",
      0
     ],
     "destination": [
      "sc6-t",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc6-t",
      5
     ],
     "destination": [
      "stopm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc6-t",
      4
     ],
     "destination": [
      "sc6-s",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc6-s",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc6-t",
      3
     ],
     "destination": [
      "sc6-k",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc6-k",
      0
     ],
     "destination": [
      "sc6-ks",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc6-t",
      2
     ],
     "destination": [
      "sc6-m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc6-m",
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
      "sc6-t",
      0
     ],
     "destination": [
      "sc6-d0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc6-d0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc6-d0",
      0
     ],
     "destination": [
      "sc6-q0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc6-q0",
      0
     ],
     "destination": [
      "sc6-f0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc6-f0",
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
      "sc6-t",
      1
     ],
     "destination": [
      "sc6-d1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc6-d1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc6-d1",
      0
     ],
     "destination": [
      "sc6-q1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc6-q1",
      0
     ],
     "destination": [
      "sc6-f1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc6-f1",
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
      "sc7-b",
      0
     ],
     "destination": [
      "sc7-t",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc7-t",
      4
     ],
     "destination": [
      "stopm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc7-t",
      3
     ],
     "destination": [
      "sc7-s",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc7-s",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc7-t",
      2
     ],
     "destination": [
      "sc7-k",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc7-k",
      0
     ],
     "destination": [
      "sc7-ks",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc7-t",
      1
     ],
     "destination": [
      "sc7-m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc7-m",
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
      "sc7-t",
      0
     ],
     "destination": [
      "sc7-d0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc7-d0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc7-d0",
      0
     ],
     "destination": [
      "sc7-q0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc7-q0",
      0
     ],
     "destination": [
      "sc7-f0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc7-f0",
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
      "sc8-b",
      0
     ],
     "destination": [
      "sc8-t",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc8-t",
      3
     ],
     "destination": [
      "stopm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc8-t",
      2
     ],
     "destination": [
      "sc8-s",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc8-s",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc8-t",
      1
     ],
     "destination": [
      "sc8-k",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc8-k",
      0
     ],
     "destination": [
      "sc8-ks",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc8-t",
      0
     ],
     "destination": [
      "sc8-m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc8-m",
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
      "sc9-b",
      0
     ],
     "destination": [
      "sc9-t",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc9-t",
      3
     ],
     "destination": [
      "stopm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc9-t",
      2
     ],
     "destination": [
      "sc9-s",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc9-s",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc9-t",
      1
     ],
     "destination": [
      "sc9-k",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc9-k",
      0
     ],
     "destination": [
      "sc9-ks",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc9-t",
      0
     ],
     "destination": [
      "sc9-m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc9-m",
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
      "sc10-b",
      0
     ],
     "destination": [
      "sc10-t",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc10-t",
      3
     ],
     "destination": [
      "stopm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc10-t",
      2
     ],
     "destination": [
      "sc10-s",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc10-s",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc10-t",
      1
     ],
     "destination": [
      "sc10-k",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc10-k",
      0
     ],
     "destination": [
      "sc10-ks",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc10-t",
      0
     ],
     "destination": [
      "sc10-m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc10-m",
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
      "sc11-b",
      0
     ],
     "destination": [
      "sc11-t",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc11-t",
      5
     ],
     "destination": [
      "stopm",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc11-t",
      4
     ],
     "destination": [
      "sc11-s",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc11-s",
      0
     ],
     "destination": [
      "dir",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc11-t",
      3
     ],
     "destination": [
      "sc11-k",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc11-k",
      0
     ],
     "destination": [
      "sc11-ks",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc11-t",
      2
     ],
     "destination": [
      "sc11-m",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc11-m",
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
      "sc11-t",
      0
     ],
     "destination": [
      "sc11-d0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc11-d0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc11-d0",
      0
     ],
     "destination": [
      "sc11-q0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc11-q0",
      0
     ],
     "destination": [
      "sc11-f0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc11-f0",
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
      "sc11-t",
      1
     ],
     "destination": [
      "sc11-d1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "stopr",
      0
     ],
     "destination": [
      "sc11-d1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc11-d1",
      0
     ],
     "destination": [
      "sc11-q1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc11-q1",
      0
     ],
     "destination": [
      "sc11-f1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "sc11-f1",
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
      "rpos",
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
      "duckM",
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
      "rpos",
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
      "bsM",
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
      "bsD",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rpos",
      2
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
      "bbM",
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
      "bbD",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rrot",
      0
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
      "duckM",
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
      "mult",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rrot",
      1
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
      "bsM",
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
      "bsD",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rrot",
      2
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
      "bbM",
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
      "bbD",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rscl",
      0
     ],
     "destination": [
      "xr6",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xr6",
      0
     ],
     "destination": [
      "xp6",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xp6",
      0
     ],
     "destination": [
      "duckM",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xp6",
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
      "rscl",
      1
     ],
     "destination": [
      "xr7",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xr7",
      0
     ],
     "destination": [
      "xp7",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xp7",
      0
     ],
     "destination": [
      "bsM",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xp7",
      0
     ],
     "destination": [
      "bsD",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rscl",
      2
     ],
     "destination": [
      "xr8",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xr8",
      0
     ],
     "destination": [
      "xp8",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xp8",
      0
     ],
     "destination": [
      "bbM",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "xp8",
      0
     ],
     "destination": [
      "bbD",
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
