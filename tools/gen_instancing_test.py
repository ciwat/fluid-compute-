#!/usr/bin/env python3
"""examples/instancing_test.maxpat: three static instances through jit.gl.multiple,
with no fluid involved, to tell an instancing problem from a simulation problem."""
import json, os

boxes, lines = [], []
def box(i, text, x, y, w, ni=1, no=1, cls="newobj"):
    boxes.append({"box": {"id": i, "maxclass": cls, "text": text, "patching_rect": [x, y, w, 22],
                          "numinlets": ni, "numoutlets": no, "outlettype": [""] * no}})
def wire(a, ao, b, bi=0): lines.append({"patchline": {"source": [a, ao], "destination": [b, bi]}})

box("c", "Expect three yellow cones. Then click [targetname duck] to swap in duck.dae, [targetname cone] to go back.", 20, 15, 640, 1, 0, "comment")
box("lb", "loadbang", 20, 45, 60)
box("world", "jit.world fct_world @enable 1 @floating 1 @size 640 360", 420, 45, 340, 1, 3)
box("setp", "setcell 0 val -0.9 0. 0., setcell 1 val 0. 0. 0., setcell 2 val 0.9 0. 0., bang", 20, 85, 440, 2, 1, "message")
box("sets", "setcell 0 val 0.25 0.25 0.25, setcell 1 val 0.4 0.4 0.4, setcell 2 val 0.25 0.25 0.25, bang", 480, 85, 440, 2, 1, "message")
for tag, x, attr in (("p", 20, "position_matrix"), ("s", 480, "scale_matrix")):
    box("m" + tag, f"jit.matrix fct_{tag} 3 float32 3", x, 120, 200, 1, 2)
    box("r" + tag, "route jit_matrix", x, 150, 100, 1, 2)
    box("a" + tag, "prepend " + attr, x, 180, 140)
    wire("m" + tag, 0, "r" + tag); wire("r" + tag, 0, "a" + tag); wire("a" + tag, 0, "mult")
    wire("set" + tag, 0, "m" + tag); wire("lb", 0, "set" + tag)
box("mult", "jit.gl.multiple fct_world 2 @targetname cone @glparams position scale", 20, 220, 420, 2, 2)
box("cone", "jit.gl.gridshape fct_world @name cone @shape cone @automatic 0 @lighting_enable 1 @color 1. 0.85 0.15 1.", 20, 255, 560, 1, 2)
box("duck", "jit.gl.model fct_world @name duck @automatic 0 @lighting_enable 1 @color 1. 0.85 0.15 1.", 20, 290, 500, 1, 2)
box("read", "read duck.dae", 540, 290, 90, 2, 1, "message")
box("td", "targetname duck", 20, 325, 110, 2, 1, "message")
box("tc", "targetname cone", 140, 325, 110, 2, 1, "message")
wire("lb", 0, "read"); wire("read", 0, "duck"); wire("td", 0, "mult"); wire("tc", 0, "mult")

if __name__ == "__main__":
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    pat = {"patcher": {"fileversion": 1, "appversion": {"major": 9, "minor": 0, "revision": 0, "architecture": "x64", "modernui": 1},
           "classnamespace": "box", "rect": [60.0, 60.0, 960.0, 420.0], "boxes": boxes, "lines": lines}}
    with open(os.path.join(root, "examples", "instancing_test.maxpat"), "w") as f:
        json.dump(pat, f, indent=1); f.write("\n")
    print("wrote instancing_test.maxpat")
