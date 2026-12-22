#!/usr/bin/env python3
"""Generates examples/fluid_scene_tester.maxpat: the scene tester.

What it draws (all with one camera pose shared by the visible world and the offscreen
depth captures):
  * the density grid as a jit.gl.isosurf mesh (3D, depth-tested),
  * the screen-space fluid (smoothed depth, Fresnel, absorption) as a see-through
    overlay on top of it (alphaout 1 in fc_ssf_shade.jxs),
  * floating objects as instanced rubber ducks (duck.dae) in the visible world,
  * rigid bodies as wireframes (spheres in shape group 1, boxes in group 2), drawn
    last and without depth test so they are always visible.
Ducks and bodies are also drawn into the object depth target, so the SSF overlay
leaves them uncovered where they are in front of the fluid.

  python3 tools/gen_depth_example.py && python3 tools/gen_ssf_example.py && python3 tools/gen_scenes_example.py
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_ssf_example as s           # builds the SSF patch in g.boxes / g.lines
g = s.g
obj, msg, com, wire, box = g.obj, g.msg, g.com, g.wire, g.box
W = s.W                                # visible world: fcs_world
DUCK = "duck.dae"

# --- adapt the SSF patch -----------------------------------------------------------------
SETUP = ("backend gpu, dt 0.02, param substeps 3, bounds -2.5 2.5, reset, objects 40, shapes 3, "
         "param object_shapes 1, param object_density 0.5, param viscosity 200., param object_scale 0.18, "
         "shape_offset 0 0. 0. 0., grid 1, gridsize 48 48 48, info")
for b in g.boxes:
    bx = b["box"]
    if bx["id"] == "title":
        bx["text"] = ("fluid.compute scene tester: isosurface + screen-space fluid overlay, rubber ducks, "
                      "wireframe rigid bodies, one-click scenes")
    elif bx["id"] == "setup":
        bx["text"] = SETUP
    elif bx["id"] == "mult":      # object depth: ducks, with the depth shader on the multiple itself
        bx["text"] = "jit.gl.multiple fcs_o @targetname duck_depth @glparams position rotate scale @shader fcs_sh_o"
    elif bx["id"] == "shape":
        bx["text"] = "jit.gl.model fcs_o @name duck_depth @automatic 0 @material_mode 0 @shader fcs_sh_o"
        bx["outlettype"] = ["jit_matrix", ""]
    elif bx["id"] == "c-cam":
        bx["text"] = "All four cameras (three captures + the visible world) share one pose and the default 45 degree lens."
# --- model shaders: blend tint -> texture, and droplet -> original shape -------------------------
# Both assume the model is centred and spans about -1..1 (jit.gl.model @normalize 1).
MORPH = '''uniform float shapemix;    // 0: every vertex on a sphere (a droplet), 1: the model's own shape
vec3 morph(vec3 p){
    float len = length(p);
    return (len > 1.0e-5) ? mix(p * (0.75 / len), p, shapemix) : p;
}'''
SHAPEMIX = '<param name="shapemix" type="float" default="1.0" />'
model_shaders = {}
model_shaders["fc_model_depth.jxs"] = g.jxs(
    "fc_model_depth", "Object depth for instanced models, with the same droplet/shape blend as fc_model_look.",
    g.MV + [SHAPEMIX], ["MV", "MVP", "pos", "shapemix"], [],
    '''#version 330 core
in vec3 pos;
uniform mat4 MV;
uniform mat4 MVP;
''' + MORPH + '''
out jit_PerVertex { smooth float vdepth; } jit_out;
void main(){
    vec3 p = morph(pos);
    jit_out.vdepth = max(-(MV * vec4(p, 1.0)).z, 0.0);
    gl_Position = MVP * vec4(p, 1.0);
}''', g.DEPTH_FP % "")
model_shaders["fc_model_look.jxs"] = g.jxs(
    "fc_model_look", "Instanced models: texmix blends the flat tint into the model texture, shapemix a droplet into the model shape.",
    g.MV + ['<param name="textureMatrix0" type="mat4" state="TEXTURE0_MATRIX" />',
            '<param name="normal" type="vec3" state="NORMAL" />', '<param name="uv" type="vec2" state="TEXCOORD" />',
            SHAPEMIX, '<param name="texmix" type="float" default="0.0" />',
            '<param name="tint" type="vec3" default="1.0 0.82 0.1" />', '<param name="tex0" type="int" default="0" />'],
    ["MV", "MVP", "textureMatrix0", "pos", "normal", "uv", "shapemix"], ["texmix", "tint", "tex0"],
    '''#version 330 core
in vec3 pos;
in vec3 normal;
in vec2 uv;
uniform mat4 MV;
uniform mat4 MVP;
uniform mat4 textureMatrix0;
''' + MORPH + '''
out jit_PerVertex { smooth vec3 n; smooth vec2 texcoord0; } jit_out;
void main(){
    vec3 p = morph(pos);
    vec3 round_n = (length(pos) > 1.0e-5) ? normalize(pos) : normal;
    jit_out.n = mat3(MV) * normalize(mix(round_n, normal, shapemix) + vec3(1.0e-6));
    jit_out.texcoord0 = vec2(textureMatrix0 * vec4(uv, 0.0, 1.0));
    gl_Position = MVP * vec4(p, 1.0);
}''',
    '''#version 330 core
in jit_PerVertex { smooth vec3 n; smooth vec2 texcoord0; } jit_in;
layout (location = 0) out vec4 outColor;
uniform sampler2D tex0;    // the model texture (not a rectangle texture)
uniform float texmix;      // 0: flat tint, 1: texture
uniform vec3 tint;
void main(){
    vec3 base = mix(tint, texture(tex0, jit_in.texcoord0).rgb, texmix);
    float light = 0.3 + 0.7 * max(dot(normalize(jit_in.n), normalize(vec3(0.4, 0.7, 0.6))), 0.0);
    outColor = vec4(base * light, 1.0);
}''')

# the cone gridshape is gone; instance outlets now go through [route 0 1 2]
drop = {("fc", 1, "mult", 0), ("fc", 2, "mult", 1), ("fc", 3, "mult", 2)}
g.lines[:] = [l for l in g.lines if (l["patchline"]["source"][0], l["patchline"]["source"][1],
              l["patchline"]["destination"][0], l["patchline"]["destination"][1]) not in drop]

# --- visible world camera, follows the same camera messages ---------------------------------
obj("camW", f"jit.gl.camera {W} @position 0. 0. 9. @lookat 0. -1. 0.", [1170, 245, 300, 22], 1, 2)
wire("cam-a", 0, "camW", 0); wire("cam-b", 0, "camW", 0)

# --- instances: route by shape group, each group drawn visibly and into the depth target -----
Y = 805
com("c-inst", "Instances by shape group: 0 = floating objects (ducks), 1 = sphere bodies, 2 = box bodies. "
    "Each group is drawn twice: visibly in the world and into the object depth target.", [20, Y, 1100, 20])
Y += 25
obj("rpos", "route 0 1 2", [20, Y, 90, 22], 1, 4, [""] * 4)
obj("rrot", "route 0 1 2", [130, Y, 90, 22], 1, 4, [""] * 4)
obj("rscl", "route 0 1 2", [240, Y, 90, 22], 1, 4, [""] * 4)
wire("fc", 1, "rpos", 0); wire("fc", 2, "rrot", 0); wire("fc", 3, "rscl", 0)

MULT = "jit.gl.multiple {ctx} @targetname {t} @glparams position rotate scale"
Y += 30
# group 0: ducks
obj("duckM", MULT.format(ctx=W, t="duck_vis"), [20, Y, 430, 22], 3, 2)
obj("duckV", f"jit.gl.model {W} @name duck_vis @automatic 0 @lighting_enable 1 @color 1. 0.85 0.15 1.", [460, Y, 470, 22], 1, 2, ["jit_matrix", ""])
msg("duckR", f"read {DUCK}", [940, Y, 90, 22])
obj("coneV", f"jit.gl.gridshape {W} @name cone_vis @shape cone @dim 16 16 @automatic 0 @lighting_enable 1 @color 1. 0.85 0.15 1.", [1130, Y, 340, 22], 1, 2, ["jit_matrix", ""])
msg("depthR", f"read {DUCK}", [1035, Y, 90, 22])   # loads the depth copy of the duck
Y += 26
msg("t-duck", "targetname duck_vis", [20, Y, 130, 22])
msg("t-cone", "targetname cone_vis", [160, Y, 130, 22])
com("c-duck", f"{DUCK} must be in the Max search path (or next to this patch). jit.gl.model scales it to -1..1 "
    "(@normalize 1); size it with param object_scale. If ducks do not show, click [targetname cone_vis] to test the instancing with cones.",
    [300, Y, 1170, 34])
Y += 44
# groups 1 and 2: bodies as wireframes, always visible
WF = "@poly_mode 1 1 @lighting_enable 0 @depth_enable 0 @layer 20"
obj("bsM", MULT.format(ctx=W, t="bsphere_vis") + " " + WF, [20, Y, 560, 22], 3, 2)
obj("bsV", f"jit.gl.gridshape {W} @name bsphere_vis @shape sphere @dim 20 14 @automatic 0 {WF} @color 1. 0.45 0.1 1.", [590, Y, 620, 22], 1, 2, ["jit_matrix", ""])
Y += 28
obj("bbM", MULT.format(ctx=W, t="bbox_vis") + " " + WF, [20, Y, 560, 22], 3, 2)
obj("bbV", f"jit.gl.gridshape {W} @name bbox_vis @shape cube @dim 4 4 @automatic 0 {WF} @color 0.3 1. 0.4 1.", [590, Y, 620, 22], 1, 2, ["jit_matrix", ""])
Y += 28
# depth copies of the bodies (solid, with the depth shader)
obj("bsD", "jit.gl.multiple fcs_o @targetname bsphere_d @glparams position rotate scale @shader fcs_sh_o", [20, Y, 560, 22], 3, 2)
obj("bsDs", "jit.gl.gridshape fcs_o @name bsphere_d @shape sphere @dim 20 14 @automatic 0 @shader fcs_sh_o", [590, Y, 620, 22], 1, 2, ["jit_matrix", ""])
Y += 28
obj("bbD", "jit.gl.multiple fcs_o @targetname bbox_d @glparams position rotate scale @shader fcs_sh_o", [20, Y, 560, 22], 3, 2)
obj("bbDs", "jit.gl.gridshape fcs_o @name bbox_d @shape cube @dim 4 4 @automatic 0 @shader fcs_sh_o", [590, Y, 620, 22], 1, 2, ["jit_matrix", ""])
for r, inlet in (("rpos", 0), ("rrot", 1), ("rscl", 2)):
    for m in ("duckM", "mult"):
        wire(r, 0, m, inlet)
    for m in ("bsM", "bsD"):
        wire(r, 1, m, inlet)
    for m in ("bbM", "bbD"):
        wire(r, 2, m, inlet)
wire("t-duck", 0, "duckM", 0); wire("t-cone", 0, "duckM", 0)
wire("duckR", 0, "duckV", 0); wire("depthR", 0, "shape", 0)
Y += 32
msg("wfx", "depth_enable 1", [20, Y, 100, 22])
msg("wfx0", "depth_enable 0", [130, Y, 100, 22])
com("c-wf", "Wireframes ignore depth by default (always visible); depth_enable 1 hides the parts behind the isosurface.", [240, Y, 700, 20])
for m in ("bsM", "bbM", "bsV", "bbV"):
    wire("wfx", 0, m, 0); wire("wfx0", 0, m, 0)

# --- model look: mix the model's own texture and shape back in -----------------------------------
Y += 36
com("c-mlook", "Model look (off until [new model look] is clicked; reopen the patch to turn it off). texture: 0 flat tint, 1 the model's image (load it with [texture image]). "
    "shape: 0 droplet, 1 the model. [load model] swaps in your own file.", [20, Y, 900, 20])
Y += 25
obj("shLook", f"jit.gl.shader {W} @name fcs_sh_look @file fc_model_look.jxs", [20, Y, 400, 22], 1, 2, ["", ""])
obj("shMD", "jit.gl.shader fcs_o @name fcs_sh_md @file fc_model_depth.jxs", [430, Y, 370, 22], 1, 2, ["", ""])
obj("mtex", f"jit.gl.texture {W} @name fcs_model_tex @rectangle 0", [810, Y, 330, 22], 1, 2, ["jit_gl_texture", ""])
Y += 30
com("c-tm", "texture", [20, Y, 55, 20])
box("tm", "flonum", None, [80, Y, 50, 22], 1, 2, ["", "bang"], minimum=0.0, maximum=1.0)
obj("tmP", "prepend param texmix", [135, Y, 130, 22])
com("c-sm", "shape", [275, Y, 45, 20])
box("sm", "flonum", None, [325, Y, 50, 22], 1, 2, ["", "bang"], minimum=0.0, maximum=1.0)
obj("smP", "prepend param shapemix", [380, Y, 150, 22])
msg("sm1", "1.", [535, Y, 30, 22])
msg("imgB", "bang", [580, Y, 40, 22]); com("c-img", "texture image", [625, Y, 90, 20])
obj("imgD", "opendialog", [720, Y, 75, 22], 1, 2, ["", "bang"])
obj("imgR", "prepend read", [800, Y, 85, 22])
msg("imgA", "texture fcs_model_tex", [895, Y, 140, 22])
msg("mdlB", "bang", [1050, Y, 40, 22]); com("c-mdl", "load model", [1095, Y, 75, 20])
obj("mdlD", "opendialog", [1175, Y, 75, 22], 1, 2, ["", "bang"])
obj("mdlR", "prepend read", [1255, Y, 85, 22])
wire("tm", 0, "tmP", 0); wire("tmP", 0, "shLook", 0)
wire("sm", 0, "smP", 0); wire("smP", 0, "shLook", 0); wire("smP", 0, "shMD", 0)
wire("lb", 0, "sm1", 0); wire("sm1", 0, "sm", 0)
wire("imgB", 0, "imgD", 0); wire("imgR", 0, "mtex", 0)
wire("imgA", 0, "duckV", 0); wire("imgA", 0, "duckM", 0)
obj("imgT", "t b s", [1350, Y, 45, 22], 1, 2, ["bang", ""])
wire("imgD", 0, "imgT", 0); wire("imgT", 1, "imgR", 0); wire("imgT", 0, "imgA", 0)
wire("mdlB", 0, "mdlD", 0); wire("mdlD", 0, "mdlR", 0); wire("mdlR", 0, "duckV", 0); wire("mdlR", 0, "shape", 0)

msg("lookOn", "bang", [1350, Y - 30, 40, 22])
com("c-on", "new model look", [1395, Y - 30, 100, 20])
obj("lookT", "t b b", [1350, Y, 45, 22], 1, 2, ["bang", "bang"])
msg("lookV", "shader fcs_sh_look", [1400, Y, 130, 22])
msg("lookD", "shader fcs_sh_md", [1540, Y, 130, 22])
wire("lookOn", 0, "lookT", 0); wire("lookT", 0, "lookV", 0); wire("lookT", 1, "lookD", 0)
for m in ("duckM", "duckV"):
    wire("lookV", 0, m, 0)
for m in ("mult", "shape"):
    wire("lookD", 0, m, 0)

# --- model check: see the models on their own, and choose how many particles use one -------------
Y += 36
com("c-chk", "Check the models: [models only] hides the fluid and enlarges them. The buttons to the right set how many "
    "particles are drawn as the model; the rest are fluid.", [20, Y, 900, 20])
Y += 25
msg("only", "models only", [20, Y, 90, 22])
msg("back", "fluid back", [120, Y, 80, 22])
obj("onlyT", "t b b b", [20, Y + 30, 60, 22], 1, 3, ["bang"] * 3)
obj("backT", "t b b b", [120, Y + 30, 60, 22], 1, 3, ["bang"] * 3)
msg("big", "param object_scale 0.5", [210, Y + 30, 150, 22])
msg("small", "param object_scale 0.18", [370, Y + 30, 160, 22])
msg("off0", "0", [540, Y + 30, 24, 22])
msg("on1", "1", [570, Y + 30, 24, 22])
wire("only", 0, "onlyT", 0); wire("onlyT", 0, "off0", 0); wire("onlyT", 2, "big", 0)
wire("back", 0, "backT", 0); wire("backT", 0, "on1", 0); wire("backT", 2, "small", 0)
wire("big", 0, "fc", 0); wire("small", 0, "fc", 0)
for m in ("off0", "on1"):
    wire(m, 0, "isoT", 0); wire(m, 0, "vpT", 0)
for i, (n, size, w) in enumerate(((40, 0.18, 0), (400, 0.12, 1), (2000, 0.08, 2))):
    msg(f"cnt{i}", f"objects {n}, param object_scale {size}", [240 + 250 * i, Y, 240, 22])
    wire(f"cnt{i}", 0, "fc", 0)
Y += 34

# --- isosurface + SSF overlay --------------------------------------------------------------
Y += 36
com("c-iso", "Surface: the isosurface mesh (density grid, outlet 4) with the screen-space fluid blended over it. "
    "Toggle either; fluidalpha sets how much the SSF layer covers the mesh.", [20, Y, 1100, 20])
Y += 25
obj("iso", f"jit.gl.isosurf {W} @dim 48 48 48 @isolevel 0.5 @scale 5. 5. 5. @color 0.2 0.45 0.85 1. @lighting_enable 1",
    [20, Y, 640, 22], 1, 2, ["", ""])
wire("fc", 4, "iso", 0)
Y += 28
box("isoT", "toggle", None, [20, Y, 24, 24], 1, 1, ["int"], parameter_enable=0)
obj("isoP", "prepend enable", [50, Y, 100, 22])
com("c-isoT", "isosurface", [155, Y, 80, 20])
box("vpT", "toggle", None, [240, Y, 24, 24], 1, 1, ["int"], parameter_enable=0)
obj("vpP", "prepend enable", [270, Y, 100, 22])
com("c-vpT", "SSF layer", [375, Y, 70, 20])
box("fa", "flonum", None, [460, Y, 50, 22], 1, 2, ["", "bang"], minimum=0.0, maximum=1.0)
obj("faP", "prepend param fluidalpha", [515, Y, 160, 22])
msg("ovl1", "param alphaout 1", [690, Y, 110, 22])
msg("ovl0", "param alphaout 0", [810, Y, 110, 22])
com("c-ovl", "alphaout 0 = opaque SSF (as fluid_ssf)", [930, Y, 260, 20])
msg("one", "1", [1200, Y, 24, 22])
msg("fa0", "0.75", [1230, Y, 40, 22])
wire("isoT", 0, "isoP", 0); wire("isoP", 0, "iso", 0)
wire("vpT", 0, "vpP", 0); wire("vpP", 0, "vp", 0)
wire("fa", 0, "faP", 0); wire("faP", 0, "shade", 0)
wire("ovl1", 0, "shade", 0); wire("ovl0", 0, "shade", 0)
wire("lb", 0, "ovl1", 0); wire("lb", 0, "one", 0); wire("lb", 0, "fa0", 0)
wire("one", 0, "isoT", 0); wire("one", 0, "vpT", 0); wire("fa0", 0, "fa", 0)
wire("lb", 0, "duckR", 0); wire("lb", 0, "depthR", 0)

# --- scene panel -----------------------------------------------------------------------------
BASE = ("clearbodies, bounds -2.5 2.5, tilt 0. 0. 9.81, dt 0.02, param substeps 3, param viscosity 200., "
        "param wall_boundary 1, grid 1, backend %s")
GPU = BASE % "gpu"
scenes = [
 ("0. setup: gpu backend, 5 m tank, still", GPU + ", reset, info", []),
 ("1. still pool: should settle flat (density_ratio near 1)", GPU + ", reset", [(6000, "info")]),
 ("1b. same without the wall terms: sits lower, boils", GPU + ", param wall_boundary 0, reset", [(6000, "info")]),
 ("2. surge: tilt the tank 30 deg at 5 s, level it at 8 s", GPU + ", reset", [(5000, "tilt 30. 0."), (8000, "tilt 0. 0."), (12000, "info")]),
 ("3. heavy sphere into the pool (needs the pool settled first)", GPU + ", reset", [(8000, "body sphere 0.3 0. 1. 0. 3. 1"), (22000, "info")]),
 ("3b. light sphere (ratio 0.4): floats", GPU + ", reset", [(8000, "body sphere 0.3 0.8 1. 0. 0.4 1"), (22000, "info")]),
 ("3c. three bodies: heavy sphere, light sphere, box", GPU + ", reset",
  [(8000, "body sphere 0.3 -0.8 1. 0. 3. 1, body sphere 0.3 0. 1. 0. 0.4 1, body box 0.3 0.2 0.15 0.8 1. 0. 1. 2"), (22000, "info")]),
 ("4. splashy: viscosity 0.05, does not settle", GPU + ", param viscosity 0.05, reset", []),
 ("5. duck pond: light ducks on a calm pool, then a surge", GPU + ", param object_density 0.3, reset",
  [(6000, "tilt 20. 0."), (8000, "tilt 0. 0.")]),
]
Y0 = Y + 70
com("sc-h", "3. Scenes: click a button (or its message) to set everything up; follow-up messages fire on timers. "
    "A new click cancels pending ones. All scenes run on the GPU backend; switch to backend cpu to compare.", [20, Y0 - 30, 1100, 20])
msg("stopm", "stop", [1150, Y0 - 30, 40, 22])
obj("stops", "s fcs_stop", [1200, Y0 - 30, 70, 22], 1, 0, [])
obj("stopr", "r fcs_stop", [1280, Y0 - 30, 70, 22], 0, 1, [""])
wire("stopm", 0, "stops", 0)
y = Y0
for i, (label, first, follow) in enumerate(scenes):
    com(f"sc{i}-l", label, [20, y, 330, 28])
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
        msg(f"sc{i}-f{k}", text, [490, y + 26 * (k + 1), 640, 22])
        wire(f"sc{i}-t", k + 1, f"sc{i}-d{k}", 0)
        wire("stopr", 0, f"sc{i}-d{k}", 0)
        # delay fires on the scheduler thread; hand the message to the main thread
        obj(f"sc{i}-q{k}", "deferlow", [1140 + 90 * k, y + 26, 60, 22], 1, 1, [""])
        wire(f"sc{i}-d{k}", 0, f"sc{i}-q{k}", 0)
        wire(f"sc{i}-q{k}", 0, f"sc{i}-f{k}", 0)
        wire(f"sc{i}-f{k}", 0, "fc", 0)
    y += 30 + 26 * len(follow)
com("ro-l", "readout (status goes to the Max window as 'fluid ...')", [20, y + 5, 400, 20])
box("ro-t", "toggle", None, [20, y + 30, 24, 24], 1, 1, ["int"], parameter_enable=0)
obj("ro-m", "metro 2000", [55, y + 30, 80, 22], 2)
msg("ro-i", "info", [145, y + 30, 40, 22])
wire("ro-t", 0, "ro-m", 0); wire("ro-m", 0, "ro-i", 0); wire("ro-i", 0, "fc", 0)

pat = {"patcher": {"fileversion": 1,
    "appversion": {"major": 9, "minor": 0, "revision": 0, "architecture": "x64", "modernui": 1},
    "classnamespace": "box", "rect": [40.0, 40.0, 1500.0, 900.0], "boxes": g.boxes, "lines": g.lines}}

if __name__ == "__main__":
    from patch_fixes import explicit_multiple, quiet_status
    explicit_multiple(pat["patcher"])
    quiet_status(pat["patcher"])
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    for name, text in model_shaders.items():
        open(os.path.join(root, "examples", "shaders", name), "w", newline="\n").write(text)
    with open(os.path.join(root, "examples", "fluid_scene_tester.maxpat"), "w") as f:
        json.dump(pat, f, indent=1); f.write("\n")
    print("wrote fluid_scene_tester.maxpat", len(g.boxes), "boxes")
