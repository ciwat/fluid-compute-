#!/usr/bin/env python3
"""Builds examples/fluid_multi.maxpat: up to three fluids, each with its own solver values and particle model."""
import json, pathlib

N = 8000
boxes, lines = [], []


def box(i, cls, text, rect, nin, nout, types, **extra):
    b = {"id": i, "maxclass": cls, "patching_rect": [float(v) for v in rect], "numinlets": nin, "numoutlets": nout}
    if nout:
        b["outlettype"] = types
    if text is not None:
        b["text"] = text
    b.update(extra)
    boxes.append({"box": b})


def obj(i, text, x, y, w, nin=1, nout=1): box(i, "newobj", text, [x, y, w, 22], nin, nout, [""] * nout)
def msg(i, text, x, y, w, h=22): box(i, "message", text, [x, y, w, h], 2, 1, [""], linecount=max(1, h // 14 - 1))
def com(i, text, x, y, w, h=20): box(i, "comment", text, [x, y, w, h], 1, 0, [])
def num(i, x, y): box(i, "flonum", None, [x, y, 60, 22], 1, 2, ["", "bang"], parameter_enable=0)
def button(i, x, y): box(i, "button", None, [x, y, 24, 24], 1, 1, ["bang"], parameter_enable=0)
def wire(a, ao, b, bi): lines.append({"patchline": {"source": [a, ao], "destination": [b, bi]}})


com("title", f"fluid_multi: up to three fluids in one box, {N} particles, one model per fluid", 20, 15, 600)
box("run", "toggle", None, [20, 45, 24, 24], 1, 1, ["int"], parameter_enable=0)
com("c-run", "1. run", 48, 47, 60)
obj("qm", "qmetro 16", 120, 45, 70, 2, 1)
obj("world", "jit.world multi_world @enable 1 @floating 1 @size 1280 720 @erase_color 0.04 0.05 0.07 1.", 220, 45, 530, 1, 3)
obj("cam", "jit.gl.camera multi_world @position 0. 1.2 6. @lookat 0. -0.6 0.", 770, 45, 400, 1, 2)
wire("run", 0, "qm", 0); wire("qm", 0, "fc", 0)

# --- scenes ----------------------------------------------------------------------------------------
# (label, fluids, [(density, viscosity, flow)], separation, fill, pour)
SCENES = [
    ("heavy on top", 3, [(0.7, 30, 1), (1.0, 30, 1), (1.6, 60, 1)], 0.3, "layers", None),
    ("oil and water", 2, [(1.3, 10, 1), (0.7, 80, 1), (1.0, 30, 1)], 1.0, "mixed", None),
    ("honey water paint", 3, [(1.4, 300, 1), (1.0, 10, 1), (1.0, 150, 0.5)], 0.5, "columns", None),
    ("oobleck paint water", 3, [(1.2, 60, 1.8), (1.0, 150, 0.5), (0.9, 10, 1)], 0.5, "columns", None),
    ("pour honey into water", 2, [(1.0, 10, 1), (1.5, 250, 1), (1.0, 30, 1)], 0.5, "layers", "0. 1.3 0. 0.4 -1.5 0. 0.15"),
]
com("c-sc", "2. scenes (each restarts the fluids)", 20, 80, 300)
for s, (label, n, coeffs, sep, fill, pour) in enumerate(SCENES):
    x = 20 + 170 * s
    msg(f"s{s}", label, x, 105, 160)
    obj(f"s{s}t", "t b b b", x, 135, 55, 1, 3)
    head = f"backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, pour off, param pour_phase -1, tilt 0 0, shapes 3, phases {n}"
    tail = f"fill {fill}, reset, objects {N}, param object_scale 0.06"
    if pour:
        tail += f", param pour_phase 1, pour {pour}"
    msg(f"s{s}h", head, x, 165, 160, 90)
    msg(f"s{s}z", tail, x, 265, 160, 62)
    wire(f"s{s}", 0, f"s{s}t", 0)
    wire(f"s{s}t", 2, f"s{s}h", 0); wire(f"s{s}h", 0, "fc", 0)
    for k, (d, v, f) in enumerate(coeffs):
        msg(f"s{s}c{k}", f"{float(d)} {float(v)} {float(f)}", x, 335 + 26 * k, 130)
        wire(f"s{s}t", 1, f"s{s}c{k}", 0); wire(f"s{s}c{k}", 0, f"u{k}", 0)
    msg(f"s{s}s", f"{float(sep)}", x, 413, 50)
    wire(f"s{s}t", 1, f"s{s}s", 0); wire(f"s{s}s", 0, "sep", 0)
    wire(f"s{s}t", 0, f"s{s}z", 0); wire(f"s{s}z", 0, "fc", 0)
msg("stop", "pour off", 880, 105, 70); wire("stop", 0, "fc", 0)

# --- live coefficients -----------------------------------------------------------------------------
com("c-co", "3. live values per fluid: density (0.25-4, higher sinks) | viscosity | flow (<1 thins, >1 thickens)", 20, 450, 600)
for k, name in enumerate(("fluid A", "fluid B", "fluid C")):
    y = 475 + 32 * k
    com(f"n{k}", name, 20, y, 55)
    obj(f"u{k}", "unpack 0. 0. 0.", 80, y, 95, 1, 3)
    for j, x in enumerate((190, 260, 330)):
        num(f"v{k}{j}", x, y)
        wire(f"u{k}", j, f"v{k}{j}", 0)
        wire(f"v{k}{j}", 0, f"p{k}", j)
    obj(f"p{k}", "pak 0. 0. 0.", 410, y, 80, 3, 1)
    obj(f"pp{k}", f"prepend phase {k}", 500, y, 110)
    wire(f"p{k}", 0, f"pp{k}", 0); wire(f"pp{k}", 0, "fc", 0)
com("c-sep", "separation (0-2)", 640, 475, 110); num("sep", 750, 475)
obj("sepP", "prepend param separation", 820, 475, 150); wire("sep", 0, "sepP", 0); wire("sepP", 0, "fc", 0)
com("c-tilt", "tilt roll / pitch", 640, 507, 110); num("roll", 750, 507); num("pitch", 820, 507)
obj("pak", "pak 0. 0.", 890, 507, 70, 2, 1); obj("ptilt", "prepend tilt", 970, 507, 85)
wire("roll", 0, "pak", 0); wire("pitch", 0, "pak", 1); wire("pak", 0, "ptilt", 0); wire("ptilt", 0, "fc", 0)

# --- solver ----------------------------------------------------------------------------------------
obj("fc", f"fluid.compute {N} multi_positions", 20, 590, 260, 1, 6)
obj("mat", f"jit.matrix 3 float32 {N} 1 @name multi_positions @thru 0", 300, 590, 340, 1, 2)
obj("quiet", "route emitted", 660, 590, 90, 1, 2)
obj("prt", "print fluid", 760, 590, 80, 1, 0)
wire("fc", 5, "quiet", 0); wire("quiet", 1, "prt", 0)
for r, (outlet, attr) in enumerate((("1", "position_matrix"), ("2", "rotate_matrix"), ("3", "scale_matrix"))):
    obj(f"r{r}", "route 0 1 2", 20 + 340 * r, 625, 90, 1, 4)
    wire("fc", int(outlet), f"r{r}", 0)
    for k in range(3):
        x, y = 20 + 340 * r, 655 + 56 * k
        obj(f"x{r}{k}", "route jit_matrix", x, y, 100, 1, 2)
        obj(f"w{r}{k}", f"prepend {attr}", x + 110, y + 26, 160)
        wire(f"r{r}", k, f"x{r}{k}", 0); wire(f"x{r}{k}", 0, f"w{r}{k}", 0); wire(f"w{r}{k}", 0, f"m{k}", 0)

# --- one model per fluid ---------------------------------------------------------------------------
com("c-md", "4. models: each fluid can use the built-in shape or a model file you load", 20, 835, 600)
MODELS = [("A", "sphere", "1. 0.82 0.1 1."), ("B", "sphere", "0.2 0.55 1. 1."), ("C", "cube", "1. 0.25 0.45 1.")]
for k, (name, shape, color) in enumerate(MODELS):
    y = 865 + 92 * k
    com(f"mn{k}", f"fluid {name}", 20, y, 55)
    obj(f"m{k}", f"jit.gl.multiple multi_world @targetname shape_{name} @glparams position rotate scale", 80, y, 460, 3, 2)
    obj(f"g{k}", f"jit.gl.gridshape multi_world @name shape_{name} @shape {shape} @dim 10 10 @automatic 0 @lighting_enable 1 @color {color}", 550, y, 640, 1, 2)
    obj(f"d{k}", f"jit.gl.model multi_world @name model_{name} @automatic 0 @lighting_enable 1", 550, y + 28, 480, 1, 2)
    button(f"o{k}", 80, y + 28); com(f"oc{k}", "load model", 108, y + 30, 70)
    obj(f"od{k}", "opendialog", 185, y + 28, 75, 1, 2)
    obj(f"ot{k}", "t s s", 270, y + 28, 45, 1, 2)
    obj(f"or{k}", "prepend read", 325, y + 28, 85)
    msg(f"um{k}", f"targetname model_{name}", 80, y + 58, 150)
    msg(f"us{k}", f"targetname shape_{name}", 240, y + 58, 150)
    wire(f"o{k}", 0, f"od{k}", 0); wire(f"od{k}", 0, f"ot{k}", 0); wire(f"ot{k}", 1, f"or{k}", 0)
    wire(f"or{k}", 0, f"d{k}", 0); wire(f"ot{k}", 0, f"um{k}", 0); wire(f"um{k}", 0, f"m{k}", 0); wire(f"us{k}", 0, f"m{k}", 0)

# on load: fluid A is the duck, then the first scene
obj("lb", "loadbang", 1210, 835, 60)
obj("lbt", "t b b b", 1210, 865, 55, 1, 3)
msg("duck", "read duck.dae", 1210, 895, 100)
wire("lb", 0, "lbt", 0); wire("lbt", 2, "duck", 0); wire("duck", 0, "d0", 0)
wire("lbt", 1, "um0", 0); wire("lbt", 0, "s0", 0)

patch = {"patcher": {"fileversion": 1, "appversion": {"major": 9, "minor": 0, "revision": 0, "architecture": "x64", "modernui": 1},
                     "classnamespace": "box", "rect": [60.0, 80.0, 1360.0, 900.0], "boxes": boxes, "lines": lines}}
out = pathlib.Path(__file__).resolve().parent.parent / "examples" / "fluid_multi.maxpat"
out.write_text(json.dumps(patch, indent=2) + "\n")
print("wrote", out.name, len(boxes), "boxes")
