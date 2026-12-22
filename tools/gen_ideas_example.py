#!/usr/bin/env python3
"""Generates examples/fluid_ideas.maxpat: scenes where you see an object only through what it
does to the fluid (hidden spheres, a ghost dancer, a gravity well, ...). It reuses the play
patch (gen_play_example.py) and replaces its scene list.

  ... && python3 tools/gen_play_example.py && python3 tools/gen_ideas_example.py
"""
import json, math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_play_example as p
g = p.g
obj, msg, com, wire, box = g.obj, g.msg, g.com, g.wire, g.box

gone = {b["box"]["id"] for b in g.boxes
        if b["box"]["id"].startswith(("sc-", "stop"))
        or (b["box"]["id"].startswith("sc") and b["box"]["id"][2:3].isdigit())}
g.boxes[:] = [b for b in g.boxes if b["box"]["id"] not in gone]
g.lines[:] = [l for l in g.lines
              if l["patchline"]["source"][0] not in gone and l["patchline"]["destination"][0] not in gone]
for b in g.boxes:
    if b["box"]["id"] == "title":
        b["box"]["text"] = "fluid.compute ideas: objects you only see through what they do to the fluid"

Y = max(b["box"]["patching_rect"][1] + b["box"]["patching_rect"][3] for b in g.boxes) + 30

# --- hand control: an XY pad moves a hidden sphere, the slider lifts it -----------------------
com("h-c", "Your hand: drag in the pad to move a hidden sphere, the slider raises and lowers it. hand off removes it.", [20, Y, 620, 20])
box("pad", "pictslider", None, [20, Y + 25, 120, 120], 2, 2, ["int", "int"])
box("lift", "slider", None, [150, Y + 25, 20, 120], 1, 1, [""])
obj("h-pack", "pack 0 0", [180, Y + 25, 70, 22], 2, 1, [""])
obj("h-hand", "prepend hand", [180, Y + 55, 90, 22], 1, 1, [""])
obj("h-lift", "prepend lift", [180, Y + 85, 90, 22], 1, 1, [""])
msg("h-off", "hand off", [180, Y + 115, 70, 22])
wire("pad", 0, "h-pack", 0); wire("pad", 1, "h-pack", 1); wire("h-pack", 0, "h-hand", 0)
wire("lift", 0, "h-lift", 0)
for src in ("h-hand", "h-lift", "h-off"):
    wire(src, 0, "dir", 0)
Y += 165


def ghosts(spheres):
    return ", ".join(f"ghost {i} {x:.2f} {y:.2f} {z:.2f} {r:.2f}" for i, (x, y, z, r) in enumerate(spheres))

DOME = [(0.0, -0.7, 0.0, 0.8)]
CASCADE = [(1.1 * math.cos(i * 0.8), 0.9 - 0.28 * i, 1.1 * math.sin(i * 0.8), 0.42) for i in range(8)]
RING = [(1.4 * math.cos(i * math.pi / 4), -1.2, 1.4 * math.sin(i * math.pi / 4), 0.35) for i in range(8)]
UP, DOWN = "tilt 180. 0. 9.81", "tilt 0. 0. 9.81"

scenes = [
 ("1. poltergeist (hidden rod, wake only)", p.CALM, "stir 0.35 1.3 1.2 1, cam orbit 8 8 4, level 0.9", "water", []),
 ("2. breathing skin", p.WATER, "breathe 0.3 1. 6, cam orbit 6 9 2", "water", []),
 ("3. weightless paint", p.PAINT, "stir 0.3 0.8 1.5, cam orbit 14 9 1", "paint",
  [(4000, "fc", "tilt 180. 0. 4."), (4800, "fc", "tilt 0. 0. 0.001")]),
 ("4. ceiling fall", p.WATER, "cam orbit 8 10 1, aim 0. 0. 0.", "water",
  [(4000, "fc", UP), (5600, "fc", DOWN), (8000, "fc", UP), (9200, "fc", DOWN), (11000, "fc", UP), (13500, "fc", DOWN)]),
 ("5. mood change: paint to oobleck and back", p.PAINT, "stir 0.3 1.2 1.5", "paint",
  [(8000, "fc", p.OOB), (8000, "looks", "oobleck"),
   (16000, "fc", p.PAINT + ", param shear_ref 5."), (16000, "looks", "paint")]),
 ("6. hidden dome under a fountain", p.CALM, "cam orbit 10 8 3", "water",
  [(100, "fc", ghosts(DOME)), (5000, "fc", "pour 0. 2. 0. 0. -3. 0. 0.25")]),
 ("7. hidden spiral cascade", p.PAINT, "cam orbit 9 9 3, aim 0. -0.5 0.", "lava",
  [(100, "fc", ghosts(CASCADE)), (4000, "fc", "pour 1.6 1.9 -0.6 -1.2 -0.5 1.3 0.22")]),
 ("8. standing ring, breathing surface", p.WATER, "breathe 0.4 0.9 5, cam path 5", "water",
  [(100, "fc", ghosts(RING))]),
 ("9. ghost dancer", p.CALM, "dance 1.4 0.9 -1.2, cam orbit 7 8 3", "water", []),
 ("10. your hand (use the pad)", p.CALM, "cam static, level 0.7", "oobleck", []),
 ("11. gravity well: planet", p.CALM + ", tilt 0. 0. 0.001, well 0. 0. 0. 12. 1. 1.2", "cam orbit 10 10 2, aim 0. 0. 0.", "lava", []),
 ("12. planet falls and reforms", p.WATER + ", tilt 0. 0. 0.001, well 0. 0. 0. 12. 1. 0.6", "cam path 5, aim 0. 0. 0.", "water",
  [(9000, "fc", "well off, " + DOWN), (13000, "fc", "tilt 0. 0. 0.001, well 0. 0. 0. 14. 1. 0.6")]),
]
p.add_scenes(scenes, Y)

pat = {"patcher": {"fileversion": 1,
    "appversion": {"major": 9, "minor": 0, "revision": 0, "architecture": "x64", "modernui": 1},
    "classnamespace": "box", "rect": [40.0, 40.0, 1500.0, 900.0], "boxes": g.boxes, "lines": g.lines}}

if __name__ == "__main__":
    from patch_fixes import explicit_multiple, quiet_status
    explicit_multiple(pat["patcher"])
    quiet_status(pat["patcher"])
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    with open(os.path.join(root, "examples", "fluid_ideas.maxpat"), "w") as f:
        json.dump(pat, f, indent=1); f.write("\n")
    print("wrote fluid_ideas.maxpat", len(g.boxes), "boxes")
