#!/usr/bin/env python3
"""Builds examples/fluid_builder.maxpat: the scene builder. It takes the rendering and controls of
fluid_combo and puts a presentation-view panel in front, driven by examples/fc_builder.js.

  python3 tools/gen_compounds.py && python3 tools/gen_builder_example.py
"""
import json, pathlib, re, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import gen_combo_example as c

m = c.m
box, obj, msg, com, wire, num = m.box, m.obj, m.msg, m.com, m.wire, m.num

# --- strip the fixed scene buttons of fluid_combo ---------------------------------------------------
OLD = re.compile(r"^(c\d+[a-z]?\d?|halt[sr]?|c-sc|br1|br0|c-br|c-tl|tl[1-3]|cm\d)$")
m.boxes[:] = [b for b in m.boxes if not OLD.match(b["box"]["id"])]
m.lines[:] = [l for l in m.lines if not (OLD.match(l["patchline"]["source"][0]) or OLD.match(l["patchline"]["destination"][0]))]
# everything else moves down, out of the panel's way in patching view
for b in m.boxes:
    b["box"]["patching_rect"][1] += 900.0
B = {b["box"]["id"]: b["box"] for b in m.boxes}
B["title"]["text"] = "fluid_builder: scene builder (presentation view). Rendering and solver objects are below."


def show(i, x, y, w, h=22):
    """Put an existing box on the panel."""
    B.setdefault(i, {b["box"]["id"]: b["box"] for b in m.boxes}.get(i))
    B[i].update(presentation=1, presentation_rect=[float(x), float(y), float(w), float(h)])


def new(i, x, y, w, h=22):
    B.update({b["box"]["id"]: b["box"] for b in m.boxes[-1:]})
    show(i, x, y, w, h)
    B[i]["patching_rect"] = [float(x), float(y), float(w), float(h)]


def label(i, text, x, y, w):
    com(i, text, 0, 0, w); new(i, x, y, w, 20)


B.update({b["box"]["id"]: b["box"] for b in m.boxes})

# --- the script and its router ------------------------------------------------------------------------
SLOTS = 24   # placed objects; fc_builder.js calls this POOL
DESTS = (["fc", "dir", "shade", "sep"] + [f"{p}{k}" for p in ("u", "lk", "sf", "m", "g", "d") for k in range(3)]
         + ["isoT", "isoA", "isoL", "isoR", "isoGn", "isoB", "blendm", "isoD", "isoW"]
         + [f"{p}{k}" for p in ("mC", "mL", "mM") for k in range(3)]
         + ["mFill", "mSize", "mAg", "mFo", "mGr", "mPo", "mBo", "mCam", "mIso", "mN", "mScene"]
         + ["mWhat", "mVal", "mEv", "eAt", "eLoop", "eOn", "eRec", "eClk"]
         + ["cdist", "chgt", "cang", "cspin", "caim", "clens", "cshake", "cglide"]
         + ["mObj", "mPlaced", "dx", "dz", "dlift", "dsize", "dyaw", "dpitch", "droll", "dspin", "dfall"]
         + [f"o{c}{k}" for c in "ms" for k in range(SLOTS)]
         + ["mInto", "fxdur", "fxamt", "g3", "dphys", "dweight", "dflip", "opv"] + [f"tx{k}" for k in range(SLOTS)])
obj("js", "js fc_builder.js", 20, 760, 130, 1, 1)
obj("rt", "route " + " ".join(DESTS), 20, 800, 1800, 1, len(DESTS) + 1)
wire("js", 0, "rt", 0)
for n, d in enumerate(DESTS):
    target = "vp" if d == "" else d
    if d in ("fc", "dir", "shade", "sep") or re.match(r"^(u|lk|sf|m|g|d)\d$", d) or d.startswith("iso") or d == "blendm":
        wire("rt", n, target, 0)
obj("lbj", "loadbang", 200, 730, 60); obj("dly", "del 800", 200, 760, 55, 2, 1); msg("ini", "init", 270, 760, 40)
wire("lbj", 0, "dly", 0); wire("dly", 0, "ini", 0); wire("ini", 0, "js", 0)
# one clock: director, then the builder's movement macros, then the solver
m.lines[:] = [l for l in m.lines if l["patchline"]["source"][0] != "tbb"]
B["tbb"].update(text="t b b b", numoutlets=3, outlettype=["bang"] * 3)
wire("tbb", 2, "dir", 0); wire("tbb", 1, "js", 0); wire("tbb", 0, "fc", 0)

_n = [0]


def nid(p):
    _n[0] += 1
    return f"{p}_{_n[0]}"


def menu(dest, key, x, y, w):
    """A umenu filled by the script; choosing an item sends [pick key index]."""
    box(dest, "umenu", None, [0, 0, w, 22], 1, 3, ["int", "", ""], parameter_enable=0); new(dest, x, y, w)
    i = nid("pk"); obj(i, f"prepend pick {key}" if key else "prepend recall", x, 700, 110)
    wire("rt", DESTS.index(dest), dest, 0); wire(dest, 0, i, 0); wire(i, 0, "js", 0)


def button(text, message, x, y, w):
    b = nid("tb"); box(b, "textbutton", text, [0, 0, w, 22], 1, 3, ["", "", "int"], parameter_enable=0); new(b, x, y, w)
    i = nid("tm"); msg(i, message, x, 730, max(40, 7 * len(message)))
    wire(b, 0, i, 0); wire(i, 0, "js", 0)
    return b


def feed(src, key):
    i = nid("fd"); obj(i, f"prepend ctl {key}", 0, 670, 120); wire(src, 0, i, 0); wire(i, 0, "js", 0)


# --- panel: top rows --------------------------------------------------------------------------------
show("run", 10, 10, 26, 26); label("h-run", "run", 40, 13, 30)
button("restart fluid", "restart", 80, 12, 90)
button("ROLL EVERYTHING", "dice all", 180, 12, 140)
button("roll movement", "dice movement", 328, 12, 110)
button("roll looks", "dice looks", 444, 12, 90)
label("h-sc", "scene", 560, 13, 40)
menu("mScene", None, 605, 12, 180)
box("name", "textedit", "my scene", [0, 0, 170, 22], 1, 4, ["", "int", "", ""], keymode=1); new("name", 795, 12, 170)
b = nid("sv"); box(b, "textbutton", "save as", [0, 0, 70, 22], 1, 3, ["", "", "int"], parameter_enable=0); new(b, 972, 12, 70)
obj("rtx", "route text", 795, 670, 70, 1, 2); obj("psv", "prepend keep", 875, 670, 85); obj("svb", "t b", 970, 670, 30, 1, 1)
wire(b, 0, "svb", 0); wire("svb", 0, "name", 0); wire("name", 0, "rtx", 0); wire("rtx", 0, "psv", 0); wire("psv", 0, "js", 0)
button("delete", "forget", 1048, 12, 60)

label("h-n", "fluids", 10, 48, 45); menu("mN", "count", 58, 47, 110)
label("h-fl", "fill", 190, 48, 25); menu("mFill", "fill", 218, 47, 100); button("roll", "dice fill", 322, 47, 40)
label("h-sp", "separation", 390, 48, 70); show("sep", 464, 47, 55); feed("sep", "separation")
label("h-sz", "particle size", 545, 48, 80); menu("mSize", "size", 628, 47, 90); button("roll", "dice size", 722, 47, 40)

# --- panel: one column per fluid ----------------------------------------------------------------------
for k, name in enumerate("ABC"):
    x = 10 + 390 * k
    label(f"h-f{k}", f"FLUID {name}", x, 84, 80)
    show(f"sf{k}", x + 300, 82, 22, 22); label(f"h-lq{k}", "liquid", x + 325, 84, 45); feed(f"sf{k}", f"liquid{k}")
    label(f"h-c{k}", "compound", x, 111, 68); menu(f"mC{k}", f"compound{k}", x + 70, 110, 190)
    button("roll", f"dice compound{k}", x + 264, 110, 40); button("invent", f"dice invent{k}", x + 308, 110, 62)
    label(f"h-l{k}", "look", x, 137, 68); menu(f"mL{k}", f"look{k}", x + 70, 136, 190)
    button("roll", f"dice look{k}", x + 264, 136, 40)
    label(f"h-m{k}", "model", x, 163, 68); menu(f"mM{k}", f"model{k}", x + 70, 162, 190)
    button("roll", f"dice model{k}", x + 264, 162, 40); show(f"o{k}", x + 308, 162, 22, 22)
    label(f"h-o{k}", "file", x + 332, 163, 34)
    i = nid("mf"); obj(i, f"prepend modelfile {k}", 0, 640, 130); wire(f"od{k}", 0, i, 0); wire(i, 0, "js", 0)
    for j, (title, key) in enumerate((("density", "density"), ("viscosity", "viscosity"), ("flow", "flow"))):
        label(f"h-v{k}{j}", title, x + 122 * j, 190, 62); show(f"v{k}{j}", x + 62 + 122 * j, 189, 52)
        feed(f"v{k}{j}", f"{key}{k}")
    for j, (title, key) in enumerate((("red", "r"), ("green", "g"), ("blue", "b"), ("opacity", "op"), ("metal", "metal"),
                                      ("rough", "rough"), ("glow", "glow"))):
        label(f"h-l{k}{j}", title, x + 53 * j, 214, 52); show(f"l{k}{j}", x + 53 * j, 236, 50)
        feed(f"l{k}{j}", f"{key}{k}")

# --- panel: movement ----------------------------------------------------------------------------------
label("h-mv", "MOVEMENT", 10, 270, 90)
for j, (title, dest, key) in enumerate((("agitator", "mAg", "agitator"), ("force", "mFo", "force"), ("gravity", "mGr", "gravity"),
                                        ("pour", "mPo", "pour"), ("bodies", "mBo", "bodies"), ("camera", "mCam", "camera"))):
    x = 10 + 190 * j
    label(f"h-{dest}", title, x, 292, 80); menu(dest, key, x, 312, 135); button("roll", f"dice {key}", x + 139, 312, 40)

# --- panel: isosurface and surfaces -------------------------------------------------------------------
label("h-is", "ISOSURFACE", 10, 350, 100)
menu("mIso", "iso", 10, 390, 100); button("roll", "dice iso", 114, 390, 40); label("h-ip", "preset", 10, 370, 60)
label("h-ish", "show", 170, 370, 40); show("isoT", 176, 390, 22, 22)
label("h-ib", "blend", 215, 370, 50); show("blendm", 215, 390, 100)
for j, (title, i_) in enumerate((("opacity", "isoA"), ("level", "isoL"), ("red", "isoR"), ("green", "isoGn"), ("blue", "isoB"))):
    label(f"h-{i_}", title, 330 + 62 * j, 370, 55); show(i_, 330 + 62 * j, 390, 55)
label("h-isd", "depth", 645, 370, 45); show("isoD", 652, 390, 22, 22)
label("h-isw", "wire", 695, 370, 40); show("isoW", 700, 390, 22, 22)
for k, i_ in enumerate(("isoT", "isoA", "isoL", "isoR", "isoGn", "isoB", "blendm", "isoD", "isoW")):
    if i_ != "isoT":
        feed(i_, i_)
label("h-ls", "LIQUID SURFACES", 760, 350, 130)
label("h-bx", "brightness", 760, 370, 70); show("expo", 760, 390, 60)
label("h-sn", "shine", 835, 370, 50); show("shin", 835, 390, 60)
label("h-vw", "view", 910, 370, 40); show("viewm", 910, 390, 100)

# --- panel: hand --------------------------------------------------------------------------------------
label("h-hd", "HAND (drag in the pad)", 1190, 48, 170)
show("pad", 1190, 70, 140, 140); label("h-lift", "lift", 1190, 218, 30); show("lf", 1225, 217, 55)
show("tl0", 1190, 245, 70)

# --- panel: camera controls ---------------------------------------------------------------------------
def number(i, key, title, x, y, w=68):
    label(f"h-{i}", title, x, y, w)
    num(i, 0, 0); new(i, x, y + 20, w - 6)
    wire("rt", DESTS.index(i), i, 0)
    if key:
        feed(i, key)


def switch(i, title, x, y):
    box(i, "toggle", None, [0, 0, 22, 22], 1, 1, ["int"], parameter_enable=0); new(i, x, y, 22, 22)
    label(f"h-{i}", title, x + 25, y + 2, 64)
    wire("rt", DESTS.index(i), i, 0); feed(i, i)


def event_button(text, cmd, x, y, w):
    b = nid("tb"); box(b, "textbutton", text, [0, 0, w, 22], 1, 3, ["", "", "int"], parameter_enable=0); new(b, x, y, w)
    i = nid("tm"); msg(i, f"event {cmd}", x, 760, 90)
    wire(b, 0, i, 0); wire(i, 0, "js", 0)


label("h-cm", "CAMERA", 10, 424, 80)
for j, (i_, title) in enumerate((("cdist", "distance"), ("chgt", "height"), ("cang", "angle"), ("cspin", "spin"))):
    number(i_, i_, title, 10 + 74 * j, 444)
for j, (i_, title) in enumerate((("caim", "aim height"), ("clens", "lens"), ("cshake", "shake"), ("cglide", "glide s"))):
    number(i_, i_, title, 10 + 74 * j, 488)
box("cpad", "pictslider", None, [0, 0, 82, 82], 2, 2, ["int", "int"]); new("cpad", 312, 446, 82, 82)
label("h-cpad", "drag to look", 312, 424, 90)
obj("cpk", "pak 0 0", 312, 790, 60, 2, 1); obj("cpd", "prepend camdrag", 380, 790, 110)
wire("cpad", 0, "cpk", 0); wire("cpad", 1, "cpk", 1); wire("cpk", 0, "cpd", 0); wire("cpd", 0, "js", 0)

# --- panel: timeline ----------------------------------------------------------------------------------
label("h-tl", "TIMELINE", 430, 424, 90)
switch("eOn", "play events", 430, 446); switch("eRec", "record", 545, 446)
label("h-eLoop", "loop every (s)", 640, 448, 90); num("eLoop", 0, 0); new("eLoop", 732, 446, 55); feed("eLoop", "eLoop")
label("h-eClk", "clock", 805, 448, 40); num("eClk", 0, 0); new("eClk", 848, 446, 55)
wire("rt", DESTS.index("eLoop"), "eLoop", 0); wire("rt", DESTS.index("eClk"), "eClk", 0)
label("h-eAt", "at (s)", 430, 478, 40); num("eAt", 0, 0); new("eAt", 472, 476, 55); feed("eAt", "eAt")
wire("rt", DESTS.index("eAt"), "eAt", 0)
menu("mWhat", "what", 535, 476, 110); menu("mVal", "value", 650, 476, 190)
event_button("add", "add", 845, 476, 45); event_button("add now", "now", 894, 476, 70)
label("h-ev", "events", 430, 508, 45); menu("mEv", "event", 478, 506, 362)
event_button("delete", "delete", 845, 506, 55); event_button("clear", "clear", 904, 506, 50)
event_button("roll timeline", "roll", 958, 506, 90)

# --- panel: object dropper ----------------------------------------------------------------------------
for c, spread in (("m", 0), ("s", 1)):
    for k in range(SLOTS):   # one mesh for the still parts of each object, one for its turning parts
        i = f"o{c}{k}"
        box(i, "newobj", "jit.gl.mesh multi_world @draw_mode triangles @auto_normals 0 @lighting_enable 1 @smooth_shading 1 "
            "@blend_enable 1 @depth_enable 1 @layer 12 @enable 0", [20 + 620 * spread, 2600 + 26 * k, 600, 22], 9, 2, ["", ""])
        wire("rt", DESTS.index(i), i, 0)

label("h-dr", "OBJECT DROPPER", 10, 540, 130)
label("h-mObj", "object", 10, 560, 60); menu("mObj", "object", 10, 580, 140)
for j, (i_, title) in enumerate((("dx", "x"), ("dz", "z"), ("dlift", "lift"), ("dsize", "size"), ("dyaw", "turn"),
                                 ("dpitch", "tip"), ("droll", "roll"), ("dspin", "spin x"))):
    number(i_, i_, title, 160 + 62 * j, 560, 58)
switch("dfall", "fall in", 660, 580)
box("ppad", "pictslider", None, [0, 0, 82, 82], 2, 2, ["int", "int"]); new("ppad", 780, 562, 78, 78)
label("h-ppad", "drag: x / z", 780, 540, 90)
obj("ppk", "pak 0 0", 750, 830, 60, 2, 1); obj("ppd", "prepend propdrag", 820, 830, 110)
wire("ppad", 0, "ppk", 0); wire("ppad", 1, "ppk", 1); wire("ppk", 0, "ppd", 0); wire("ppd", 0, "js", 0)


def prop_button(text, cmd, x, y, w):
    b = nid("tb"); box(b, "textbutton", text, [0, 0, w, 22], 1, 3, ["", "", "int"], parameter_enable=0); new(b, x, y, w)
    i = nid("tm"); msg(i, f"prop {cmd}", x, 860, 90)
    wire(b, 0, i, 0); wire(i, 0, "js", 0)


prop_button("DROP", "drop", 10, 614, 60); prop_button("roll object", "roll", 76, 614, 80)
b = nid("tb"); box(b, "textbutton", "load model", [0, 0, 70, 22], 1, 3, ["", "", "int"], parameter_enable=0); new(b, 162, 614, 70)
obj("objb", "t b", 162, 890, 30, 1, 1); box("objd", "newobj", "opendialog", [200, 890, 75, 22], 1, 2, ["", "bang"])
obj("objp", "prepend objfile", 285, 890, 100)
wire(b, 0, "objb", 0); wire("objb", 0, "objd", 0); wire("objd", 0, "objp", 0); wire("objp", 0, "js", 0)
label("h-pl", "placed", 246, 616, 50); menu("mPlaced", "placed", 298, 614, 190)
prop_button("move to these values", "move", 494, 614, 130); prop_button("remove", "remove", 630, 614, 60)
prop_button("clear all", "clear", 696, 614, 60)
label("h-opacity", "object opacity", 880, 560, 90); num("opacity", 0, 0); new("opacity", 880, 580, 55); feed("opacity", "opacity")

# --- the vapour fluid and the moved body groups (fill the sixth shape group) -----------------------------
m.lines[:] = [l for l in m.lines if not (l["patchline"]["source"][0] in ("r0", "r1", "r2") and l["patchline"]["destination"][0] in ("bm0", "bm1"))]
for r in range(3):
    B[f"r{r}"].update(text="route 0 1 2 3 4 5", numoutlets=7, outlettype=[""] * 7)
obj("g3", "jit.gl.gridshape multi_world @name shape_gas @shape sphere @dim 6 5 @automatic 0 @lighting_enable 0 @blend_enable 1 @color 0.85 0.92 1. 0.3", 20, 2900, 640, 1, 2)
obj("m3", "jit.gl.multiple multi_world 3 @targetname shape_gas @glparams position rotate scale @blend_enable 1 @depth_enable 0 @layer 8", 20, 2930, 560, 3, 2)
wire("rt", DESTS.index("g3"), "g3", 0)
for r in range(3):
    wire(f"r{r}", 3, "m3", r); wire(f"r{r}", 4, "bm0", r); wire(f"r{r}", 5, "bm1", r)

# --- panel: dissolving -----------------------------------------------------------------------------------
label("h-fx", "DISSOLVE the placed object", 990, 540, 190)
label("h-mInto", "melt into", 990, 560, 70); menu("mInto", "into", 990, 580, 90)
number("fxdur", "fxdur", "over (s)", 1086, 560, 62); number("fxamt", "fxamt", "particles", 1150, 560, 70)


def fx_button(text, cmd, x, y, w):
    b = nid("tb"); box(b, "textbutton", text, [0, 0, w, 22], 1, 3, ["", "", "int"], parameter_enable=0); new(b, x, y, w)
    i = nid("tm"); msg(i, f"fx {cmd}", x, 2960, 90)
    wire(b, 0, i, 0); wire(i, 0, "js", 0)


fx_button("melt", "melt", 990, 614, 60); fx_button("evaporate", "evaporate", 1056, 614, 80); fx_button("condense", "condense", 1142, 614, 80)

# --- panel: physical objects and textures --------------------------------------------------------------
switch("dphys", "physical", 10, 646)
label("h-dweight", "weight (under 1 floats)", 108, 648, 140)
num("dweight", 0, 0); new("dweight", 250, 646, 52); wire("rt", DESTS.index("dweight"), "dweight", 0); feed("dweight", "dweight")
switch("dflip", "flip texture", 320, 646); B["h-dflip"]["presentation_rect"][2] = 90.0
for k in range(SLOTS):
    obj(f"tx{k}", f"jit.gl.texture multi_world @name fc_tx{k} @rectangle 0", 700, 3000 + 26 * k, 300, 1, 2)
    wire("rt", DESTS.index(f"tx{k}"), f"tx{k}", 0)
    B.update({b["box"]["id"]: b["box"] for b in m.boxes})
    B[f"om{k}"]["text"] += f" @texture fc_tx{k}"
# where the physical objects are, on request
obj("rpose", "route pose", 20, 3000, 70, 2, 2); obj("ppose", "prepend pose", 20, 3030, 90)
wire("fc", 5, "rpose", 0); wire("rpose", 0, "ppose", 0); wire("ppose", 0, "js", 0)

# --- panel: screen shape (boxes come from fluid_multi) ------------------------------------------------
label("h-scr", "SCREEN", 10, 680, 60); show("scrM", 72, 678, 200)
for i, (key, text, x, w) in enumerate((("wide", "custom w", 290, 62), ("high", "h", 424, 16), ("preview", "window max h", 514, 90),
                                       ("detail", "detail", 678, 44))):
    label(f"h-scr{key}", text, x, 680, w); show(f"scr{key}", x + w + 4, 678, 52)
show("scrF", 790, 680, 18, 18); label("h-scrF", "fullscreen", 812, 680, 70)
show("scrS", 900, 680, 300, 20)

# --- panel: particle opacity, one slider per fluid and one for the vapour ----------------------------
label("h-ops", "PARTICLE OPACITY", 10, 714, 130)
for k, (name, x) in enumerate((("fluid A", 146), ("fluid B", 376), ("fluid C", 606), ("vapour", 836))):
    s = f"op-s{k}"
    label(f"h-{s}", name, x, 714, 52)
    box(s, "slider", None, [0, 0, 160, 20], 1, 1, [""], parameter_enable=0, floatoutput=1, size=1.0); new(s, x + 54, 714, 160, 20)
    if k < 3:
        obj(f"op-t{k}", "prepend set", 300 + 100 * k, 3300, 80)
        wire(s, 0, f"l{k}3", 0)                                   # the fluid's own opacity value does the rest
        wire(f"l{k}3", 0, f"op-t{k}", 0); wire(f"op-t{k}", 0, s, 0)
    else:
        wire("rt", DESTS.index("opv"), s, 0)
        feed(s, "opv")

panel = m.patch["patcher"]
panel["openinpresentation"] = 1
panel["rect"] = [40.0, 60.0, 1380.0, 764.0]

if __name__ == "__main__":
    out = pathlib.Path(__file__).resolve().parent.parent / "examples" / "fluid_builder.maxpat"
    out.write_text(json.dumps(m.patch, indent=2) + "\n")
    print("wrote", out.name, len(m.boxes), "boxes")
