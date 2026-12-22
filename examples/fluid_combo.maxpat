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
      1400.0,
      920.0
    ],
    "boxes": [
      {
        "box": {
          "id": "title",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            15.0,
            600.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "fluid_combo: several fluids with stirring, camera moves, hidden shapes, gravity, bodies and pouring (8000 particles)"
        }
      },
      {
        "box": {
          "id": "run",
          "maxclass": "toggle",
          "patching_rect": [
            20.0,
            45.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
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
          "patching_rect": [
            48.0,
            47.0,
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
            45.0,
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
            45.0,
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
            45.0,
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
            1310.0,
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
            940.0,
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
            1340.0,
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
            1340.0,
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
            1340.0,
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
          "id": "l01",
          "maxclass": "flonum",
          "patching_rect": [
            325.0,
            1340.0,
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
          "id": "l02",
          "maxclass": "flonum",
          "patching_rect": [
            390.0,
            1340.0,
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
          "id": "l03",
          "maxclass": "flonum",
          "patching_rect": [
            455.0,
            1340.0,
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
          "id": "l04",
          "maxclass": "flonum",
          "patching_rect": [
            520.0,
            1340.0,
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
          "id": "l05",
          "maxclass": "flonum",
          "patching_rect": [
            585.0,
            1340.0,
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
          "id": "l06",
          "maxclass": "flonum",
          "patching_rect": [
            650.0,
            1340.0,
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
          "id": "col0",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            1370.0,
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
            1370.0,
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
            1370.0,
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
            1370.0,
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
            1370.0,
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
            1370.0,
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
            1370.0,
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
            1370.0,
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
            1398.0,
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
            1398.0,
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
            1398.0,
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
            1398.0,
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
            1398.0,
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
            1398.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "sfc0",
          "maxclass": "comment",
          "patching_rect": [
            888.0,
            1400.0,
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
            1398.0,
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
            1398.0,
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
            1460.0,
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
            1460.0,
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
            1460.0,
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
          "id": "l11",
          "maxclass": "flonum",
          "patching_rect": [
            325.0,
            1460.0,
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
          "id": "l12",
          "maxclass": "flonum",
          "patching_rect": [
            390.0,
            1460.0,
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
          "id": "l13",
          "maxclass": "flonum",
          "patching_rect": [
            455.0,
            1460.0,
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
          "id": "l14",
          "maxclass": "flonum",
          "patching_rect": [
            520.0,
            1460.0,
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
          "id": "l15",
          "maxclass": "flonum",
          "patching_rect": [
            585.0,
            1460.0,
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
          "id": "l16",
          "maxclass": "flonum",
          "patching_rect": [
            650.0,
            1460.0,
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
          "id": "col1",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            1490.0,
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
            1490.0,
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
            1490.0,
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
            1490.0,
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
            1490.0,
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
            1490.0,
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
            1490.0,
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
            1490.0,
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
            1518.0,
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
            1518.0,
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
            1518.0,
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
            1518.0,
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
            1518.0,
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
            1518.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "sfc1",
          "maxclass": "comment",
          "patching_rect": [
            888.0,
            1520.0,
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
            1518.0,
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
            1518.0,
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
            1580.0,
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
            1580.0,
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
            1580.0,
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
          "id": "l21",
          "maxclass": "flonum",
          "patching_rect": [
            325.0,
            1580.0,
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
          "id": "l22",
          "maxclass": "flonum",
          "patching_rect": [
            390.0,
            1580.0,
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
          "id": "l23",
          "maxclass": "flonum",
          "patching_rect": [
            455.0,
            1580.0,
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
          "id": "l24",
          "maxclass": "flonum",
          "patching_rect": [
            520.0,
            1580.0,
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
          "id": "l25",
          "maxclass": "flonum",
          "patching_rect": [
            585.0,
            1580.0,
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
          "id": "l26",
          "maxclass": "flonum",
          "patching_rect": [
            650.0,
            1580.0,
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
          "id": "col2",
          "maxclass": "newobj",
          "patching_rect": [
            80.0,
            1610.0,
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
            1610.0,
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
            1610.0,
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
            1610.0,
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
            1610.0,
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
            1610.0,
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
            1610.0,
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
            1610.0,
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
            1638.0,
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
            1638.0,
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
            1638.0,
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
            1638.0,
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
            1638.0,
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
            1638.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "sfc2",
          "maxclass": "comment",
          "patching_rect": [
            888.0,
            1640.0,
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
            1638.0,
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
            1638.0,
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
            1700.0,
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
            1702.0,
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
            1700.0,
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
            1702.0,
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
            1700.0,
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
            1700.0,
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
            1700.0,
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
            1700.0,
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
            1700.0,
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
            1702.0,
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
            1700.0,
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
          "id": "expoP",
          "maxclass": "newobj",
          "patching_rect": [
            940.0,
            1700.0,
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
            1702.0,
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
            1700.0,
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
          "id": "shinP",
          "maxclass": "newobj",
          "patching_rect": [
            1200.0,
            1700.0,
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
            1702.0,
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
            1700.0,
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
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "viewP",
          "maxclass": "newobj",
          "patching_rect": [
            1545.0,
            1700.0,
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
            1672.0,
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
            1672.0,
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
            1672.0,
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
            1305.0,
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
            1331.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "c-isT",
          "maxclass": "comment",
          "patching_rect": [
            1238.0,
            1333.0,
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
            1331.0,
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
            1331.0,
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
            1331.0,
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
            1361.0,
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
            1395.0,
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
            1395.0,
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
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "blsel",
          "maxclass": "newobj",
          "patching_rect": [
            1385.0,
            1395.0,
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
            1425.0,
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
            1425.0,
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
            1425.0,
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
            1425.0,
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
            1425.0,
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
            1455.0,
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
            1477.0,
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
          "id": "c-isoL",
          "maxclass": "comment",
          "patching_rect": [
            1300.0,
            1455.0,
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
            1477.0,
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
          "id": "c-isoR",
          "maxclass": "comment",
          "patching_rect": [
            1390.0,
            1455.0,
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
            1477.0,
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
          "id": "c-isoGn",
          "maxclass": "comment",
          "patching_rect": [
            1480.0,
            1455.0,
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
            1477.0,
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
          "id": "c-isoB",
          "maxclass": "comment",
          "patching_rect": [
            1570.0,
            1455.0,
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
            1477.0,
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
          "id": "isoC",
          "maxclass": "newobj",
          "patching_rect": [
            1210.0,
            1507.0,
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
            1507.0,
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
            1507.0,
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
            1539.0,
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
            1537.0,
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
            1567.0,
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
            1537.0,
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
            1567.0,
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
            1537.0,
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
            1567.0,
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
            1567.0,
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
            1599.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "c-isD",
          "maxclass": "comment",
          "patching_rect": [
            1238.0,
            1601.0,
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
            1599.0,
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
            1599.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "c-isW",
          "maxclass": "comment",
          "patching_rect": [
            1488.0,
            1601.0,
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
            1599.0,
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
            1635.0,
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
            1635.0,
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
            1667.0,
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
            1667.0,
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
            1667.0,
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
            1667.0,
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
            1667.0,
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
            1667.0,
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
            1740.0,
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
            1770.0,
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
            1770.0,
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
            2180.0,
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
            2210.0,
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
            1805.0,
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
            1805.0,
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
            1805.0,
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
            1833.0,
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
            1833.0,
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
            1861.0,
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
            1861.0,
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
            1861.0,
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
            1889.0,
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
            1889.0,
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
            1927.0,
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
            1927.0,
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
            1927.0,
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
            1955.0,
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
            1955.0,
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
            1983.0,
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
            1983.0,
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
            1983.0,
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
            2011.0,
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
            2011.0,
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
            2049.0,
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
            2049.0,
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
            2049.0,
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
            2077.0,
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
            2077.0,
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
            2105.0,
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
            2105.0,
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
            2105.0,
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
            2133.0,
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
            2133.0,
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
            970.0,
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
            1000.0,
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
            450.0,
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
            475.0,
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
            475.0,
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
            475.0,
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
          "id": "v01",
          "maxclass": "flonum",
          "patching_rect": [
            260.0,
            475.0,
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
          "id": "v02",
          "maxclass": "flonum",
          "patching_rect": [
            330.0,
            475.0,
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
          "id": "p0",
          "maxclass": "newobj",
          "patching_rect": [
            410.0,
            475.0,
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
            475.0,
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
            507.0,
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
            507.0,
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
            507.0,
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
          "id": "v11",
          "maxclass": "flonum",
          "patching_rect": [
            260.0,
            507.0,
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
          "id": "v12",
          "maxclass": "flonum",
          "patching_rect": [
            330.0,
            507.0,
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
          "id": "p1",
          "maxclass": "newobj",
          "patching_rect": [
            410.0,
            507.0,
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
            507.0,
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
            539.0,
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
            539.0,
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
            539.0,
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
          "id": "v21",
          "maxclass": "flonum",
          "patching_rect": [
            260.0,
            539.0,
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
          "id": "v22",
          "maxclass": "flonum",
          "patching_rect": [
            330.0,
            539.0,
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
          "id": "p2",
          "maxclass": "newobj",
          "patching_rect": [
            410.0,
            539.0,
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
            539.0,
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
            475.0,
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
            475.0,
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
          "id": "sepP",
          "maxclass": "newobj",
          "patching_rect": [
            820.0,
            475.0,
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
            507.0,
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
            507.0,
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
            507.0,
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
            507.0,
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
            507.0,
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
            590.0,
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
            590.0,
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
            590.0,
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
            590.0,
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
            625.0,
            90.0,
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
          "text": "route 0 1 2 3 4"
        }
      },
      {
        "box": {
          "id": "x00",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            655.0,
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
            681.0,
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
            711.0,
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
            737.0,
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
            767.0,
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
            793.0,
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
            625.0,
            90.0,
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
          "text": "route 0 1 2 3 4"
        }
      },
      {
        "box": {
          "id": "x10",
          "maxclass": "newobj",
          "patching_rect": [
            360.0,
            655.0,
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
            681.0,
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
            711.0,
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
            737.0,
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
            767.0,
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
            793.0,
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
            625.0,
            90.0,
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
          "text": "route 0 1 2 3 4"
        }
      },
      {
        "box": {
          "id": "x20",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            655.0,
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
            681.0,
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
            711.0,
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
            737.0,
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
            767.0,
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
            793.0,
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
            835.0,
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
            865.0,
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
            865.0,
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
            865.0,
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
            893.0,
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
            893.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "bang"
          ],
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "oc0",
          "maxclass": "comment",
          "patching_rect": [
            108.0,
            895.0,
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
            893.0,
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
            893.0,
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
            893.0,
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
            923.0,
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
            923.0,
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
            957.0,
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
            957.0,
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
            957.0,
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
            985.0,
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
            985.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "bang"
          ],
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "oc1",
          "maxclass": "comment",
          "patching_rect": [
            108.0,
            987.0,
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
            985.0,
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
            985.0,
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
            985.0,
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
            1015.0,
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
            1015.0,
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
            1049.0,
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
            1049.0,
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
            1049.0,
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
            1077.0,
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
            1077.0,
            24.0,
            24.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "bang"
          ],
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "oc2",
          "maxclass": "comment",
          "patching_rect": [
            108.0,
            1079.0,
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
            1077.0,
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
            1077.0,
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
            1077.0,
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
            1107.0,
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
            1107.0,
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
            835.0,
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
            865.0,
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
            895.0,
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
            20.0,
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
            46.0,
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
          ]
        }
      },
      {
        "box": {
          "id": "scrP",
          "maxclass": "newobj",
          "patching_rect": [
            1900.0,
            46.0,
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
            210.0,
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
            78.0,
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
            78.0,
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
          "id": "scrpwide",
          "maxclass": "newobj",
          "patching_rect": [
            1900.0,
            78.0,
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
            106.0,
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
            106.0,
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
          "id": "scrphigh",
          "maxclass": "newobj",
          "patching_rect": [
            1900.0,
            106.0,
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
            134.0,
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
            134.0,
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
          "id": "scrppreview",
          "maxclass": "newobj",
          "patching_rect": [
            1900.0,
            134.0,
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
            162.0,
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
            162.0,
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
          "id": "scrpdetail",
          "maxclass": "newobj",
          "patching_rect": [
            1900.0,
            162.0,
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
            190.0,
            16.0,
            16.0
          ],
          "numinlets": 1,
          "numoutlets": 1,
          "outlettype": [
            "int"
          ],
          "parameter_enable": 0
        }
      },
      {
        "box": {
          "id": "c-scrF",
          "maxclass": "comment",
          "patching_rect": [
            1700.0,
            188.0,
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
            188.0,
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
            240.0,
            300.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "1280 x 720, liquid at 640 x 360"
        }
      },
      {
        "box": {
          "id": "scrR",
          "maxclass": "newobj",
          "patching_rect": [
            2130.0,
            210.0,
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
            240.0,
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
            600.0,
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
          "id": "dir",
          "maxclass": "newobj",
          "patching_rect": [
            1210.0,
            600.0,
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
            600.0,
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
            630.0,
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
            632.0,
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
            700.0,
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
            700.0,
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
            730.0,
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
            730.0,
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
          "id": "c-sc",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            80.0,
            700.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "2. combination scenes (each restarts the fluids; 'liquid' ticks and models are left as you set them)"
        }
      },
      {
        "box": {
          "id": "halt",
          "maxclass": "message",
          "patching_rect": [
            760.0,
            78.0,
            40.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "stop",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "halts",
          "maxclass": "newobj",
          "patching_rect": [
            810.0,
            78.0,
            90.0,
            22.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "s combo_stop"
        }
      },
      {
        "box": {
          "id": "haltr",
          "maxclass": "newobj",
          "patching_rect": [
            910.0,
            78.0,
            90.0,
            22.0
          ],
          "numinlets": 0,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "r combo_stop"
        }
      },
      {
        "box": {
          "id": "c0",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            105.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1. stirred layers",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c0t",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            145.0,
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
          "id": "c0d",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            175.0,
            128.0,
            100.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "stir off, rock off, dance off, hand off, aim 0. -0.6 0., cam orbit 0 6 1.8, stir 0.25 0.8 1.6, cam orbit 10 6 2",
          "linecount": 6
        }
      },
      {
        "box": {
          "id": "c0h",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            280.0,
            128.0,
            150.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, stirrer off, pour off, param pour_phase -1, ghost off, well 0 0 0 0 1 0, gravity 0 -9.81 0, clearbodies, shapes 5, phases 3",
          "linecount": 9
        }
      },
      {
        "box": {
          "id": "c0c0",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            2260.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.5 150.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c0l0",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            2340.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1. 0.62 0.08 0.92 0. 0.12 0.05",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c0c1",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            2286.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0 20.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c0l1",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            2380.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.15 0.5 0.95 0.45 0. 0.05 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c0c2",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            2312.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.7 20.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c0l2",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            2420.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.95 0.15 0.45 1. 0. 0.45 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c0s",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            2464.0,
            50.0,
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
          "id": "c0n",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            2492.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param nf 3",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c0z",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            2520.0,
            128.0,
            130.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fill layers, reset, objects 8000, param object_scale 0.06",
          "linecount": 8
        }
      },
      {
        "box": {
          "id": "c1",
          "maxclass": "message",
          "patching_rect": [
            155.0,
            105.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "2. poltergeist in oil and water",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c1t",
          "maxclass": "newobj",
          "patching_rect": [
            155.0,
            145.0,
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
          "id": "c1d",
          "maxclass": "message",
          "patching_rect": [
            155.0,
            175.0,
            128.0,
            100.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "stir off, rock off, dance off, hand off, aim 0. -0.6 0., cam orbit 0 6 1.8, stir 0.3 0.8 1.3 1, cam orbit 6 6 3",
          "linecount": 6
        }
      },
      {
        "box": {
          "id": "c1h",
          "maxclass": "message",
          "patching_rect": [
            155.0,
            280.0,
            128.0,
            150.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, stirrer off, pour off, param pour_phase -1, ghost off, well 0 0 0 0 1 0, gravity 0 -9.81 0, clearbodies, shapes 5, phases 2",
          "linecount": 9
        }
      },
      {
        "box": {
          "id": "c1c0",
          "maxclass": "message",
          "patching_rect": [
            155.0,
            2260.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.3 15.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c1l0",
          "maxclass": "message",
          "patching_rect": [
            155.0,
            2340.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.15 0.5 0.95 0.45 0. 0.05 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c1c1",
          "maxclass": "message",
          "patching_rect": [
            155.0,
            2286.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.7 60.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c1l1",
          "maxclass": "message",
          "patching_rect": [
            155.0,
            2380.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.85 0.75 0.2 0.7 0.1 0.08 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c1c2",
          "maxclass": "message",
          "patching_rect": [
            155.0,
            2312.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0 30.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c1l2",
          "maxclass": "message",
          "patching_rect": [
            155.0,
            2420.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.95 0.15 0.45 1. 0. 0.45 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c1s",
          "maxclass": "message",
          "patching_rect": [
            155.0,
            2464.0,
            50.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c1n",
          "maxclass": "message",
          "patching_rect": [
            155.0,
            2492.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param nf 2",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c1z",
          "maxclass": "message",
          "patching_rect": [
            155.0,
            2520.0,
            128.0,
            130.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fill layers, reset, objects 8000, param object_scale 0.06",
          "linecount": 8
        }
      },
      {
        "box": {
          "id": "c2",
          "maxclass": "message",
          "patching_rect": [
            290.0,
            105.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "3. rocking tank, path camera",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c2t",
          "maxclass": "newobj",
          "patching_rect": [
            290.0,
            145.0,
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
          "id": "c2d",
          "maxclass": "message",
          "patching_rect": [
            290.0,
            175.0,
            128.0,
            100.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "stir off, rock off, dance off, hand off, aim 0. -0.6 0., cam orbit 0 6 1.8, rock 18 3.5, cam path 5",
          "linecount": 6
        }
      },
      {
        "box": {
          "id": "c2h",
          "maxclass": "message",
          "patching_rect": [
            290.0,
            280.0,
            128.0,
            150.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, stirrer off, pour off, param pour_phase -1, ghost off, well 0 0 0 0 1 0, gravity 0 -9.81 0, clearbodies, shapes 5, phases 3",
          "linecount": 9
        }
      },
      {
        "box": {
          "id": "c2c0",
          "maxclass": "message",
          "patching_rect": [
            290.0,
            2260.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.4 250.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c2l0",
          "maxclass": "message",
          "patching_rect": [
            290.0,
            2340.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1. 0.62 0.08 0.92 0. 0.12 0.05",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c2c1",
          "maxclass": "message",
          "patching_rect": [
            290.0,
            2286.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0 20.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c2l1",
          "maxclass": "message",
          "patching_rect": [
            290.0,
            2380.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.15 0.5 0.95 0.45 0. 0.05 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c2c2",
          "maxclass": "message",
          "patching_rect": [
            290.0,
            2312.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.8 120.0 0.5",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c2l2",
          "maxclass": "message",
          "patching_rect": [
            290.0,
            2420.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.95 0.15 0.45 1. 0. 0.45 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c2s",
          "maxclass": "message",
          "patching_rect": [
            290.0,
            2464.0,
            50.0,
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
          "id": "c2n",
          "maxclass": "message",
          "patching_rect": [
            290.0,
            2492.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param nf 3",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c2z",
          "maxclass": "message",
          "patching_rect": [
            290.0,
            2520.0,
            128.0,
            130.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fill columns, reset, objects 8000, param object_scale 0.06",
          "linecount": 8
        }
      },
      {
        "box": {
          "id": "c3",
          "maxclass": "message",
          "patching_rect": [
            425.0,
            105.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "4. weightless planet",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c3t",
          "maxclass": "newobj",
          "patching_rect": [
            425.0,
            145.0,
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
          "id": "c3d",
          "maxclass": "message",
          "patching_rect": [
            425.0,
            175.0,
            128.0,
            100.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "stir off, rock off, dance off, hand off, aim 0. -0.6 0., cam orbit 0 6 1.8, cam orbit 14 5 1",
          "linecount": 6
        }
      },
      {
        "box": {
          "id": "c3h",
          "maxclass": "message",
          "patching_rect": [
            425.0,
            280.0,
            128.0,
            150.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, stirrer off, pour off, param pour_phase -1, ghost off, well 0 0 0 0 1 0, gravity 0 -9.81 0, clearbodies, shapes 5, phases 3",
          "linecount": 9
        }
      },
      {
        "box": {
          "id": "c3c0",
          "maxclass": "message",
          "patching_rect": [
            425.0,
            2260.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.6 80.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c3l0",
          "maxclass": "message",
          "patching_rect": [
            425.0,
            2340.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.75 0.78 0.82 1. 1. 0.15 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c3c1",
          "maxclass": "message",
          "patching_rect": [
            425.0,
            2286.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0 60.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c3l1",
          "maxclass": "message",
          "patching_rect": [
            425.0,
            2380.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.15 0.5 0.95 0.45 0. 0.05 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c3c2",
          "maxclass": "message",
          "patching_rect": [
            425.0,
            2312.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.6 40.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c3l2",
          "maxclass": "message",
          "patching_rect": [
            425.0,
            2420.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.2 1. 0.5 1. 0. 0.4 0.6",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c3s",
          "maxclass": "message",
          "patching_rect": [
            425.0,
            2464.0,
            50.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.2",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c3n",
          "maxclass": "message",
          "patching_rect": [
            425.0,
            2492.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param nf 3",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c3z",
          "maxclass": "message",
          "patching_rect": [
            425.0,
            2520.0,
            128.0,
            130.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fill mixed, reset, objects 8000, param object_scale 0.06, gravity 0 0 0, well 0. -0.4 0. 14 0.7 0.8",
          "linecount": 8
        }
      },
      {
        "box": {
          "id": "c4",
          "maxclass": "message",
          "patching_rect": [
            560.0,
            105.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "5. ceiling fall and back",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c4t",
          "maxclass": "newobj",
          "patching_rect": [
            560.0,
            145.0,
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
          "id": "c4d",
          "maxclass": "message",
          "patching_rect": [
            560.0,
            175.0,
            128.0,
            100.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "stir off, rock off, dance off, hand off, aim 0. -0.6 0., cam orbit 0 6 1.8, cam orbit 5 6.5 0.5",
          "linecount": 6
        }
      },
      {
        "box": {
          "id": "c4h",
          "maxclass": "message",
          "patching_rect": [
            560.0,
            280.0,
            128.0,
            150.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, stirrer off, pour off, param pour_phase -1, ghost off, well 0 0 0 0 1 0, gravity 0 -9.81 0, clearbodies, shapes 5, phases 3",
          "linecount": 9
        }
      },
      {
        "box": {
          "id": "c4c0",
          "maxclass": "message",
          "patching_rect": [
            560.0,
            2260.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.5 150.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c4l0",
          "maxclass": "message",
          "patching_rect": [
            560.0,
            2340.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.75 0.78 0.82 1. 1. 0.15 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c4c1",
          "maxclass": "message",
          "patching_rect": [
            560.0,
            2286.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0 20.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c4l1",
          "maxclass": "message",
          "patching_rect": [
            560.0,
            2380.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.15 0.5 0.95 0.45 0. 0.05 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c4c2",
          "maxclass": "message",
          "patching_rect": [
            560.0,
            2312.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.7 20.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c4l2",
          "maxclass": "message",
          "patching_rect": [
            560.0,
            2420.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.2 1. 0.5 1. 0. 0.4 0.6",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c4s",
          "maxclass": "message",
          "patching_rect": [
            560.0,
            2464.0,
            50.0,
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
          "id": "c4n",
          "maxclass": "message",
          "patching_rect": [
            560.0,
            2492.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param nf 3",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c4z",
          "maxclass": "message",
          "patching_rect": [
            560.0,
            2520.0,
            128.0,
            130.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fill layers, reset, objects 8000, param object_scale 0.06",
          "linecount": 8
        }
      },
      {
        "box": {
          "id": "c4w0",
          "maxclass": "newobj",
          "patching_rect": [
            560.0,
            2680.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "del 3000"
        }
      },
      {
        "box": {
          "id": "c4f0",
          "maxclass": "message",
          "patching_rect": [
            560.0,
            2706.0,
            128.0,
            34.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "gravity 0 9.81 0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c4w1",
          "maxclass": "newobj",
          "patching_rect": [
            560.0,
            2742.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "del 8000"
        }
      },
      {
        "box": {
          "id": "c4f1",
          "maxclass": "message",
          "patching_rect": [
            560.0,
            2768.0,
            128.0,
            34.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "gravity 0 -9.81 0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c5",
          "maxclass": "message",
          "patching_rect": [
            695.0,
            105.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "6. bodies on layered fluids",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c5t",
          "maxclass": "newobj",
          "patching_rect": [
            695.0,
            145.0,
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
          "id": "c5d",
          "maxclass": "message",
          "patching_rect": [
            695.0,
            175.0,
            128.0,
            100.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "stir off, rock off, dance off, hand off, aim 0. -0.6 0., cam orbit 0 6 1.8, cam orbit 8 6 2.5",
          "linecount": 6
        }
      },
      {
        "box": {
          "id": "c5h",
          "maxclass": "message",
          "patching_rect": [
            695.0,
            280.0,
            128.0,
            150.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, stirrer off, pour off, param pour_phase -1, ghost off, well 0 0 0 0 1 0, gravity 0 -9.81 0, clearbodies, shapes 5, phases 3",
          "linecount": 9
        }
      },
      {
        "box": {
          "id": "c5c0",
          "maxclass": "message",
          "patching_rect": [
            695.0,
            2260.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.5 150.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c5l0",
          "maxclass": "message",
          "patching_rect": [
            695.0,
            2340.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1. 0.62 0.08 0.92 0. 0.12 0.05",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c5c1",
          "maxclass": "message",
          "patching_rect": [
            695.0,
            2286.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0 20.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c5l1",
          "maxclass": "message",
          "patching_rect": [
            695.0,
            2380.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.15 0.5 0.95 0.45 0. 0.05 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c5c2",
          "maxclass": "message",
          "patching_rect": [
            695.0,
            2312.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.7 20.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c5l2",
          "maxclass": "message",
          "patching_rect": [
            695.0,
            2420.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.85 0.75 0.2 0.7 0.1 0.08 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c5s",
          "maxclass": "message",
          "patching_rect": [
            695.0,
            2464.0,
            50.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.8",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c5n",
          "maxclass": "message",
          "patching_rect": [
            695.0,
            2492.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param nf 3",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c5z",
          "maxclass": "message",
          "patching_rect": [
            695.0,
            2520.0,
            128.0,
            130.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fill layers, reset, objects 8000, param object_scale 0.06",
          "linecount": 8
        }
      },
      {
        "box": {
          "id": "c5w0",
          "maxclass": "newobj",
          "patching_rect": [
            695.0,
            2680.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "del 3000"
        }
      },
      {
        "box": {
          "id": "c5f0",
          "maxclass": "message",
          "patching_rect": [
            695.0,
            2706.0,
            128.0,
            34.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "body sphere 0.3 -0.5 1.2 0. 1.2 3",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c5w1",
          "maxclass": "newobj",
          "patching_rect": [
            695.0,
            2742.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "del 3500"
        }
      },
      {
        "box": {
          "id": "c5f1",
          "maxclass": "message",
          "patching_rect": [
            695.0,
            2768.0,
            128.0,
            34.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "body box 0.3 0.2 0.25 0.6 1.2 0.2 0.5 4",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c6",
          "maxclass": "message",
          "patching_rect": [
            830.0,
            105.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "7. double pour",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c6t",
          "maxclass": "newobj",
          "patching_rect": [
            830.0,
            145.0,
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
          "id": "c6d",
          "maxclass": "message",
          "patching_rect": [
            830.0,
            175.0,
            128.0,
            100.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "stir off, rock off, dance off, hand off, aim 0. -0.6 0., cam orbit 0 6 1.8, cam orbit 6 6 2",
          "linecount": 6
        }
      },
      {
        "box": {
          "id": "c6h",
          "maxclass": "message",
          "patching_rect": [
            830.0,
            280.0,
            128.0,
            150.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, stirrer off, pour off, param pour_phase -1, ghost off, well 0 0 0 0 1 0, gravity 0 -9.81 0, clearbodies, shapes 5, phases 3",
          "linecount": 9
        }
      },
      {
        "box": {
          "id": "c6c0",
          "maxclass": "message",
          "patching_rect": [
            830.0,
            2260.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0 15.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c6l0",
          "maxclass": "message",
          "patching_rect": [
            830.0,
            2340.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.15 0.5 0.95 0.45 0. 0.05 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c6c1",
          "maxclass": "message",
          "patching_rect": [
            830.0,
            2286.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.6 200.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c6l1",
          "maxclass": "message",
          "patching_rect": [
            830.0,
            2380.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1. 0.62 0.08 0.92 0. 0.12 0.05",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c6c2",
          "maxclass": "message",
          "patching_rect": [
            830.0,
            2312.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.7 30.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c6l2",
          "maxclass": "message",
          "patching_rect": [
            830.0,
            2420.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.2 1. 0.5 1. 0. 0.4 0.6",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c6s",
          "maxclass": "message",
          "patching_rect": [
            830.0,
            2464.0,
            50.0,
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
          "id": "c6n",
          "maxclass": "message",
          "patching_rect": [
            830.0,
            2492.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param nf 3",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c6z",
          "maxclass": "message",
          "patching_rect": [
            830.0,
            2520.0,
            128.0,
            130.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fill layers, reset, objects 8000, param object_scale 0.06, param pour_phase 1, pour -0.7 1.3 0. 0.8 -1.5 0. 0.15",
          "linecount": 8
        }
      },
      {
        "box": {
          "id": "c6w0",
          "maxclass": "newobj",
          "patching_rect": [
            830.0,
            2680.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "del 6000"
        }
      },
      {
        "box": {
          "id": "c6f0",
          "maxclass": "message",
          "patching_rect": [
            830.0,
            2706.0,
            128.0,
            34.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param pour_phase 2, pour 0.7 1.3 0. -0.8 -1.5 0. 0.15",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c6w1",
          "maxclass": "newobj",
          "patching_rect": [
            830.0,
            2742.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "del 13000"
        }
      },
      {
        "box": {
          "id": "c6f1",
          "maxclass": "message",
          "patching_rect": [
            830.0,
            2768.0,
            128.0,
            34.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pour off",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c7",
          "maxclass": "message",
          "patching_rect": [
            965.0,
            105.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "8. ghost dancer",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c7t",
          "maxclass": "newobj",
          "patching_rect": [
            965.0,
            145.0,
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
          "id": "c7d",
          "maxclass": "message",
          "patching_rect": [
            965.0,
            175.0,
            128.0,
            100.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "stir off, rock off, dance off, hand off, aim 0. -0.6 0., cam orbit 0 6 1.8, dance 0.9 1.4 -0.9, cam orbit 7 6 2.5",
          "linecount": 6
        }
      },
      {
        "box": {
          "id": "c7h",
          "maxclass": "message",
          "patching_rect": [
            965.0,
            280.0,
            128.0,
            150.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, stirrer off, pour off, param pour_phase -1, ghost off, well 0 0 0 0 1 0, gravity 0 -9.81 0, clearbodies, shapes 5, phases 3",
          "linecount": 9
        }
      },
      {
        "box": {
          "id": "c7c0",
          "maxclass": "message",
          "patching_rect": [
            965.0,
            2260.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.3 40.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c7l0",
          "maxclass": "message",
          "patching_rect": [
            965.0,
            2340.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.2 1. 0.5 1. 0. 0.4 0.6",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c7c1",
          "maxclass": "message",
          "patching_rect": [
            965.0,
            2286.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0 20.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c7l1",
          "maxclass": "message",
          "patching_rect": [
            965.0,
            2380.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.15 0.5 0.95 0.45 0. 0.05 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c7c2",
          "maxclass": "message",
          "patching_rect": [
            965.0,
            2312.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.8 100.0 0.5",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c7l2",
          "maxclass": "message",
          "patching_rect": [
            965.0,
            2420.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.95 0.15 0.45 1. 0. 0.45 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c7s",
          "maxclass": "message",
          "patching_rect": [
            965.0,
            2464.0,
            50.0,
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
          "id": "c7n",
          "maxclass": "message",
          "patching_rect": [
            965.0,
            2492.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param nf 3",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c7z",
          "maxclass": "message",
          "patching_rect": [
            965.0,
            2520.0,
            128.0,
            130.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fill columns, reset, objects 8000, param object_scale 0.06",
          "linecount": 8
        }
      },
      {
        "box": {
          "id": "c8",
          "maxclass": "message",
          "patching_rect": [
            1100.0,
            105.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "9. pour over a hidden dome",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c8t",
          "maxclass": "newobj",
          "patching_rect": [
            1100.0,
            145.0,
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
          "id": "c8d",
          "maxclass": "message",
          "patching_rect": [
            1100.0,
            175.0,
            128.0,
            100.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "stir off, rock off, dance off, hand off, aim 0. -0.6 0., cam orbit 0 6 1.8, cam orbit 9 6 1.5",
          "linecount": 6
        }
      },
      {
        "box": {
          "id": "c8h",
          "maxclass": "message",
          "patching_rect": [
            1100.0,
            280.0,
            128.0,
            150.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, stirrer off, pour off, param pour_phase -1, ghost off, well 0 0 0 0 1 0, gravity 0 -9.81 0, clearbodies, shapes 5, phases 2",
          "linecount": 9
        }
      },
      {
        "box": {
          "id": "c8c0",
          "maxclass": "message",
          "patching_rect": [
            1100.0,
            2260.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0 20.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c8l0",
          "maxclass": "message",
          "patching_rect": [
            1100.0,
            2340.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.15 0.5 0.95 0.45 0. 0.05 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c8c1",
          "maxclass": "message",
          "patching_rect": [
            1100.0,
            2286.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.4 200.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c8l1",
          "maxclass": "message",
          "patching_rect": [
            1100.0,
            2380.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1. 0.62 0.08 0.92 0. 0.12 0.05",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c8c2",
          "maxclass": "message",
          "patching_rect": [
            1100.0,
            2312.0,
            128.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0 30.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c8l2",
          "maxclass": "message",
          "patching_rect": [
            1100.0,
            2420.0,
            128.0,
            36.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.95 0.15 0.45 1. 0. 0.45 0.",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c8s",
          "maxclass": "message",
          "patching_rect": [
            1100.0,
            2464.0,
            50.0,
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
          "id": "c8n",
          "maxclass": "message",
          "patching_rect": [
            1100.0,
            2492.0,
            90.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "param nf 2",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c8z",
          "maxclass": "message",
          "patching_rect": [
            1100.0,
            2520.0,
            128.0,
            130.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fill layers, reset, objects 8000, param object_scale 0.06, ghost 1 0. -1.1 0. 0.7, param pour_phase 1, pour 0. 1.3 0. 0.2 -1.5 0. 0.18",
          "linecount": 8
        }
      },
      {
        "box": {
          "id": "c8w0",
          "maxclass": "newobj",
          "patching_rect": [
            1100.0,
            2680.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "del 12000"
        }
      },
      {
        "box": {
          "id": "c8f0",
          "maxclass": "message",
          "patching_rect": [
            1100.0,
            2706.0,
            128.0,
            34.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pour off",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c-tl",
          "maxclass": "comment",
          "patching_rect": [
            1210.0,
            1040.0,
            420.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "7. play on top of any scene: XY pad = hidden hand, lift = its height"
        }
      },
      {
        "box": {
          "id": "pad",
          "maxclass": "pictslider",
          "patching_rect": [
            1210.0,
            1065.0,
            120.0,
            120.0
          ],
          "numinlets": 2,
          "numoutlets": 2,
          "outlettype": [
            "int",
            "int"
          ]
        }
      },
      {
        "box": {
          "id": "padP",
          "maxclass": "newobj",
          "patching_rect": [
            1340.0,
            1065.0,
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
            1065.0,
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
            1100.0,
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
            1100.0,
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
          "id": "lfP",
          "maxclass": "newobj",
          "patching_rect": [
            1445.0,
            1100.0,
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
            1195.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "hand off",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tl1",
          "maxclass": "message",
          "patching_rect": [
            1288.0,
            1195.0,
            115.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "stir 0.25 0.8 1.6",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tl2",
          "maxclass": "message",
          "patching_rect": [
            1411.0,
            1195.0,
            60.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "stir off",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "tl3",
          "maxclass": "message",
          "patching_rect": [
            1479.0,
            1195.0,
            70.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "dance off",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "cm0",
          "maxclass": "message",
          "patching_rect": [
            1210.0,
            1225.0,
            122.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "cam orbit 0 6 1.8",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "cm1",
          "maxclass": "message",
          "patching_rect": [
            1340.0,
            1225.0,
            122.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "cam orbit 25 6 3",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "cm2",
          "maxclass": "message",
          "patching_rect": [
            1470.0,
            1225.0,
            122.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "cam path 4",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "br1",
          "maxclass": "message",
          "patching_rect": [
            1210.0,
            1255.0,
            122.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "breathe 0.3 1. 6",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "br0",
          "maxclass": "message",
          "patching_rect": [
            1340.0,
            1255.0,
            140.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "breathe off, level 0.5",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "c-br",
          "maxclass": "comment",
          "patching_rect": [
            1490.0,
            1257.0,
            140.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "isosurface breathing"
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
            "r0",
            3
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
            "r1",
            3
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
            "r2",
            3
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
            "r0",
            4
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
            4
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
            4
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
            "halt",
            0
          ],
          "destination": [
            "halts",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c0",
            0
          ],
          "destination": [
            "c0t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c0t",
            5
          ],
          "destination": [
            "halt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c0t",
            4
          ],
          "destination": [
            "c0d",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c0d",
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
            "c0t",
            3
          ],
          "destination": [
            "c0h",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c0h",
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
            "c0t",
            2
          ],
          "destination": [
            "c0c0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c0c0",
            0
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
            "c0t",
            2
          ],
          "destination": [
            "c0l0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c0l0",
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
            "c0t",
            2
          ],
          "destination": [
            "c0c1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c0c1",
            0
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
            "c0t",
            2
          ],
          "destination": [
            "c0l1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c0l1",
            0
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
            "c0t",
            2
          ],
          "destination": [
            "c0c2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c0c2",
            0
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
            "c0t",
            2
          ],
          "destination": [
            "c0l2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c0l2",
            0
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
            "c0t",
            2
          ],
          "destination": [
            "c0s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c0s",
            0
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
            "c0t",
            2
          ],
          "destination": [
            "c0n",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c0n",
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
            "c0t",
            1
          ],
          "destination": [
            "c0z",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c0z",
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
            "c1",
            0
          ],
          "destination": [
            "c1t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c1t",
            5
          ],
          "destination": [
            "halt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c1t",
            4
          ],
          "destination": [
            "c1d",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c1d",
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
            "c1t",
            3
          ],
          "destination": [
            "c1h",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c1h",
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
            "c1t",
            2
          ],
          "destination": [
            "c1c0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c1c0",
            0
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
            "c1t",
            2
          ],
          "destination": [
            "c1l0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c1l0",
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
            "c1t",
            2
          ],
          "destination": [
            "c1c1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c1c1",
            0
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
            "c1t",
            2
          ],
          "destination": [
            "c1l1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c1l1",
            0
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
            "c1t",
            2
          ],
          "destination": [
            "c1c2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c1c2",
            0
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
            "c1t",
            2
          ],
          "destination": [
            "c1l2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c1l2",
            0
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
            "c1t",
            2
          ],
          "destination": [
            "c1s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c1s",
            0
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
            "c1t",
            2
          ],
          "destination": [
            "c1n",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c1n",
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
            "c1t",
            1
          ],
          "destination": [
            "c1z",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c1z",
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
            "c2",
            0
          ],
          "destination": [
            "c2t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c2t",
            5
          ],
          "destination": [
            "halt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c2t",
            4
          ],
          "destination": [
            "c2d",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c2d",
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
            "c2t",
            3
          ],
          "destination": [
            "c2h",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c2h",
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
            "c2t",
            2
          ],
          "destination": [
            "c2c0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c2c0",
            0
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
            "c2t",
            2
          ],
          "destination": [
            "c2l0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c2l0",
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
            "c2t",
            2
          ],
          "destination": [
            "c2c1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c2c1",
            0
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
            "c2t",
            2
          ],
          "destination": [
            "c2l1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c2l1",
            0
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
            "c2t",
            2
          ],
          "destination": [
            "c2c2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c2c2",
            0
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
            "c2t",
            2
          ],
          "destination": [
            "c2l2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c2l2",
            0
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
            "c2t",
            2
          ],
          "destination": [
            "c2s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c2s",
            0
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
            "c2t",
            2
          ],
          "destination": [
            "c2n",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c2n",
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
            "c2t",
            1
          ],
          "destination": [
            "c2z",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c2z",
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
            "c3",
            0
          ],
          "destination": [
            "c3t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c3t",
            5
          ],
          "destination": [
            "halt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c3t",
            4
          ],
          "destination": [
            "c3d",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c3d",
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
            "c3t",
            3
          ],
          "destination": [
            "c3h",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c3h",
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
            "c3t",
            2
          ],
          "destination": [
            "c3c0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c3c0",
            0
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
            "c3t",
            2
          ],
          "destination": [
            "c3l0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c3l0",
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
            "c3t",
            2
          ],
          "destination": [
            "c3c1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c3c1",
            0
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
            "c3t",
            2
          ],
          "destination": [
            "c3l1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c3l1",
            0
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
            "c3t",
            2
          ],
          "destination": [
            "c3c2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c3c2",
            0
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
            "c3t",
            2
          ],
          "destination": [
            "c3l2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c3l2",
            0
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
            "c3t",
            2
          ],
          "destination": [
            "c3s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c3s",
            0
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
            "c3t",
            2
          ],
          "destination": [
            "c3n",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c3n",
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
            "c3t",
            1
          ],
          "destination": [
            "c3z",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c3z",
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
            "c4",
            0
          ],
          "destination": [
            "c4t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4t",
            5
          ],
          "destination": [
            "halt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4t",
            4
          ],
          "destination": [
            "c4d",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4d",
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
            "c4t",
            3
          ],
          "destination": [
            "c4h",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4h",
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
            "c4t",
            2
          ],
          "destination": [
            "c4c0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4c0",
            0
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
            "c4t",
            2
          ],
          "destination": [
            "c4l0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4l0",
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
            "c4t",
            2
          ],
          "destination": [
            "c4c1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4c1",
            0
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
            "c4t",
            2
          ],
          "destination": [
            "c4l1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4l1",
            0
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
            "c4t",
            2
          ],
          "destination": [
            "c4c2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4c2",
            0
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
            "c4t",
            2
          ],
          "destination": [
            "c4l2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4l2",
            0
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
            "c4t",
            2
          ],
          "destination": [
            "c4s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4s",
            0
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
            "c4t",
            2
          ],
          "destination": [
            "c4n",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4n",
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
            "c4t",
            1
          ],
          "destination": [
            "c4z",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4z",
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
            "c4t",
            0
          ],
          "destination": [
            "c4w0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "haltr",
            0
          ],
          "destination": [
            "c4w0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4w0",
            0
          ],
          "destination": [
            "c4f0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4f0",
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
            "c4t",
            0
          ],
          "destination": [
            "c4w1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "haltr",
            0
          ],
          "destination": [
            "c4w1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4w1",
            0
          ],
          "destination": [
            "c4f1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c4f1",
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
            "c5",
            0
          ],
          "destination": [
            "c5t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5t",
            5
          ],
          "destination": [
            "halt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5t",
            4
          ],
          "destination": [
            "c5d",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5d",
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
            "c5t",
            3
          ],
          "destination": [
            "c5h",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5h",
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
            "c5t",
            2
          ],
          "destination": [
            "c5c0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5c0",
            0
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
            "c5t",
            2
          ],
          "destination": [
            "c5l0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5l0",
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
            "c5t",
            2
          ],
          "destination": [
            "c5c1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5c1",
            0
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
            "c5t",
            2
          ],
          "destination": [
            "c5l1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5l1",
            0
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
            "c5t",
            2
          ],
          "destination": [
            "c5c2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5c2",
            0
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
            "c5t",
            2
          ],
          "destination": [
            "c5l2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5l2",
            0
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
            "c5t",
            2
          ],
          "destination": [
            "c5s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5s",
            0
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
            "c5t",
            2
          ],
          "destination": [
            "c5n",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5n",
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
            "c5t",
            1
          ],
          "destination": [
            "c5z",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5z",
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
            "c5t",
            0
          ],
          "destination": [
            "c5w0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "haltr",
            0
          ],
          "destination": [
            "c5w0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5w0",
            0
          ],
          "destination": [
            "c5f0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5f0",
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
            "c5t",
            0
          ],
          "destination": [
            "c5w1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "haltr",
            0
          ],
          "destination": [
            "c5w1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5w1",
            0
          ],
          "destination": [
            "c5f1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c5f1",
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
            "c6",
            0
          ],
          "destination": [
            "c6t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6t",
            5
          ],
          "destination": [
            "halt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6t",
            4
          ],
          "destination": [
            "c6d",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6d",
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
            "c6t",
            3
          ],
          "destination": [
            "c6h",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6h",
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
            "c6t",
            2
          ],
          "destination": [
            "c6c0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6c0",
            0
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
            "c6t",
            2
          ],
          "destination": [
            "c6l0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6l0",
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
            "c6t",
            2
          ],
          "destination": [
            "c6c1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6c1",
            0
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
            "c6t",
            2
          ],
          "destination": [
            "c6l1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6l1",
            0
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
            "c6t",
            2
          ],
          "destination": [
            "c6c2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6c2",
            0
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
            "c6t",
            2
          ],
          "destination": [
            "c6l2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6l2",
            0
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
            "c6t",
            2
          ],
          "destination": [
            "c6s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6s",
            0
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
            "c6t",
            2
          ],
          "destination": [
            "c6n",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6n",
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
            "c6t",
            1
          ],
          "destination": [
            "c6z",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6z",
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
            "c6t",
            0
          ],
          "destination": [
            "c6w0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "haltr",
            0
          ],
          "destination": [
            "c6w0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6w0",
            0
          ],
          "destination": [
            "c6f0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6f0",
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
            "c6t",
            0
          ],
          "destination": [
            "c6w1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "haltr",
            0
          ],
          "destination": [
            "c6w1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6w1",
            0
          ],
          "destination": [
            "c6f1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c6f1",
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
            "c7",
            0
          ],
          "destination": [
            "c7t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c7t",
            5
          ],
          "destination": [
            "halt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c7t",
            4
          ],
          "destination": [
            "c7d",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c7d",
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
            "c7t",
            3
          ],
          "destination": [
            "c7h",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c7h",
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
            "c7t",
            2
          ],
          "destination": [
            "c7c0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c7c0",
            0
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
            "c7t",
            2
          ],
          "destination": [
            "c7l0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c7l0",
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
            "c7t",
            2
          ],
          "destination": [
            "c7c1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c7c1",
            0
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
            "c7t",
            2
          ],
          "destination": [
            "c7l1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c7l1",
            0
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
            "c7t",
            2
          ],
          "destination": [
            "c7c2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c7c2",
            0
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
            "c7t",
            2
          ],
          "destination": [
            "c7l2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c7l2",
            0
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
            "c7t",
            2
          ],
          "destination": [
            "c7s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c7s",
            0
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
            "c7t",
            2
          ],
          "destination": [
            "c7n",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c7n",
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
            "c7t",
            1
          ],
          "destination": [
            "c7z",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c7z",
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
            "c8",
            0
          ],
          "destination": [
            "c8t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8t",
            5
          ],
          "destination": [
            "halt",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8t",
            4
          ],
          "destination": [
            "c8d",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8d",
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
            "c8t",
            3
          ],
          "destination": [
            "c8h",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8h",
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
            "c8t",
            2
          ],
          "destination": [
            "c8c0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8c0",
            0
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
            "c8t",
            2
          ],
          "destination": [
            "c8l0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8l0",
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
            "c8t",
            2
          ],
          "destination": [
            "c8c1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8c1",
            0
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
            "c8t",
            2
          ],
          "destination": [
            "c8l1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8l1",
            0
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
            "c8t",
            2
          ],
          "destination": [
            "c8c2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8c2",
            0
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
            "c8t",
            2
          ],
          "destination": [
            "c8l2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8l2",
            0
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
            "c8t",
            2
          ],
          "destination": [
            "c8s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8s",
            0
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
            "c8t",
            2
          ],
          "destination": [
            "c8n",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8n",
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
            "c8t",
            1
          ],
          "destination": [
            "c8z",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8z",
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
            "c8t",
            0
          ],
          "destination": [
            "c8w0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "haltr",
            0
          ],
          "destination": [
            "c8w0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8w0",
            0
          ],
          "destination": [
            "c8f0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "c8f0",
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
            "lbt",
            0
          ],
          "destination": [
            "c0",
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
            "tl1",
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
            "tl2",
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
            "tl3",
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
            "br1",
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
            "br0",
            0
          ],
          "destination": [
            "dir",
            0
          ]
        }
      }
    ]
  }
}
