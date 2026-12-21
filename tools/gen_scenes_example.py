#!/usr/bin/env python3
"""Generates examples/fluid_scene_tester.maxpat: the screen-space fluid render of
fluid_ssf.maxpat plus rigid-body rendering and a one-click scene panel (each scene
sets up the solver and plays its own timed follow-up messages).

  python3 tools/gen_depth_example.py && python3 tools/gen_ssf_example.py && python3 tools/gen_scenes_example.py
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_ssf_example as s           # builds the SSF patch in g.boxes / g.lines
g = s.g
obj, msg, com, wire, box = g.obj, g.msg, g.com, g.wire, g.box

# --- adapt the SSF patch: two shapes (objects = cones, bodies = spheres) -------------
for b in g.boxes:
    bx = b["box"]
    if bx["id"] == "title":
        bx["text"] = "fluid.compute scene tester: screen-space fluid render, rigid bodies, one-click scenes"
    if bx["id"] == "setup":
        bx["text"] = "backend gpu, dt 0.0166, param substeps 6, bounds -2.5 2.5, reset, objects 300, shapes 2, param object_shapes 1, param viscosity 200., param object_scale 0.06, shape_offset 0 0. 0. 0., info"
drop = {("fc", 1, "mult", 0), ("fc", 2, "mult", 1), ("fc", 3, "mult", 2)}
g.lines[:] = [l for l in g.lines if (l["patchline"]["source"][0], l["patchline"]["source"][1],
              l["patchline"]["destination"][0], l["patchline"]["destination"][1]) not in drop]
obj("rpos", "route 0 1", [20, 805, 90, 22], 1, 3, ["", "", ""])
obj("rrot", "route 0 1", [130, 805, 90, 22], 1, 3, ["", "", ""])
obj("rscl", "route 0 1", [240, 805, 90, 22], 1, 3, ["", "", ""])
obj("mult2", "jit.gl.multiple fcs_o @targetname body @glparams position rotate scale", [350, 805, 470, 22], 3, 2)
obj("bshape", "jit.gl.gridshape fcs_o @name body @shape sphere @dim 24 24 @automatic 0 @shader fcs_sh_o", [350, 833, 560, 22], 1, 2, ["jit_matrix", ""])
for a, b_, c in [("fc", 1, "rpos"), ("fc", 2, "rrot"), ("fc", 3, "rscl")]: wire(a, b_, c, 0)
for r, i in (("rpos", 0), ("rrot", 1), ("rscl", 2)):
    wire(r, 0, "mult", i); wire(r, 1, "mult2", i)

# --- scene panel -----------------------------------------------------------------------
BASE = "clearbodies, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.0166, param substeps 6, param viscosity 200., param wall_boundary 1, grid 0, backend %s"
GPU, CPU = BASE % "gpu", BASE % "cpu"
scenes = [
 ("0. setup: gpu backend, 5 m tank, still", GPU + ", reset, info", []),
 ("1. still pool: should settle flat (density_ratio near 1)", GPU + ", reset", [(6000, "info")]),
 ("1b. same without the wall terms: sits lower, boils", GPU + ", param wall_boundary 0, reset", [(6000, "info")]),
 ("2. surge: tilt the tank 30 deg at 5 s, level it at 8 s", GPU + ", reset", [(5000, "tilt 30. 0."), (8000, "tilt 0. 0."), (12000, "info")]),
 ("3. heavy sphere into the pool (cpu backend, needs the pool settled first)", CPU + ", reset", [(8000, "body sphere 0.3 0. 1. 0. 3. 1"), (22000, "info")]),
 ("3b. light sphere (ratio 0.4): floats", CPU + ", reset", [(8000, "body sphere 0.3 0.8 1. 0. 0.4 1"), (22000, "info")]),
 ("3c. three bodies: heavy sphere, light sphere, box", CPU + ", reset", [(8000, "body sphere 0.3 -0.8 1. 0. 3. 1, body sphere 0.3 0. 1. 0. 0.4 1, body box 0.3 0.2 0.15 0.8 1. 0. 1. 1"), (22000, "info")]),
 ("4. splashy: viscosity 0.05, does not settle", GPU + ", param viscosity 0.05, reset", []),
]
Y0 = 885
com("sc-h", "3. Scenes: click a button (or its message) to set everything up; follow-up messages fire on timers. A new click cancels pending ones. Bodies need the cpu backend: those scenes are slow (about 20 fps).", [20, Y0 - 30, 1100, 20])
msg("stopm", "stop", [1150, Y0 - 30, 40, 22])
obj("stops", "s fcs_stop", [1150, Y0, 70, 22], 1, 0, [])
obj("stopr", "r fcs_stop", [1230, Y0, 70, 22], 0, 1, [""])
wire("stopm", 0, "stops", 0)
y = Y0 + 20
for i, (label, first, follow) in enumerate(scenes):
    com(f"sc{i}-l", label, [20, y, 330, 34])
    box(f"sc{i}-b", "button", None, [355, y, 24, 24], 1, 1, ["bang"])
    n = len(follow)
    obj(f"sc{i}-t", "t " + "b " * (n + 2), [390, y, 90, 22], 1, n + 2, ["bang"] * (n + 2))
    msg(f"sc{i}-m", first, [490, y, 640, 22])
    wire(f"sc{i}-b", 0, f"sc{i}-t", 0)
    wire(f"sc{i}-t", 0, f"sc{i}-m", 0)           # leftmost fires last: setup after stop and arming
    wire(f"sc{i}-m", 0, "fc", 0)
    wire(f"sc{i}-t", n + 1, "stopm", 0)           # rightmost fires first: cancel pending timers
    for k, (ms, text) in enumerate(follow):
        obj(f"sc{i}-d{k}", f"delay {ms}", [1140 + 90 * k, y, 80, 22], 2, 1, ["bang"])
    y += 30 + 26 * max(len(follow), 1)
    # follow-up message boxes placed on their own rows below the scene row
    for k, (ms, text) in enumerate(follow):
        fy = y - 26 * max(len(follow), 1) + 26 * k
        msg(f"sc{i}-f{k}", text, [490, fy, 640, 22])
        wire(f"sc{i}-t", k + 1, f"sc{i}-d{k}", 0)
        wire("stopr", 0, f"sc{i}-d{k}", 0)
        wire(f"sc{i}-d{k}", 0, f"sc{i}-f{k}", 0)
        wire(f"sc{i}-f{k}", 0, "fc", 0)
# readout
com("ro-l", "readout (status goes to the Max window as 'fluid ...')", [20, y + 5, 400, 20])
box("ro-t", "toggle", None, [20, y + 30, 24, 24], 1, 1, ["int"], parameter_enable=0)
obj("ro-m", "metro 2000", [55, y + 30, 80, 22], 2)
msg("ro-i", "info", [145, y + 30, 40, 22])
wire("ro-t", 0, "ro-m", 0); wire("ro-m", 0, "ro-i", 0); wire("ro-i", 0, "fc", 0)

pat = {"patcher": {"fileversion": 1,
    "appversion": {"major": 9, "minor": 0, "revision": 0, "architecture": "x64", "modernui": 1},
    "classnamespace": "box", "rect": [40.0, 40.0, 1500.0, float(y + 120)], "boxes": g.boxes, "lines": g.lines}}

if __name__ == "__main__":
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    with open(os.path.join(root, "examples", "fluid_scene_tester.maxpat"), "w") as f:
        json.dump(pat, f, indent=1); f.write("\n")
    print("wrote fluid_scene_tester.maxpat", len(g.boxes), "boxes")
