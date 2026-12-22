#!/usr/bin/env python3
"""Builds examples/fluid_multi.maxpat: up to three fluids, each with its own solver values and particle model."""
import json, pathlib

N = 8000
boxes, lines = [], []


SURFACE = (pathlib.Path(__file__).resolve().parent / "multi_surface.jxs.in").read_text()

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

# look of each fluid: red green blue, opacity, metalness, roughness, glow
HONEY, WATER, OIL = "1. 0.62 0.08 0.92 0. 0.12 0.05", "0.15 0.5 0.95 0.45 0. 0.05 0.", "0.85 0.75 0.2 0.7 0.1 0.08 0."
PAINT, CHROME, GLOW = "0.95 0.15 0.45 1. 0. 0.45 0.", "0.75 0.78 0.82 1. 1. 0.15 0.", "0.2 1. 0.5 1. 0. 0.4 0.6"
CHALK = "0.92 0.9 0.82 1. 0. 0.8 0."
LOOKS = [(CHROME, WATER, GLOW), (WATER, OIL, PAINT), (HONEY, WATER, PAINT), (CHALK, PAINT, WATER), (WATER, HONEY, PAINT)]
for s, looks in enumerate(LOOKS):
    x = 20 + 170 * s
    n = SCENES[s][1]
    for k, look in enumerate(looks):
        msg(f"s{s}l{k}", look, x, 1150 + 40 * k, 160, 36)
        wire(f"s{s}t", 1, f"s{s}l{k}", 0); wire(f"s{s}l{k}", 0, f"lk{k}", 0)
    msg(f"s{s}n", f"param nf {n}", x, 1272, 90)
    wire(f"s{s}t", 2, f"s{s}n", 0); wire(f"s{s}n", 0, "shade", 0)
com("c-lk", "5. look of each fluid (set by the scenes, then edit): red | green | blue | opacity | metalness | roughness | glow. "
    "Tick 'liquid' to draw that fluid as a surface instead of models.", 20, 1310, 900)

# --- materials and surface switches ----------------------------------------------------------------
obj("light", "jit.gl.light multi_world @position 3. 4. 5.", 1210, 940, 260, 1, 2)
for k, name in enumerate("ABC"):
    y = 1340 + 120 * k
    com(f"ln{k}", f"fluid {name}", 20, y, 55)
    obj(f"lk{k}", "unpack 0. 0. 0. 0. 0. 0. 0.", 80, y, 170, 1, 7)
    for j in range(7):
        num(f"l{k}{j}", 260 + 65 * j, y)
        wire(f"lk{k}", j, f"l{k}{j}", 0)
    obj(f"col{k}", "pak 0. 0. 0. 1.", 80, y + 30, 90, 4, 1)
    for j in range(4):
        wire(f"l{k}{j}", 0, f"col{k}", j)
    obj(f"md{k}", "prepend mat_diffuse", 180, y + 30, 120)
    obj(f"tn{k}", f"prepend param tint{name}", 310, y + 30, 130)
    obj(f"me{k}", "prepend metalness", 450, y + 30, 110)
    obj(f"ro{k}", "prepend roughness", 570, y + 30, 110)
    obj(f"gt{k}", "t b f", 690, y + 30, 45, 1, 2)
    obj(f"em{k}", "vexpr $f1 * $f2 @scalarmode 1", 745, y + 30, 180, 2, 1)
    obj(f"ep{k}", "prepend mat_emission", 935, y + 30, 130)
    obj(f"lv{k}", "pak 0. 0.3 0. 0.", 80, y + 58, 100, 4, 1)
    obj(f"lp{k}", f"prepend param look{name}", 190, y + 58, 140)
    obj(f"lt{k}", "< 0.99", 340, y + 58, 50, 2, 1)
    obj(f"bl{k}", "prepend blend_enable", 400, y + 58, 130)
    obj(f"pbr{k}", f"jit.gl.pbr multi_world @name pbr_{name} @override 1", 540, y + 58, 300, 1, 2)
    box(f"sf{k}", "toggle", None, [860, y + 58, 24, 24], 1, 1, ["int"], parameter_enable=0)
    com(f"sfc{k}", "liquid", 888, y + 60, 45)
    obj(f"inv{k}", "!- 1", 940, y + 58, 40, 2, 1)
    obj(f"en{k}", "prepend enable", 990, y + 58, 95)
    wire(f"col{k}", 0, f"md{k}", 0); wire(f"md{k}", 0, f"pbr{k}", 0)
    wire(f"col{k}", 0, f"tn{k}", 0); wire(f"tn{k}", 0, "shade", 0)
    wire(f"col{k}", 0, f"em{k}", 0); wire(f"em{k}", 0, f"ep{k}", 0); wire(f"ep{k}", 0, f"pbr{k}", 0)
    wire(f"l{k}4", 0, f"me{k}", 0); wire(f"me{k}", 0, f"pbr{k}", 0); wire(f"l{k}4", 0, f"lv{k}", 0)
    wire(f"l{k}5", 0, f"ro{k}", 0); wire(f"ro{k}", 0, f"pbr{k}", 0); wire(f"l{k}5", 0, f"lv{k}", 1)
    wire(f"l{k}6", 0, f"gt{k}", 0); wire(f"gt{k}", 1, f"em{k}", 1); wire(f"gt{k}", 0, f"col{k}", 0)
    wire(f"l{k}6", 0, f"lv{k}", 2)
    wire(f"lv{k}", 0, f"lp{k}", 0); wire(f"lp{k}", 0, "shade", 0)
    wire(f"l{k}3", 0, f"lt{k}", 0); wire(f"lt{k}", 0, f"bl{k}", 0); wire(f"bl{k}", 0, f"m{k}", 0)
    wire(f"pbr{k}", 0, f"m{k}", 0)     # the material goes to the multiple, not to the copied object
    wire(f"sf{k}", 0, f"inv{k}", 0); wire(f"inv{k}", 0, f"en{k}", 0); wire(f"en{k}", 0, f"m{k}", 0)
    wire(f"sf{k}", 0, "surf", k)
msg("allS", "1", 20, 1700, 30); com("c-allS", "all liquid", 55, 1702, 70)
msg("allM", "0", 130, 1700, 30); com("c-allM", "all models", 165, 1702, 70)
for k in range(3):
    wire("allS", 0, f"sf{k}", 0); wire("allM", 0, f"sf{k}", 0)
obj("surf", "pak 0. 0. 0.", 260, 1700, 90, 3, 1)
obj("surfP", "prepend param surf", 360, 1700, 120)
obj("sum", "zl sum", 500, 1700, 60, 2, 2)
obj("any", "> 0.", 570, 1700, 45, 2, 1)
obj("anyP", "prepend enable", 680, 1700, 95)
wire("surf", 0, "surfP", 0); wire("surfP", 0, "shade", 0); wire("surf", 0, "sum", 0); wire("sum", 0, "any", 0); wire("any", 0, "anyP", 0)

com("c-ex", "brightness", 800, 1702, 70); num("expo", 872, 1700)
obj("expoP", "prepend param exposure", 940, 1700, 140)
com("c-sh2", "shine", 1090, 1702, 40); num("shin", 1132, 1700)
obj("shinP", "prepend param shine", 1200, 1700, 125)
com("c-vw", "surface view", 1340, 1702, 80)
box("viewm", "umenu", None, [1425, 1700, 110, 22], 1, 3, ["int", "", ""],
    items=["shaded", ",", "flat color", ",", "depth", ",", "normals", ",", "thickness"], parameter_enable=0)
obj("viewP", "prepend param view", 1545, 1700, 120)
for a, b in (("expo", "expoP"), ("shin", "shinP"), ("viewm", "viewP")):
    wire(a, 0, b, 0); wire(b, 0, "shade", 0)
obj("lb3", "loadbang", 800, 1672, 60); msg("ex0", "0.9", 870, 1672, 34); msg("sh0", "0.5", 1132, 1672, 34)
wire("lb3", 0, "ex0", 0); wire("ex0", 0, "expo", 0); wire("lb3", 0, "sh0", 0); wire("sh0", 0, "shin", 0)

# --- isosurface of the whole fluid, with blending options ------------------------------------------
X, Y = 1210, 1305
com("c-is", "8. isosurface: one mesh around all the fluids", X, Y, 330)
box("isoT", "toggle", None, [X, Y + 26, 24, 24], 1, 1, ["int"], parameter_enable=0)
com("c-isT", "show", X + 28, Y + 28, 40)
obj("isoG", "prepend grid", X + 75, Y + 26, 85); obj("isoE", "prepend enable", X + 170, Y + 26, 95)
msg("isoS", "gridsize 48 48 48", X + 275, Y + 26, 115)
obj("iso", "jit.gl.isosurf multi_world @dim 48 48 48 @isolevel 0.5 @scale 3.2 3.2 3.2 @lighting_enable 1 "
    "@blend_enable 1 @enable 0 @layer 5 @color 0.6 0.75 0.95 0.45", X, Y + 56, 640, 1, 2)
wire("fc", 4, "iso", 0); wire("lb3", 0, "isoS", 0); wire("isoS", 0, "fc", 0)
wire("isoT", 0, "isoG", 0); wire("isoG", 0, "fc", 0); wire("isoT", 0, "isoE", 0); wire("isoE", 0, "iso", 0)

com("c-bm", "blend", X, Y + 90, 50)
BLENDS = (("normal", "6 7"), ("add", "1 1"), ("screen", "4 1"), ("multiply", "2 1"), ("soft add", "6 1"))
items = []
for i, (name, _) in enumerate(BLENDS):
    items += ([","] if i else []) + [name]
box("blendm", "umenu", None, [X + 55, Y + 90, 110, 22], 1, 3, ["int", "", ""], items=items, parameter_enable=0)
obj("blsel", "select 0 1 2 3 4", X + 175, Y + 90, 110, 1, 6)
wire("blendm", 0, "blsel", 0)
for i, (name, factors) in enumerate(BLENDS):
    msg(f"bld{i}", f"blend_mode {factors}", X + 100 * i, Y + 120, 96)
    wire("blsel", i, f"bld{i}", 0); wire(f"bld{i}", 0, "iso", 0)

for i, (label, i_id) in enumerate((("opacity", "isoA"), ("level", "isoL"), ("red", "isoR"), ("green", "isoGn"), ("blue", "isoB"))):
    com(f"c-{i_id}", label, X + 90 * i, Y + 150, 60); num(i_id, X + 90 * i, Y + 172)
obj("isoC", "pak 0.6 0.75 0.95 0.45", X, Y + 202, 140, 4, 1); obj("isoCp", "prepend color", X + 150, Y + 202, 90)
for j, n in enumerate(("isoR", "isoGn", "isoB", "isoA")):
    wire(n, 0, "isoC", j)
wire("isoC", 0, "isoCp", 0); wire("isoCp", 0, "iso", 0)
obj("isoLp", "prepend isolevel", X + 250, Y + 202, 100); wire("isoL", 0, "isoLp", 0); wire("isoLp", 0, "iso", 0)
com("c-cp", "copy color from", X, Y + 234, 100)
for k, name in enumerate("ABC"):
    msg(f"cp{k}", f"fluid {name}", X + 105 + 65 * k, Y + 232, 58)
    obj(f"rg{k}", "zl reg", X + 100 * k, Y + 262, 50, 2, 2)
    wire(f"col{k}", 0, f"rg{k}", 1); wire(f"cp{k}", 0, f"rg{k}", 0); wire(f"rg{k}", 0, "isoU", 0)
obj("isoU", "unpack 0. 0. 0.", X + 310, Y + 262, 100, 1, 3)
for j, n in enumerate(("isoR", "isoGn", "isoB")):
    wire("isoU", j, n, 0)
box("isoD", "toggle", None, [X, Y + 294, 24, 24], 1, 1, ["int"], parameter_enable=0)
com("c-isD", "depth test", X + 28, Y + 296, 70); obj("isoDp", "prepend depth_enable", X + 100, Y + 294, 130)
box("isoW", "toggle", None, [X + 250, Y + 294, 24, 24], 1, 1, ["int"], parameter_enable=0)
com("c-isW", "wireframe", X + 278, Y + 296, 70)
msg("isoWm", "poly_mode $1 $1", X + 440, Y + 294, 110)
wire("isoD", 0, "isoDp", 0); wire("isoDp", 0, "iso", 0)
wire("isoW", 0, "isoWm", 0); wire("isoWm", 0, "iso", 0)
# starting values
obj("isoI", "loadbang", X, Y + 330, 60)
obj("isoIt", "t b b b b b b", X + 70, Y + 330, 100, 1, 6)
wire("isoI", 0, "isoIt", 0)
for j, (n, v) in enumerate((("isoR", "0.6"), ("isoGn", "0.75"), ("isoB", "0.95"), ("isoA", "0.45"), ("isoL", "0.5"), ("isoD", "1"))):
    msg(f"iv{j}", v, X + 70 + 55 * j, Y + 362, 45)
    wire("isoIt", j, f"iv{j}", 0); wire(f"iv{j}", 0, n, 0)

# --- liquid surfaces: one depth capture per fluid, shared thickness, one composite pass ------------
CAM = "@position 0. 1.2 6. @lookat 0. -0.6 0."
com("c-sf", "6. surface passes: particle depth per fluid (blurred), thickness in one image (red, green, blue = A, B, C)", 20, 1740, 700)
NODE = "jit.gl.node multi_world @name {n} @capture 1 @type float32 @adapt 0 @dim {w} {h} @erase_color {e} @depth_enable {d}"
SL = "jit.gl.slab multi_world @file {f} @inputs {i} @type float32 @adapt 0 @dim 640 360"
obj("nodeT", NODE.format(n="fm_t", w=320, h=180, e="0. 0. 0. 0.", d=0), 20, 1770, 560, 1, 3)
obj("camT", f"jit.gl.camera fm_t {CAM}", 600, 1770, 360, 1, 2)
obj("shade", SL.format(f="fc_multi_surface.jxs", i=4), 20, 2180, 560, 4, 2)
obj("vp", "jit.gl.videoplane multi_world @transform_reset 2 @depth_enable 0 @blend_enable 1 @layer 10", 20, 2210, 500, 2, 2)
wire("nodeT", 0, "shade", 3); wire("shade", 0, "vp", 0)
for k in range(3):
    y = 1805 + 122 * k
    obj(f"nodeD{k}", NODE.format(n=f"fm_d{k}", w=640, h=360, e="100. 100. 100. 1.", d=1), 20, y, 560, 1, 3)
    obj(f"camD{k}", f"jit.gl.camera fm_d{k} {CAM}", 600, y, 360, 1, 2)
    obj(f"shP{k}", f"jit.gl.shader fm_d{k} @name fm_sh_p{k} @file fc_depth_points.jxs", 970, y, 400, 1, 2)
    obj(f"meshP{k}", f"jit.gl.mesh fm_d{k} @draw_mode points @point_mode user_shader @shader fm_sh_p{k} @depth_enable 1 @blend_enable 0", 20, y + 28, 620, 2, 2)
    obj(f"shT{k}", f"jit.gl.shader fm_t @name fm_sh_t{k} @file fc_thick_multi.jxs", 970, y + 28, 400, 1, 2)
    obj(f"meshT{k}", f"jit.gl.mesh fm_t @draw_mode points @point_mode user_shader @shader fm_sh_t{k} @depth_enable 0 @blend_enable 1 @blend_mode 1 1", 20, y + 56, 660, 2, 2)
    msg(f"ch{k}", f"param channel {k}, param pointsize 0.2", 700, y + 56, 250)
    msg(f"ps{k}", "param pointsize 0.2", 970, y + 56, 130)
    obj(f"bh{k}", SL.format(f="fc_ssf_blur_h.jxs", i=1), 20, y + 84, 460, 1, 2)
    obj(f"bv{k}", SL.format(f="fc_ssf_blur_v.jxs", i=1), 500, y + 84, 460, 1, 2)
    wire("r0", k, f"meshP{k}", 0); wire("r0", k, f"meshT{k}", 0)   # needs the whole "jit_matrix NAME" message
    wire(f"nodeD{k}", 0, f"bh{k}", 0); wire(f"bh{k}", 0, f"bv{k}", 0); wire(f"bv{k}", 0, "shade", k)
    wire(f"ch{k}", 0, f"shT{k}", 0); wire(f"ps{k}", 0, f"shP{k}", 0)
    wire("anyP", 0, f"nodeD{k}", 0)
wire("anyP", 0, "nodeT", 0); wire("anyP", 0, "vp", 0)
obj("lb2", "loadbang", 1210, 970, 60)
obj("lb2t", "t b b", 1210, 1000, 45, 1, 2)
wire("lb2", 0, "lb2t", 0)
wire("lb2t", 1, "ch0", 0)
for k in range(3):
    if k:
        wire("lb2t", 1, f"ch{k}", 0)
    wire("lb2t", 1, f"ps{k}", 0)
wire("lb2t", 0, "allM", 0)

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
    obj(f"m{k}", f"jit.gl.multiple multi_world 3 @targetname shape_{name} @glparams position rotate scale", 80, y, 460, 3, 2)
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

# --- screen shape: jit.world and the liquid buffers together (fc_screen.js) --------------------------
SX, SY = 1700, 20
com("c-scr", "SCREEN: output size for jit.world and the liquid surface buffers", SX, SY, 420)
box("scrM", "umenu", None, [SX, SY + 26, 190, 22], 1, 3, ["int", "", ""], parameter_enable=0,
    items="1280 x 720 widescreen , 1920 x 1080 widescreen , 1080 x 1920 portrait , 1080 x 1350 portrait 4:5 , "
          "1080 x 1080 square , 1440 x 1080 4:3 , 1920 x 1200 16:10 , 2560 x 1440 monitor , 3440 x 1440 ultrawide , "
          "custom , follow window".split(" "))
obj("scrP", "prepend preset", SX + 200, SY + 26, 90)
obj("scr", "js fc_screen.js", SX, SY + 190, 420, 1, 7)
wire("scrM", 0, "scrP", 0); wire("scrP", 0, "scr", 0)
for i, (key, text, val) in enumerate((("wide", "custom w", "1080"), ("high", "custom h", "1920"),
                                     ("preview", "window max h", "900"), ("detail", "liquid detail", "1."))):
    y = SY + 58 + 28 * i
    com(f"c-scr{i}", text, SX, y, 100)
    box(f"scr{key}", "flonum", None, [SX + 105, y, 60, 22], 1, 2, ["", "bang"], parameter_enable=0)
    obj(f"scrp{key}", f"prepend {key}", SX + 200, y, 100)
    wire(f"scr{key}", 0, f"scrp{key}", 0); wire(f"scrp{key}", 0, "scr", 0)
box("scrF", "toggle", None, [SX + 105, SY + 170, 16, 16], 1, 1, ["int"], parameter_enable=0)
com("c-scrF", "fullscreen", SX, SY + 168, 100)
obj("scrpF", "prepend full", SX + 200, SY + 168, 90)
wire("scrF", 0, "scrpF", 0); wire("scrpF", 0, "scr", 0)
com("scrS", "1280 x 720, liquid at 640 x 360", SX, SY + 220, 300)
obj("scrR", "route size", SX + 430, SY + 190, 70, 2, 2)
obj("scrW", "prepend winsize", SX + 430, SY + 220, 100)
wire("world", 2, "scrR", 0); wire("scrR", 0, "scrW", 0); wire("scrW", 0, "scr", 0)
wire("scr", 0, "world", 0)
for k in range(3):
    for t in (f"nodeD{k}", f"bh{k}", f"bv{k}"):
        wire("scr", 1, t, 0)
    wire("scr", 4, f"shP{k}", 0); wire("scr", 4, f"shT{k}", 0)
wire("scr", 1, "shade", 0); wire("scr", 2, "nodeT", 0); wire("scr", 3, "shade", 0)
wire("scr", 6, "scrS", 0)

# shaders for the surfaces
shaders = pathlib.Path(__file__).resolve().parent.parent / "examples" / "shaders"
thick = (shaders / "fc_thick_points.jxs").read_text()
thick = thick.replace('name="fc_thick_points"', 'name="fc_thick_multi"')
thick = thick.replace('<language', '<param name="channel" type="int" default="0" />\n\t<language', 1)
thick = thick.replace('<program name="vp"', '<bind param="channel" program="fp" />\n\t\t<program name="vp"', 1)
thick = thick.replace("uniform float pointsize;\nvoid main", "uniform float pointsize;\nuniform int channel;   // which fluid: 0 red, 1 green, 2 blue\nvoid main")
thick = thick.replace("outColor = vec4(t, t, t, 1.0);", "outColor = vec4(channel == 0 ? t : 0.0, channel == 1 ? t : 0.0, channel == 2 ? t : 0.0, 1.0);")
(shaders / "fc_thick_multi.jxs").write_text(thick, newline="\n")
(shaders / "fc_multi_surface.jxs").write_text(SURFACE, newline="\n")

patch = {"patcher": {"fileversion": 1, "appversion": {"major": 9, "minor": 0, "revision": 0, "architecture": "x64", "modernui": 1},
                     "classnamespace": "box", "rect": [60.0, 80.0, 1360.0, 900.0], "boxes": boxes, "lines": lines}}
out = pathlib.Path(__file__).resolve().parent.parent / "examples" / "fluid_multi.maxpat"
out.write_text(json.dumps(patch, indent=2) + "\n")
print("wrote", out.name, len(boxes), "boxes")
