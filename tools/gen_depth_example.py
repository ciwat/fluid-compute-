#!/usr/bin/env python3
"""Generates examples/shaders/*.jxs and examples/fluid_depth.maxpat (phase 1+2 of the
GPU fluid brief: offscreen depth capture + depth-source selector).

Run from the repo root:  python3 tools/gen_depth_example.py
The sampler-target choice for captured textures (rectangle vs 2D) is the one thing
that could not be verified without Max; flip RECT below and re-run if the debug
view comes out black.
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

RECT = True   # captured textures sampled as sampler2DRect (pixel coords)

def jxs(name, desc, params, binds_vp, binds_fp, vp, fp):
    ps = "\n".join("\t" + p for p in params)
    b = "\n".join(["\t\t<bind param=\"%s\" program=\"vp\" />" % x for x in binds_vp] +
                  ["\t\t<bind param=\"%s\" program=\"fp\" />" % x for x in binds_fp])
    return f'''<jittershader name="{name}">
\t<description>{desc}</description>
{ps}
\t<language name="glsl" version="1.5">
{b}
\t\t<program name="vp" type="vertex">
<![CDATA[
{vp.strip()}
]]>
\t\t</program>
\t\t<program name="fp" type="fragment">
<![CDATA[
{fp.strip()}
]]>
\t\t</program>
\t</language>
</jittershader>
'''

SAMP = "sampler2DRect" if RECT else "sampler2D"
MV = ['<param name="MV" type="mat4" state="MODELVIEW_MATRIX" />',
      '<param name="MVP" type="mat4" state="MODELVIEW_PROJECTION_MATRIX" />',
      '<param name="pos" type="vec3" state="POSITION" />']

DEPTH_FP = '''#version 330 core
in jit_PerVertex { smooth float vdepth; } jit_in;
layout (location = 0) out vec4 outColor;
void main(){
%s
    outColor = vec4(jit_in.vdepth, jit_in.vdepth, jit_in.vdepth, 1.0);
}'''

files = {}
POINT_PARAMS = ['<param name="pointsize" type="float" default="0.1" />',
                '<param name="viewheight" type="float" default="360.0" />']
POINT_VP = '''#version 330 core
in vec3 pos;
uniform mat4 MV;
uniform mat4 MVP;
uniform float pointsize;   // world-space particle diameter (metres)
uniform float viewheight;  // pixels of the capture target, vertical
out jit_PerVertex { smooth float vdepth; } jit_out;
void main(){
    vec4 v = MV * vec4(pos, 1.0);
    float d = max(-v.z, 0.01);
    jit_out.vdepth = d;
    gl_Position = MVP * vec4(pos, 1.0);
    // jit.gl.camera default lens_angle is 45 deg: pixels = size / (2 d tan(22.5deg)) * height
    gl_PointSize = max(pointsize / (0.8284 * d) * viewheight, 1.0);
}'''
files["fc_depth_points.jxs"] = jxs(
    "fc_depth_points",
    "Particle depth: writes the view-space distance (metres) of the sphere's front surface into red, and the matching gl_FragDepth. Needs @point_mode user_shader on the mesh.",
    MV + POINT_PARAMS + ['<param name="PM" type="mat4" state="PROJECTION_MATRIX" />',
                         '<param name="fragdepth" type="int" default="1" />'],
    ["MV", "MVP", "pos", "pointsize", "viewheight"], ["pointsize", "PM", "fragdepth"],
    POINT_VP,
    '''#version 330 core
in jit_PerVertex { smooth float vdepth; } jit_in;
layout (location = 0) out vec4 outColor;
uniform float pointsize;
uniform mat4 PM;
uniform int fragdepth;    // 1: write the sphere-surface depth to the depth buffer too
void main(){
    vec2 c = gl_PointCoord * 2.0 - 1.0;
    float r2 = dot(c, c);
    if (r2 > 1.0) discard;
    float d = max(jit_in.vdepth - sqrt(1.0 - r2) * 0.5 * pointsize, 0.001);
    outColor = vec4(d, d, d, 1.0);
    float ndc = (PM[2][2] * -d + PM[3][2]) / d;
    gl_FragDepth = (fragdepth == 1) ? (ndc * 0.5 + 0.5) : gl_FragCoord.z;
}''')

files["fc_thick_points.jxs"] = jxs(
    "fc_thick_points",
    "Particle thickness: each point adds the chord length of its sphere (metres) along the view ray. Render additively (blend_mode 1 1, no depth test). Needs @point_mode user_shader.",
    MV + POINT_PARAMS,
    ["MV", "MVP", "pos", "pointsize", "viewheight"], ["pointsize"],
    POINT_VP,
    '''#version 330 core
in jit_PerVertex { smooth float vdepth; } jit_in;
layout (location = 0) out vec4 outColor;
uniform float pointsize;
void main(){
    vec2 c = gl_PointCoord * 2.0 - 1.0;
    float r2 = dot(c, c);
    if (r2 > 1.0) discard;
    float t = pointsize * sqrt(1.0 - r2);
    outColor = vec4(t, t, t, 1.0);
}''')

files["fc_depth_mesh.jxs"] = jxs(
    "fc_depth_mesh",
    "Object depth: writes view-space distance (metres) into red for any mesh (duck instances).",
    MV, ["MV", "MVP", "pos"], [],
    '''#version 330 core
in vec3 pos;
uniform mat4 MV;
uniform mat4 MVP;
out jit_PerVertex { smooth float vdepth; } jit_out;
void main(){
    vec4 v = MV * vec4(pos, 1.0);
    jit_out.vdepth = max(-v.z, 0.0);
    gl_Position = MVP * vec4(pos, 1.0);
}''', DEPTH_FP % "")

QUAD = ['<param name="MVP" type="mat4" state="MODELVIEW_PROJECTION_MATRIX" />',
        '<param name="textureMatrix0" type="mat4" state="TEXTURE0_MATRIX" />',
        '<param name="pos" type="vec3" state="POSITION" />',
        '<param name="uv" type="vec2" state="TEXCOORD" />']
QUAD_VP = '''#version 330 core
in vec3 pos;
in vec2 uv;
uniform mat4 MVP;
uniform mat4 textureMatrix0;
out jit_PerVertex { smooth vec2 texcoord0; } jit_out;
void main(){
    gl_Position = MVP * vec4(pos, 1.0);
    jit_out.texcoord0 = vec2(textureMatrix0 * vec4(uv, 0.0, 1.0));
}'''
files["fc_depth_combine.jxs"] = jxs(
    "fc_depth_combine",
    "Depth-source selector. mode 0 = particles, 1 = objects, 2 = combined (nearest). Output: r = chosen depth (metres), g = particle depth, b = object depth, a = 1 where anything was hit.",
    QUAD + ['<param name="tex0" type="int" default="0" />',
            '<param name="tex1" type="int" default="1" />',
            '<param name="mode" type="int" default="2" />',
            '<param name="dfar" type="float" default="50.0" />'],
    ["MVP", "textureMatrix0", "pos", "uv"], ["tex0", "tex1", "mode", "dfar"],
    QUAD_VP,
    f'''#version 330 core
in jit_PerVertex {{ smooth vec2 texcoord0; }} jit_in;
layout (location = 0) out vec4 outColor;
uniform {SAMP} tex0;   // particle depth
uniform {SAMP} tex1;   // object depth
uniform int mode;
uniform float dfar;     // anything at or beyond this distance counts as empty
void main(){{
    float dp = texture(tex0, jit_in.texcoord0).r;
    float dob = texture(tex1, jit_in.texcoord0).r;
    if (dp >= dfar) dp = dfar;
    if (dob >= dfar) dob = dfar;
    float d = (mode == 0) ? dp : ((mode == 1) ? dob : min(dp, dob));
    outColor = vec4(d, dp, dob, (d < dfar) ? 1.0 : 0.0);
}}''')
files["fc_depth_view.jxs"] = jxs(
    "fc_depth_view",
    "Debug view of the combined depth: near = bright. Tint shows which source supplied the depth (cyan particles, orange objects).",
    QUAD + ['<param name="tex0" type="int" default="0" />',
            '<param name="dnear" type="float" default="2.0" />',
            '<param name="dfar" type="float" default="14.0" />'],
    ["MVP", "textureMatrix0", "pos", "uv"], ["tex0", "dnear", "dfar"],
    QUAD_VP,
    f'''#version 330 core
in jit_PerVertex {{ smooth vec2 texcoord0; }} jit_in;
layout (location = 0) out vec4 outColor;
uniform {SAMP} tex0;
uniform float dnear;
uniform float dfar;
void main(){{
    vec4 s = texture(tex0, jit_in.texcoord0);
    if (s.a < 0.5) {{ outColor = vec4(0.03, 0.04, 0.06, 1.0); return; }}
    float g = 1.0 - clamp((s.r - dnear) / max(dfar - dnear, 0.001), 0.0, 1.0);
    bool obj = s.r == s.b;
    vec3 tint = obj ? vec3(1.0, 0.65, 0.3) : vec3(0.45, 0.85, 1.0);
    outColor = vec4(tint * (0.15 + 0.85 * g), 1.0);
}}''')

# ---- patcher -------------------------------------------------------------
boxes, lines = [], []
def box(id, cls, text, rect, ni, no, ot=None, **kw):
    b = {"id": id, "maxclass": cls, "numinlets": ni, "numoutlets": no,
         "patching_rect": rect, "outlettype": ot or [""] * no}
    if text is not None: b["text"] = text
    b.update(kw); boxes.append({"box": b})
def obj(id, text, rect, ni=1, no=1, ot=None): box(id, "newobj", text, rect, ni, no, ot)
def msg(id, text, rect): box(id, "message", text, rect, 2, 1)
def com(id, text, rect): box(id, "comment", text, rect, 1, 0, None)
def wire(a, ao, b, bi=0): lines.append({"patchline": {"source": [a, ao], "destination": [b, bi]}})

W = "fcd_world"
com("title", "fluid.compute phase 1+2: offscreen depth capture of particles and instanced objects, with a depth-source selector", [20, 15, 900, 20])
box("tog", "toggle", None, [20, 50, 24, 24], 1, 1, ["int"], parameter_enable=0)
com("c-run", "1. click to run", [50, 52, 120, 20])
obj("qm", "qmetro 16", [20, 85, 80, 22], 2)
obj("lb", "loadbang", [320, 50, 60, 22])
msg("setup", "backend gpu, dt 0.02, param substeps 3, bounds -2.5 2.5, reset, objects 400, shapes 1, param viscosity 200., param object_scale 0.06, shape_offset 0 0. 0. 0., info", [320, 80, 760, 22])
obj("fc", "fluid.compute 20000 fluid_positions", [20, 160, 520, 22], 1, 6, [""] * 6)
obj("mat", "jit.matrix 3 float32 20000 1 @name fluid_positions @thru 0", [560, 160, 330, 22], 1, 2, ["jit_matrix", ""])
obj("prt", "print fluid", [560, 240, 80, 22])
obj("world", f"jit.world {W} @enable 1 @floating 1 @size 960 540 @erase_color 0.04 0.05 0.07 1.", [560, 300, 560, 22], 1, 3, ["jit_gl_texture", "bang", ""])

com("c-nodes", "Two offscreen float targets, 640x360 (1 render each): A = particle depth, B = object depth. Far value (100 m) is the clear colour.", [20, 215, 900, 20])
obj("nodeP", f"jit.gl.node {W} @name fcd_p @capture 1 @type float32 @adapt 0 @dim 640 360 @erase_color 100. 100. 100. 1. @depth_enable 1", [20, 245, 640, 22], 1, 3, ["jit_gl_texture", "", ""])
obj("nodeO", f"jit.gl.node {W} @name fcd_o @capture 1 @type float32 @adapt 0 @dim 640 360 @erase_color 100. 100. 100. 1. @depth_enable 1", [20, 400, 640, 22], 1, 3, ["jit_gl_texture", "", ""])
obj("shP", "jit.gl.shader fcd_p @name fcd_sh_p @file fc_depth_points.jxs", [20, 275, 420, 22], 1, 2, ["", ""])
obj("shO", "jit.gl.shader fcd_o @name fcd_sh_o @file fc_depth_mesh.jxs", [20, 430, 420, 22], 1, 2, ["", ""])
obj("mesh", "jit.gl.mesh fcd_p @draw_mode points @point_mode user_shader @shader fcd_sh_p @depth_enable 1 @blend_enable 0", [20, 305, 520, 22], 2, 2, ["jit_matrix", ""])
obj("camP", "jit.gl.camera fcd_p @position 0. 0. 9. @lookat 0. -1. 0.", [560, 245, 330, 22], 1, 2)
obj("camO", "jit.gl.camera fcd_o @position 0. 0. 9. @lookat 0. -1. 0.", [560, 400, 330, 22], 1, 2)
obj("mult", "jit.gl.multiple fcd_o 3 @targetname duck @glparams position rotate scale", [20, 460, 470, 22], 3, 2)
obj("shape", "jit.gl.gridshape fcd_o @name duck @shape cone @dim 16 16 @automatic 0 @shader fcd_sh_o", [20, 490, 470, 22], 1, 2, ["jit_matrix", ""])
com("c-cam", "Both cameras must have the same pose and fov. Send camera changes to both with the message boxes below.", [560, 270, 520, 34])
msg("cam-a", "position 0. 0. 9., lookat 0. -1. 0.", [560, 355, 220, 22])
msg("cam-b", "position 6. 3. 7., lookat 0. -1. 0.", [790, 355, 220, 22])

com("c-comb", "Combine + select: inputs 0 = particle depth, 1 = object depth. Output r = chosen depth, g/b = per-source, a = hit. Then a debug view.", [20, 540, 900, 20])
obj("comb", f"jit.gl.slab {W} @file fc_depth_combine.jxs @inputs 2 @type float32 @adapt 0 @dim 640 360", [20, 570, 640, 22], 2, 2, ["jit_gl_texture", ""])
obj("view", f"jit.gl.slab {W} @file fc_depth_view.jxs @inputs 1 @type float32 @adapt 0 @dim 640 360", [20, 600, 640, 22], 1, 2, ["jit_gl_texture", ""])
obj("vp", f"jit.gl.videoplane {W} @scale 1.78 1. 1. @position 0. 0. 0.", [20, 630, 420, 22], 2, 2)
com("c-sel", "Depth source:", [700, 570, 100, 20])
box("sel", "umenu", None, [700, 595, 120, 22], 1, 3, ["int", "", ""], items=["particles", ",", "objects", ",", "combined"], parameter_enable=0)
obj("selm", "prepend param mode", [700, 625, 120, 22])
msg("two","2",[330, 595, 30, 22])
msg("nf", "param dnear 2., param dfar 14.", [830, 595, 140, 22])
msg("ds", "param pointsize 0.1", [830, 625, 130, 22])
com("c-note", "Switch the selector while running: particles only, objects only, nearest of both. Cyan = particle won, orange = object won. If the view is black see README (rectangle vs 2D sampler).", [20, 670, 900, 34])

for a, ao, b, bi in [("tog",0,"qm",0),("qm",0,"fc",0),("lb",0,"setup",0),("lb",0,"two",0),("two",0,"sel",0),("setup",0,"fc",0),
    ("fc",0,"mesh",0),("fc",5,"prt",0),
    ("fc",1,"mult",0),("fc",2,"mult",1),("fc",3,"mult",2),
    ("nodeP",0,"comb",0),("nodeO",0,"comb",1),("comb",0,"view",0),("view",0,"vp",0),
    ("sel",0,"selm",0),("selm",0,"comb",0),("nf",0,"view",0),("ds",0,"shP",0),
    ("cam-a",0,"camP",0),("cam-a",0,"camO",0),("cam-b",0,"camP",0),("cam-b",0,"camO",0)]:
    wire(a, ao, b, bi)

pat = {"patcher": {"fileversion": 1,
    "appversion": {"major": 9, "minor": 0, "revision": 0, "architecture": "x64", "modernui": 1},
    "classnamespace": "box", "rect": [80.0, 80.0, 1140.0, 760.0], "boxes": boxes, "lines": lines}}

if __name__ == "__main__":
    from patch_fixes import explicit_multiple, quiet_status
    explicit_multiple(pat["patcher"])
    quiet_status(pat["patcher"])
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    os.makedirs(os.path.join(root, "examples", "shaders"), exist_ok=True)
    for n, t in files.items():
        open(os.path.join(root, "examples", "shaders", n), "w", newline="\n").write(t)
    with open(os.path.join(root, "examples", "fluid_depth.maxpat"), "w") as f:
        json.dump(pat, f, indent=1); f.write("\n")
    print("wrote", len(files), "shaders and fluid_depth.maxpat")
