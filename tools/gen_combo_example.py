#!/usr/bin/env python3
"""Builds examples/fluid_combo.maxpat: fluid_multi (several fluids, materials, liquid surfaces) combined with
the stirring rod, camera director, hidden shapes, gravity tricks, rigid bodies and pouring of the other examples.

  python3 tools/gen_combo_example.py     (also rewrites fluid_multi.maxpat, which it starts from)
"""
import json, pathlib, re, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import gen_multi_example as m

box, obj, msg, com, wire, num = m.box, m.obj, m.msg, m.com, m.wire, m.num
N = m.N

# --- take fluid_multi and drop its own scene row ----------------------------------------------------
OLD = re.compile(r"^(s[0-4]([a-z]\d?)?|stop|c-sc)$")
m.boxes[:] = [b for b in m.boxes if not OLD.match(b["box"]["id"])]
m.lines[:] = [l for l in m.lines if not (OLD.match(l["patchline"]["source"][0]) or OLD.match(l["patchline"]["destination"][0]))]
B = {b["box"]["id"]: b["box"] for b in m.boxes}
B["title"]["text"] = f"fluid_combo: several fluids with stirring, camera moves, hidden shapes, gravity, bodies and pouring ({N} particles)"

# five shape groups: fluids A B C, then sphere bodies and box bodies
for r in range(3):
    B[f"r{r}"].update(text="route 0 1 2 3 4", numoutlets=6, outlettype=[""] * 6)

# --- director: camera, stirring rod, hidden-shape dancer and XY hand ---------------------------------
m.lines[:] = [l for l in m.lines if not (l["patchline"]["source"][0] == "qm" and l["patchline"]["destination"][0] == "fc")]
obj("tbb", "t b b", 1350, 600, 45, 1, 2)
obj("dir", "js fc_director.js", 1210, 600, 130, 1, 5)
wire("qm", 0, "tbb", 0); wire("tbb", 1, "dir", 0); wire("tbb", 0, "fc", 0)
for cam in ("cam", "camT", "camD0", "camD1", "camD2"):
    wire("dir", 0, cam, 0)
wire("dir", 1, "shade", 0); wire("dir", 2, "fc", 0); wire("dir", 4, "iso", 0)   # level / breathe
ROD = "@shape cylinder @dim 24 4 @automatic 0 @rotatexyz 0. 0. 90. @scale 1.6 0.25 0.25 @enable 0"
obj("rod", f"jit.gl.gridshape multi_world {ROD} @lighting_enable 1 @color 0.8 0.8 0.85 1.", 1420, 600, 560, 1, 2)
wire("dir", 3, "rod", 0)
wire("scr", 5, "dir", 0)   # narrow screens pull the camera back
msg("rodup", "rotatexyz 0. 0. 0.", 1420, 630, 130); wire("rodup", 0, "rod", 0)
com("c-rodup", "click if the rod lies flat", 1560, 632, 180)

# wireframe rigid bodies (shape groups 3 and 4)
WF = "@poly_mode 1 1 @lighting_enable 0 @depth_enable 0 @layer 20"
for i, (name, shape, color) in enumerate((("bsphere", "sphere", "1. 0.45 0.1 1."), ("bbox", "cube", "0.3 1. 0.4 1."))):
    y = 700 + 30 * i
    obj(f"bm{i}", f"jit.gl.multiple multi_world 3 @targetname {name}_c @glparams position rotate scale {WF}", 1210, y, 580, 3, 2)
    obj(f"bg{i}", f"jit.gl.gridshape multi_world @name {name}_c @shape {shape} @dim 14 10 @automatic 0 {WF} @color {color}", 1800, y, 600, 1, 2)
    for r in range(3):
        wire(f"r{r}", 3 + i, f"bm{i}", r)

# --- combination scenes ------------------------------------------------------------------------------
# (label, fluids, [(density, viscosity, flow)], separation, fill, director, looks, extra fc messages, [(ms, fc message)])
H, W, O = m.HONEY, m.WATER, m.OIL
P, C, G, K = m.PAINT, m.CHROME, m.GLOW, m.CHALK
L3 = [(1.5, 150, 1), (1.0, 20, 1), (0.7, 20, 1)]
SCENES = [
    ("1. stirred layers", 3, L3, 0.5, "layers", "stir 0.25 0.8 1.6, cam orbit 10 6 2", (H, W, P), "", []),
    ("2. poltergeist in oil and water", 2, [(1.3, 15, 1), (0.7, 60, 1), (1, 30, 1)], 1.0, "layers",
     "stir 0.3 0.8 1.3 1, cam orbit 6 6 3", (W, O, P), "", []),
    ("3. rocking tank, path camera", 3, [(1.4, 250, 1), (1.0, 20, 1), (0.8, 120, 0.5)], 0.5, "columns",
     "rock 18 3.5, cam path 5", (H, W, P), "", []),
    ("4. weightless planet", 3, [(1.6, 80, 1), (1.0, 60, 1), (0.6, 40, 1)], 1.2, "mixed",
     "cam orbit 14 5 1", (C, W, G), "gravity 0 0 0, well 0. -0.4 0. 14 0.7 0.8", []),
    ("5. ceiling fall and back", 3, L3, 0.5, "layers", "cam orbit 5 6.5 0.5", (C, W, G), "",
     [(3000, "gravity 0 9.81 0"), (8000, "gravity 0 -9.81 0")]),
    ("6. bodies on layered fluids", 3, L3, 0.8, "layers", "cam orbit 8 6 2.5", (H, W, O), "",
     [(3000, "body sphere 0.3 -0.5 1.2 0. 1.2 3"), (3500, "body box 0.3 0.2 0.25 0.6 1.2 0.2 0.5 4")]),
    ("7. double pour", 3, [(1.0, 15, 1), (1.6, 200, 1), (0.7, 30, 1)], 0.6, "layers", "cam orbit 6 6 2", (W, H, G),
     "param pour_phase 1, pour -0.7 1.3 0. 0.8 -1.5 0. 0.15",
     [(6000, "param pour_phase 2, pour 0.7 1.3 0. -0.8 -1.5 0. 0.15"), (13000, "pour off")]),
    ("8. ghost dancer", 3, [(1.3, 40, 1), (1.0, 20, 1), (0.8, 100, 0.5)], 0.5, "columns",
     "dance 0.9 1.4 -0.9, cam orbit 7 6 2.5", (G, W, P), "", []),
    ("9. pour over a hidden dome", 2, [(1.0, 20, 1), (1.4, 200, 1), (1, 30, 1)], 0.5, "layers", "cam orbit 9 6 1.5",
     (W, H, P), "ghost 1 0. -1.1 0. 0.7, param pour_phase 1, pour 0. 1.3 0. 0.2 -1.5 0. 0.18", [(12000, "pour off")]),
]
RESET_DIR = "stir off, rock off, dance off, hand off, aim 0. -0.6 0., cam orbit 0 6 1.8"


def scene_fc(sc):
    """The two fluid.compute messages of a scene: settings, then fill/reset and tools."""
    _, n, _, _, fill, _, _, extra, _ = sc
    head = ("backend gpu, dt 0.02, param substeps 6, bounds -1.6 1.6, stirrer off, pour off, param pour_phase -1, "
            f"ghost off, well 0 0 0 0 1 0, gravity 0 -9.81 0, clearbodies, shapes 5, phases {n}")
    tail = f"fill {fill}, reset, objects {N}, param object_scale 0.06" + (f", {extra}" if extra else "")
    return head, tail


com("c-sc", "2. combination scenes (each restarts the fluids; 'liquid' ticks and models are left as you set them)", 20, 80, 700)
msg("halt", "stop", 760, 78, 40); obj("halts", "s combo_stop", 810, 78, 90, 1, 0); wire("halt", 0, "halts", 0)
obj("haltr", "r combo_stop", 910, 78, 90, 0, 1)
for i, sc in enumerate(SCENES):
    label, n, coeffs, sep, fill, director, looks, extra, follow = sc
    x = 20 + 135 * i
    head, tail = scene_fc(sc)
    msg(f"c{i}", label, x, 105, 128, 36)
    obj(f"c{i}t", "t b b b b b b", x, 145, 100, 1, 6)
    wire(f"c{i}", 0, f"c{i}t", 0); wire(f"c{i}t", 5, "halt", 0)
    msg(f"c{i}d", f"{RESET_DIR}, {director}", x, 175, 128, 100); wire(f"c{i}t", 4, f"c{i}d", 0); wire(f"c{i}d", 0, "dir", 0)
    msg(f"c{i}h", head, x, 280, 128, 150); wire(f"c{i}t", 3, f"c{i}h", 0); wire(f"c{i}h", 0, "fc", 0)
    # coefficients, looks and fluid count go to the same controls as in fluid_multi
    x2, y2 = 20 + 135 * i, 2000 + 260
    for k in range(3):
        d, v, f = coeffs[k]
        msg(f"c{i}c{k}", f"{float(d)} {float(v)} {float(f)}", x2, y2 + 26 * k, 128)
        wire(f"c{i}t", 2, f"c{i}c{k}", 0); wire(f"c{i}c{k}", 0, f"u{k}", 0)
        msg(f"c{i}l{k}", looks[k], x2, y2 + 80 + 40 * k, 128, 36)
        wire(f"c{i}t", 2, f"c{i}l{k}", 0); wire(f"c{i}l{k}", 0, f"lk{k}", 0)
    msg(f"c{i}s", f"{float(sep)}", x2, y2 + 204, 50); wire(f"c{i}t", 2, f"c{i}s", 0); wire(f"c{i}s", 0, "sep", 0)
    msg(f"c{i}n", f"param nf {n}", x2, y2 + 232, 90); wire(f"c{i}t", 2, f"c{i}n", 0); wire(f"c{i}n", 0, "shade", 0)
    msg(f"c{i}z", tail, x2, y2 + 260, 128, 130); wire(f"c{i}t", 1, f"c{i}z", 0); wire(f"c{i}z", 0, "fc", 0)
    for j, (ms, text) in enumerate(follow):
        y3 = 2680 + 62 * j
        obj(f"c{i}w{j}", f"del {ms}", x, y3, 70, 2, 1)
        msg(f"c{i}f{j}", text, x, y3 + 26, 128, 34)
        wire(f"c{i}t", 0, f"c{i}w{j}", 0); wire("haltr", 0, f"c{i}w{j}", 0)
        wire(f"c{i}w{j}", 0, f"c{i}f{j}", 0); wire(f"c{i}f{j}", 0, "fc", 0)
B["lb"]  # the loadbang of fluid_multi now starts combination scene 1
wire("lbt", 0, "c0", 0)

# --- extra tools to play on top of any scene ----------------------------------------------------------
com("c-tl", "7. play on top of any scene: XY pad = hidden hand, lift = its height", 1210, 1040, 420)
box("pad", "pictslider", None, [1210, 1065, 120, 120], 2, 2, ["int", "int"])
obj("padP", "pak 64 64", 1340, 1065, 70, 2, 1); obj("padH", "prepend hand", 1420, 1065, 90)
wire("pad", 0, "padP", 0); wire("pad", 1, "padP", 1); wire("padP", 0, "padH", 0); wire("padH", 0, "dir", 0)
com("c-lf", "lift", 1340, 1100, 30); num("lf", 1375, 1100); obj("lfP", "prepend lift", 1445, 1100, 80)
wire("lf", 0, "lfP", 0); wire("lfP", 0, "dir", 0)
x = 1210
for i, (text, w) in enumerate((("hand off", 70), ("stir 0.25 0.8 1.6", 115), ("stir off", 60), ("dance off", 70))):
    msg(f"tl{i}", text, x, 1195, w); wire(f"tl{i}", 0, "dir", 0); x += w + 8
for i, text in enumerate(("cam orbit 0 6 1.8", "cam orbit 25 6 3", "cam path 4")):
    msg(f"cm{i}", text, 1210 + 130 * i, 1225, 122); wire(f"cm{i}", 0, "dir", 0)

msg("br1", "breathe 0.3 1. 6", 1210, 1255, 122); msg("br0", "breathe off, level 0.5", 1340, 1255, 140)
com("c-br", "isosurface breathing", 1490, 1257, 140)
wire("br1", 0, "dir", 0); wire("br0", 0, "dir", 0)

m.patch["patcher"]["rect"] = [40.0, 60.0, 1400.0, 920.0]
if __name__ == "__main__":
    out = pathlib.Path(__file__).resolve().parent.parent / "examples" / "fluid_combo.maxpat"
    out.write_text(json.dumps(m.patch, indent=2) + "\n")
    print("wrote", out.name, len(m.boxes), "boxes")
