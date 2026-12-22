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
   960.0,
   420.0
  ],
  "boxes": [
   {
    "box": {
     "id": "c",
     "maxclass": "comment",
     "text": "Expect three yellow cones. Then click [targetname duck] to swap in duck.dae, [targetname cone] to go back.",
     "patching_rect": [
      20,
      15,
      640,
      22
     ],
     "numinlets": 1,
     "numoutlets": 0,
     "outlettype": []
    }
   },
   {
    "box": {
     "id": "lb",
     "maxclass": "newobj",
     "text": "loadbang",
     "patching_rect": [
      20,
      45,
      60,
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
     "id": "world",
     "maxclass": "newobj",
     "text": "jit.world fct_world @enable 1 @floating 1 @size 640 360",
     "patching_rect": [
      420,
      45,
      340,
      22
     ],
     "numinlets": 1,
     "numoutlets": 3,
     "outlettype": [
      "",
      "",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "setp",
     "maxclass": "message",
     "text": "setcell 0 val -0.9 0. 0., setcell 1 val 0. 0. 0., setcell 2 val 0.9 0. 0., bang",
     "patching_rect": [
      20,
      85,
      440,
      22
     ],
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "sets",
     "maxclass": "message",
     "text": "setcell 0 val 0.25 0.25 0.25, setcell 1 val 0.4 0.4 0.4, setcell 2 val 0.25 0.25 0.25, bang",
     "patching_rect": [
      480,
      85,
      440,
      22
     ],
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "mp",
     "maxclass": "newobj",
     "text": "jit.matrix fct_p 3 float32 3",
     "patching_rect": [
      20,
      120,
      200,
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
     "id": "rp",
     "maxclass": "newobj",
     "text": "route jit_matrix",
     "patching_rect": [
      20,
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
     "id": "ap",
     "maxclass": "newobj",
     "text": "prepend position_matrix",
     "patching_rect": [
      20,
      180,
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
     "id": "ms",
     "maxclass": "newobj",
     "text": "jit.matrix fct_s 3 float32 3",
     "patching_rect": [
      480,
      120,
      200,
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
     "id": "rs",
     "maxclass": "newobj",
     "text": "route jit_matrix",
     "patching_rect": [
      480,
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
     "id": "as",
     "maxclass": "newobj",
     "text": "prepend scale_matrix",
     "patching_rect": [
      480,
      180,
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
     "id": "mult",
     "maxclass": "newobj",
     "text": "jit.gl.multiple fct_world 2 @targetname cone @glparams position scale",
     "patching_rect": [
      20,
      220,
      420,
      22
     ],
     "numinlets": 2,
     "numoutlets": 2,
     "outlettype": [
      "",
      ""
     ]
    }
   },
   {
    "box": {
     "id": "cone",
     "maxclass": "newobj",
     "text": "jit.gl.gridshape fct_world @name cone @shape cone @automatic 0 @lighting_enable 1 @color 1. 0.85 0.15 1.",
     "patching_rect": [
      20,
      255,
      560,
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
     "id": "duck",
     "maxclass": "newobj",
     "text": "jit.gl.model fct_world @name duck @automatic 0 @lighting_enable 1 @color 1. 0.85 0.15 1.",
     "patching_rect": [
      20,
      290,
      500,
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
     "id": "read",
     "maxclass": "message",
     "text": "read duck.dae",
     "patching_rect": [
      540,
      290,
      90,
      22
     ],
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "td",
     "maxclass": "message",
     "text": "targetname duck",
     "patching_rect": [
      20,
      325,
      110,
      22
     ],
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   },
   {
    "box": {
     "id": "tc",
     "maxclass": "message",
     "text": "targetname cone",
     "patching_rect": [
      140,
      325,
      110,
      22
     ],
     "numinlets": 2,
     "numoutlets": 1,
     "outlettype": [
      ""
     ]
    }
   }
  ],
  "lines": [
   {
    "patchline": {
     "source": [
      "mp",
      0
     ],
     "destination": [
      "rp",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rp",
      0
     ],
     "destination": [
      "ap",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "ap",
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
      "setp",
      0
     ],
     "destination": [
      "mp",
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
      "setp",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "ms",
      0
     ],
     "destination": [
      "rs",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "rs",
      0
     ],
     "destination": [
      "as",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "as",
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
      "sets",
      0
     ],
     "destination": [
      "ms",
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
      "sets",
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
      "read",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "read",
      0
     ],
     "destination": [
      "duck",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "td",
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
      "tc",
      0
     ],
     "destination": [
      "mult",
      0
     ]
    }
   }
  ]
 }
}
