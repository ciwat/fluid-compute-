#!/usr/bin/env python3
"""Generates examples/fluid_play.maxpat: stirring, rocking, impacts, pouring, power-law
fluids and looks, with an orbit / path camera (examples/fc_director.js). It reuses the
rendering of the scene tester and replaces its scene panel.

  python3 tools/gen_depth_example.py && python3 tools/gen_ssf_example.py && \\
  python3 tools/gen_scenes_example.py && python3 tools/gen_play_example.py
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_scenes_example as t
g = t.g
obj, msg, com, wire, box = g.obj, g.msg, g.com, g.wire, g.box
W = t.W

# --- drop the tester's scene panel and fixed camera buttons ---------------------------------
gone = {b["box"]["id"] for b in g.boxes
        if b["box"]["id"].startswith(("sc-", "ro-", "stop", "cam-", "c-cam"))
        or (b["box"]["id"].startswith("sc") and b["box"]["id"][2:3].isdigit())}
g.boxes[:] = [b for b in g.boxes if b["box"]["id"] not in gone]
g.lines[:] = [l for l in g.lines
              if l["patchline"]["source"][0] not in gone and l["patchline"]["destination"][0] not in gone]
g.lines[:] = [l for l in g.lines if not (l["patchline"]["source"][0] == "qm" and l["patchline"]["destination"][0] == "fc")]
for b in g.boxes:
    bx = b["box"]
    if bx["id"] == "title":
        bx["text"] = "fluid.compute play set: stirring, impacts, pouring, power-law fluids, looks, moving camera"
    if bx["id"] in ("camW", "camP", "camO", "camT"):
        bx["text"] += " @tripod 1 @locklook 1"

bottom = max(b["box"]["patching_rect"][1] + b["box"]["patching_rect"][3] for b in g.boxes)

# --- director: one clock for camera, rod and rocking; runs before each simulation step -------
Y = bottom + 30
com("c-dir", "Director (fc_director.js, next to this patch): camera, stirring rod and rocking. It runs before every simulation step.", [20, Y, 900, 20])
Y += 25
obj("tbb", "t b b", [20, Y, 50, 22], 1, 2, ["bang", "bang"])
obj("dir", "js fc_director.js", [90, Y, 130, 22], 1, 5, [""] * 5)
wire("qm", 0, "tbb", 0); wire("tbb", 1, "dir", 0); wire("tbb", 0, "fc", 0)
for cam in ("camW", "camP", "camO", "camT"):
    wire("dir", 0, cam, 0)
wire("dir", 1, "shade", 0)
wire("dir", 2, "fc", 0)
wire("dir", 4, "iso", 0)
ROD = "@shape cylinder @dim 24 4 @automatic 0 @rotatexyz 0. 0. 90. @scale 2.5 0.3 0.3 @enable 0"
obj("rod", f"jit.gl.gridshape {W} {ROD} @lighting_enable 1 @color 0.8 0.8 0.85 1.", [240, Y, 620, 22], 1, 2, ["jit_matrix", ""])
obj("rodD", f"jit.gl.gridshape fcs_o {ROD} @shader fcs_sh_o", [880, Y, 560, 22], 1, 2, ["jit_matrix", ""])
wire("dir", 3, "rod", 0); wire("dir", 3, "rodD", 0)

# camera buttons
Y += 36
com("c-cam2", "Camera", [20, Y, 60, 20])
x = 90
for i, (text, w) in enumerate((("cam static", 80), ("cam orbit 15 9 1", 120), ("cam orbit 40 8 4", 120),
                               ("cam path 4", 80), ("cam path 1.5", 90), ("aim 0. -1. 0.", 100), ("aim 0. -2. 0.", 100))):
    msg(f"cm{i}", text, [x, Y, w, 22]); wire(f"cm{i}", 0, "dir", 0); x += w + 10
msg("rodup", "rotatexyz 0. 0. 0.", [x + 20, Y, 130, 22])
com("c-rodup", "click if the rod lies flat", [x + 160, Y, 180, 20])
wire("rodup", 0, "rod", 0); wire("rodup", 0, "rodD", 0)

# --- looks ------------------------------------------------------------------------------------
LOOKS = {
    "water": ((0.04, 0.22, 0.36), (0.55, 0.15, 0.06), (0.35, 0.55, 0.85), (0.75, 0.85, 0.95), (0.2, 0.45, 0.85), (0.04, 0.05, 0.07), 60),
    "paint": ((0.75, 0.08, 0.30), (0.05, 0.9, 0.5), (0.9, 0.6, 0.65), (1.0, 0.85, 0.85), (0.8, 0.12, 0.35), (0.93, 0.91, 0.86), 120),
    "oobleck": ((0.55, 0.60, 0.42), (0.3, 0.25, 0.45), (0.6, 0.65, 0.55), (0.92, 0.92, 0.85), (0.72, 0.74, 0.55), (0.08, 0.08, 0.09), 20),
    "lava": ((1.0, 0.28, 0.02), (0.05, 0.6, 1.2), (0.35, 0.05, 0.02), (1.0, 0.55, 0.1), (0.9, 0.22, 0.02), (0.02, 0.01, 0.01), 25),
}
V = lambda v: " ".join(f"{c:g}." if float(c).is_integer() else f"{c:g}" for c in v)
Y += 36
com("c-look", "Looks", [20, Y, 60, 20])
obj("lr", "r fcs_look", [90, Y, 70, 22], 0, 1, [""])
obj("lsel", "route " + " ".join(LOOKS), [170, Y, 220, 22], 1, len(LOOKS) + 1, ["bang"] * len(LOOKS) + [""])
wire("lr", 0, "lsel", 0)
for i, (name, (water, absorb, zen, hor, iso, back, shine)) in enumerate(LOOKS.items()):
    y = Y + 30 + 28 * i
    msg(f"lb{i}", name, [20, y, 60, 22])
    obj(f"ls{i}", "s fcs_look", [90, y, 70, 22], 1, 0, [])
    msg(f"lk{i}", f"param watercol {V(water)}, param absorbcol {V(absorb)}, param skyzen {V(zen)}, "
        f"param skyhor {V(hor)}, param shininess {shine}.", [170, y, 720, 22])
    msg(f"li{i}", f"color {V(iso)} 1.", [900, y, 200, 22])
    msg(f"lw{i}", f"erase_color {V(back)} 1.", [1110, y, 220, 22])
    wire(f"lb{i}", 0, f"ls{i}", 0)
    for j, dst in ((f"lk{i}", "shade"), (f"li{i}", "iso"), (f"lw{i}", "world")):
        wire("lsel", i, j, 0); wire(j, 0, dst, 0)
Y += 30 + 28 * len(LOOKS) + 20

# --- scenes -----------------------------------------------------------------------------------
BASE = ("backend gpu, clearbodies, pour off, ghost off, well off, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.02, param substeps 3, "
        "param wall_boundary 1, param flow_index 1., param visc_min 0.1, param visc_max 10., param shear_ref 5., grid 1")
WATER = "param viscosity 20."
CALM = "param viscosity 200."
PAINT = "param viscosity 150., param flow_index 0.4, param visc_min 0.05, param visc_max 4., param substeps 6"
OOB = "param viscosity 30., param flow_index 2.2, param visc_min 1., param visc_max 40., param substeps 12"
STIR = "stir 0.3 1.2 1.5"
DROP = "body sphere 0.35 0. 1.5 0. 3. 1"
scenes = [
 # label, fluid params, director, look, follow-ups (ms, destination, text)
 ("1. stir water", WATER, STIR, "water", []),
 ("2. stir paint (thins where stirred)", PAINT, STIR, "paint", []),
 ("3. stir oobleck (resists the rod)", OOB, STIR, "oobleck", []),
 ("4. rocking tank, orbit camera", WATER, "rock 14 3.2, cam orbit 12 9 2", "water", []),
 ("5. surge and slosh", WATER, "rock 30 5, cam path 5", "water", []),
 ("6. impact: heavy sphere into water", CALM, "cam orbit 10 8 2", "water", [(7000, "fc", DROP)]),
 ("7. same impact into oobleck", OOB, "cam orbit 10 8 2", "oobleck", [(7000, "fc", DROP)]),
 ("8. three bodies land together", WATER, "cam path 3", "lava",
  [(6000, "fc", "body sphere 0.3 -1. 1.5 0. 3. 1, body sphere 0.3 0.2 1.8 0.6 0.4 1, body box 0.3 0.2 0.25 1. 1.4 -0.5 2. 2")]),
 ("9. pour water into the pool", CALM, "cam orbit 8 9 2", "water", [(5000, "fc", "pour -2. 1.6 0. 2.5 0. 0. 0.28")]),
 ("10. pour paint, two directions", PAINT, "cam path 4", "paint",
  [(4000, "fc", "pour -2. 1.5 -0.8 2.2 0. 0.6 0.26"), (10000, "fc", "pour 2. 1.5 0.8 -2.2 0. -0.6 0.26"), (18000, "fc", "pour off")]),
 ("11. lava: slow, thick, lit from the orbit", "param viscosity 400.", "stir 0.45 0.9 0.6, cam orbit 6 8 3", "lava", []),
]
# every scene starts from the same director state
DIR_RESET = "stir off, rock off, dance off, hand off, breathe off, level 0.5, cam static, aim 0. -1. 0., "
obj("looks", "s fcs_look", [1080, Y - 25, 70, 22], 1, 0, [])

def add_scenes(scenes, Y):
    com("sc-h", "Scenes: click a button. Each one resets the fluid, sets the camera and tools, and picks a look. [stop] cancels pending timers.", [20, Y, 900, 20])
    msg("stopm", "stop", [940, Y, 40, 22])
    obj("stops", "s fcs_stop", [990, Y, 70, 22], 1, 0, [])
    obj("stopr", "r fcs_stop", [1070, Y, 70, 22], 0, 1, [""])
    wire("stopm", 0, "stops", 0)
    y = Y + 30
    for i, (label, fluid, director, look, follow) in enumerate(scenes):
        com(f"sc{i}-l", label, [20, y, 250, 22])
        box(f"sc{i}-b", "button", None, [275, y, 24, 24], 1, 1, ["bang"])
        n = len(follow)
        # right to left: stop timers, director, look, fluid, then arm the timers
        obj(f"sc{i}-t", "t " + "b " * (n + 4), [310, y, 100, 22], 1, n + 4, ["bang"] * (n + 4))
        wire(f"sc{i}-b", 0, f"sc{i}-t", 0)
        msg(f"sc{i}-s", DIR_RESET + director, [420, y, 380, 22])
        msg(f"sc{i}-k", look, [810, y, 60, 22])
        obj(f"sc{i}-ks", "s fcs_look", [880, y, 70, 22], 1, 0, [])
        msg(f"sc{i}-m", f"{BASE}, {fluid}, reset", [420, y + 26, 900, 22])
        wire(f"sc{i}-t", n + 3, "stopm", 0)
        wire(f"sc{i}-t", n + 2, f"sc{i}-s", 0); wire(f"sc{i}-s", 0, "dir", 0)
        wire(f"sc{i}-t", n + 1, f"sc{i}-k", 0); wire(f"sc{i}-k", 0, f"sc{i}-ks", 0)
        wire(f"sc{i}-t", n, f"sc{i}-m", 0); wire(f"sc{i}-m", 0, "fc", 0)
        for k, (ms, dest, text) in enumerate(follow):
            yy = y + 52 + 26 * k
            obj(f"sc{i}-d{k}", f"delay {ms}", [420, yy, 80, 22], 2, 1, ["bang"])
            obj(f"sc{i}-q{k}", "deferlow", [510, yy, 60, 22], 1, 1, [""])
            msg(f"sc{i}-f{k}", text, [580, yy, 740, 22])
            wire(f"sc{i}-t", k, f"sc{i}-d{k}", 0); wire("stopr", 0, f"sc{i}-d{k}", 0)
            wire(f"sc{i}-d{k}", 0, f"sc{i}-q{k}", 0); wire(f"sc{i}-q{k}", 0, f"sc{i}-f{k}", 0)
            wire(f"sc{i}-f{k}", 0, dest, 0)
        y += 62 + 26 * len(follow)

add_scenes(scenes, Y)

pat = {"patcher": {"fileversion": 1,
    "appversion": {"major": 9, "minor": 0, "revision": 0, "architecture": "x64", "modernui": 1},
    "classnamespace": "box", "rect": [40.0, 40.0, 1500.0, 900.0], "boxes": g.boxes, "lines": g.lines}}

if __name__ == "__main__":
    from patch_fixes import explicit_multiple, quiet_status
    explicit_multiple(pat["patcher"])
    quiet_status(pat["patcher"])
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    with open(os.path.join(root, "examples", "fluid_play.maxpat"), "w") as f:
        json.dump(pat, f, indent=1); f.write("\n")
    print("wrote fluid_play.maxpat", len(g.boxes), "boxes")
