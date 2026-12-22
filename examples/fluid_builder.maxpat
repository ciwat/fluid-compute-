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
      60.0,
      1380.0,
      764.0
    ],
    "boxes": [
      {
        "box": {
          "id": "title",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            915.0,
            600.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluid_builder: scene builder (presentation view). Rendering and solver objects are below."
        }
      },
      {
        "box": {
          "id": "run",
          "maxclass": "toggle",
          "patching_rect": [
            20.0,
            945.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            10.0,
            10.0,
            26.0,
            26.0
          ]
        }
      },
      {
        "box": {
          "id": "c-run",
          "maxclass": "comment",
          "patching_rect": [
            48.0,
            947.0,
            60.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "1. run"
        }
      },
      {
        "box": {
          "id": "qm",
          "maxclass": "newobj",
          "patching_rect": [
            120.0,
            945.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "qmetro 16"
        }
      },
      {
        "box": {
          "id": "world",
          "maxclass": "newobj",
          "patching_rect": [
            220.0,
            945.0,
            530.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            ""
          ],
          "text": "jit.world multi_world @enable 1 @floating 1 @size 1280 720 @erase_color 0.04 0.05 0.07 1."
        }
      },
      {
        "box": {
          "id": "cam",
          "maxclass": "newobj",
          "patching_rect": [
            770.0,
            945.0,
            400.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.camera multi_world @position 0. 1.2 6. @lookat 0. -0.6 0."
        }
      },
      {
        "box": {
          "id": "c-lk",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            2210.0,
            900.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "5. look of each fluid (set by the scenes, then edit): red | green | blue | opacity | metalness | roughness | glow. Tick 'liquid' to draw that fluid as a surface instead of models."
        }
      },
      {
        "box": {
          "id": "light",
          "maxclass": "newobj",
          "patching_rect": [
            1210.0,
            1840.0,
            260.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.light multi_world @position 3. 4. 5."
        }
      },
      {
        "box": {
          "id": "ln0",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            2240.0,
            55.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluid A"
        }
      },
      {
        "box": {
          "id": "lk0",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            2240.0,
            170.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 7,
          "outlettype": [
            "",
            "",
            "",
            "",
            "",
            "",
            ""
          ],
          "text": "unpack 0. 0. 0. 0. 0. 0. 0."
        }
      },
      {
        "box": {
          "id": "l00",
          "maxclass": "flonum",
          "patching_rect": [
            260.0,
            2240.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            10.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l01",
          "maxclass": "flonum",
          "patching_rect": [
            325.0,
            2240.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            63.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l02",
          "maxclass": "flonum",
          "patching_rect": [
            390.0,
            2240.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            116.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l03",
          "maxclass": "flonum",
          "patching_rect": [
            455.0,
            2240.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            169.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l04",
          "maxclass": "flonum",
          "patching_rect": [
            520.0,
            2240.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            222.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l05",
          "maxclass": "flonum",
          "patching_rect": [
            585.0,
            2240.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            275.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l06",
          "maxclass": "flonum",
          "patching_rect": [
            650.0,
            2240.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            328.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "col0",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            2270.0,
            90.0,
            22.0
          ],
          "numinlets": 4,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 0. 0. 0. 1."
        }
      },
      {
        "box": {
          "id": "md0",
          "maxclass": "newobj",
          "patching_rect": [
            180.0,
            2270.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend mat_diffuse"
        }
      },
      {
        "box": {
          "id": "tn0",
          "maxclass": "newobj",
          "patching_rect": [
            310.0,
            2270.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend param tintA"
        }
      },
      {
        "box": {
          "id": "me0",
          "maxclass": "newobj",
          "patching_rect": [
            450.0,
            2270.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend metalness"
        }
      },
      {
        "box": {
          "id": "ro0",
          "maxclass": "newobj",
          "patching_rect": [
            570.0,
            2270.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend roughness"
        }
      },
      {
        "box": {
          "id": "gt0",
          "maxclass": "newobj",
          "patching_rect": [
            690.0,
            2270.0,
            45.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "t b f"
        }
      },
      {
        "box": {
          "id": "em0",
          "maxclass": "newobj",
          "patching_rect": [
            745.0,
            2270.0,
            180.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "vexpr $f1 * $f2 @scalarmode 1"
        }
      },
      {
        "box": {
          "id": "ep0",
          "maxclass": "newobj",
          "patching_rect": [
            935.0,
            2270.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend mat_emission"
        }
      },
      {
        "box": {
          "id": "lv0",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            2298.0,
            100.0,
            22.0
          ],
          "numinlets": 4,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 0. 0.3 0. 0."
        }
      },
      {
        "box": {
          "id": "lp0",
          "maxclass": "newobj",
          "patching_rect": [
            190.0,
            2298.0,
            140.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend param lookA"
        }
      },
      {
        "box": {
          "id": "lt0",
          "maxclass": "newobj",
          "patching_rect": [
            340.0,
            2298.0,
            50.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "< 0.99"
        }
      },
      {
        "box": {
          "id": "bl0",
          "maxclass": "newobj",
          "patching_rect": [
            400.0,
            2298.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend blend_enable"
        }
      },
      {
        "box": {
          "id": "pbr0",
          "maxclass": "newobj",
          "patching_rect": [
            540.0,
            2298.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.pbr multi_world @name pbr_A @override 1"
        }
      },
      {
        "box": {
          "id": "sf0",
          "maxclass": "toggle",
          "patching_rect": [
            860.0,
            2298.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            310.0,
            82.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "sfc0",
          "maxclass": "comment",
          "patching_rect": [
            888.0,
            2300.0,
            45.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "liquid"
        }
      },
      {
        "box": {
          "id": "inv0",
          "maxclass": "newobj",
          "patching_rect": [
            940.0,
            2298.0,
            40.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "!- 1"
        }
      },
      {
        "box": {
          "id": "en0",
          "maxclass": "newobj",
          "patching_rect": [
            990.0,
            2298.0,
            95.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend enable"
        }
      },
      {
        "box": {
          "id": "ln1",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            2360.0,
            55.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluid B"
        }
      },
      {
        "box": {
          "id": "lk1",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            2360.0,
            170.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 7,
          "outlettype": [
            "",
            "",
            "",
            "",
            "",
            "",
            ""
          ],
          "text": "unpack 0. 0. 0. 0. 0. 0. 0."
        }
      },
      {
        "box": {
          "id": "l10",
          "maxclass": "flonum",
          "patching_rect": [
            260.0,
            2360.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            400.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l11",
          "maxclass": "flonum",
          "patching_rect": [
            325.0,
            2360.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            453.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l12",
          "maxclass": "flonum",
          "patching_rect": [
            390.0,
            2360.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            506.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l13",
          "maxclass": "flonum",
          "patching_rect": [
            455.0,
            2360.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            559.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l14",
          "maxclass": "flonum",
          "patching_rect": [
            520.0,
            2360.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            612.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l15",
          "maxclass": "flonum",
          "patching_rect": [
            585.0,
            2360.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            665.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l16",
          "maxclass": "flonum",
          "patching_rect": [
            650.0,
            2360.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            718.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "col1",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            2390.0,
            90.0,
            22.0
          ],
          "numinlets": 4,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 0. 0. 0. 1."
        }
      },
      {
        "box": {
          "id": "md1",
          "maxclass": "newobj",
          "patching_rect": [
            180.0,
            2390.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend mat_diffuse"
        }
      },
      {
        "box": {
          "id": "tn1",
          "maxclass": "newobj",
          "patching_rect": [
            310.0,
            2390.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend param tintB"
        }
      },
      {
        "box": {
          "id": "me1",
          "maxclass": "newobj",
          "patching_rect": [
            450.0,
            2390.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend metalness"
        }
      },
      {
        "box": {
          "id": "ro1",
          "maxclass": "newobj",
          "patching_rect": [
            570.0,
            2390.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend roughness"
        }
      },
      {
        "box": {
          "id": "gt1",
          "maxclass": "newobj",
          "patching_rect": [
            690.0,
            2390.0,
            45.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "t b f"
        }
      },
      {
        "box": {
          "id": "em1",
          "maxclass": "newobj",
          "patching_rect": [
            745.0,
            2390.0,
            180.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "vexpr $f1 * $f2 @scalarmode 1"
        }
      },
      {
        "box": {
          "id": "ep1",
          "maxclass": "newobj",
          "patching_rect": [
            935.0,
            2390.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend mat_emission"
        }
      },
      {
        "box": {
          "id": "lv1",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            2418.0,
            100.0,
            22.0
          ],
          "numinlets": 4,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 0. 0.3 0. 0."
        }
      },
      {
        "box": {
          "id": "lp1",
          "maxclass": "newobj",
          "patching_rect": [
            190.0,
            2418.0,
            140.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend param lookB"
        }
      },
      {
        "box": {
          "id": "lt1",
          "maxclass": "newobj",
          "patching_rect": [
            340.0,
            2418.0,
            50.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "< 0.99"
        }
      },
      {
        "box": {
          "id": "bl1",
          "maxclass": "newobj",
          "patching_rect": [
            400.0,
            2418.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend blend_enable"
        }
      },
      {
        "box": {
          "id": "pbr1",
          "maxclass": "newobj",
          "patching_rect": [
            540.0,
            2418.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.pbr multi_world @name pbr_B @override 1"
        }
      },
      {
        "box": {
          "id": "sf1",
          "maxclass": "toggle",
          "patching_rect": [
            860.0,
            2418.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            700.0,
            82.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "sfc1",
          "maxclass": "comment",
          "patching_rect": [
            888.0,
            2420.0,
            45.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "liquid"
        }
      },
      {
        "box": {
          "id": "inv1",
          "maxclass": "newobj",
          "patching_rect": [
            940.0,
            2418.0,
            40.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "!- 1"
        }
      },
      {
        "box": {
          "id": "en1",
          "maxclass": "newobj",
          "patching_rect": [
            990.0,
            2418.0,
            95.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend enable"
        }
      },
      {
        "box": {
          "id": "ln2",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            2480.0,
            55.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluid C"
        }
      },
      {
        "box": {
          "id": "lk2",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            2480.0,
            170.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 7,
          "outlettype": [
            "",
            "",
            "",
            "",
            "",
            "",
            ""
          ],
          "text": "unpack 0. 0. 0. 0. 0. 0. 0."
        }
      },
      {
        "box": {
          "id": "l20",
          "maxclass": "flonum",
          "patching_rect": [
            260.0,
            2480.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            790.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l21",
          "maxclass": "flonum",
          "patching_rect": [
            325.0,
            2480.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            843.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l22",
          "maxclass": "flonum",
          "patching_rect": [
            390.0,
            2480.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            896.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l23",
          "maxclass": "flonum",
          "patching_rect": [
            455.0,
            2480.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            949.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l24",
          "maxclass": "flonum",
          "patching_rect": [
            520.0,
            2480.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1002.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l25",
          "maxclass": "flonum",
          "patching_rect": [
            585.0,
            2480.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1055.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "l26",
          "maxclass": "flonum",
          "patching_rect": [
            650.0,
            2480.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1108.0,
            236.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "col2",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            2510.0,
            90.0,
            22.0
          ],
          "numinlets": 4,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 0. 0. 0. 1."
        }
      },
      {
        "box": {
          "id": "md2",
          "maxclass": "newobj",
          "patching_rect": [
            180.0,
            2510.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend mat_diffuse"
        }
      },
      {
        "box": {
          "id": "tn2",
          "maxclass": "newobj",
          "patching_rect": [
            310.0,
            2510.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend param tintC"
        }
      },
      {
        "box": {
          "id": "me2",
          "maxclass": "newobj",
          "patching_rect": [
            450.0,
            2510.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend metalness"
        }
      },
      {
        "box": {
          "id": "ro2",
          "maxclass": "newobj",
          "patching_rect": [
            570.0,
            2510.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend roughness"
        }
      },
      {
        "box": {
          "id": "gt2",
          "maxclass": "newobj",
          "patching_rect": [
            690.0,
            2510.0,
            45.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "t b f"
        }
      },
      {
        "box": {
          "id": "em2",
          "maxclass": "newobj",
          "patching_rect": [
            745.0,
            2510.0,
            180.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "vexpr $f1 * $f2 @scalarmode 1"
        }
      },
      {
        "box": {
          "id": "ep2",
          "maxclass": "newobj",
          "patching_rect": [
            935.0,
            2510.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend mat_emission"
        }
      },
      {
        "box": {
          "id": "lv2",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            2538.0,
            100.0,
            22.0
          ],
          "numinlets": 4,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 0. 0.3 0. 0."
        }
      },
      {
        "box": {
          "id": "lp2",
          "maxclass": "newobj",
          "patching_rect": [
            190.0,
            2538.0,
            140.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend param lookC"
        }
      },
      {
        "box": {
          "id": "lt2",
          "maxclass": "newobj",
          "patching_rect": [
            340.0,
            2538.0,
            50.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "< 0.99"
        }
      },
      {
        "box": {
          "id": "bl2",
          "maxclass": "newobj",
          "patching_rect": [
            400.0,
            2538.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend blend_enable"
        }
      },
      {
        "box": {
          "id": "pbr2",
          "maxclass": "newobj",
          "patching_rect": [
            540.0,
            2538.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.pbr multi_world @name pbr_C @override 1"
        }
      },
      {
        "box": {
          "id": "sf2",
          "maxclass": "toggle",
          "patching_rect": [
            860.0,
            2538.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1090.0,
            82.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "sfc2",
          "maxclass": "comment",
          "patching_rect": [
            888.0,
            2540.0,
            45.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "liquid"
        }
      },
      {
        "box": {
          "id": "inv2",
          "maxclass": "newobj",
          "patching_rect": [
            940.0,
            2538.0,
            40.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "!- 1"
        }
      },
      {
        "box": {
          "id": "en2",
          "maxclass": "newobj",
          "patching_rect": [
            990.0,
            2538.0,
            95.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend enable"
        }
      },
      {
        "box": {
          "id": "allS",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            2600.0,
            30.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c-allS",
          "maxclass": "comment",
          "patching_rect": [
            55.0,
            2602.0,
            70.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "all liquid"
        }
      },
      {
        "box": {
          "id": "allM",
          "maxclass": "message",
          "patching_rect": [
            130.0,
            2600.0,
            30.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c-allM",
          "maxclass": "comment",
          "patching_rect": [
            165.0,
            2602.0,
            70.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "all models"
        }
      },
      {
        "box": {
          "id": "surf",
          "maxclass": "newobj",
          "patching_rect": [
            260.0,
            2600.0,
            90.0,
            22.0
          ],
          "numinlets": 3,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 0. 0. 0."
        }
      },
      {
        "box": {
          "id": "surfP",
          "maxclass": "newobj",
          "patching_rect": [
            360.0,
            2600.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend param surf"
        }
      },
      {
        "box": {
          "id": "sum",
          "maxclass": "newobj",
          "patching_rect": [
            500.0,
            2600.0,
            60.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "zl sum"
        }
      },
      {
        "box": {
          "id": "any",
          "maxclass": "newobj",
          "patching_rect": [
            570.0,
            2600.0,
            45.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "> 0."
        }
      },
      {
        "box": {
          "id": "anyP",
          "maxclass": "newobj",
          "patching_rect": [
            680.0,
            2600.0,
            95.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend enable"
        }
      },
      {
        "box": {
          "id": "c-ex",
          "maxclass": "comment",
          "patching_rect": [
            800.0,
            2602.0,
            70.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "brightness"
        }
      },
      {
        "box": {
          "id": "expo",
          "maxclass": "flonum",
          "patching_rect": [
            872.0,
            2600.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            760.0,
            390.0,
            60.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "expoP",
          "maxclass": "newobj",
          "patching_rect": [
            940.0,
            2600.0,
            140.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend param exposure"
        }
      },
      {
        "box": {
          "id": "c-sh2",
          "maxclass": "comment",
          "patching_rect": [
            1090.0,
            2602.0,
            40.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "shine"
        }
      },
      {
        "box": {
          "id": "shin",
          "maxclass": "flonum",
          "patching_rect": [
            1132.0,
            2600.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            835.0,
            390.0,
            60.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "shinP",
          "maxclass": "newobj",
          "patching_rect": [
            1200.0,
            2600.0,
            125.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend param shine"
        }
      },
      {
        "box": {
          "id": "c-vw",
          "maxclass": "comment",
          "patching_rect": [
            1340.0,
            2602.0,
            80.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "surface view"
        }
      },
      {
        "box": {
          "id": "viewm",
          "maxclass": "umenu",
          "patching_rect": [
            1425.0,
            2600.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "items": [
            "shaded",
            ",",
            "flat color",
            ",",
            "depth",
            ",",
            "normals",
            ",",
            "thickness"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            910.0,
            390.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "viewP",
          "maxclass": "newobj",
          "patching_rect": [
            1545.0,
            2600.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend param view"
        }
      },
      {
        "box": {
          "id": "lb3",
          "maxclass": "newobj",
          "patching_rect": [
            800.0,
            2572.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "loadbang"
        }
      },
      {
        "box": {
          "id": "ex0",
          "maxclass": "message",
          "patching_rect": [
            870.0,
            2572.0,
            34.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.9",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "sh0",
          "maxclass": "message",
          "patching_rect": [
            1132.0,
            2572.0,
            34.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.5",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c-is",
          "maxclass": "comment",
          "patching_rect": [
            1210.0,
            2205.0,
            330.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "8. isosurface: one mesh around all the fluids"
        }
      },
      {
        "box": {
          "id": "isoT",
          "maxclass": "toggle",
          "patching_rect": [
            1210.0,
            2231.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            176.0,
            390.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "c-isT",
          "maxclass": "comment",
          "patching_rect": [
            1238.0,
            2233.0,
            40.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "show"
        }
      },
      {
        "box": {
          "id": "isoG",
          "maxclass": "newobj",
          "patching_rect": [
            1285.0,
            2231.0,
            85.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend grid"
        }
      },
      {
        "box": {
          "id": "isoE",
          "maxclass": "newobj",
          "patching_rect": [
            1380.0,
            2231.0,
            95.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend enable"
        }
      },
      {
        "box": {
          "id": "isoS",
          "maxclass": "message",
          "patching_rect": [
            1485.0,
            2231.0,
            115.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "gridsize 48 48 48",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "iso",
          "maxclass": "newobj",
          "patching_rect": [
            1210.0,
            2261.0,
            640.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.isosurf multi_world @dim 48 48 48 @isolevel 0.5 @scale 3.2 3.2 3.2 @lighting_enable 1 @blend_enable 1 @enable 0 @layer 5 @color 0.6 0.75 0.95 0.45"
        }
      },
      {
        "box": {
          "id": "c-bm",
          "maxclass": "comment",
          "patching_rect": [
            1210.0,
            2295.0,
            50.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "blend"
        }
      },
      {
        "box": {
          "id": "blendm",
          "maxclass": "umenu",
          "patching_rect": [
            1265.0,
            2295.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "items": [
            "normal",
            ",",
            "add",
            ",",
            "screen",
            ",",
            "multiply",
            ",",
            "soft add"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            215.0,
            390.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "blsel",
          "maxclass": "newobj",
          "patching_rect": [
            1385.0,
            2295.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 6,
          "outlettype": [
            "",
            "",
            "",
            "",
            "",
            ""
          ],
          "text": "select 0 1 2 3 4"
        }
      },
      {
        "box": {
          "id": "bld0",
          "maxclass": "message",
          "patching_rect": [
            1210.0,
            2325.0,
            96.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "blend_mode 6 7",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "bld1",
          "maxclass": "message",
          "patching_rect": [
            1310.0,
            2325.0,
            96.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "blend_mode 1 1",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "bld2",
          "maxclass": "message",
          "patching_rect": [
            1410.0,
            2325.0,
            96.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "blend_mode 4 1",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "bld3",
          "maxclass": "message",
          "patching_rect": [
            1510.0,
            2325.0,
            96.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "blend_mode 2 1",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "bld4",
          "maxclass": "message",
          "patching_rect": [
            1610.0,
            2325.0,
            96.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "blend_mode 6 1",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c-isoA",
          "maxclass": "comment",
          "patching_rect": [
            1210.0,
            2355.0,
            60.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "opacity"
        }
      },
      {
        "box": {
          "id": "isoA",
          "maxclass": "flonum",
          "patching_rect": [
            1210.0,
            2377.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            330.0,
            390.0,
            55.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "c-isoL",
          "maxclass": "comment",
          "patching_rect": [
            1300.0,
            2355.0,
            60.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "level"
        }
      },
      {
        "box": {
          "id": "isoL",
          "maxclass": "flonum",
          "patching_rect": [
            1300.0,
            2377.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            392.0,
            390.0,
            55.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "c-isoR",
          "maxclass": "comment",
          "patching_rect": [
            1390.0,
            2355.0,
            60.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "red"
        }
      },
      {
        "box": {
          "id": "isoR",
          "maxclass": "flonum",
          "patching_rect": [
            1390.0,
            2377.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            454.0,
            390.0,
            55.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "c-isoGn",
          "maxclass": "comment",
          "patching_rect": [
            1480.0,
            2355.0,
            60.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "green"
        }
      },
      {
        "box": {
          "id": "isoGn",
          "maxclass": "flonum",
          "patching_rect": [
            1480.0,
            2377.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            516.0,
            390.0,
            55.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "c-isoB",
          "maxclass": "comment",
          "patching_rect": [
            1570.0,
            2355.0,
            60.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "blue"
        }
      },
      {
        "box": {
          "id": "isoB",
          "maxclass": "flonum",
          "patching_rect": [
            1570.0,
            2377.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            578.0,
            390.0,
            55.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "isoC",
          "maxclass": "newobj",
          "patching_rect": [
            1210.0,
            2407.0,
            140.0,
            22.0
          ],
          "numinlets": 4,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 0.6 0.75 0.95 0.45"
        }
      },
      {
        "box": {
          "id": "isoCp",
          "maxclass": "newobj",
          "patching_rect": [
            1360.0,
            2407.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend color"
        }
      },
      {
        "box": {
          "id": "isoLp",
          "maxclass": "newobj",
          "patching_rect": [
            1460.0,
            2407.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend isolevel"
        }
      },
      {
        "box": {
          "id": "c-cp",
          "maxclass": "comment",
          "patching_rect": [
            1210.0,
            2439.0,
            100.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "copy color from"
        }
      },
      {
        "box": {
          "id": "cp0",
          "maxclass": "message",
          "patching_rect": [
            1315.0,
            2437.0,
            58.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fluid A",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "rg0",
          "maxclass": "newobj",
          "patching_rect": [
            1210.0,
            2467.0,
            50.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "zl reg"
        }
      },
      {
        "box": {
          "id": "cp1",
          "maxclass": "message",
          "patching_rect": [
            1380.0,
            2437.0,
            58.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fluid B",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "rg1",
          "maxclass": "newobj",
          "patching_rect": [
            1310.0,
            2467.0,
            50.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "zl reg"
        }
      },
      {
        "box": {
          "id": "cp2",
          "maxclass": "message",
          "patching_rect": [
            1445.0,
            2437.0,
            58.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fluid C",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "rg2",
          "maxclass": "newobj",
          "patching_rect": [
            1410.0,
            2467.0,
            50.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "zl reg"
        }
      },
      {
        "box": {
          "id": "isoU",
          "maxclass": "newobj",
          "patching_rect": [
            1520.0,
            2467.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            ""
          ],
          "text": "unpack 0. 0. 0."
        }
      },
      {
        "box": {
          "id": "isoD",
          "maxclass": "toggle",
          "patching_rect": [
            1210.0,
            2499.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            652.0,
            390.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "c-isD",
          "maxclass": "comment",
          "patching_rect": [
            1238.0,
            2501.0,
            70.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "depth test"
        }
      },
      {
        "box": {
          "id": "isoDp",
          "maxclass": "newobj",
          "patching_rect": [
            1310.0,
            2499.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend depth_enable"
        }
      },
      {
        "box": {
          "id": "isoW",
          "maxclass": "toggle",
          "patching_rect": [
            1460.0,
            2499.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            700.0,
            390.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "c-isW",
          "maxclass": "comment",
          "patching_rect": [
            1488.0,
            2501.0,
            70.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "wireframe"
        }
      },
      {
        "box": {
          "id": "isoWm",
          "maxclass": "message",
          "patching_rect": [
            1650.0,
            2499.0,
            110.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "poly_mode $1 $1",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "isoI",
          "maxclass": "newobj",
          "patching_rect": [
            1210.0,
            2535.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "loadbang"
        }
      },
      {
        "box": {
          "id": "isoIt",
          "maxclass": "newobj",
          "patching_rect": [
            1280.0,
            2535.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 6,
          "outlettype": [
            "",
            "",
            "",
            "",
            "",
            ""
          ],
          "text": "t b b b b b b"
        }
      },
      {
        "box": {
          "id": "iv0",
          "maxclass": "message",
          "patching_rect": [
            1280.0,
            2567.0,
            45.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.6",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "iv1",
          "maxclass": "message",
          "patching_rect": [
            1335.0,
            2567.0,
            45.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.75",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "iv2",
          "maxclass": "message",
          "patching_rect": [
            1390.0,
            2567.0,
            45.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.95",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "iv3",
          "maxclass": "message",
          "patching_rect": [
            1445.0,
            2567.0,
            45.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.45",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "iv4",
          "maxclass": "message",
          "patching_rect": [
            1500.0,
            2567.0,
            45.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.5",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "iv5",
          "maxclass": "message",
          "patching_rect": [
            1555.0,
            2567.0,
            45.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c-sf",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            2640.0,
            700.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "6. surface passes: particle depth per fluid (blurred), thickness in one image (red, green, blue = A, B, C)"
        }
      },
      {
        "box": {
          "id": "nodeT",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2670.0,
            560.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            ""
          ],
          "text": "jit.gl.node multi_world @name fm_t @capture 1 @type float32 @adapt 0 @dim 320 180 @erase_color 0. 0. 0. 0. @depth_enable 0"
        }
      },
      {
        "box": {
          "id": "camT",
          "maxclass": "newobj",
          "patching_rect": [
            600.0,
            2670.0,
            360.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.camera fm_t @position 0. 1.2 6. @lookat 0. -0.6 0."
        }
      },
      {
        "box": {
          "id": "shade",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            3080.0,
            560.0,
            22.0
          ],
          "numinlets": 4,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.slab multi_world @file fc_multi_surface.jxs @inputs 4 @type float32 @adapt 0 @dim 640 360"
        }
      },
      {
        "box": {
          "id": "vp",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            3110.0,
            500.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.videoplane multi_world @transform_reset 2 @depth_enable 0 @blend_enable 1 @layer 10"
        }
      },
      {
        "box": {
          "id": "nodeD0",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2705.0,
            560.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            ""
          ],
          "text": "jit.gl.node multi_world @name fm_d0 @capture 1 @type float32 @adapt 0 @dim 640 360 @erase_color 100. 100. 100. 1. @depth_enable 1"
        }
      },
      {
        "box": {
          "id": "camD0",
          "maxclass": "newobj",
          "patching_rect": [
            600.0,
            2705.0,
            360.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.camera fm_d0 @position 0. 1.2 6. @lookat 0. -0.6 0."
        }
      },
      {
        "box": {
          "id": "shP0",
          "maxclass": "newobj",
          "patching_rect": [
            970.0,
            2705.0,
            400.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.shader fm_d0 @name fm_sh_p0 @file fc_depth_points.jxs"
        }
      },
      {
        "box": {
          "id": "meshP0",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2733.0,
            620.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh fm_d0 @draw_mode points @point_mode user_shader @shader fm_sh_p0 @depth_enable 1 @blend_enable 0"
        }
      },
      {
        "box": {
          "id": "shT0",
          "maxclass": "newobj",
          "patching_rect": [
            970.0,
            2733.0,
            400.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.shader fm_t @name fm_sh_t0 @file fc_thick_multi.jxs"
        }
      },
      {
        "box": {
          "id": "meshT0",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2761.0,
            660.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh fm_t @draw_mode points @point_mode user_shader @shader fm_sh_t0 @depth_enable 0 @blend_enable 1 @blend_mode 1 1"
        }
      },
      {
        "box": {
          "id": "ch0",
          "maxclass": "message",
          "patching_rect": [
            700.0,
            2761.0,
            250.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param channel 0, param pointsize 0.2",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "ps0",
          "maxclass": "message",
          "patching_rect": [
            970.0,
            2761.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param pointsize 0.2",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "bh0",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2789.0,
            460.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.slab multi_world @file fc_ssf_blur_h.jxs @inputs 1 @type float32 @adapt 0 @dim 640 360"
        }
      },
      {
        "box": {
          "id": "bv0",
          "maxclass": "newobj",
          "patching_rect": [
            500.0,
            2789.0,
            460.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.slab multi_world @file fc_ssf_blur_v.jxs @inputs 1 @type float32 @adapt 0 @dim 640 360"
        }
      },
      {
        "box": {
          "id": "nodeD1",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2827.0,
            560.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            ""
          ],
          "text": "jit.gl.node multi_world @name fm_d1 @capture 1 @type float32 @adapt 0 @dim 640 360 @erase_color 100. 100. 100. 1. @depth_enable 1"
        }
      },
      {
        "box": {
          "id": "camD1",
          "maxclass": "newobj",
          "patching_rect": [
            600.0,
            2827.0,
            360.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.camera fm_d1 @position 0. 1.2 6. @lookat 0. -0.6 0."
        }
      },
      {
        "box": {
          "id": "shP1",
          "maxclass": "newobj",
          "patching_rect": [
            970.0,
            2827.0,
            400.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.shader fm_d1 @name fm_sh_p1 @file fc_depth_points.jxs"
        }
      },
      {
        "box": {
          "id": "meshP1",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2855.0,
            620.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh fm_d1 @draw_mode points @point_mode user_shader @shader fm_sh_p1 @depth_enable 1 @blend_enable 0"
        }
      },
      {
        "box": {
          "id": "shT1",
          "maxclass": "newobj",
          "patching_rect": [
            970.0,
            2855.0,
            400.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.shader fm_t @name fm_sh_t1 @file fc_thick_multi.jxs"
        }
      },
      {
        "box": {
          "id": "meshT1",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2883.0,
            660.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh fm_t @draw_mode points @point_mode user_shader @shader fm_sh_t1 @depth_enable 0 @blend_enable 1 @blend_mode 1 1"
        }
      },
      {
        "box": {
          "id": "ch1",
          "maxclass": "message",
          "patching_rect": [
            700.0,
            2883.0,
            250.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param channel 1, param pointsize 0.2",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "ps1",
          "maxclass": "message",
          "patching_rect": [
            970.0,
            2883.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param pointsize 0.2",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "bh1",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2911.0,
            460.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.slab multi_world @file fc_ssf_blur_h.jxs @inputs 1 @type float32 @adapt 0 @dim 640 360"
        }
      },
      {
        "box": {
          "id": "bv1",
          "maxclass": "newobj",
          "patching_rect": [
            500.0,
            2911.0,
            460.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.slab multi_world @file fc_ssf_blur_v.jxs @inputs 1 @type float32 @adapt 0 @dim 640 360"
        }
      },
      {
        "box": {
          "id": "nodeD2",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2949.0,
            560.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            ""
          ],
          "text": "jit.gl.node multi_world @name fm_d2 @capture 1 @type float32 @adapt 0 @dim 640 360 @erase_color 100. 100. 100. 1. @depth_enable 1"
        }
      },
      {
        "box": {
          "id": "camD2",
          "maxclass": "newobj",
          "patching_rect": [
            600.0,
            2949.0,
            360.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.camera fm_d2 @position 0. 1.2 6. @lookat 0. -0.6 0."
        }
      },
      {
        "box": {
          "id": "shP2",
          "maxclass": "newobj",
          "patching_rect": [
            970.0,
            2949.0,
            400.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.shader fm_d2 @name fm_sh_p2 @file fc_depth_points.jxs"
        }
      },
      {
        "box": {
          "id": "meshP2",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2977.0,
            620.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh fm_d2 @draw_mode points @point_mode user_shader @shader fm_sh_p2 @depth_enable 1 @blend_enable 0"
        }
      },
      {
        "box": {
          "id": "shT2",
          "maxclass": "newobj",
          "patching_rect": [
            970.0,
            2977.0,
            400.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.shader fm_t @name fm_sh_t2 @file fc_thick_multi.jxs"
        }
      },
      {
        "box": {
          "id": "meshT2",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            3005.0,
            660.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh fm_t @draw_mode points @point_mode user_shader @shader fm_sh_t2 @depth_enable 0 @blend_enable 1 @blend_mode 1 1"
        }
      },
      {
        "box": {
          "id": "ch2",
          "maxclass": "message",
          "patching_rect": [
            700.0,
            3005.0,
            250.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param channel 2, param pointsize 0.2",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "ps2",
          "maxclass": "message",
          "patching_rect": [
            970.0,
            3005.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param pointsize 0.2",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "bh2",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            3033.0,
            460.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.slab multi_world @file fc_ssf_blur_h.jxs @inputs 1 @type float32 @adapt 0 @dim 640 360"
        }
      },
      {
        "box": {
          "id": "bv2",
          "maxclass": "newobj",
          "patching_rect": [
            500.0,
            3033.0,
            460.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.slab multi_world @file fc_ssf_blur_v.jxs @inputs 1 @type float32 @adapt 0 @dim 640 360"
        }
      },
      {
        "box": {
          "id": "lb2",
          "maxclass": "newobj",
          "patching_rect": [
            1210.0,
            1870.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "loadbang"
        }
      },
      {
        "box": {
          "id": "lb2t",
          "maxclass": "newobj",
          "patching_rect": [
            1210.0,
            1900.0,
            45.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "t b b"
        }
      },
      {
        "box": {
          "id": "c-co",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            1350.0,
            600.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "3. live values per fluid: density (0.25-4, higher sinks) | viscosity | flow (<1 thins, >1 thickens)"
        }
      },
      {
        "box": {
          "id": "n0",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            1375.0,
            55.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluid A"
        }
      },
      {
        "box": {
          "id": "u0",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            1375.0,
            95.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            ""
          ],
          "text": "unpack 0. 0. 0."
        }
      },
      {
        "box": {
          "id": "v00",
          "maxclass": "flonum",
          "patching_rect": [
            190.0,
            1375.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            72.0,
            189.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "v01",
          "maxclass": "flonum",
          "patching_rect": [
            260.0,
            1375.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            194.0,
            189.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "v02",
          "maxclass": "flonum",
          "patching_rect": [
            330.0,
            1375.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            316.0,
            189.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "p0",
          "maxclass": "newobj",
          "patching_rect": [
            410.0,
            1375.0,
            80.0,
            22.0
          ],
          "numinlets": 3,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 0. 0. 0."
        }
      },
      {
        "box": {
          "id": "pp0",
          "maxclass": "newobj",
          "patching_rect": [
            500.0,
            1375.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend phase 0"
        }
      },
      {
        "box": {
          "id": "n1",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            1407.0,
            55.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluid B"
        }
      },
      {
        "box": {
          "id": "u1",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            1407.0,
            95.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            ""
          ],
          "text": "unpack 0. 0. 0."
        }
      },
      {
        "box": {
          "id": "v10",
          "maxclass": "flonum",
          "patching_rect": [
            190.0,
            1407.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            462.0,
            189.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "v11",
          "maxclass": "flonum",
          "patching_rect": [
            260.0,
            1407.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            584.0,
            189.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "v12",
          "maxclass": "flonum",
          "patching_rect": [
            330.0,
            1407.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            706.0,
            189.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "p1",
          "maxclass": "newobj",
          "patching_rect": [
            410.0,
            1407.0,
            80.0,
            22.0
          ],
          "numinlets": 3,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 0. 0. 0."
        }
      },
      {
        "box": {
          "id": "pp1",
          "maxclass": "newobj",
          "patching_rect": [
            500.0,
            1407.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend phase 1"
        }
      },
      {
        "box": {
          "id": "n2",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            1439.0,
            55.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluid C"
        }
      },
      {
        "box": {
          "id": "u2",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            1439.0,
            95.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            ""
          ],
          "text": "unpack 0. 0. 0."
        }
      },
      {
        "box": {
          "id": "v20",
          "maxclass": "flonum",
          "patching_rect": [
            190.0,
            1439.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            852.0,
            189.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "v21",
          "maxclass": "flonum",
          "patching_rect": [
            260.0,
            1439.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            974.0,
            189.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "v22",
          "maxclass": "flonum",
          "patching_rect": [
            330.0,
            1439.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1096.0,
            189.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "p2",
          "maxclass": "newobj",
          "patching_rect": [
            410.0,
            1439.0,
            80.0,
            22.0
          ],
          "numinlets": 3,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 0. 0. 0."
        }
      },
      {
        "box": {
          "id": "pp2",
          "maxclass": "newobj",
          "patching_rect": [
            500.0,
            1439.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend phase 2"
        }
      },
      {
        "box": {
          "id": "c-sep",
          "maxclass": "comment",
          "patching_rect": [
            640.0,
            1375.0,
            110.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "separation (0-2)"
        }
      },
      {
        "box": {
          "id": "sep",
          "maxclass": "flonum",
          "patching_rect": [
            750.0,
            1375.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            464.0,
            47.0,
            55.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "sepP",
          "maxclass": "newobj",
          "patching_rect": [
            820.0,
            1375.0,
            150.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend param separation"
        }
      },
      {
        "box": {
          "id": "c-tilt",
          "maxclass": "comment",
          "patching_rect": [
            640.0,
            1407.0,
            110.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "tilt roll / pitch"
        }
      },
      {
        "box": {
          "id": "roll",
          "maxclass": "flonum",
          "patching_rect": [
            750.0,
            1407.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "pitch",
          "maxclass": "flonum",
          "patching_rect": [
            820.0,
            1407.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "pak",
          "maxclass": "newobj",
          "patching_rect": [
            890.0,
            1407.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 0. 0."
        }
      },
      {
        "box": {
          "id": "ptilt",
          "maxclass": "newobj",
          "patching_rect": [
            970.0,
            1407.0,
            85.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend tilt"
        }
      },
      {
        "box": {
          "id": "fc",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            1490.0,
            260.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 6,
          "outlettype": [
            "",
            "",
            "",
            "",
            "",
            ""
          ],
          "text": "fluid.compute 8000 multi_positions"
        }
      },
      {
        "box": {
          "id": "mat",
          "maxclass": "newobj",
          "patching_rect": [
            300.0,
            1490.0,
            340.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.matrix 3 float32 8000 1 @name multi_positions @thru 0"
        }
      },
      {
        "box": {
          "id": "quiet",
          "maxclass": "newobj",
          "patching_rect": [
            660.0,
            1490.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "route emitted"
        }
      },
      {
        "box": {
          "id": "prt",
          "maxclass": "newobj",
          "patching_rect": [
            760.0,
            1490.0,
            80.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "print fluid"
        }
      },
      {
        "box": {
          "id": "r0",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            1525.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 7,
          "outlettype": [
            "",
            "",
            "",
            "",
            "",
            "",
            ""
          ],
          "text": "route 0 1 2 3 4 5"
        }
      },
      {
        "box": {
          "id": "x00",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            1555.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "route jit_matrix"
        }
      },
      {
        "box": {
          "id": "w00",
          "maxclass": "newobj",
          "patching_rect": [
            130.0,
            1581.0,
            160.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend position_matrix"
        }
      },
      {
        "box": {
          "id": "x01",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            1611.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "route jit_matrix"
        }
      },
      {
        "box": {
          "id": "w01",
          "maxclass": "newobj",
          "patching_rect": [
            130.0,
            1637.0,
            160.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend position_matrix"
        }
      },
      {
        "box": {
          "id": "x02",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            1667.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "route jit_matrix"
        }
      },
      {
        "box": {
          "id": "w02",
          "maxclass": "newobj",
          "patching_rect": [
            130.0,
            1693.0,
            160.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend position_matrix"
        }
      },
      {
        "box": {
          "id": "r1",
          "maxclass": "newobj",
          "patching_rect": [
            360.0,
            1525.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 7,
          "outlettype": [
            "",
            "",
            "",
            "",
            "",
            "",
            ""
          ],
          "text": "route 0 1 2 3 4 5"
        }
      },
      {
        "box": {
          "id": "x10",
          "maxclass": "newobj",
          "patching_rect": [
            360.0,
            1555.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "route jit_matrix"
        }
      },
      {
        "box": {
          "id": "w10",
          "maxclass": "newobj",
          "patching_rect": [
            470.0,
            1581.0,
            160.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend rotate_matrix"
        }
      },
      {
        "box": {
          "id": "x11",
          "maxclass": "newobj",
          "patching_rect": [
            360.0,
            1611.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "route jit_matrix"
        }
      },
      {
        "box": {
          "id": "w11",
          "maxclass": "newobj",
          "patching_rect": [
            470.0,
            1637.0,
            160.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend rotate_matrix"
        }
      },
      {
        "box": {
          "id": "x12",
          "maxclass": "newobj",
          "patching_rect": [
            360.0,
            1667.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "route jit_matrix"
        }
      },
      {
        "box": {
          "id": "w12",
          "maxclass": "newobj",
          "patching_rect": [
            470.0,
            1693.0,
            160.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend rotate_matrix"
        }
      },
      {
        "box": {
          "id": "r2",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            1525.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 7,
          "outlettype": [
            "",
            "",
            "",
            "",
            "",
            "",
            ""
          ],
          "text": "route 0 1 2 3 4 5"
        }
      },
      {
        "box": {
          "id": "x20",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            1555.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "route jit_matrix"
        }
      },
      {
        "box": {
          "id": "w20",
          "maxclass": "newobj",
          "patching_rect": [
            810.0,
            1581.0,
            160.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend scale_matrix"
        }
      },
      {
        "box": {
          "id": "x21",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            1611.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "route jit_matrix"
        }
      },
      {
        "box": {
          "id": "w21",
          "maxclass": "newobj",
          "patching_rect": [
            810.0,
            1637.0,
            160.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend scale_matrix"
        }
      },
      {
        "box": {
          "id": "x22",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            1667.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "route jit_matrix"
        }
      },
      {
        "box": {
          "id": "w22",
          "maxclass": "newobj",
          "patching_rect": [
            810.0,
            1693.0,
            160.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend scale_matrix"
        }
      },
      {
        "box": {
          "id": "c-md",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            1735.0,
            600.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "4. models: each fluid can use the built-in shape or a model file you load"
        }
      },
      {
        "box": {
          "id": "mn0",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            1765.0,
            55.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluid A"
        }
      },
      {
        "box": {
          "id": "m0",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            1765.0,
            460.0,
            22.0
          ],
          "numinlets": 3,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.multiple multi_world 3 @targetname shape_A @glparams position rotate scale"
        }
      },
      {
        "box": {
          "id": "g0",
          "maxclass": "newobj",
          "patching_rect": [
            550.0,
            1765.0,
            640.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.gridshape multi_world @name shape_A @shape sphere @dim 10 10 @automatic 0 @lighting_enable 1 @color 1. 0.82 0.1 1."
        }
      },
      {
        "box": {
          "id": "d0",
          "maxclass": "newobj",
          "patching_rect": [
            550.0,
            1793.0,
            480.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.model multi_world @name model_A @automatic 0 @lighting_enable 1"
        }
      },
      {
        "box": {
          "id": "o0",
          "maxclass": "button",
          "patching_rect": [
            80.0,
            1793.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            318.0,
            162.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "oc0",
          "maxclass": "comment",
          "patching_rect": [
            108.0,
            1795.0,
            70.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "load model"
        }
      },
      {
        "box": {
          "id": "od0",
          "maxclass": "newobj",
          "patching_rect": [
            185.0,
            1793.0,
            75.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "opendialog"
        }
      },
      {
        "box": {
          "id": "ot0",
          "maxclass": "newobj",
          "patching_rect": [
            270.0,
            1793.0,
            45.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "t s s"
        }
      },
      {
        "box": {
          "id": "or0",
          "maxclass": "newobj",
          "patching_rect": [
            325.0,
            1793.0,
            85.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend read"
        }
      },
      {
        "box": {
          "id": "um0",
          "maxclass": "message",
          "patching_rect": [
            80.0,
            1823.0,
            150.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "targetname model_A",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "us0",
          "maxclass": "message",
          "patching_rect": [
            240.0,
            1823.0,
            150.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "targetname shape_A",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "mn1",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            1857.0,
            55.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluid B"
        }
      },
      {
        "box": {
          "id": "m1",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            1857.0,
            460.0,
            22.0
          ],
          "numinlets": 3,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.multiple multi_world 3 @targetname shape_B @glparams position rotate scale"
        }
      },
      {
        "box": {
          "id": "g1",
          "maxclass": "newobj",
          "patching_rect": [
            550.0,
            1857.0,
            640.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.gridshape multi_world @name shape_B @shape sphere @dim 10 10 @automatic 0 @lighting_enable 1 @color 0.2 0.55 1. 1."
        }
      },
      {
        "box": {
          "id": "d1",
          "maxclass": "newobj",
          "patching_rect": [
            550.0,
            1885.0,
            480.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.model multi_world @name model_B @automatic 0 @lighting_enable 1"
        }
      },
      {
        "box": {
          "id": "o1",
          "maxclass": "button",
          "patching_rect": [
            80.0,
            1885.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            708.0,
            162.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "oc1",
          "maxclass": "comment",
          "patching_rect": [
            108.0,
            1887.0,
            70.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "load model"
        }
      },
      {
        "box": {
          "id": "od1",
          "maxclass": "newobj",
          "patching_rect": [
            185.0,
            1885.0,
            75.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "opendialog"
        }
      },
      {
        "box": {
          "id": "ot1",
          "maxclass": "newobj",
          "patching_rect": [
            270.0,
            1885.0,
            45.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "t s s"
        }
      },
      {
        "box": {
          "id": "or1",
          "maxclass": "newobj",
          "patching_rect": [
            325.0,
            1885.0,
            85.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend read"
        }
      },
      {
        "box": {
          "id": "um1",
          "maxclass": "message",
          "patching_rect": [
            80.0,
            1915.0,
            150.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "targetname model_B",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "us1",
          "maxclass": "message",
          "patching_rect": [
            240.0,
            1915.0,
            150.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "targetname shape_B",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "mn2",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            1949.0,
            55.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluid C"
        }
      },
      {
        "box": {
          "id": "m2",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            1949.0,
            460.0,
            22.0
          ],
          "numinlets": 3,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.multiple multi_world 3 @targetname shape_C @glparams position rotate scale"
        }
      },
      {
        "box": {
          "id": "g2",
          "maxclass": "newobj",
          "patching_rect": [
            550.0,
            1949.0,
            640.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.gridshape multi_world @name shape_C @shape cube @dim 10 10 @automatic 0 @lighting_enable 1 @color 1. 0.25 0.45 1."
        }
      },
      {
        "box": {
          "id": "d2",
          "maxclass": "newobj",
          "patching_rect": [
            550.0,
            1977.0,
            480.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.model multi_world @name model_C @automatic 0 @lighting_enable 1"
        }
      },
      {
        "box": {
          "id": "o2",
          "maxclass": "button",
          "patching_rect": [
            80.0,
            1977.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1098.0,
            162.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "oc2",
          "maxclass": "comment",
          "patching_rect": [
            108.0,
            1979.0,
            70.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "load model"
        }
      },
      {
        "box": {
          "id": "od2",
          "maxclass": "newobj",
          "patching_rect": [
            185.0,
            1977.0,
            75.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "opendialog"
        }
      },
      {
        "box": {
          "id": "ot2",
          "maxclass": "newobj",
          "patching_rect": [
            270.0,
            1977.0,
            45.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "t s s"
        }
      },
      {
        "box": {
          "id": "or2",
          "maxclass": "newobj",
          "patching_rect": [
            325.0,
            1977.0,
            85.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend read"
        }
      },
      {
        "box": {
          "id": "um2",
          "maxclass": "message",
          "patching_rect": [
            80.0,
            2007.0,
            150.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "targetname model_C",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "us2",
          "maxclass": "message",
          "patching_rect": [
            240.0,
            2007.0,
            150.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "targetname shape_C",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "lb",
          "maxclass": "newobj",
          "patching_rect": [
            1210.0,
            1735.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "loadbang"
        }
      },
      {
        "box": {
          "id": "lbt",
          "maxclass": "newobj",
          "patching_rect": [
            1210.0,
            1765.0,
            55.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            ""
          ],
          "text": "t b b b"
        }
      },
      {
        "box": {
          "id": "duck",
          "maxclass": "message",
          "patching_rect": [
            1210.0,
            1795.0,
            100.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "read duck.dae",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c-scr",
          "maxclass": "comment",
          "patching_rect": [
            1700.0,
            920.0,
            420.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "SCREEN: output size for jit.world and the liquid surface buffers"
        }
      },
      {
        "box": {
          "id": "scrM",
          "maxclass": "umenu",
          "patching_rect": [
            1700.0,
            946.0,
            190.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "items": [
            "1280",
            "x",
            "720",
            "widescreen",
            ",",
            "1920",
            "x",
            "1080",
            "widescreen",
            ",",
            "1080",
            "x",
            "1920",
            "portrait",
            ",",
            "1080",
            "x",
            "1350",
            "portrait",
            "4:5",
            ",",
            "1080",
            "x",
            "1080",
            "square",
            ",",
            "1440",
            "x",
            "1080",
            "4:3",
            ",",
            "1920",
            "x",
            "1200",
            "16:10",
            ",",
            "2560",
            "x",
            "1440",
            "monitor",
            ",",
            "3440",
            "x",
            "1440",
            "ultrawide",
            ",",
            "custom",
            ",",
            "follow",
            "window"
          ],
          "presentation": 1,
          "presentation_rect": [
            72.0,
            678.0,
            200.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "scrP",
          "maxclass": "newobj",
          "patching_rect": [
            1900.0,
            946.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend preset"
        }
      },
      {
        "box": {
          "id": "scr",
          "maxclass": "newobj",
          "patching_rect": [
            1700.0,
            1110.0,
            420.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 7,
          "outlettype": [
            "",
            "",
            "",
            "",
            "",
            "",
            ""
          ],
          "text": "js fc_screen.js"
        }
      },
      {
        "box": {
          "id": "c-scr0",
          "maxclass": "comment",
          "patching_rect": [
            1700.0,
            978.0,
            100.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "custom w"
        }
      },
      {
        "box": {
          "id": "scrwide",
          "maxclass": "flonum",
          "patching_rect": [
            1805.0,
            978.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            356.0,
            678.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "scrpwide",
          "maxclass": "newobj",
          "patching_rect": [
            1900.0,
            978.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend wide"
        }
      },
      {
        "box": {
          "id": "c-scr1",
          "maxclass": "comment",
          "patching_rect": [
            1700.0,
            1006.0,
            100.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "custom h"
        }
      },
      {
        "box": {
          "id": "scrhigh",
          "maxclass": "flonum",
          "patching_rect": [
            1805.0,
            1006.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            444.0,
            678.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "scrphigh",
          "maxclass": "newobj",
          "patching_rect": [
            1900.0,
            1006.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend high"
        }
      },
      {
        "box": {
          "id": "c-scr2",
          "maxclass": "comment",
          "patching_rect": [
            1700.0,
            1034.0,
            100.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "window max h"
        }
      },
      {
        "box": {
          "id": "scrpreview",
          "maxclass": "flonum",
          "patching_rect": [
            1805.0,
            1034.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            608.0,
            678.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "scrppreview",
          "maxclass": "newobj",
          "patching_rect": [
            1900.0,
            1034.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend preview"
        }
      },
      {
        "box": {
          "id": "c-scr3",
          "maxclass": "comment",
          "patching_rect": [
            1700.0,
            1062.0,
            100.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "liquid detail"
        }
      },
      {
        "box": {
          "id": "scrdetail",
          "maxclass": "flonum",
          "patching_rect": [
            1805.0,
            1062.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            726.0,
            678.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "scrpdetail",
          "maxclass": "newobj",
          "patching_rect": [
            1900.0,
            1062.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend detail"
        }
      },
      {
        "box": {
          "id": "scrF",
          "maxclass": "toggle",
          "patching_rect": [
            1805.0,
            1090.0,
            16.0,
            16.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            790.0,
            680.0,
            18.0,
            18.0
          ]
        }
      },
      {
        "box": {
          "id": "c-scrF",
          "maxclass": "comment",
          "patching_rect": [
            1700.0,
            1088.0,
            100.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fullscreen"
        }
      },
      {
        "box": {
          "id": "scrpF",
          "maxclass": "newobj",
          "patching_rect": [
            1900.0,
            1088.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend full"
        }
      },
      {
        "box": {
          "id": "scrS",
          "maxclass": "comment",
          "patching_rect": [
            1700.0,
            1140.0,
            300.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "1280 x 720, liquid at 640 x 360",
          "presentation": 1,
          "presentation_rect": [
            900.0,
            680.0,
            300.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "scrR",
          "maxclass": "newobj",
          "patching_rect": [
            2130.0,
            1110.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "route size"
        }
      },
      {
        "box": {
          "id": "scrW",
          "maxclass": "newobj",
          "patching_rect": [
            2130.0,
            1140.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend winsize"
        }
      },
      {
        "box": {
          "id": "tbb",
          "maxclass": "newobj",
          "patching_rect": [
            1350.0,
            1500.0,
            45.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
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
          "id": "dir",
          "maxclass": "newobj",
          "patching_rect": [
            1210.0,
            1500.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 5,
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
          "patching_rect": [
            1420.0,
            1500.0,
            560.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.gridshape multi_world @shape cylinder @dim 24 4 @automatic 0 @rotatexyz 0. 0. 90. @scale 1.6 0.25 0.25 @enable 0 @lighting_enable 1 @color 0.8 0.8 0.85 1."
        }
      },
      {
        "box": {
          "id": "rodup",
          "maxclass": "message",
          "patching_rect": [
            1420.0,
            1530.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "rotatexyz 0. 0. 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c-rodup",
          "maxclass": "comment",
          "patching_rect": [
            1560.0,
            1532.0,
            180.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "click if the rod lies flat"
        }
      },
      {
        "box": {
          "id": "bm0",
          "maxclass": "newobj",
          "patching_rect": [
            1210.0,
            1600.0,
            580.0,
            22.0
          ],
          "numinlets": 3,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.multiple multi_world 3 @targetname bsphere_c @glparams position rotate scale @poly_mode 1 1 @lighting_enable 0 @depth_enable 0 @layer 20"
        }
      },
      {
        "box": {
          "id": "bg0",
          "maxclass": "newobj",
          "patching_rect": [
            1800.0,
            1600.0,
            600.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.gridshape multi_world @name bsphere_c @shape sphere @dim 14 10 @automatic 0 @poly_mode 1 1 @lighting_enable 0 @depth_enable 0 @layer 20 @color 1. 0.45 0.1 1."
        }
      },
      {
        "box": {
          "id": "bm1",
          "maxclass": "newobj",
          "patching_rect": [
            1210.0,
            1630.0,
            580.0,
            22.0
          ],
          "numinlets": 3,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.multiple multi_world 3 @targetname bbox_c @glparams position rotate scale @poly_mode 1 1 @lighting_enable 0 @depth_enable 0 @layer 20"
        }
      },
      {
        "box": {
          "id": "bg1",
          "maxclass": "newobj",
          "patching_rect": [
            1800.0,
            1630.0,
            600.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.gridshape multi_world @name bbox_c @shape cube @dim 14 10 @automatic 0 @poly_mode 1 1 @lighting_enable 0 @depth_enable 0 @layer 20 @color 0.3 1. 0.4 1."
        }
      },
      {
        "box": {
          "id": "pad",
          "maxclass": "pictslider",
          "patching_rect": [
            1210.0,
            1965.0,
            120.0,
            120.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "int",
            "int"
          ],
          "presentation": 1,
          "presentation_rect": [
            1190.0,
            70.0,
            140.0,
            140.0
          ]
        }
      },
      {
        "box": {
          "id": "padP",
          "maxclass": "newobj",
          "patching_rect": [
            1340.0,
            1965.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 64 64"
        }
      },
      {
        "box": {
          "id": "padH",
          "maxclass": "newobj",
          "patching_rect": [
            1420.0,
            1965.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend hand"
        }
      },
      {
        "box": {
          "id": "c-lf",
          "maxclass": "comment",
          "patching_rect": [
            1340.0,
            2000.0,
            30.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "lift"
        }
      },
      {
        "box": {
          "id": "lf",
          "maxclass": "flonum",
          "patching_rect": [
            1375.0,
            2000.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1225.0,
            217.0,
            55.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "lfP",
          "maxclass": "newobj",
          "patching_rect": [
            1445.0,
            2000.0,
            80.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend lift"
        }
      },
      {
        "box": {
          "id": "tl0",
          "maxclass": "message",
          "patching_rect": [
            1210.0,
            2095.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "hand off",
          "linecount": 1,
          "presentation": 1,
          "presentation_rect": [
            1190.0,
            245.0,
            70.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "js",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            760.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "js fc_builder.js"
        }
      },
      {
        "box": {
          "id": "rt",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            800.0,
            1800.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 159,
          "outlettype": [
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            "",
            ""
          ],
          "text": "route fc dir shade sep u0 u1 u2 lk0 lk1 lk2 sf0 sf1 sf2 m0 m1 m2 g0 g1 g2 d0 d1 d2 isoT isoA isoL isoR isoGn isoB blendm isoD isoW mC0 mC1 mC2 mL0 mL1 mL2 mM0 mM1 mM2 mFill mSize mAg mFo mGr mPo mBo mCam mIso mN mScene mWhat mVal mEv eAt eLoop eOn eRec eClk cdist chgt cang cspin caim clens cshake cglide mObj mPlaced dx dz dlift dsize dyaw dpitch droll dspin dfall om0 om1 om2 om3 om4 om5 om6 om7 om8 om9 om10 om11 om12 om13 om14 om15 om16 om17 om18 om19 om20 om21 om22 om23 os0 os1 os2 os3 os4 os5 os6 os7 os8 os9 os10 os11 os12 os13 os14 os15 os16 os17 os18 os19 os20 os21 os22 os23 mInto fxdur fxamt g3 dphys dweight dflip opv tx0 tx1 tx2 tx3 tx4 tx5 tx6 tx7 tx8 tx9 tx10 tx11 tx12 tx13 tx14 tx15 tx16 tx17 tx18 tx19 tx20 tx21 tx22 tx23"
        }
      },
      {
        "box": {
          "id": "lbj",
          "maxclass": "newobj",
          "patching_rect": [
            200.0,
            730.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "loadbang"
        }
      },
      {
        "box": {
          "id": "dly",
          "maxclass": "newobj",
          "patching_rect": [
            200.0,
            760.0,
            55.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "del 800"
        }
      },
      {
        "box": {
          "id": "ini",
          "maxclass": "message",
          "patching_rect": [
            270.0,
            760.0,
            40.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "init",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-run",
          "maxclass": "comment",
          "patching_rect": [
            40.0,
            13.0,
            30.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "run",
          "presentation": 1,
          "presentation_rect": [
            40.0,
            13.0,
            30.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "tb_1",
          "maxclass": "textbutton",
          "patching_rect": [
            80.0,
            12.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "restart fluid",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            80.0,
            12.0,
            90.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_2",
          "maxclass": "message",
          "patching_rect": [
            80.0,
            730.0,
            49.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "restart",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_3",
          "maxclass": "textbutton",
          "patching_rect": [
            180.0,
            12.0,
            140.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "ROLL EVERYTHING",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            180.0,
            12.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_4",
          "maxclass": "message",
          "patching_rect": [
            180.0,
            730.0,
            56.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice all",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_5",
          "maxclass": "textbutton",
          "patching_rect": [
            328.0,
            12.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll movement",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            328.0,
            12.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_6",
          "maxclass": "message",
          "patching_rect": [
            328.0,
            730.0,
            91.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice movement",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_7",
          "maxclass": "textbutton",
          "patching_rect": [
            444.0,
            12.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll looks",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            444.0,
            12.0,
            90.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_8",
          "maxclass": "message",
          "patching_rect": [
            444.0,
            730.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice looks",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-sc",
          "maxclass": "comment",
          "patching_rect": [
            560.0,
            13.0,
            40.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "scene",
          "presentation": 1,
          "presentation_rect": [
            560.0,
            13.0,
            40.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mScene",
          "maxclass": "umenu",
          "patching_rect": [
            605.0,
            12.0,
            180.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            605.0,
            12.0,
            180.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_9",
          "maxclass": "newobj",
          "patching_rect": [
            605.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend recall"
        }
      },
      {
        "box": {
          "id": "name",
          "maxclass": "textedit",
          "patching_rect": [
            795.0,
            12.0,
            170.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 4,
          "outlettype": [
            "",
            "int",
            "",
            ""
          ],
          "text": "my scene",
          "keymode": 1,
          "presentation": 1,
          "presentation_rect": [
            795.0,
            12.0,
            170.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "sv_10",
          "maxclass": "textbutton",
          "patching_rect": [
            972.0,
            12.0,
            70.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "save as",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            972.0,
            12.0,
            70.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "rtx",
          "maxclass": "newobj",
          "patching_rect": [
            795.0,
            670.0,
            70.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "route text"
        }
      },
      {
        "box": {
          "id": "psv",
          "maxclass": "newobj",
          "patching_rect": [
            875.0,
            670.0,
            85.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend keep"
        }
      },
      {
        "box": {
          "id": "svb",
          "maxclass": "newobj",
          "patching_rect": [
            970.0,
            670.0,
            30.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "t b"
        }
      },
      {
        "box": {
          "id": "tb_11",
          "maxclass": "textbutton",
          "patching_rect": [
            1048.0,
            12.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "delete",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1048.0,
            12.0,
            60.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_12",
          "maxclass": "message",
          "patching_rect": [
            1048.0,
            730.0,
            42.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "forget",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-n",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            48.0,
            45.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluids",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            48.0,
            45.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mN",
          "maxclass": "umenu",
          "patching_rect": [
            58.0,
            47.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            58.0,
            47.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_13",
          "maxclass": "newobj",
          "patching_rect": [
            58.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick count"
        }
      },
      {
        "box": {
          "id": "h-fl",
          "maxclass": "comment",
          "patching_rect": [
            190.0,
            48.0,
            25.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fill",
          "presentation": 1,
          "presentation_rect": [
            190.0,
            48.0,
            25.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mFill",
          "maxclass": "umenu",
          "patching_rect": [
            218.0,
            47.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            218.0,
            47.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_14",
          "maxclass": "newobj",
          "patching_rect": [
            218.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick fill"
        }
      },
      {
        "box": {
          "id": "tb_15",
          "maxclass": "textbutton",
          "patching_rect": [
            322.0,
            47.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            322.0,
            47.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_16",
          "maxclass": "message",
          "patching_rect": [
            322.0,
            730.0,
            63.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice fill",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-sp",
          "maxclass": "comment",
          "patching_rect": [
            390.0,
            48.0,
            70.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "separation",
          "presentation": 1,
          "presentation_rect": [
            390.0,
            48.0,
            70.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_17",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl separation"
        }
      },
      {
        "box": {
          "id": "h-sz",
          "maxclass": "comment",
          "patching_rect": [
            545.0,
            48.0,
            80.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "particle size",
          "presentation": 1,
          "presentation_rect": [
            545.0,
            48.0,
            80.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mSize",
          "maxclass": "umenu",
          "patching_rect": [
            628.0,
            47.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            628.0,
            47.0,
            90.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_18",
          "maxclass": "newobj",
          "patching_rect": [
            628.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick size"
        }
      },
      {
        "box": {
          "id": "tb_19",
          "maxclass": "textbutton",
          "patching_rect": [
            722.0,
            47.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            722.0,
            47.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_20",
          "maxclass": "message",
          "patching_rect": [
            722.0,
            730.0,
            63.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice size",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-f0",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            84.0,
            80.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "FLUID A",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            84.0,
            80.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-lq0",
          "maxclass": "comment",
          "patching_rect": [
            335.0,
            84.0,
            45.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "liquid",
          "presentation": 1,
          "presentation_rect": [
            335.0,
            84.0,
            45.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_21",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl liquid0"
        }
      },
      {
        "box": {
          "id": "h-c0",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            111.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "compound",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            111.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mC0",
          "maxclass": "umenu",
          "patching_rect": [
            80.0,
            110.0,
            190.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            80.0,
            110.0,
            190.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_22",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick compound0"
        }
      },
      {
        "box": {
          "id": "tb_23",
          "maxclass": "textbutton",
          "patching_rect": [
            274.0,
            110.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            274.0,
            110.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_24",
          "maxclass": "message",
          "patching_rect": [
            274.0,
            730.0,
            98.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice compound0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_25",
          "maxclass": "textbutton",
          "patching_rect": [
            318.0,
            110.0,
            62.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "invent",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            318.0,
            110.0,
            62.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_26",
          "maxclass": "message",
          "patching_rect": [
            318.0,
            730.0,
            84.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice invent0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-l0",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            137.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "look",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            137.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mL0",
          "maxclass": "umenu",
          "patching_rect": [
            80.0,
            136.0,
            190.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            80.0,
            136.0,
            190.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_27",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick look0"
        }
      },
      {
        "box": {
          "id": "tb_28",
          "maxclass": "textbutton",
          "patching_rect": [
            274.0,
            136.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            274.0,
            136.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_29",
          "maxclass": "message",
          "patching_rect": [
            274.0,
            730.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice look0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-m0",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            163.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "model",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            163.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mM0",
          "maxclass": "umenu",
          "patching_rect": [
            80.0,
            162.0,
            190.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            80.0,
            162.0,
            190.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_30",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick model0"
        }
      },
      {
        "box": {
          "id": "tb_31",
          "maxclass": "textbutton",
          "patching_rect": [
            274.0,
            162.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            274.0,
            162.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_32",
          "maxclass": "message",
          "patching_rect": [
            274.0,
            730.0,
            77.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice model0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-o0",
          "maxclass": "comment",
          "patching_rect": [
            342.0,
            163.0,
            34.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "file",
          "presentation": 1,
          "presentation_rect": [
            342.0,
            163.0,
            34.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mf_33",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            640.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend modelfile 0"
        }
      },
      {
        "box": {
          "id": "h-v00",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            190.0,
            62.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "density",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            190.0,
            62.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_34",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl density0"
        }
      },
      {
        "box": {
          "id": "h-v01",
          "maxclass": "comment",
          "patching_rect": [
            132.0,
            190.0,
            62.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "viscosity",
          "presentation": 1,
          "presentation_rect": [
            132.0,
            190.0,
            62.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_35",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl viscosity0"
        }
      },
      {
        "box": {
          "id": "h-v02",
          "maxclass": "comment",
          "patching_rect": [
            254.0,
            190.0,
            62.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "flow",
          "presentation": 1,
          "presentation_rect": [
            254.0,
            190.0,
            62.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_36",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl flow0"
        }
      },
      {
        "box": {
          "id": "h-l00",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "red",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_37",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl r0"
        }
      },
      {
        "box": {
          "id": "h-l01",
          "maxclass": "comment",
          "patching_rect": [
            63.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "green",
          "presentation": 1,
          "presentation_rect": [
            63.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_38",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl g0"
        }
      },
      {
        "box": {
          "id": "h-l02",
          "maxclass": "comment",
          "patching_rect": [
            116.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "blue",
          "presentation": 1,
          "presentation_rect": [
            116.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_39",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl b0"
        }
      },
      {
        "box": {
          "id": "h-l03",
          "maxclass": "comment",
          "patching_rect": [
            169.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "opacity",
          "presentation": 1,
          "presentation_rect": [
            169.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_40",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl op0"
        }
      },
      {
        "box": {
          "id": "h-l04",
          "maxclass": "comment",
          "patching_rect": [
            222.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "metal",
          "presentation": 1,
          "presentation_rect": [
            222.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_41",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl metal0"
        }
      },
      {
        "box": {
          "id": "h-l05",
          "maxclass": "comment",
          "patching_rect": [
            275.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "rough",
          "presentation": 1,
          "presentation_rect": [
            275.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_42",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl rough0"
        }
      },
      {
        "box": {
          "id": "h-l06",
          "maxclass": "comment",
          "patching_rect": [
            328.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "glow",
          "presentation": 1,
          "presentation_rect": [
            328.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_43",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl glow0"
        }
      },
      {
        "box": {
          "id": "h-f1",
          "maxclass": "comment",
          "patching_rect": [
            400.0,
            84.0,
            80.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "FLUID B",
          "presentation": 1,
          "presentation_rect": [
            400.0,
            84.0,
            80.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-lq1",
          "maxclass": "comment",
          "patching_rect": [
            725.0,
            84.0,
            45.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "liquid",
          "presentation": 1,
          "presentation_rect": [
            725.0,
            84.0,
            45.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_44",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl liquid1"
        }
      },
      {
        "box": {
          "id": "h-c1",
          "maxclass": "comment",
          "patching_rect": [
            400.0,
            111.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "compound",
          "presentation": 1,
          "presentation_rect": [
            400.0,
            111.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mC1",
          "maxclass": "umenu",
          "patching_rect": [
            470.0,
            110.0,
            190.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            470.0,
            110.0,
            190.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_45",
          "maxclass": "newobj",
          "patching_rect": [
            470.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick compound1"
        }
      },
      {
        "box": {
          "id": "tb_46",
          "maxclass": "textbutton",
          "patching_rect": [
            664.0,
            110.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            664.0,
            110.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_47",
          "maxclass": "message",
          "patching_rect": [
            664.0,
            730.0,
            98.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice compound1",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_48",
          "maxclass": "textbutton",
          "patching_rect": [
            708.0,
            110.0,
            62.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "invent",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            708.0,
            110.0,
            62.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_49",
          "maxclass": "message",
          "patching_rect": [
            708.0,
            730.0,
            84.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice invent1",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-l1",
          "maxclass": "comment",
          "patching_rect": [
            400.0,
            137.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "look",
          "presentation": 1,
          "presentation_rect": [
            400.0,
            137.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mL1",
          "maxclass": "umenu",
          "patching_rect": [
            470.0,
            136.0,
            190.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            470.0,
            136.0,
            190.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_50",
          "maxclass": "newobj",
          "patching_rect": [
            470.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick look1"
        }
      },
      {
        "box": {
          "id": "tb_51",
          "maxclass": "textbutton",
          "patching_rect": [
            664.0,
            136.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            664.0,
            136.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_52",
          "maxclass": "message",
          "patching_rect": [
            664.0,
            730.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice look1",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-m1",
          "maxclass": "comment",
          "patching_rect": [
            400.0,
            163.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "model",
          "presentation": 1,
          "presentation_rect": [
            400.0,
            163.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mM1",
          "maxclass": "umenu",
          "patching_rect": [
            470.0,
            162.0,
            190.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            470.0,
            162.0,
            190.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_53",
          "maxclass": "newobj",
          "patching_rect": [
            470.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick model1"
        }
      },
      {
        "box": {
          "id": "tb_54",
          "maxclass": "textbutton",
          "patching_rect": [
            664.0,
            162.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            664.0,
            162.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_55",
          "maxclass": "message",
          "patching_rect": [
            664.0,
            730.0,
            77.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice model1",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-o1",
          "maxclass": "comment",
          "patching_rect": [
            732.0,
            163.0,
            34.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "file",
          "presentation": 1,
          "presentation_rect": [
            732.0,
            163.0,
            34.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mf_56",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            640.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend modelfile 1"
        }
      },
      {
        "box": {
          "id": "h-v10",
          "maxclass": "comment",
          "patching_rect": [
            400.0,
            190.0,
            62.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "density",
          "presentation": 1,
          "presentation_rect": [
            400.0,
            190.0,
            62.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_57",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl density1"
        }
      },
      {
        "box": {
          "id": "h-v11",
          "maxclass": "comment",
          "patching_rect": [
            522.0,
            190.0,
            62.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "viscosity",
          "presentation": 1,
          "presentation_rect": [
            522.0,
            190.0,
            62.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_58",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl viscosity1"
        }
      },
      {
        "box": {
          "id": "h-v12",
          "maxclass": "comment",
          "patching_rect": [
            644.0,
            190.0,
            62.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "flow",
          "presentation": 1,
          "presentation_rect": [
            644.0,
            190.0,
            62.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_59",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl flow1"
        }
      },
      {
        "box": {
          "id": "h-l10",
          "maxclass": "comment",
          "patching_rect": [
            400.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "red",
          "presentation": 1,
          "presentation_rect": [
            400.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_60",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl r1"
        }
      },
      {
        "box": {
          "id": "h-l11",
          "maxclass": "comment",
          "patching_rect": [
            453.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "green",
          "presentation": 1,
          "presentation_rect": [
            453.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_61",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl g1"
        }
      },
      {
        "box": {
          "id": "h-l12",
          "maxclass": "comment",
          "patching_rect": [
            506.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "blue",
          "presentation": 1,
          "presentation_rect": [
            506.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_62",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl b1"
        }
      },
      {
        "box": {
          "id": "h-l13",
          "maxclass": "comment",
          "patching_rect": [
            559.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "opacity",
          "presentation": 1,
          "presentation_rect": [
            559.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_63",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl op1"
        }
      },
      {
        "box": {
          "id": "h-l14",
          "maxclass": "comment",
          "patching_rect": [
            612.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "metal",
          "presentation": 1,
          "presentation_rect": [
            612.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_64",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl metal1"
        }
      },
      {
        "box": {
          "id": "h-l15",
          "maxclass": "comment",
          "patching_rect": [
            665.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "rough",
          "presentation": 1,
          "presentation_rect": [
            665.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_65",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl rough1"
        }
      },
      {
        "box": {
          "id": "h-l16",
          "maxclass": "comment",
          "patching_rect": [
            718.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "glow",
          "presentation": 1,
          "presentation_rect": [
            718.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_66",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl glow1"
        }
      },
      {
        "box": {
          "id": "h-f2",
          "maxclass": "comment",
          "patching_rect": [
            790.0,
            84.0,
            80.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "FLUID C",
          "presentation": 1,
          "presentation_rect": [
            790.0,
            84.0,
            80.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-lq2",
          "maxclass": "comment",
          "patching_rect": [
            1115.0,
            84.0,
            45.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "liquid",
          "presentation": 1,
          "presentation_rect": [
            1115.0,
            84.0,
            45.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_67",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl liquid2"
        }
      },
      {
        "box": {
          "id": "h-c2",
          "maxclass": "comment",
          "patching_rect": [
            790.0,
            111.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "compound",
          "presentation": 1,
          "presentation_rect": [
            790.0,
            111.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mC2",
          "maxclass": "umenu",
          "patching_rect": [
            860.0,
            110.0,
            190.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            860.0,
            110.0,
            190.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_68",
          "maxclass": "newobj",
          "patching_rect": [
            860.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick compound2"
        }
      },
      {
        "box": {
          "id": "tb_69",
          "maxclass": "textbutton",
          "patching_rect": [
            1054.0,
            110.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1054.0,
            110.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_70",
          "maxclass": "message",
          "patching_rect": [
            1054.0,
            730.0,
            98.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice compound2",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_71",
          "maxclass": "textbutton",
          "patching_rect": [
            1098.0,
            110.0,
            62.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "invent",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1098.0,
            110.0,
            62.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_72",
          "maxclass": "message",
          "patching_rect": [
            1098.0,
            730.0,
            84.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice invent2",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-l2",
          "maxclass": "comment",
          "patching_rect": [
            790.0,
            137.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "look",
          "presentation": 1,
          "presentation_rect": [
            790.0,
            137.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mL2",
          "maxclass": "umenu",
          "patching_rect": [
            860.0,
            136.0,
            190.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            860.0,
            136.0,
            190.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_73",
          "maxclass": "newobj",
          "patching_rect": [
            860.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick look2"
        }
      },
      {
        "box": {
          "id": "tb_74",
          "maxclass": "textbutton",
          "patching_rect": [
            1054.0,
            136.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1054.0,
            136.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_75",
          "maxclass": "message",
          "patching_rect": [
            1054.0,
            730.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice look2",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-m2",
          "maxclass": "comment",
          "patching_rect": [
            790.0,
            163.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "model",
          "presentation": 1,
          "presentation_rect": [
            790.0,
            163.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mM2",
          "maxclass": "umenu",
          "patching_rect": [
            860.0,
            162.0,
            190.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            860.0,
            162.0,
            190.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_76",
          "maxclass": "newobj",
          "patching_rect": [
            860.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick model2"
        }
      },
      {
        "box": {
          "id": "tb_77",
          "maxclass": "textbutton",
          "patching_rect": [
            1054.0,
            162.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1054.0,
            162.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_78",
          "maxclass": "message",
          "patching_rect": [
            1054.0,
            730.0,
            77.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice model2",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-o2",
          "maxclass": "comment",
          "patching_rect": [
            1122.0,
            163.0,
            34.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "file",
          "presentation": 1,
          "presentation_rect": [
            1122.0,
            163.0,
            34.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mf_79",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            640.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend modelfile 2"
        }
      },
      {
        "box": {
          "id": "h-v20",
          "maxclass": "comment",
          "patching_rect": [
            790.0,
            190.0,
            62.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "density",
          "presentation": 1,
          "presentation_rect": [
            790.0,
            190.0,
            62.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_80",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl density2"
        }
      },
      {
        "box": {
          "id": "h-v21",
          "maxclass": "comment",
          "patching_rect": [
            912.0,
            190.0,
            62.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "viscosity",
          "presentation": 1,
          "presentation_rect": [
            912.0,
            190.0,
            62.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_81",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl viscosity2"
        }
      },
      {
        "box": {
          "id": "h-v22",
          "maxclass": "comment",
          "patching_rect": [
            1034.0,
            190.0,
            62.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "flow",
          "presentation": 1,
          "presentation_rect": [
            1034.0,
            190.0,
            62.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_82",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl flow2"
        }
      },
      {
        "box": {
          "id": "h-l20",
          "maxclass": "comment",
          "patching_rect": [
            790.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "red",
          "presentation": 1,
          "presentation_rect": [
            790.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_83",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl r2"
        }
      },
      {
        "box": {
          "id": "h-l21",
          "maxclass": "comment",
          "patching_rect": [
            843.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "green",
          "presentation": 1,
          "presentation_rect": [
            843.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_84",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl g2"
        }
      },
      {
        "box": {
          "id": "h-l22",
          "maxclass": "comment",
          "patching_rect": [
            896.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "blue",
          "presentation": 1,
          "presentation_rect": [
            896.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_85",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl b2"
        }
      },
      {
        "box": {
          "id": "h-l23",
          "maxclass": "comment",
          "patching_rect": [
            949.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "opacity",
          "presentation": 1,
          "presentation_rect": [
            949.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_86",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl op2"
        }
      },
      {
        "box": {
          "id": "h-l24",
          "maxclass": "comment",
          "patching_rect": [
            1002.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "metal",
          "presentation": 1,
          "presentation_rect": [
            1002.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_87",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl metal2"
        }
      },
      {
        "box": {
          "id": "h-l25",
          "maxclass": "comment",
          "patching_rect": [
            1055.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "rough",
          "presentation": 1,
          "presentation_rect": [
            1055.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_88",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl rough2"
        }
      },
      {
        "box": {
          "id": "h-l26",
          "maxclass": "comment",
          "patching_rect": [
            1108.0,
            214.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "glow",
          "presentation": 1,
          "presentation_rect": [
            1108.0,
            214.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_89",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl glow2"
        }
      },
      {
        "box": {
          "id": "h-mv",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            270.0,
            90.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "MOVEMENT",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            270.0,
            90.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-mAg",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            292.0,
            80.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "agitator",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            292.0,
            80.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mAg",
          "maxclass": "umenu",
          "patching_rect": [
            10.0,
            312.0,
            135.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            10.0,
            312.0,
            135.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_90",
          "maxclass": "newobj",
          "patching_rect": [
            10.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick agitator"
        }
      },
      {
        "box": {
          "id": "tb_91",
          "maxclass": "textbutton",
          "patching_rect": [
            149.0,
            312.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            149.0,
            312.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_92",
          "maxclass": "message",
          "patching_rect": [
            149.0,
            730.0,
            91.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice agitator",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-mFo",
          "maxclass": "comment",
          "patching_rect": [
            200.0,
            292.0,
            80.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "force",
          "presentation": 1,
          "presentation_rect": [
            200.0,
            292.0,
            80.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mFo",
          "maxclass": "umenu",
          "patching_rect": [
            200.0,
            312.0,
            135.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            200.0,
            312.0,
            135.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_93",
          "maxclass": "newobj",
          "patching_rect": [
            200.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick force"
        }
      },
      {
        "box": {
          "id": "tb_94",
          "maxclass": "textbutton",
          "patching_rect": [
            339.0,
            312.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            339.0,
            312.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_95",
          "maxclass": "message",
          "patching_rect": [
            339.0,
            730.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice force",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-mGr",
          "maxclass": "comment",
          "patching_rect": [
            390.0,
            292.0,
            80.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "gravity",
          "presentation": 1,
          "presentation_rect": [
            390.0,
            292.0,
            80.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mGr",
          "maxclass": "umenu",
          "patching_rect": [
            390.0,
            312.0,
            135.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            390.0,
            312.0,
            135.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_96",
          "maxclass": "newobj",
          "patching_rect": [
            390.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick gravity"
        }
      },
      {
        "box": {
          "id": "tb_97",
          "maxclass": "textbutton",
          "patching_rect": [
            529.0,
            312.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            529.0,
            312.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_98",
          "maxclass": "message",
          "patching_rect": [
            529.0,
            730.0,
            84.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice gravity",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-mPo",
          "maxclass": "comment",
          "patching_rect": [
            580.0,
            292.0,
            80.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "pour",
          "presentation": 1,
          "presentation_rect": [
            580.0,
            292.0,
            80.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mPo",
          "maxclass": "umenu",
          "patching_rect": [
            580.0,
            312.0,
            135.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            580.0,
            312.0,
            135.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_99",
          "maxclass": "newobj",
          "patching_rect": [
            580.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick pour"
        }
      },
      {
        "box": {
          "id": "tb_100",
          "maxclass": "textbutton",
          "patching_rect": [
            719.0,
            312.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            719.0,
            312.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_101",
          "maxclass": "message",
          "patching_rect": [
            719.0,
            730.0,
            63.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice pour",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-mBo",
          "maxclass": "comment",
          "patching_rect": [
            770.0,
            292.0,
            80.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "bodies",
          "presentation": 1,
          "presentation_rect": [
            770.0,
            292.0,
            80.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mBo",
          "maxclass": "umenu",
          "patching_rect": [
            770.0,
            312.0,
            135.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            770.0,
            312.0,
            135.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_102",
          "maxclass": "newobj",
          "patching_rect": [
            770.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick bodies"
        }
      },
      {
        "box": {
          "id": "tb_103",
          "maxclass": "textbutton",
          "patching_rect": [
            909.0,
            312.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            909.0,
            312.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_104",
          "maxclass": "message",
          "patching_rect": [
            909.0,
            730.0,
            77.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice bodies",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-mCam",
          "maxclass": "comment",
          "patching_rect": [
            960.0,
            292.0,
            80.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "camera",
          "presentation": 1,
          "presentation_rect": [
            960.0,
            292.0,
            80.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mCam",
          "maxclass": "umenu",
          "patching_rect": [
            960.0,
            312.0,
            135.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            960.0,
            312.0,
            135.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_105",
          "maxclass": "newobj",
          "patching_rect": [
            960.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick camera"
        }
      },
      {
        "box": {
          "id": "tb_106",
          "maxclass": "textbutton",
          "patching_rect": [
            1099.0,
            312.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1099.0,
            312.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_107",
          "maxclass": "message",
          "patching_rect": [
            1099.0,
            730.0,
            77.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice camera",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-is",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            350.0,
            100.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "ISOSURFACE",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            350.0,
            100.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mIso",
          "maxclass": "umenu",
          "patching_rect": [
            10.0,
            390.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            10.0,
            390.0,
            100.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_108",
          "maxclass": "newobj",
          "patching_rect": [
            10.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick iso"
        }
      },
      {
        "box": {
          "id": "tb_109",
          "maxclass": "textbutton",
          "patching_rect": [
            114.0,
            390.0,
            40.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            114.0,
            390.0,
            40.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_110",
          "maxclass": "message",
          "patching_rect": [
            114.0,
            730.0,
            56.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dice iso",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-ip",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            370.0,
            60.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "preset",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            370.0,
            60.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-ish",
          "maxclass": "comment",
          "patching_rect": [
            170.0,
            370.0,
            40.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "show",
          "presentation": 1,
          "presentation_rect": [
            170.0,
            370.0,
            40.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-ib",
          "maxclass": "comment",
          "patching_rect": [
            215.0,
            370.0,
            50.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "blend",
          "presentation": 1,
          "presentation_rect": [
            215.0,
            370.0,
            50.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-isoA",
          "maxclass": "comment",
          "patching_rect": [
            330.0,
            370.0,
            55.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "opacity",
          "presentation": 1,
          "presentation_rect": [
            330.0,
            370.0,
            55.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-isoL",
          "maxclass": "comment",
          "patching_rect": [
            392.0,
            370.0,
            55.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "level",
          "presentation": 1,
          "presentation_rect": [
            392.0,
            370.0,
            55.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-isoR",
          "maxclass": "comment",
          "patching_rect": [
            454.0,
            370.0,
            55.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "red",
          "presentation": 1,
          "presentation_rect": [
            454.0,
            370.0,
            55.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-isoGn",
          "maxclass": "comment",
          "patching_rect": [
            516.0,
            370.0,
            55.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "green",
          "presentation": 1,
          "presentation_rect": [
            516.0,
            370.0,
            55.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-isoB",
          "maxclass": "comment",
          "patching_rect": [
            578.0,
            370.0,
            55.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "blue",
          "presentation": 1,
          "presentation_rect": [
            578.0,
            370.0,
            55.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-isd",
          "maxclass": "comment",
          "patching_rect": [
            645.0,
            370.0,
            45.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "depth",
          "presentation": 1,
          "presentation_rect": [
            645.0,
            370.0,
            45.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-isw",
          "maxclass": "comment",
          "patching_rect": [
            695.0,
            370.0,
            40.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "wire",
          "presentation": 1,
          "presentation_rect": [
            695.0,
            370.0,
            40.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_111",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl isoA"
        }
      },
      {
        "box": {
          "id": "fd_112",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl isoL"
        }
      },
      {
        "box": {
          "id": "fd_113",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl isoR"
        }
      },
      {
        "box": {
          "id": "fd_114",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl isoGn"
        }
      },
      {
        "box": {
          "id": "fd_115",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl isoB"
        }
      },
      {
        "box": {
          "id": "fd_116",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl blendm"
        }
      },
      {
        "box": {
          "id": "fd_117",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl isoD"
        }
      },
      {
        "box": {
          "id": "fd_118",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl isoW"
        }
      },
      {
        "box": {
          "id": "h-ls",
          "maxclass": "comment",
          "patching_rect": [
            760.0,
            350.0,
            130.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "LIQUID SURFACES",
          "presentation": 1,
          "presentation_rect": [
            760.0,
            350.0,
            130.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-bx",
          "maxclass": "comment",
          "patching_rect": [
            760.0,
            370.0,
            70.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "brightness",
          "presentation": 1,
          "presentation_rect": [
            760.0,
            370.0,
            70.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-sn",
          "maxclass": "comment",
          "patching_rect": [
            835.0,
            370.0,
            50.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "shine",
          "presentation": 1,
          "presentation_rect": [
            835.0,
            370.0,
            50.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-vw",
          "maxclass": "comment",
          "patching_rect": [
            910.0,
            370.0,
            40.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "view",
          "presentation": 1,
          "presentation_rect": [
            910.0,
            370.0,
            40.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-hd",
          "maxclass": "comment",
          "patching_rect": [
            1190.0,
            48.0,
            170.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "HAND (drag in the pad)",
          "presentation": 1,
          "presentation_rect": [
            1190.0,
            48.0,
            170.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-lift",
          "maxclass": "comment",
          "patching_rect": [
            1190.0,
            218.0,
            30.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "lift",
          "presentation": 1,
          "presentation_rect": [
            1190.0,
            218.0,
            30.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-cm",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            424.0,
            80.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "CAMERA",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            424.0,
            80.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-cdist",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            444.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "distance",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            444.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "cdist",
          "maxclass": "flonum",
          "patching_rect": [
            10.0,
            464.0,
            62.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            10.0,
            464.0,
            62.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_119",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl cdist"
        }
      },
      {
        "box": {
          "id": "h-chgt",
          "maxclass": "comment",
          "patching_rect": [
            84.0,
            444.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "height",
          "presentation": 1,
          "presentation_rect": [
            84.0,
            444.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "chgt",
          "maxclass": "flonum",
          "patching_rect": [
            84.0,
            464.0,
            62.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            84.0,
            464.0,
            62.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_120",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl chgt"
        }
      },
      {
        "box": {
          "id": "h-cang",
          "maxclass": "comment",
          "patching_rect": [
            158.0,
            444.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "angle",
          "presentation": 1,
          "presentation_rect": [
            158.0,
            444.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "cang",
          "maxclass": "flonum",
          "patching_rect": [
            158.0,
            464.0,
            62.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            158.0,
            464.0,
            62.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_121",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl cang"
        }
      },
      {
        "box": {
          "id": "h-cspin",
          "maxclass": "comment",
          "patching_rect": [
            232.0,
            444.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "spin",
          "presentation": 1,
          "presentation_rect": [
            232.0,
            444.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "cspin",
          "maxclass": "flonum",
          "patching_rect": [
            232.0,
            464.0,
            62.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            232.0,
            464.0,
            62.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_122",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl cspin"
        }
      },
      {
        "box": {
          "id": "h-caim",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            488.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "aim height",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            488.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "caim",
          "maxclass": "flonum",
          "patching_rect": [
            10.0,
            508.0,
            62.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            10.0,
            508.0,
            62.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_123",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl caim"
        }
      },
      {
        "box": {
          "id": "h-clens",
          "maxclass": "comment",
          "patching_rect": [
            84.0,
            488.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "lens",
          "presentation": 1,
          "presentation_rect": [
            84.0,
            488.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "clens",
          "maxclass": "flonum",
          "patching_rect": [
            84.0,
            508.0,
            62.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            84.0,
            508.0,
            62.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_124",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl clens"
        }
      },
      {
        "box": {
          "id": "h-cshake",
          "maxclass": "comment",
          "patching_rect": [
            158.0,
            488.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "shake",
          "presentation": 1,
          "presentation_rect": [
            158.0,
            488.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "cshake",
          "maxclass": "flonum",
          "patching_rect": [
            158.0,
            508.0,
            62.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            158.0,
            508.0,
            62.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_125",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl cshake"
        }
      },
      {
        "box": {
          "id": "h-cglide",
          "maxclass": "comment",
          "patching_rect": [
            232.0,
            488.0,
            68.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "glide s",
          "presentation": 1,
          "presentation_rect": [
            232.0,
            488.0,
            68.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "cglide",
          "maxclass": "flonum",
          "patching_rect": [
            232.0,
            508.0,
            62.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            232.0,
            508.0,
            62.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_126",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl cglide"
        }
      },
      {
        "box": {
          "id": "cpad",
          "maxclass": "pictslider",
          "patching_rect": [
            312.0,
            446.0,
            82.0,
            82.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "int",
            "int"
          ],
          "presentation": 1,
          "presentation_rect": [
            312.0,
            446.0,
            82.0,
            82.0
          ]
        }
      },
      {
        "box": {
          "id": "h-cpad",
          "maxclass": "comment",
          "patching_rect": [
            312.0,
            424.0,
            90.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "drag to look",
          "presentation": 1,
          "presentation_rect": [
            312.0,
            424.0,
            90.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "cpk",
          "maxclass": "newobj",
          "patching_rect": [
            312.0,
            790.0,
            60.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 0 0"
        }
      },
      {
        "box": {
          "id": "cpd",
          "maxclass": "newobj",
          "patching_rect": [
            380.0,
            790.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend camdrag"
        }
      },
      {
        "box": {
          "id": "h-tl",
          "maxclass": "comment",
          "patching_rect": [
            430.0,
            424.0,
            90.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "TIMELINE",
          "presentation": 1,
          "presentation_rect": [
            430.0,
            424.0,
            90.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "eOn",
          "maxclass": "toggle",
          "patching_rect": [
            430.0,
            446.0,
            22.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            430.0,
            446.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "h-eOn",
          "maxclass": "comment",
          "patching_rect": [
            455.0,
            448.0,
            64.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "play events",
          "presentation": 1,
          "presentation_rect": [
            455.0,
            448.0,
            64.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_127",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl eOn"
        }
      },
      {
        "box": {
          "id": "eRec",
          "maxclass": "toggle",
          "patching_rect": [
            545.0,
            446.0,
            22.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            545.0,
            446.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "h-eRec",
          "maxclass": "comment",
          "patching_rect": [
            570.0,
            448.0,
            64.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "record",
          "presentation": 1,
          "presentation_rect": [
            570.0,
            448.0,
            64.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_128",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl eRec"
        }
      },
      {
        "box": {
          "id": "h-eLoop",
          "maxclass": "comment",
          "patching_rect": [
            640.0,
            448.0,
            90.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "loop every (s)",
          "presentation": 1,
          "presentation_rect": [
            640.0,
            448.0,
            90.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "eLoop",
          "maxclass": "flonum",
          "patching_rect": [
            732.0,
            446.0,
            55.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            732.0,
            446.0,
            55.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_129",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl eLoop"
        }
      },
      {
        "box": {
          "id": "h-eClk",
          "maxclass": "comment",
          "patching_rect": [
            805.0,
            448.0,
            40.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "clock",
          "presentation": 1,
          "presentation_rect": [
            805.0,
            448.0,
            40.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "eClk",
          "maxclass": "flonum",
          "patching_rect": [
            848.0,
            446.0,
            55.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            848.0,
            446.0,
            55.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "h-eAt",
          "maxclass": "comment",
          "patching_rect": [
            430.0,
            478.0,
            40.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "at (s)",
          "presentation": 1,
          "presentation_rect": [
            430.0,
            478.0,
            40.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "eAt",
          "maxclass": "flonum",
          "patching_rect": [
            472.0,
            476.0,
            55.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            472.0,
            476.0,
            55.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_130",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl eAt"
        }
      },
      {
        "box": {
          "id": "mWhat",
          "maxclass": "umenu",
          "patching_rect": [
            535.0,
            476.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            535.0,
            476.0,
            110.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_131",
          "maxclass": "newobj",
          "patching_rect": [
            535.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick what"
        }
      },
      {
        "box": {
          "id": "mVal",
          "maxclass": "umenu",
          "patching_rect": [
            650.0,
            476.0,
            190.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            650.0,
            476.0,
            190.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_132",
          "maxclass": "newobj",
          "patching_rect": [
            650.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick value"
        }
      },
      {
        "box": {
          "id": "tb_133",
          "maxclass": "textbutton",
          "patching_rect": [
            845.0,
            476.0,
            45.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "add",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            845.0,
            476.0,
            45.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_134",
          "maxclass": "message",
          "patching_rect": [
            845.0,
            760.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "event add",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_135",
          "maxclass": "textbutton",
          "patching_rect": [
            894.0,
            476.0,
            70.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "add now",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            894.0,
            476.0,
            70.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_136",
          "maxclass": "message",
          "patching_rect": [
            894.0,
            760.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "event now",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-ev",
          "maxclass": "comment",
          "patching_rect": [
            430.0,
            508.0,
            45.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "events",
          "presentation": 1,
          "presentation_rect": [
            430.0,
            508.0,
            45.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mEv",
          "maxclass": "umenu",
          "patching_rect": [
            478.0,
            506.0,
            362.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            478.0,
            506.0,
            362.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_137",
          "maxclass": "newobj",
          "patching_rect": [
            478.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick event"
        }
      },
      {
        "box": {
          "id": "tb_138",
          "maxclass": "textbutton",
          "patching_rect": [
            845.0,
            506.0,
            55.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "delete",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            845.0,
            506.0,
            55.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_139",
          "maxclass": "message",
          "patching_rect": [
            845.0,
            760.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "event delete",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_140",
          "maxclass": "textbutton",
          "patching_rect": [
            904.0,
            506.0,
            50.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "clear",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            904.0,
            506.0,
            50.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_141",
          "maxclass": "message",
          "patching_rect": [
            904.0,
            760.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "event clear",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_142",
          "maxclass": "textbutton",
          "patching_rect": [
            958.0,
            506.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll timeline",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            958.0,
            506.0,
            90.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_143",
          "maxclass": "message",
          "patching_rect": [
            958.0,
            760.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "event roll",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "om0",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2600.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx0"
        }
      },
      {
        "box": {
          "id": "om1",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2626.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx1"
        }
      },
      {
        "box": {
          "id": "om2",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2652.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx2"
        }
      },
      {
        "box": {
          "id": "om3",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2678.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx3"
        }
      },
      {
        "box": {
          "id": "om4",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2704.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx4"
        }
      },
      {
        "box": {
          "id": "om5",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2730.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx5"
        }
      },
      {
        "box": {
          "id": "om6",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2756.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx6"
        }
      },
      {
        "box": {
          "id": "om7",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2782.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx7"
        }
      },
      {
        "box": {
          "id": "om8",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2808.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx8"
        }
      },
      {
        "box": {
          "id": "om9",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2834.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx9"
        }
      },
      {
        "box": {
          "id": "om10",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2860.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx10"
        }
      },
      {
        "box": {
          "id": "om11",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2886.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx11"
        }
      },
      {
        "box": {
          "id": "om12",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2912.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx12"
        }
      },
      {
        "box": {
          "id": "om13",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2938.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx13"
        }
      },
      {
        "box": {
          "id": "om14",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2964.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx14"
        }
      },
      {
        "box": {
          "id": "om15",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2990.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx15"
        }
      },
      {
        "box": {
          "id": "om16",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            3016.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx16"
        }
      },
      {
        "box": {
          "id": "om17",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            3042.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx17"
        }
      },
      {
        "box": {
          "id": "om18",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            3068.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx18"
        }
      },
      {
        "box": {
          "id": "om19",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            3094.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx19"
        }
      },
      {
        "box": {
          "id": "om20",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            3120.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx20"
        }
      },
      {
        "box": {
          "id": "om21",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            3146.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx21"
        }
      },
      {
        "box": {
          "id": "om22",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            3172.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx22"
        }
      },
      {
        "box": {
          "id": "om23",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            3198.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0 @texture fc_tx23"
        }
      },
      {
        "box": {
          "id": "os0",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2600.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os1",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2626.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os2",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2652.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os3",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2678.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os4",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2704.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os5",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2730.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os6",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2756.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os7",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2782.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os8",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2808.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os9",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2834.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os10",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2860.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os11",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2886.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os12",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2912.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os13",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2938.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os14",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2964.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os15",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            2990.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os16",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            3016.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os17",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            3042.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os18",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            3068.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os19",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            3094.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os20",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            3120.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os21",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            3146.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os22",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            3172.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "os23",
          "maxclass": "newobj",
          "patching_rect": [
            640.0,
            3198.0,
            600.0,
            22.0
          ],
          "numinlets": 9,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 @blend_enable 1 @depth_enable 1 @layer 12 @enable 0"
        }
      },
      {
        "box": {
          "id": "h-dr",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            540.0,
            130.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "OBJECT DROPPER",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            540.0,
            130.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-mObj",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            560.0,
            60.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "object",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            560.0,
            60.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mObj",
          "maxclass": "umenu",
          "patching_rect": [
            10.0,
            580.0,
            140.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            10.0,
            580.0,
            140.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_144",
          "maxclass": "newobj",
          "patching_rect": [
            10.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick object"
        }
      },
      {
        "box": {
          "id": "h-dx",
          "maxclass": "comment",
          "patching_rect": [
            160.0,
            560.0,
            58.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "x",
          "presentation": 1,
          "presentation_rect": [
            160.0,
            560.0,
            58.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "dx",
          "maxclass": "flonum",
          "patching_rect": [
            160.0,
            580.0,
            52.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            160.0,
            580.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_145",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl dx"
        }
      },
      {
        "box": {
          "id": "h-dz",
          "maxclass": "comment",
          "patching_rect": [
            222.0,
            560.0,
            58.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "z",
          "presentation": 1,
          "presentation_rect": [
            222.0,
            560.0,
            58.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "dz",
          "maxclass": "flonum",
          "patching_rect": [
            222.0,
            580.0,
            52.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            222.0,
            580.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_146",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl dz"
        }
      },
      {
        "box": {
          "id": "h-dlift",
          "maxclass": "comment",
          "patching_rect": [
            284.0,
            560.0,
            58.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "lift",
          "presentation": 1,
          "presentation_rect": [
            284.0,
            560.0,
            58.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "dlift",
          "maxclass": "flonum",
          "patching_rect": [
            284.0,
            580.0,
            52.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            284.0,
            580.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_147",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl dlift"
        }
      },
      {
        "box": {
          "id": "h-dsize",
          "maxclass": "comment",
          "patching_rect": [
            346.0,
            560.0,
            58.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "size",
          "presentation": 1,
          "presentation_rect": [
            346.0,
            560.0,
            58.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "dsize",
          "maxclass": "flonum",
          "patching_rect": [
            346.0,
            580.0,
            52.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            346.0,
            580.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_148",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl dsize"
        }
      },
      {
        "box": {
          "id": "h-dyaw",
          "maxclass": "comment",
          "patching_rect": [
            408.0,
            560.0,
            58.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "turn",
          "presentation": 1,
          "presentation_rect": [
            408.0,
            560.0,
            58.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "dyaw",
          "maxclass": "flonum",
          "patching_rect": [
            408.0,
            580.0,
            52.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            408.0,
            580.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_149",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl dyaw"
        }
      },
      {
        "box": {
          "id": "h-dpitch",
          "maxclass": "comment",
          "patching_rect": [
            470.0,
            560.0,
            58.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "tip",
          "presentation": 1,
          "presentation_rect": [
            470.0,
            560.0,
            58.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "dpitch",
          "maxclass": "flonum",
          "patching_rect": [
            470.0,
            580.0,
            52.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            470.0,
            580.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_150",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl dpitch"
        }
      },
      {
        "box": {
          "id": "h-droll",
          "maxclass": "comment",
          "patching_rect": [
            532.0,
            560.0,
            58.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "roll",
          "presentation": 1,
          "presentation_rect": [
            532.0,
            560.0,
            58.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "droll",
          "maxclass": "flonum",
          "patching_rect": [
            532.0,
            580.0,
            52.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            532.0,
            580.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_151",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl droll"
        }
      },
      {
        "box": {
          "id": "h-dspin",
          "maxclass": "comment",
          "patching_rect": [
            594.0,
            560.0,
            58.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "spin x",
          "presentation": 1,
          "presentation_rect": [
            594.0,
            560.0,
            58.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "dspin",
          "maxclass": "flonum",
          "patching_rect": [
            594.0,
            580.0,
            52.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            594.0,
            580.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_152",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl dspin"
        }
      },
      {
        "box": {
          "id": "dfall",
          "maxclass": "toggle",
          "patching_rect": [
            660.0,
            580.0,
            22.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            660.0,
            580.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "h-dfall",
          "maxclass": "comment",
          "patching_rect": [
            685.0,
            582.0,
            64.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fall in",
          "presentation": 1,
          "presentation_rect": [
            685.0,
            582.0,
            64.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_153",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl dfall"
        }
      },
      {
        "box": {
          "id": "ppad",
          "maxclass": "pictslider",
          "patching_rect": [
            780.0,
            562.0,
            78.0,
            78.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "int",
            "int"
          ],
          "presentation": 1,
          "presentation_rect": [
            780.0,
            562.0,
            78.0,
            78.0
          ]
        }
      },
      {
        "box": {
          "id": "h-ppad",
          "maxclass": "comment",
          "patching_rect": [
            780.0,
            540.0,
            90.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "drag: x / z",
          "presentation": 1,
          "presentation_rect": [
            780.0,
            540.0,
            90.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "ppk",
          "maxclass": "newobj",
          "patching_rect": [
            750.0,
            830.0,
            60.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pak 0 0"
        }
      },
      {
        "box": {
          "id": "ppd",
          "maxclass": "newobj",
          "patching_rect": [
            820.0,
            830.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend propdrag"
        }
      },
      {
        "box": {
          "id": "tb_154",
          "maxclass": "textbutton",
          "patching_rect": [
            10.0,
            614.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "DROP",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            10.0,
            614.0,
            60.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_155",
          "maxclass": "message",
          "patching_rect": [
            10.0,
            860.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prop drop",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_156",
          "maxclass": "textbutton",
          "patching_rect": [
            76.0,
            614.0,
            80.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "roll object",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            76.0,
            614.0,
            80.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_157",
          "maxclass": "message",
          "patching_rect": [
            76.0,
            860.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prop roll",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_158",
          "maxclass": "textbutton",
          "patching_rect": [
            162.0,
            614.0,
            70.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "load model",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            162.0,
            614.0,
            70.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "objb",
          "maxclass": "newobj",
          "patching_rect": [
            162.0,
            890.0,
            30.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "t b"
        }
      },
      {
        "box": {
          "id": "objd",
          "maxclass": "newobj",
          "patching_rect": [
            200.0,
            890.0,
            75.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "text": "opendialog"
        }
      },
      {
        "box": {
          "id": "objp",
          "maxclass": "newobj",
          "patching_rect": [
            285.0,
            890.0,
            100.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend objfile"
        }
      },
      {
        "box": {
          "id": "h-pl",
          "maxclass": "comment",
          "patching_rect": [
            246.0,
            616.0,
            50.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "placed",
          "presentation": 1,
          "presentation_rect": [
            246.0,
            616.0,
            50.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mPlaced",
          "maxclass": "umenu",
          "patching_rect": [
            298.0,
            614.0,
            190.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            298.0,
            614.0,
            190.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_159",
          "maxclass": "newobj",
          "patching_rect": [
            298.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick placed"
        }
      },
      {
        "box": {
          "id": "tb_160",
          "maxclass": "textbutton",
          "patching_rect": [
            494.0,
            614.0,
            130.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "move to these values",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            494.0,
            614.0,
            130.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_161",
          "maxclass": "message",
          "patching_rect": [
            494.0,
            860.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prop move",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_162",
          "maxclass": "textbutton",
          "patching_rect": [
            630.0,
            614.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "remove",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            630.0,
            614.0,
            60.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_163",
          "maxclass": "message",
          "patching_rect": [
            630.0,
            860.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prop remove",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_164",
          "maxclass": "textbutton",
          "patching_rect": [
            696.0,
            614.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "clear all",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            696.0,
            614.0,
            60.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_165",
          "maxclass": "message",
          "patching_rect": [
            696.0,
            860.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prop clear",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "h-opacity",
          "maxclass": "comment",
          "patching_rect": [
            880.0,
            560.0,
            90.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "object opacity",
          "presentation": 1,
          "presentation_rect": [
            880.0,
            560.0,
            90.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "opacity",
          "maxclass": "flonum",
          "patching_rect": [
            880.0,
            580.0,
            55.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            880.0,
            580.0,
            55.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_166",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl opacity"
        }
      },
      {
        "box": {
          "id": "g3",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2900.0,
            640.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.gridshape multi_world @name shape_gas @shape sphere @dim 6 5 @automatic 0 @lighting_enable 0 @blend_enable 1 @color 0.85 0.92 1. 0.3"
        }
      },
      {
        "box": {
          "id": "m3",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            2930.0,
            560.0,
            22.0
          ],
          "numinlets": 3,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.multiple multi_world 3 @targetname shape_gas @glparams position rotate scale @blend_enable 1 @depth_enable 0 @layer 8"
        }
      },
      {
        "box": {
          "id": "h-fx",
          "maxclass": "comment",
          "patching_rect": [
            990.0,
            540.0,
            190.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "DISSOLVE the placed object",
          "presentation": 1,
          "presentation_rect": [
            990.0,
            540.0,
            190.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-mInto",
          "maxclass": "comment",
          "patching_rect": [
            990.0,
            560.0,
            70.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "melt into",
          "presentation": 1,
          "presentation_rect": [
            990.0,
            560.0,
            70.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "mInto",
          "maxclass": "umenu",
          "patching_rect": [
            990.0,
            580.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "int",
            "",
            ""
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            990.0,
            580.0,
            90.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "pk_167",
          "maxclass": "newobj",
          "patching_rect": [
            990.0,
            700.0,
            110.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pick into"
        }
      },
      {
        "box": {
          "id": "h-fxdur",
          "maxclass": "comment",
          "patching_rect": [
            1086.0,
            560.0,
            62.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "over (s)",
          "presentation": 1,
          "presentation_rect": [
            1086.0,
            560.0,
            62.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fxdur",
          "maxclass": "flonum",
          "patching_rect": [
            1086.0,
            580.0,
            56.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1086.0,
            580.0,
            56.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_168",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl fxdur"
        }
      },
      {
        "box": {
          "id": "h-fxamt",
          "maxclass": "comment",
          "patching_rect": [
            1150.0,
            560.0,
            70.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "particles",
          "presentation": 1,
          "presentation_rect": [
            1150.0,
            560.0,
            70.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fxamt",
          "maxclass": "flonum",
          "patching_rect": [
            1150.0,
            580.0,
            64.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1150.0,
            580.0,
            64.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_169",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl fxamt"
        }
      },
      {
        "box": {
          "id": "tb_170",
          "maxclass": "textbutton",
          "patching_rect": [
            990.0,
            614.0,
            60.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "melt",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            990.0,
            614.0,
            60.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_171",
          "maxclass": "message",
          "patching_rect": [
            990.0,
            2960.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fx melt",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_172",
          "maxclass": "textbutton",
          "patching_rect": [
            1056.0,
            614.0,
            80.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "evaporate",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1056.0,
            614.0,
            80.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_173",
          "maxclass": "message",
          "patching_rect": [
            1056.0,
            2960.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fx evaporate",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tb_174",
          "maxclass": "textbutton",
          "patching_rect": [
            1142.0,
            614.0,
            80.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 3,
          "outlettype": [
            "",
            "",
            "int"
          ],
          "text": "condense",
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            1142.0,
            614.0,
            80.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "tm_175",
          "maxclass": "message",
          "patching_rect": [
            1142.0,
            2960.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fx condense",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "dphys",
          "maxclass": "toggle",
          "patching_rect": [
            10.0,
            646.0,
            22.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            10.0,
            646.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "h-dphys",
          "maxclass": "comment",
          "patching_rect": [
            35.0,
            648.0,
            64.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "physical",
          "presentation": 1,
          "presentation_rect": [
            35.0,
            648.0,
            64.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_176",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl dphys"
        }
      },
      {
        "box": {
          "id": "h-dweight",
          "maxclass": "comment",
          "patching_rect": [
            108.0,
            648.0,
            140.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "weight (under 1 floats)",
          "presentation": 1,
          "presentation_rect": [
            108.0,
            648.0,
            140.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "dweight",
          "maxclass": "flonum",
          "patching_rect": [
            250.0,
            646.0,
            52.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            "bang"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            250.0,
            646.0,
            52.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_177",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl dweight"
        }
      },
      {
        "box": {
          "id": "dflip",
          "maxclass": "toggle",
          "patching_rect": [
            320.0,
            646.0,
            22.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0,
          "presentation": 1,
          "presentation_rect": [
            320.0,
            646.0,
            22.0,
            22.0
          ]
        }
      },
      {
        "box": {
          "id": "h-dflip",
          "maxclass": "comment",
          "patching_rect": [
            345.0,
            648.0,
            64.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "flip texture",
          "presentation": 1,
          "presentation_rect": [
            345.0,
            648.0,
            90.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_178",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl dflip"
        }
      },
      {
        "box": {
          "id": "tx0",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3000.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx0 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx1",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3026.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx1 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx2",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3052.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx2 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx3",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3078.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx3 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx4",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3104.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx4 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx5",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3130.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx5 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx6",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3156.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx6 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx7",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3182.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx7 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx8",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3208.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx8 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx9",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3234.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx9 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx10",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3260.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx10 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx11",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3286.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx11 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx12",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3312.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx12 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx13",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3338.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx13 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx14",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3364.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx14 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx15",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3390.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx15 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx16",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3416.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx16 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx17",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3442.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx17 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx18",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3468.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx18 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx19",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3494.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx19 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx20",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3520.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx20 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx21",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3546.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx21 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx22",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3572.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx22 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "tx23",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            3598.0,
            300.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "jit.gl.texture multi_world @name fc_tx23 @rectangle 0"
        }
      },
      {
        "box": {
          "id": "rpose",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            3000.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "",
            ""
          ],
          "text": "route pose"
        }
      },
      {
        "box": {
          "id": "ppose",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            3030.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend pose"
        }
      },
      {
        "box": {
          "id": "h-scr",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            680.0,
            60.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "SCREEN",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            680.0,
            60.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-scrwide",
          "maxclass": "comment",
          "patching_rect": [
            290.0,
            680.0,
            62.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "custom w",
          "presentation": 1,
          "presentation_rect": [
            290.0,
            680.0,
            62.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-scrhigh",
          "maxclass": "comment",
          "patching_rect": [
            424.0,
            680.0,
            16.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "h",
          "presentation": 1,
          "presentation_rect": [
            424.0,
            680.0,
            16.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-scrpreview",
          "maxclass": "comment",
          "patching_rect": [
            514.0,
            680.0,
            90.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "window max h",
          "presentation": 1,
          "presentation_rect": [
            514.0,
            680.0,
            90.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-scrdetail",
          "maxclass": "comment",
          "patching_rect": [
            678.0,
            680.0,
            44.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "detail",
          "presentation": 1,
          "presentation_rect": [
            678.0,
            680.0,
            44.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-scrF",
          "maxclass": "comment",
          "patching_rect": [
            812.0,
            680.0,
            70.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fullscreen",
          "presentation": 1,
          "presentation_rect": [
            812.0,
            680.0,
            70.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-ops",
          "maxclass": "comment",
          "patching_rect": [
            10.0,
            714.0,
            130.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "PARTICLE OPACITY",
          "presentation": 1,
          "presentation_rect": [
            10.0,
            714.0,
            130.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "h-op-s0",
          "maxclass": "comment",
          "patching_rect": [
            146.0,
            714.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluid A",
          "presentation": 1,
          "presentation_rect": [
            146.0,
            714.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "op-s0",
          "maxclass": "slider",
          "patching_rect": [
            200.0,
            714.0,
            160.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "parameter_enable": 0,
          "floatoutput": 1,
          "size": 1.0,
          "presentation": 1,
          "presentation_rect": [
            200.0,
            714.0,
            160.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "op-t0",
          "maxclass": "newobj",
          "patching_rect": [
            300.0,
            3300.0,
            80.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend set"
        }
      },
      {
        "box": {
          "id": "h-op-s1",
          "maxclass": "comment",
          "patching_rect": [
            376.0,
            714.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluid B",
          "presentation": 1,
          "presentation_rect": [
            376.0,
            714.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "op-s1",
          "maxclass": "slider",
          "patching_rect": [
            430.0,
            714.0,
            160.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "parameter_enable": 0,
          "floatoutput": 1,
          "size": 1.0,
          "presentation": 1,
          "presentation_rect": [
            430.0,
            714.0,
            160.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "op-t1",
          "maxclass": "newobj",
          "patching_rect": [
            400.0,
            3300.0,
            80.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend set"
        }
      },
      {
        "box": {
          "id": "h-op-s2",
          "maxclass": "comment",
          "patching_rect": [
            606.0,
            714.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluid C",
          "presentation": 1,
          "presentation_rect": [
            606.0,
            714.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "op-s2",
          "maxclass": "slider",
          "patching_rect": [
            660.0,
            714.0,
            160.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "parameter_enable": 0,
          "floatoutput": 1,
          "size": 1.0,
          "presentation": 1,
          "presentation_rect": [
            660.0,
            714.0,
            160.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "op-t2",
          "maxclass": "newobj",
          "patching_rect": [
            500.0,
            3300.0,
            80.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend set"
        }
      },
      {
        "box": {
          "id": "h-op-s3",
          "maxclass": "comment",
          "patching_rect": [
            836.0,
            714.0,
            52.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "vapour",
          "presentation": 1,
          "presentation_rect": [
            836.0,
            714.0,
            52.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "op-s3",
          "maxclass": "slider",
          "patching_rect": [
            890.0,
            714.0,
            160.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "parameter_enable": 0,
          "floatoutput": 1,
          "size": 1.0,
          "presentation": 1,
          "presentation_rect": [
            890.0,
            714.0,
            160.0,
            20.0
          ]
        }
      },
      {
        "box": {
          "id": "fd_179",
          "maxclass": "newobj",
          "patching_rect": [
            0.0,
            670.0,
            120.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "prepend ctl opv"
        }
      }
    ],
    "lines": [
      {
        "patchline": {
          "source": [
            "run",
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
            "lk0",
            0
          ],
          "destination": [
            "l00",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk0",
            1
          ],
          "destination": [
            "l01",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk0",
            2
          ],
          "destination": [
            "l02",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk0",
            3
          ],
          "destination": [
            "l03",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk0",
            4
          ],
          "destination": [
            "l04",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk0",
            5
          ],
          "destination": [
            "l05",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk0",
            6
          ],
          "destination": [
            "l06",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l00",
            0
          ],
          "destination": [
            "col0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l01",
            0
          ],
          "destination": [
            "col0",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l02",
            0
          ],
          "destination": [
            "col0",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l03",
            0
          ],
          "destination": [
            "col0",
            3
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "col0",
            0
          ],
          "destination": [
            "md0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "md0",
            0
          ],
          "destination": [
            "pbr0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "col0",
            0
          ],
          "destination": [
            "tn0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tn0",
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
            "col0",
            0
          ],
          "destination": [
            "em0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "em0",
            0
          ],
          "destination": [
            "ep0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ep0",
            0
          ],
          "destination": [
            "pbr0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l04",
            0
          ],
          "destination": [
            "me0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "me0",
            0
          ],
          "destination": [
            "pbr0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l04",
            0
          ],
          "destination": [
            "lv0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l05",
            0
          ],
          "destination": [
            "ro0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ro0",
            0
          ],
          "destination": [
            "pbr0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l05",
            0
          ],
          "destination": [
            "lv0",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l06",
            0
          ],
          "destination": [
            "gt0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "gt0",
            1
          ],
          "destination": [
            "em0",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "gt0",
            0
          ],
          "destination": [
            "col0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l06",
            0
          ],
          "destination": [
            "lv0",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lv0",
            0
          ],
          "destination": [
            "lp0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lp0",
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
            "l03",
            0
          ],
          "destination": [
            "lt0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lt0",
            0
          ],
          "destination": [
            "bl0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bl0",
            0
          ],
          "destination": [
            "m0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pbr0",
            0
          ],
          "destination": [
            "m0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sf0",
            0
          ],
          "destination": [
            "inv0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "inv0",
            0
          ],
          "destination": [
            "en0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "en0",
            0
          ],
          "destination": [
            "m0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sf0",
            0
          ],
          "destination": [
            "surf",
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
            "l10",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk1",
            1
          ],
          "destination": [
            "l11",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk1",
            2
          ],
          "destination": [
            "l12",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk1",
            3
          ],
          "destination": [
            "l13",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk1",
            4
          ],
          "destination": [
            "l14",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk1",
            5
          ],
          "destination": [
            "l15",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk1",
            6
          ],
          "destination": [
            "l16",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l10",
            0
          ],
          "destination": [
            "col1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l11",
            0
          ],
          "destination": [
            "col1",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l12",
            0
          ],
          "destination": [
            "col1",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l13",
            0
          ],
          "destination": [
            "col1",
            3
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "col1",
            0
          ],
          "destination": [
            "md1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "md1",
            0
          ],
          "destination": [
            "pbr1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "col1",
            0
          ],
          "destination": [
            "tn1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tn1",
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
            "col1",
            0
          ],
          "destination": [
            "em1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "em1",
            0
          ],
          "destination": [
            "ep1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ep1",
            0
          ],
          "destination": [
            "pbr1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l14",
            0
          ],
          "destination": [
            "me1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "me1",
            0
          ],
          "destination": [
            "pbr1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l14",
            0
          ],
          "destination": [
            "lv1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l15",
            0
          ],
          "destination": [
            "ro1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ro1",
            0
          ],
          "destination": [
            "pbr1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l15",
            0
          ],
          "destination": [
            "lv1",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l16",
            0
          ],
          "destination": [
            "gt1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "gt1",
            1
          ],
          "destination": [
            "em1",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "gt1",
            0
          ],
          "destination": [
            "col1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l16",
            0
          ],
          "destination": [
            "lv1",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lv1",
            0
          ],
          "destination": [
            "lp1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lp1",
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
            "l13",
            0
          ],
          "destination": [
            "lt1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lt1",
            0
          ],
          "destination": [
            "bl1",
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
            "m1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pbr1",
            0
          ],
          "destination": [
            "m1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sf1",
            0
          ],
          "destination": [
            "inv1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "inv1",
            0
          ],
          "destination": [
            "en1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "en1",
            0
          ],
          "destination": [
            "m1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sf1",
            0
          ],
          "destination": [
            "surf",
            1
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
            "l20",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk2",
            1
          ],
          "destination": [
            "l21",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk2",
            2
          ],
          "destination": [
            "l22",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk2",
            3
          ],
          "destination": [
            "l23",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk2",
            4
          ],
          "destination": [
            "l24",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk2",
            5
          ],
          "destination": [
            "l25",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lk2",
            6
          ],
          "destination": [
            "l26",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l20",
            0
          ],
          "destination": [
            "col2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l21",
            0
          ],
          "destination": [
            "col2",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l22",
            0
          ],
          "destination": [
            "col2",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l23",
            0
          ],
          "destination": [
            "col2",
            3
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "col2",
            0
          ],
          "destination": [
            "md2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "md2",
            0
          ],
          "destination": [
            "pbr2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "col2",
            0
          ],
          "destination": [
            "tn2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tn2",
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
            "col2",
            0
          ],
          "destination": [
            "em2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "em2",
            0
          ],
          "destination": [
            "ep2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ep2",
            0
          ],
          "destination": [
            "pbr2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l24",
            0
          ],
          "destination": [
            "me2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "me2",
            0
          ],
          "destination": [
            "pbr2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l24",
            0
          ],
          "destination": [
            "lv2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l25",
            0
          ],
          "destination": [
            "ro2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ro2",
            0
          ],
          "destination": [
            "pbr2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l25",
            0
          ],
          "destination": [
            "lv2",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l26",
            0
          ],
          "destination": [
            "gt2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "gt2",
            1
          ],
          "destination": [
            "em2",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "gt2",
            0
          ],
          "destination": [
            "col2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l26",
            0
          ],
          "destination": [
            "lv2",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lv2",
            0
          ],
          "destination": [
            "lp2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lp2",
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
            "l23",
            0
          ],
          "destination": [
            "lt2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lt2",
            0
          ],
          "destination": [
            "bl2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bl2",
            0
          ],
          "destination": [
            "m2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pbr2",
            0
          ],
          "destination": [
            "m2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sf2",
            0
          ],
          "destination": [
            "inv2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "inv2",
            0
          ],
          "destination": [
            "en2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "en2",
            0
          ],
          "destination": [
            "m2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sf2",
            0
          ],
          "destination": [
            "surf",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "allS",
            0
          ],
          "destination": [
            "sf0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "allM",
            0
          ],
          "destination": [
            "sf0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "allS",
            0
          ],
          "destination": [
            "sf1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "allM",
            0
          ],
          "destination": [
            "sf1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "allS",
            0
          ],
          "destination": [
            "sf2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "allM",
            0
          ],
          "destination": [
            "sf2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "surf",
            0
          ],
          "destination": [
            "surfP",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "surfP",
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
            "surf",
            0
          ],
          "destination": [
            "sum",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sum",
            0
          ],
          "destination": [
            "any",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "any",
            0
          ],
          "destination": [
            "anyP",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "expo",
            0
          ],
          "destination": [
            "expoP",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "expoP",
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
            "shin",
            0
          ],
          "destination": [
            "shinP",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "shinP",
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
            "viewm",
            0
          ],
          "destination": [
            "viewP",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "viewP",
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
            "lb3",
            0
          ],
          "destination": [
            "ex0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ex0",
            0
          ],
          "destination": [
            "expo",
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
            "sh0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sh0",
            0
          ],
          "destination": [
            "shin",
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
            "lb3",
            0
          ],
          "destination": [
            "isoS",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoS",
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
            "isoT",
            0
          ],
          "destination": [
            "isoG",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoG",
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
            "isoT",
            0
          ],
          "destination": [
            "isoE",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoE",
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
            "blendm",
            0
          ],
          "destination": [
            "blsel",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "blsel",
            0
          ],
          "destination": [
            "bld0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bld0",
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
            "blsel",
            1
          ],
          "destination": [
            "bld1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bld1",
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
            "blsel",
            2
          ],
          "destination": [
            "bld2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bld2",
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
            "blsel",
            3
          ],
          "destination": [
            "bld3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bld3",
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
            "blsel",
            4
          ],
          "destination": [
            "bld4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bld4",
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
            "isoR",
            0
          ],
          "destination": [
            "isoC",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoGn",
            0
          ],
          "destination": [
            "isoC",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoB",
            0
          ],
          "destination": [
            "isoC",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoA",
            0
          ],
          "destination": [
            "isoC",
            3
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoC",
            0
          ],
          "destination": [
            "isoCp",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoCp",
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
            "isoL",
            0
          ],
          "destination": [
            "isoLp",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoLp",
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
            "col0",
            0
          ],
          "destination": [
            "rg0",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cp0",
            0
          ],
          "destination": [
            "rg0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rg0",
            0
          ],
          "destination": [
            "isoU",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "col1",
            0
          ],
          "destination": [
            "rg1",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cp1",
            0
          ],
          "destination": [
            "rg1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rg1",
            0
          ],
          "destination": [
            "isoU",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "col2",
            0
          ],
          "destination": [
            "rg2",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cp2",
            0
          ],
          "destination": [
            "rg2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rg2",
            0
          ],
          "destination": [
            "isoU",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoU",
            0
          ],
          "destination": [
            "isoR",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoU",
            1
          ],
          "destination": [
            "isoGn",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoU",
            2
          ],
          "destination": [
            "isoB",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoD",
            0
          ],
          "destination": [
            "isoDp",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoDp",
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
            "isoW",
            0
          ],
          "destination": [
            "isoWm",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoWm",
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
            "isoI",
            0
          ],
          "destination": [
            "isoIt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoIt",
            0
          ],
          "destination": [
            "iv0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "iv0",
            0
          ],
          "destination": [
            "isoR",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoIt",
            1
          ],
          "destination": [
            "iv1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "iv1",
            0
          ],
          "destination": [
            "isoGn",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoIt",
            2
          ],
          "destination": [
            "iv2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "iv2",
            0
          ],
          "destination": [
            "isoB",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoIt",
            3
          ],
          "destination": [
            "iv3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "iv3",
            0
          ],
          "destination": [
            "isoA",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoIt",
            4
          ],
          "destination": [
            "iv4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "iv4",
            0
          ],
          "destination": [
            "isoL",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoIt",
            5
          ],
          "destination": [
            "iv5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "iv5",
            0
          ],
          "destination": [
            "isoD",
            0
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
            "shade",
            3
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
            "r0",
            0
          ],
          "destination": [
            "meshP0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r0",
            0
          ],
          "destination": [
            "meshT0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "nodeD0",
            0
          ],
          "destination": [
            "bh0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bh0",
            0
          ],
          "destination": [
            "bv0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bv0",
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
            "ch0",
            0
          ],
          "destination": [
            "shT0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ps0",
            0
          ],
          "destination": [
            "shP0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "anyP",
            0
          ],
          "destination": [
            "nodeD0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r0",
            1
          ],
          "destination": [
            "meshP1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r0",
            1
          ],
          "destination": [
            "meshT1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "nodeD1",
            0
          ],
          "destination": [
            "bh1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bh1",
            0
          ],
          "destination": [
            "bv1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bv1",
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
            "ch1",
            0
          ],
          "destination": [
            "shT1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ps1",
            0
          ],
          "destination": [
            "shP1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "anyP",
            0
          ],
          "destination": [
            "nodeD1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r0",
            2
          ],
          "destination": [
            "meshP2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r0",
            2
          ],
          "destination": [
            "meshT2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "nodeD2",
            0
          ],
          "destination": [
            "bh2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bh2",
            0
          ],
          "destination": [
            "bv2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "bv2",
            0
          ],
          "destination": [
            "shade",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ch2",
            0
          ],
          "destination": [
            "shT2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ps2",
            0
          ],
          "destination": [
            "shP2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "anyP",
            0
          ],
          "destination": [
            "nodeD2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "anyP",
            0
          ],
          "destination": [
            "nodeT",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "anyP",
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
            "lb2",
            0
          ],
          "destination": [
            "lb2t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lb2t",
            1
          ],
          "destination": [
            "ch0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lb2t",
            1
          ],
          "destination": [
            "ps0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lb2t",
            1
          ],
          "destination": [
            "ch1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lb2t",
            1
          ],
          "destination": [
            "ps1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lb2t",
            1
          ],
          "destination": [
            "ch2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lb2t",
            1
          ],
          "destination": [
            "ps2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lb2t",
            0
          ],
          "destination": [
            "allM",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "u0",
            0
          ],
          "destination": [
            "v00",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v00",
            0
          ],
          "destination": [
            "p0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "u0",
            1
          ],
          "destination": [
            "v01",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v01",
            0
          ],
          "destination": [
            "p0",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "u0",
            2
          ],
          "destination": [
            "v02",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v02",
            0
          ],
          "destination": [
            "p0",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "p0",
            0
          ],
          "destination": [
            "pp0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pp0",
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
            "u1",
            0
          ],
          "destination": [
            "v10",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v10",
            0
          ],
          "destination": [
            "p1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "u1",
            1
          ],
          "destination": [
            "v11",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v11",
            0
          ],
          "destination": [
            "p1",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "u1",
            2
          ],
          "destination": [
            "v12",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v12",
            0
          ],
          "destination": [
            "p1",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "p1",
            0
          ],
          "destination": [
            "pp1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pp1",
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
            "u2",
            0
          ],
          "destination": [
            "v20",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v20",
            0
          ],
          "destination": [
            "p2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "u2",
            1
          ],
          "destination": [
            "v21",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v21",
            0
          ],
          "destination": [
            "p2",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "u2",
            2
          ],
          "destination": [
            "v22",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v22",
            0
          ],
          "destination": [
            "p2",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "p2",
            0
          ],
          "destination": [
            "pp2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pp2",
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
            "sep",
            0
          ],
          "destination": [
            "sepP",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sepP",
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
            "fc",
            5
          ],
          "destination": [
            "quiet",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "quiet",
            1
          ],
          "destination": [
            "prt",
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
            "r0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r0",
            0
          ],
          "destination": [
            "x00",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "x00",
            0
          ],
          "destination": [
            "w00",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "w00",
            0
          ],
          "destination": [
            "m0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r0",
            1
          ],
          "destination": [
            "x01",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "x01",
            0
          ],
          "destination": [
            "w01",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "w01",
            0
          ],
          "destination": [
            "m1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r0",
            2
          ],
          "destination": [
            "x02",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "x02",
            0
          ],
          "destination": [
            "w02",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "w02",
            0
          ],
          "destination": [
            "m2",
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
            "r1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r1",
            0
          ],
          "destination": [
            "x10",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "x10",
            0
          ],
          "destination": [
            "w10",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "w10",
            0
          ],
          "destination": [
            "m0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r1",
            1
          ],
          "destination": [
            "x11",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "x11",
            0
          ],
          "destination": [
            "w11",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "w11",
            0
          ],
          "destination": [
            "m1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r1",
            2
          ],
          "destination": [
            "x12",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "x12",
            0
          ],
          "destination": [
            "w12",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "w12",
            0
          ],
          "destination": [
            "m2",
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
            "r2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r2",
            0
          ],
          "destination": [
            "x20",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "x20",
            0
          ],
          "destination": [
            "w20",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "w20",
            0
          ],
          "destination": [
            "m0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r2",
            1
          ],
          "destination": [
            "x21",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "x21",
            0
          ],
          "destination": [
            "w21",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "w21",
            0
          ],
          "destination": [
            "m1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r2",
            2
          ],
          "destination": [
            "x22",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "x22",
            0
          ],
          "destination": [
            "w22",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "w22",
            0
          ],
          "destination": [
            "m2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "o0",
            0
          ],
          "destination": [
            "od0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "od0",
            0
          ],
          "destination": [
            "ot0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ot0",
            1
          ],
          "destination": [
            "or0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "or0",
            0
          ],
          "destination": [
            "d0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ot0",
            0
          ],
          "destination": [
            "um0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "um0",
            0
          ],
          "destination": [
            "m0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "us0",
            0
          ],
          "destination": [
            "m0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "o1",
            0
          ],
          "destination": [
            "od1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "od1",
            0
          ],
          "destination": [
            "ot1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ot1",
            1
          ],
          "destination": [
            "or1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "or1",
            0
          ],
          "destination": [
            "d1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ot1",
            0
          ],
          "destination": [
            "um1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "um1",
            0
          ],
          "destination": [
            "m1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "us1",
            0
          ],
          "destination": [
            "m1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "o2",
            0
          ],
          "destination": [
            "od2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "od2",
            0
          ],
          "destination": [
            "ot2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ot2",
            1
          ],
          "destination": [
            "or2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "or2",
            0
          ],
          "destination": [
            "d2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ot2",
            0
          ],
          "destination": [
            "um2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "um2",
            0
          ],
          "destination": [
            "m2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "us2",
            0
          ],
          "destination": [
            "m2",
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
            "lbt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lbt",
            2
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
            "duck",
            0
          ],
          "destination": [
            "d0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lbt",
            1
          ],
          "destination": [
            "um0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scrM",
            0
          ],
          "destination": [
            "scrP",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scrP",
            0
          ],
          "destination": [
            "scr",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scrwide",
            0
          ],
          "destination": [
            "scrpwide",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scrpwide",
            0
          ],
          "destination": [
            "scr",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scrhigh",
            0
          ],
          "destination": [
            "scrphigh",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scrphigh",
            0
          ],
          "destination": [
            "scr",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scrpreview",
            0
          ],
          "destination": [
            "scrppreview",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scrppreview",
            0
          ],
          "destination": [
            "scr",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scrdetail",
            0
          ],
          "destination": [
            "scrpdetail",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scrpdetail",
            0
          ],
          "destination": [
            "scr",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scrF",
            0
          ],
          "destination": [
            "scrpF",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scrpF",
            0
          ],
          "destination": [
            "scr",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "world",
            2
          ],
          "destination": [
            "scrR",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scrR",
            0
          ],
          "destination": [
            "scrW",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scrW",
            0
          ],
          "destination": [
            "scr",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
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
            "scr",
            1
          ],
          "destination": [
            "nodeD0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            1
          ],
          "destination": [
            "bh0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            1
          ],
          "destination": [
            "bv0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            4
          ],
          "destination": [
            "shP0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            4
          ],
          "destination": [
            "shT0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            1
          ],
          "destination": [
            "nodeD1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            1
          ],
          "destination": [
            "bh1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            1
          ],
          "destination": [
            "bv1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            4
          ],
          "destination": [
            "shP1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            4
          ],
          "destination": [
            "shT1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            1
          ],
          "destination": [
            "nodeD2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            1
          ],
          "destination": [
            "bh2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            1
          ],
          "destination": [
            "bv2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            4
          ],
          "destination": [
            "shP2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            4
          ],
          "destination": [
            "shT2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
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
            "scr",
            2
          ],
          "destination": [
            "nodeT",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "scr",
            3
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
            "scr",
            6
          ],
          "destination": [
            "scrS",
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
            "dir",
            0
          ],
          "destination": [
            "cam",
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
            0
          ],
          "destination": [
            "camD0",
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
            "camD1",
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
            "camD2",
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
            "scr",
            5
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
            "pad",
            0
          ],
          "destination": [
            "padP",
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
            "padP",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "padP",
            0
          ],
          "destination": [
            "padH",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "padH",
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
            "lf",
            0
          ],
          "destination": [
            "lfP",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lfP",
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
            "tl0",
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
            "js",
            0
          ],
          "destination": [
            "rt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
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
            "rt",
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
            "rt",
            2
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
            "rt",
            3
          ],
          "destination": [
            "sep",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            4
          ],
          "destination": [
            "u0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            5
          ],
          "destination": [
            "u1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            6
          ],
          "destination": [
            "u2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            7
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
            "rt",
            8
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
            "rt",
            9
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
            "rt",
            10
          ],
          "destination": [
            "sf0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            11
          ],
          "destination": [
            "sf1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            12
          ],
          "destination": [
            "sf2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            13
          ],
          "destination": [
            "m0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            14
          ],
          "destination": [
            "m1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            15
          ],
          "destination": [
            "m2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            16
          ],
          "destination": [
            "g0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            17
          ],
          "destination": [
            "g1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            18
          ],
          "destination": [
            "g2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            19
          ],
          "destination": [
            "d0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            20
          ],
          "destination": [
            "d1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            21
          ],
          "destination": [
            "d2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            22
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
            "rt",
            23
          ],
          "destination": [
            "isoA",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            24
          ],
          "destination": [
            "isoL",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            25
          ],
          "destination": [
            "isoR",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            26
          ],
          "destination": [
            "isoGn",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            27
          ],
          "destination": [
            "isoB",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            28
          ],
          "destination": [
            "blendm",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            29
          ],
          "destination": [
            "isoD",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            30
          ],
          "destination": [
            "isoW",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            129
          ],
          "destination": [
            "g3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "lbj",
            0
          ],
          "destination": [
            "dly",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dly",
            0
          ],
          "destination": [
            "ini",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ini",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tbb",
            2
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
            1
          ],
          "destination": [
            "js",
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
            "tb_1",
            0
          ],
          "destination": [
            "tm_2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_2",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_3",
            0
          ],
          "destination": [
            "tm_4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_4",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_5",
            0
          ],
          "destination": [
            "tm_6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_6",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_7",
            0
          ],
          "destination": [
            "tm_8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_8",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            50
          ],
          "destination": [
            "mScene",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mScene",
            0
          ],
          "destination": [
            "pk_9",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_9",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sv_10",
            0
          ],
          "destination": [
            "svb",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "svb",
            0
          ],
          "destination": [
            "name",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "name",
            0
          ],
          "destination": [
            "rtx",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rtx",
            0
          ],
          "destination": [
            "psv",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "psv",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_11",
            0
          ],
          "destination": [
            "tm_12",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_12",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            49
          ],
          "destination": [
            "mN",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mN",
            0
          ],
          "destination": [
            "pk_13",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_13",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            40
          ],
          "destination": [
            "mFill",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mFill",
            0
          ],
          "destination": [
            "pk_14",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_14",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_15",
            0
          ],
          "destination": [
            "tm_16",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_16",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sep",
            0
          ],
          "destination": [
            "fd_17",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_17",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            41
          ],
          "destination": [
            "mSize",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mSize",
            0
          ],
          "destination": [
            "pk_18",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_18",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_19",
            0
          ],
          "destination": [
            "tm_20",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_20",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sf0",
            0
          ],
          "destination": [
            "fd_21",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_21",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            31
          ],
          "destination": [
            "mC0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mC0",
            0
          ],
          "destination": [
            "pk_22",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_22",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_23",
            0
          ],
          "destination": [
            "tm_24",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_24",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_25",
            0
          ],
          "destination": [
            "tm_26",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_26",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            34
          ],
          "destination": [
            "mL0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mL0",
            0
          ],
          "destination": [
            "pk_27",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_27",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_28",
            0
          ],
          "destination": [
            "tm_29",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_29",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            37
          ],
          "destination": [
            "mM0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mM0",
            0
          ],
          "destination": [
            "pk_30",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_30",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_31",
            0
          ],
          "destination": [
            "tm_32",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_32",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "od0",
            0
          ],
          "destination": [
            "mf_33",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mf_33",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v00",
            0
          ],
          "destination": [
            "fd_34",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_34",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v01",
            0
          ],
          "destination": [
            "fd_35",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_35",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v02",
            0
          ],
          "destination": [
            "fd_36",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_36",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l00",
            0
          ],
          "destination": [
            "fd_37",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_37",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l01",
            0
          ],
          "destination": [
            "fd_38",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_38",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l02",
            0
          ],
          "destination": [
            "fd_39",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_39",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l03",
            0
          ],
          "destination": [
            "fd_40",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_40",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l04",
            0
          ],
          "destination": [
            "fd_41",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_41",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l05",
            0
          ],
          "destination": [
            "fd_42",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_42",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l06",
            0
          ],
          "destination": [
            "fd_43",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_43",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sf1",
            0
          ],
          "destination": [
            "fd_44",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_44",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            32
          ],
          "destination": [
            "mC1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mC1",
            0
          ],
          "destination": [
            "pk_45",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_45",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_46",
            0
          ],
          "destination": [
            "tm_47",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_47",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_48",
            0
          ],
          "destination": [
            "tm_49",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_49",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            35
          ],
          "destination": [
            "mL1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mL1",
            0
          ],
          "destination": [
            "pk_50",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_50",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_51",
            0
          ],
          "destination": [
            "tm_52",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_52",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            38
          ],
          "destination": [
            "mM1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mM1",
            0
          ],
          "destination": [
            "pk_53",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_53",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_54",
            0
          ],
          "destination": [
            "tm_55",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_55",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "od1",
            0
          ],
          "destination": [
            "mf_56",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mf_56",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v10",
            0
          ],
          "destination": [
            "fd_57",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_57",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v11",
            0
          ],
          "destination": [
            "fd_58",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_58",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v12",
            0
          ],
          "destination": [
            "fd_59",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_59",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l10",
            0
          ],
          "destination": [
            "fd_60",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_60",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l11",
            0
          ],
          "destination": [
            "fd_61",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_61",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l12",
            0
          ],
          "destination": [
            "fd_62",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_62",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l13",
            0
          ],
          "destination": [
            "fd_63",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_63",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l14",
            0
          ],
          "destination": [
            "fd_64",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_64",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l15",
            0
          ],
          "destination": [
            "fd_65",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_65",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l16",
            0
          ],
          "destination": [
            "fd_66",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_66",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "sf2",
            0
          ],
          "destination": [
            "fd_67",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_67",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            33
          ],
          "destination": [
            "mC2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mC2",
            0
          ],
          "destination": [
            "pk_68",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_68",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_69",
            0
          ],
          "destination": [
            "tm_70",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_70",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_71",
            0
          ],
          "destination": [
            "tm_72",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_72",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            36
          ],
          "destination": [
            "mL2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mL2",
            0
          ],
          "destination": [
            "pk_73",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_73",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_74",
            0
          ],
          "destination": [
            "tm_75",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_75",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            39
          ],
          "destination": [
            "mM2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mM2",
            0
          ],
          "destination": [
            "pk_76",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_76",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_77",
            0
          ],
          "destination": [
            "tm_78",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_78",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "od2",
            0
          ],
          "destination": [
            "mf_79",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mf_79",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v20",
            0
          ],
          "destination": [
            "fd_80",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_80",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v21",
            0
          ],
          "destination": [
            "fd_81",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_81",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "v22",
            0
          ],
          "destination": [
            "fd_82",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_82",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l20",
            0
          ],
          "destination": [
            "fd_83",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_83",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l21",
            0
          ],
          "destination": [
            "fd_84",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_84",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l22",
            0
          ],
          "destination": [
            "fd_85",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_85",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l23",
            0
          ],
          "destination": [
            "fd_86",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_86",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l24",
            0
          ],
          "destination": [
            "fd_87",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_87",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l25",
            0
          ],
          "destination": [
            "fd_88",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_88",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l26",
            0
          ],
          "destination": [
            "fd_89",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_89",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            42
          ],
          "destination": [
            "mAg",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mAg",
            0
          ],
          "destination": [
            "pk_90",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_90",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_91",
            0
          ],
          "destination": [
            "tm_92",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_92",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            43
          ],
          "destination": [
            "mFo",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mFo",
            0
          ],
          "destination": [
            "pk_93",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_93",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_94",
            0
          ],
          "destination": [
            "tm_95",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_95",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            44
          ],
          "destination": [
            "mGr",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mGr",
            0
          ],
          "destination": [
            "pk_96",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_96",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_97",
            0
          ],
          "destination": [
            "tm_98",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_98",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            45
          ],
          "destination": [
            "mPo",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mPo",
            0
          ],
          "destination": [
            "pk_99",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_99",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_100",
            0
          ],
          "destination": [
            "tm_101",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_101",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            46
          ],
          "destination": [
            "mBo",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mBo",
            0
          ],
          "destination": [
            "pk_102",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_102",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_103",
            0
          ],
          "destination": [
            "tm_104",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_104",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            47
          ],
          "destination": [
            "mCam",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mCam",
            0
          ],
          "destination": [
            "pk_105",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_105",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_106",
            0
          ],
          "destination": [
            "tm_107",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_107",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            48
          ],
          "destination": [
            "mIso",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mIso",
            0
          ],
          "destination": [
            "pk_108",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_108",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_109",
            0
          ],
          "destination": [
            "tm_110",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_110",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoA",
            0
          ],
          "destination": [
            "fd_111",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_111",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoL",
            0
          ],
          "destination": [
            "fd_112",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_112",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoR",
            0
          ],
          "destination": [
            "fd_113",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_113",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoGn",
            0
          ],
          "destination": [
            "fd_114",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_114",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoB",
            0
          ],
          "destination": [
            "fd_115",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_115",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "blendm",
            0
          ],
          "destination": [
            "fd_116",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_116",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoD",
            0
          ],
          "destination": [
            "fd_117",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_117",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "isoW",
            0
          ],
          "destination": [
            "fd_118",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_118",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            59
          ],
          "destination": [
            "cdist",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cdist",
            0
          ],
          "destination": [
            "fd_119",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_119",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            60
          ],
          "destination": [
            "chgt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "chgt",
            0
          ],
          "destination": [
            "fd_120",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_120",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            61
          ],
          "destination": [
            "cang",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cang",
            0
          ],
          "destination": [
            "fd_121",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_121",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            62
          ],
          "destination": [
            "cspin",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cspin",
            0
          ],
          "destination": [
            "fd_122",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_122",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            63
          ],
          "destination": [
            "caim",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "caim",
            0
          ],
          "destination": [
            "fd_123",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_123",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            64
          ],
          "destination": [
            "clens",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "clens",
            0
          ],
          "destination": [
            "fd_124",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_124",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            65
          ],
          "destination": [
            "cshake",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cshake",
            0
          ],
          "destination": [
            "fd_125",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_125",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            66
          ],
          "destination": [
            "cglide",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cglide",
            0
          ],
          "destination": [
            "fd_126",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_126",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cpad",
            0
          ],
          "destination": [
            "cpk",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cpad",
            1
          ],
          "destination": [
            "cpk",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cpk",
            0
          ],
          "destination": [
            "cpd",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "cpd",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            56
          ],
          "destination": [
            "eOn",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "eOn",
            0
          ],
          "destination": [
            "fd_127",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_127",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            57
          ],
          "destination": [
            "eRec",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "eRec",
            0
          ],
          "destination": [
            "fd_128",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_128",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "eLoop",
            0
          ],
          "destination": [
            "fd_129",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_129",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            55
          ],
          "destination": [
            "eLoop",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            58
          ],
          "destination": [
            "eClk",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "eAt",
            0
          ],
          "destination": [
            "fd_130",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_130",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            54
          ],
          "destination": [
            "eAt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            51
          ],
          "destination": [
            "mWhat",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mWhat",
            0
          ],
          "destination": [
            "pk_131",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_131",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            52
          ],
          "destination": [
            "mVal",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mVal",
            0
          ],
          "destination": [
            "pk_132",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_132",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_133",
            0
          ],
          "destination": [
            "tm_134",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_134",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_135",
            0
          ],
          "destination": [
            "tm_136",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_136",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            53
          ],
          "destination": [
            "mEv",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mEv",
            0
          ],
          "destination": [
            "pk_137",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_137",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_138",
            0
          ],
          "destination": [
            "tm_139",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_139",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_140",
            0
          ],
          "destination": [
            "tm_141",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_141",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_142",
            0
          ],
          "destination": [
            "tm_143",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_143",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            78
          ],
          "destination": [
            "om0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            79
          ],
          "destination": [
            "om1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            80
          ],
          "destination": [
            "om2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            81
          ],
          "destination": [
            "om3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            82
          ],
          "destination": [
            "om4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            83
          ],
          "destination": [
            "om5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            84
          ],
          "destination": [
            "om6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            85
          ],
          "destination": [
            "om7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            86
          ],
          "destination": [
            "om8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            87
          ],
          "destination": [
            "om9",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            88
          ],
          "destination": [
            "om10",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            89
          ],
          "destination": [
            "om11",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            90
          ],
          "destination": [
            "om12",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            91
          ],
          "destination": [
            "om13",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            92
          ],
          "destination": [
            "om14",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            93
          ],
          "destination": [
            "om15",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            94
          ],
          "destination": [
            "om16",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            95
          ],
          "destination": [
            "om17",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            96
          ],
          "destination": [
            "om18",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            97
          ],
          "destination": [
            "om19",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            98
          ],
          "destination": [
            "om20",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            99
          ],
          "destination": [
            "om21",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            100
          ],
          "destination": [
            "om22",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            101
          ],
          "destination": [
            "om23",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            102
          ],
          "destination": [
            "os0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            103
          ],
          "destination": [
            "os1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            104
          ],
          "destination": [
            "os2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            105
          ],
          "destination": [
            "os3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            106
          ],
          "destination": [
            "os4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            107
          ],
          "destination": [
            "os5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            108
          ],
          "destination": [
            "os6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            109
          ],
          "destination": [
            "os7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            110
          ],
          "destination": [
            "os8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            111
          ],
          "destination": [
            "os9",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            112
          ],
          "destination": [
            "os10",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            113
          ],
          "destination": [
            "os11",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            114
          ],
          "destination": [
            "os12",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            115
          ],
          "destination": [
            "os13",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            116
          ],
          "destination": [
            "os14",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            117
          ],
          "destination": [
            "os15",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            118
          ],
          "destination": [
            "os16",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            119
          ],
          "destination": [
            "os17",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            120
          ],
          "destination": [
            "os18",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            121
          ],
          "destination": [
            "os19",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            122
          ],
          "destination": [
            "os20",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            123
          ],
          "destination": [
            "os21",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            124
          ],
          "destination": [
            "os22",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            125
          ],
          "destination": [
            "os23",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            67
          ],
          "destination": [
            "mObj",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mObj",
            0
          ],
          "destination": [
            "pk_144",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_144",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            69
          ],
          "destination": [
            "dx",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dx",
            0
          ],
          "destination": [
            "fd_145",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_145",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            70
          ],
          "destination": [
            "dz",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dz",
            0
          ],
          "destination": [
            "fd_146",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_146",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            71
          ],
          "destination": [
            "dlift",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dlift",
            0
          ],
          "destination": [
            "fd_147",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_147",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            72
          ],
          "destination": [
            "dsize",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dsize",
            0
          ],
          "destination": [
            "fd_148",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_148",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            73
          ],
          "destination": [
            "dyaw",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dyaw",
            0
          ],
          "destination": [
            "fd_149",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_149",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            74
          ],
          "destination": [
            "dpitch",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dpitch",
            0
          ],
          "destination": [
            "fd_150",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_150",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            75
          ],
          "destination": [
            "droll",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "droll",
            0
          ],
          "destination": [
            "fd_151",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_151",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            76
          ],
          "destination": [
            "dspin",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dspin",
            0
          ],
          "destination": [
            "fd_152",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_152",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            77
          ],
          "destination": [
            "dfall",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dfall",
            0
          ],
          "destination": [
            "fd_153",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_153",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ppad",
            0
          ],
          "destination": [
            "ppk",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ppad",
            1
          ],
          "destination": [
            "ppk",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ppk",
            0
          ],
          "destination": [
            "ppd",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ppd",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_154",
            0
          ],
          "destination": [
            "tm_155",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_155",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_156",
            0
          ],
          "destination": [
            "tm_157",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_157",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_158",
            0
          ],
          "destination": [
            "objb",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "objb",
            0
          ],
          "destination": [
            "objd",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "objd",
            0
          ],
          "destination": [
            "objp",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "objp",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            68
          ],
          "destination": [
            "mPlaced",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mPlaced",
            0
          ],
          "destination": [
            "pk_159",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_159",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_160",
            0
          ],
          "destination": [
            "tm_161",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_161",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_162",
            0
          ],
          "destination": [
            "tm_163",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_163",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_164",
            0
          ],
          "destination": [
            "tm_165",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_165",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "opacity",
            0
          ],
          "destination": [
            "fd_166",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_166",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            129
          ],
          "destination": [
            "g3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r0",
            3
          ],
          "destination": [
            "m3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r0",
            4
          ],
          "destination": [
            "bm0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r0",
            5
          ],
          "destination": [
            "bm1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r1",
            3
          ],
          "destination": [
            "m3",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r1",
            4
          ],
          "destination": [
            "bm0",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r1",
            5
          ],
          "destination": [
            "bm1",
            1
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r2",
            3
          ],
          "destination": [
            "m3",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r2",
            4
          ],
          "destination": [
            "bm0",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "r2",
            5
          ],
          "destination": [
            "bm1",
            2
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            126
          ],
          "destination": [
            "mInto",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "mInto",
            0
          ],
          "destination": [
            "pk_167",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "pk_167",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            127
          ],
          "destination": [
            "fxdur",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fxdur",
            0
          ],
          "destination": [
            "fd_168",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_168",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            128
          ],
          "destination": [
            "fxamt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fxamt",
            0
          ],
          "destination": [
            "fd_169",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_169",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_170",
            0
          ],
          "destination": [
            "tm_171",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_171",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_172",
            0
          ],
          "destination": [
            "tm_173",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_173",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tb_174",
            0
          ],
          "destination": [
            "tm_175",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "tm_175",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            130
          ],
          "destination": [
            "dphys",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dphys",
            0
          ],
          "destination": [
            "fd_176",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_176",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            131
          ],
          "destination": [
            "dweight",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dweight",
            0
          ],
          "destination": [
            "fd_177",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_177",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            132
          ],
          "destination": [
            "dflip",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "dflip",
            0
          ],
          "destination": [
            "fd_178",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_178",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            134
          ],
          "destination": [
            "tx0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            135
          ],
          "destination": [
            "tx1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            136
          ],
          "destination": [
            "tx2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            137
          ],
          "destination": [
            "tx3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            138
          ],
          "destination": [
            "tx4",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            139
          ],
          "destination": [
            "tx5",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            140
          ],
          "destination": [
            "tx6",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            141
          ],
          "destination": [
            "tx7",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            142
          ],
          "destination": [
            "tx8",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            143
          ],
          "destination": [
            "tx9",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            144
          ],
          "destination": [
            "tx10",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            145
          ],
          "destination": [
            "tx11",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            146
          ],
          "destination": [
            "tx12",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            147
          ],
          "destination": [
            "tx13",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            148
          ],
          "destination": [
            "tx14",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            149
          ],
          "destination": [
            "tx15",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            150
          ],
          "destination": [
            "tx16",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            151
          ],
          "destination": [
            "tx17",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            152
          ],
          "destination": [
            "tx18",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            153
          ],
          "destination": [
            "tx19",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            154
          ],
          "destination": [
            "tx20",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            155
          ],
          "destination": [
            "tx21",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            156
          ],
          "destination": [
            "tx22",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            157
          ],
          "destination": [
            "tx23",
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
            "rpose",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rpose",
            0
          ],
          "destination": [
            "ppose",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "ppose",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "op-s0",
            0
          ],
          "destination": [
            "l03",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l03",
            0
          ],
          "destination": [
            "op-t0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "op-t0",
            0
          ],
          "destination": [
            "op-s0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "op-s1",
            0
          ],
          "destination": [
            "l13",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l13",
            0
          ],
          "destination": [
            "op-t1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "op-t1",
            0
          ],
          "destination": [
            "op-s1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "op-s2",
            0
          ],
          "destination": [
            "l23",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "l23",
            0
          ],
          "destination": [
            "op-t2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "op-t2",
            0
          ],
          "destination": [
            "op-s2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "rt",
            133
          ],
          "destination": [
            "op-s3",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "op-s3",
            0
          ],
          "destination": [
            "fd_179",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "fd_179",
            0
          ],
          "destination": [
            "js",
            0
          ]
        }
      }
    ],
    "openinpresentation": 1
  }
}
