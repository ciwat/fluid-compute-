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
      80.0,
      1360.0,
      900.0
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
          "text": "fluid_multi: up to three fluids in one box, 8000 particles, one model per fluid"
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
          "id": "c-sc",
          "maxclass": "comment",
          "patching_rect": [
            20.0,
            80.0,
            300.0,
            20.0
          ],
          "numinlets": 1,
          "numoutlets": 0,
          "text": "2. scenes (each restarts the fluids)"
        }
      },
      {
        "box": {
          "id": "s0",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            105.0,
            160.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "heavy on top",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s0t",
          "maxclass": "newobj",
          "patching_rect": [
            20.0,
            135.0,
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
          "id": "s0h",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            165.0,
            160.0,
            90.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, pour off, param pour_phase -1, tilt 0 0, shapes 3, phases 3",
          "linecount": 5
        }
      },
      {
        "box": {
          "id": "s0z",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            265.0,
            160.0,
            62.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fill layers, reset, objects 8000, param object_scale 0.06",
          "linecount": 3
        }
      },
      {
        "box": {
          "id": "s0c0",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            335.0,
            130.0,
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
          "id": "s0c1",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            361.0,
            130.0,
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
          "id": "s0c2",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            387.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.6 60.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s0s",
          "maxclass": "message",
          "patching_rect": [
            20.0,
            413.0,
            50.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.3",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s1",
          "maxclass": "message",
          "patching_rect": [
            190.0,
            105.0,
            160.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "oil and water",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s1t",
          "maxclass": "newobj",
          "patching_rect": [
            190.0,
            135.0,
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
          "id": "s1h",
          "maxclass": "message",
          "patching_rect": [
            190.0,
            165.0,
            160.0,
            90.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, pour off, param pour_phase -1, tilt 0 0, shapes 3, phases 2",
          "linecount": 5
        }
      },
      {
        "box": {
          "id": "s1z",
          "maxclass": "message",
          "patching_rect": [
            190.0,
            265.0,
            160.0,
            62.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fill mixed, reset, objects 8000, param object_scale 0.06",
          "linecount": 3
        }
      },
      {
        "box": {
          "id": "s1c0",
          "maxclass": "message",
          "patching_rect": [
            190.0,
            335.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.3 10.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s1c1",
          "maxclass": "message",
          "patching_rect": [
            190.0,
            361.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.7 80.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s1c2",
          "maxclass": "message",
          "patching_rect": [
            190.0,
            387.0,
            130.0,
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
          "id": "s1s",
          "maxclass": "message",
          "patching_rect": [
            190.0,
            413.0,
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
          "id": "s2",
          "maxclass": "message",
          "patching_rect": [
            360.0,
            105.0,
            160.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "honey water paint",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s2t",
          "maxclass": "newobj",
          "patching_rect": [
            360.0,
            135.0,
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
          "id": "s2h",
          "maxclass": "message",
          "patching_rect": [
            360.0,
            165.0,
            160.0,
            90.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, pour off, param pour_phase -1, tilt 0 0, shapes 3, phases 3",
          "linecount": 5
        }
      },
      {
        "box": {
          "id": "s2z",
          "maxclass": "message",
          "patching_rect": [
            360.0,
            265.0,
            160.0,
            62.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fill columns, reset, objects 8000, param object_scale 0.06",
          "linecount": 3
        }
      },
      {
        "box": {
          "id": "s2c0",
          "maxclass": "message",
          "patching_rect": [
            360.0,
            335.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.4 300.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s2c1",
          "maxclass": "message",
          "patching_rect": [
            360.0,
            361.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0 10.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s2c2",
          "maxclass": "message",
          "patching_rect": [
            360.0,
            387.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0 150.0 0.5",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s2s",
          "maxclass": "message",
          "patching_rect": [
            360.0,
            413.0,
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
          "id": "s3",
          "maxclass": "message",
          "patching_rect": [
            530.0,
            105.0,
            160.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "oobleck paint water",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s3t",
          "maxclass": "newobj",
          "patching_rect": [
            530.0,
            135.0,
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
          "id": "s3h",
          "maxclass": "message",
          "patching_rect": [
            530.0,
            165.0,
            160.0,
            90.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, pour off, param pour_phase -1, tilt 0 0, shapes 3, phases 3",
          "linecount": 5
        }
      },
      {
        "box": {
          "id": "s3z",
          "maxclass": "message",
          "patching_rect": [
            530.0,
            265.0,
            160.0,
            62.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fill columns, reset, objects 8000, param object_scale 0.06",
          "linecount": 3
        }
      },
      {
        "box": {
          "id": "s3c0",
          "maxclass": "message",
          "patching_rect": [
            530.0,
            335.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.2 60.0 1.8",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s3c1",
          "maxclass": "message",
          "patching_rect": [
            530.0,
            361.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0 150.0 0.5",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s3c2",
          "maxclass": "message",
          "patching_rect": [
            530.0,
            387.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "0.9 10.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s3s",
          "maxclass": "message",
          "patching_rect": [
            530.0,
            413.0,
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
          "id": "s4",
          "maxclass": "message",
          "patching_rect": [
            700.0,
            105.0,
            160.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "pour honey into water",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s4t",
          "maxclass": "newobj",
          "patching_rect": [
            700.0,
            135.0,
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
          "id": "s4h",
          "maxclass": "message",
          "patching_rect": [
            700.0,
            165.0,
            160.0,
            90.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, pour off, param pour_phase -1, tilt 0 0, shapes 3, phases 2",
          "linecount": 5
        }
      },
      {
        "box": {
          "id": "s4z",
          "maxclass": "message",
          "patching_rect": [
            700.0,
            265.0,
            160.0,
            62.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "fill layers, reset, objects 8000, param object_scale 0.06, param pour_phase 1, pour 0. 1.3 0. 0.4 -1.5 0. 0.15",
          "linecount": 3
        }
      },
      {
        "box": {
          "id": "s4c0",
          "maxclass": "message",
          "patching_rect": [
            700.0,
            335.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.0 10.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s4c1",
          "maxclass": "message",
          "patching_rect": [
            700.0,
            361.0,
            130.0,
            22.0
          ],
          "numinlets": 2,
          "numoutlets": 1,
          "outlettype": [
            ""
          ],
          "text": "1.5 250.0 1.0",
          "linecount": 1
        }
      },
      {
        "box": {
          "id": "s4c2",
          "maxclass": "message",
          "patching_rect": [
            700.0,
            387.0,
            130.0,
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
          "id": "s4s",
          "maxclass": "message",
          "patching_rect": [
            700.0,
            413.0,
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
          "id": "stop",
          "maxclass": "message",
          "patching_rect": [
            880.0,
            105.0,
            70.0,
            22.0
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
          "numoutlets": 4,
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
          "numoutlets": 4,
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
          "numoutlets": 4,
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
          "text": "jit.gl.multiple multi_world @targetname shape_A @glparams position rotate scale"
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
          "text": "jit.gl.multiple multi_world @targetname shape_B @glparams position rotate scale"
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
          "text": "jit.gl.multiple multi_world @targetname shape_C @glparams position rotate scale"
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
            "s0",
            0
          ],
          "destination": [
            "s0t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s0t",
            2
          ],
          "destination": [
            "s0h",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s0h",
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
            "s0t",
            1
          ],
          "destination": [
            "s0c0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s0c0",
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
            "s0t",
            1
          ],
          "destination": [
            "s0c1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s0c1",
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
            "s0t",
            1
          ],
          "destination": [
            "s0c2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s0c2",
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
            "s0t",
            1
          ],
          "destination": [
            "s0s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s0s",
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
            "s0t",
            0
          ],
          "destination": [
            "s0z",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s0z",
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
            "s1",
            0
          ],
          "destination": [
            "s1t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s1t",
            2
          ],
          "destination": [
            "s1h",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s1h",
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
            "s1t",
            1
          ],
          "destination": [
            "s1c0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s1c0",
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
            "s1t",
            1
          ],
          "destination": [
            "s1c1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s1c1",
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
            "s1t",
            1
          ],
          "destination": [
            "s1c2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s1c2",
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
            "s1t",
            1
          ],
          "destination": [
            "s1s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s1s",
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
            "s1t",
            0
          ],
          "destination": [
            "s1z",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s1z",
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
            "s2",
            0
          ],
          "destination": [
            "s2t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s2t",
            2
          ],
          "destination": [
            "s2h",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s2h",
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
            "s2t",
            1
          ],
          "destination": [
            "s2c0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s2c0",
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
            "s2t",
            1
          ],
          "destination": [
            "s2c1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s2c1",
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
            "s2t",
            1
          ],
          "destination": [
            "s2c2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s2c2",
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
            "s2t",
            1
          ],
          "destination": [
            "s2s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s2s",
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
            "s2t",
            0
          ],
          "destination": [
            "s2z",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s2z",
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
            "s3",
            0
          ],
          "destination": [
            "s3t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s3t",
            2
          ],
          "destination": [
            "s3h",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s3h",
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
            "s3t",
            1
          ],
          "destination": [
            "s3c0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s3c0",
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
            "s3t",
            1
          ],
          "destination": [
            "s3c1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s3c1",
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
            "s3t",
            1
          ],
          "destination": [
            "s3c2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s3c2",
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
            "s3t",
            1
          ],
          "destination": [
            "s3s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s3s",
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
            "s3t",
            0
          ],
          "destination": [
            "s3z",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s3z",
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
            "s4",
            0
          ],
          "destination": [
            "s4t",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s4t",
            2
          ],
          "destination": [
            "s4h",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s4h",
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
            "s4t",
            1
          ],
          "destination": [
            "s4c0",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s4c0",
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
            "s4t",
            1
          ],
          "destination": [
            "s4c1",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s4c1",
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
            "s4t",
            1
          ],
          "destination": [
            "s4c2",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s4c2",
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
            "s4t",
            1
          ],
          "destination": [
            "s4s",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s4s",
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
            "s4t",
            0
          ],
          "destination": [
            "s4z",
            0
          ]
        }
      },
      {
        "patchline": {
          "source": [
            "s4z",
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
            "stop",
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
            "lbt",
            0
          ],
          "destination": [
            "s0",
            0
          ]
        }
      }
    ]
  }
}
