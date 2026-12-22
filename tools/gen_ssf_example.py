#!/usr/bin/env python3
"""Generates the phase 3+4 example: examples/fluid_ssf.maxpat plus
examples/shaders/fc_ssf_blur_h.jxs, fc_ssf_blur_v.jxs, fc_ssf_shade.jxs
(the point/thickness/depth shaders come from gen_depth_example.py).

  python3 tools/gen_depth_example.py && python3 tools/gen_ssf_example.py

Screen-space fluid: particle depth (sphere surface) -> bilateral blur H,V ->
combine with object depth (nearest wins) -> normals, Fresnel and absorption in one
shade pass.  Thickness: additive point chords -> Gaussian blur H,V -> shade.
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_depth_example as g

g.boxes.clear(); g.lines.clear()      # reuse its helpers with a fresh patch
RECT, SAMP = g.RECT, g.SAMP

if RECT:   # sampler2DRect: coordinates are pixels
    HELP = '''#define SZ(s) vec2(textureSize(s))
#define TC(n, s) ((n) * SZ(s))
#define UVN(t, s) ((t) / SZ(s))
#define TEXEL(s) vec2(1.0)'''
else:      # sampler2D: coordinates are 0..1
    HELP = '''#define SZ(s) vec2(textureSize(s, 0))
#define TC(n, s) (n)
#define UVN(t, s) (t)
#define TEXEL(s) (vec2(1.0) / SZ(s))'''

FPIN = '''in jit_PerVertex { smooth vec2 texcoord0; } jit_in;
layout (location = 0) out vec4 outColor;'''

def blur(name, direction, desc):
    return g.jxs(name, desc,
        g.QUAD + ['<param name="tex0" type="int" default="0" />',
                  f'<param name="dir" type="vec2" default="{direction}" />',
                  '<param name="dstep" type="float" default="2.0" />',
                  '<param name="dsigma" type="float" default="0.15" />',
                  '<param name="emptyd" type="float" default="50.0" />'],
        ["MVP", "textureMatrix0", "pos", "uv"], ["tex0", "dir", "dstep", "dsigma", "emptyd"],
        g.QUAD_VP,
        f'''#version 330 core
{HELP}
{FPIN}
uniform {SAMP} tex0;
uniform vec2 dir;       // (1,0) horizontal, (0,1) vertical
uniform float dstep;    // tap spacing in pixels
uniform float dsigma;   // depth difference (metres) at which a tap's weight falls to 1/e; large = plain Gaussian
uniform float emptyd;   // values at or above this are empty and never blended
void main(){{
    vec2 t = jit_in.texcoord0;
    vec4 c = texture(tex0, t);
    if (c.r >= emptyd) {{ outColor = c; return; }}
    const float w[5] = float[5](0.0625, 0.25, 0.375, 0.25, 0.0625);
    vec2 o = dir * dstep * TEXEL(tex0);
    float sum = c.r * w[2];
    float ws = w[2];
    for (int i = -2; i <= 2; i++) {{
        if (i == 0) continue;
        float dn = texture(tex0, t + o * float(i)).r;
        if (dn >= emptyd) continue;
        float dd = (dn - c.r) / dsigma;
        float wt = w[i + 2] * exp(-dd * dd);
        sum += dn * wt;
        ws += wt;
    }}
    outColor = vec4(sum / ws, c.g, c.b, c.a);
}}''')

files = {}
files["fc_ssf_blur_h.jxs"] = blur("fc_ssf_blur_h", "1.0 0.0",
    "Horizontal 5-tap bilateral blur of the red channel (depth). Empty pixels stay empty.")
files["fc_ssf_blur_v.jxs"] = blur("fc_ssf_blur_v", "0.0 1.0",
    "Vertical 5-tap bilateral blur of the red channel (depth). Empty pixels stay empty.")

V3 = lambda n, v: f'<param name="{n}" type="vec3" default="{v}" />'
F1 = lambda n, v: f'<param name="{n}" type="float" default="{v}" />'
shade_params = ['<param name="tex0" type="int" default="0" />', '<param name="tex1" type="int" default="1" />',
    '<param name="view" type="int" default="0" />', '<param name="flipy" type="int" default="0" />',
    F1("aspect", "1.7778"), F1("tanhalf", "0.41421"), F1("emptyd", "50.0"), F1("jump", "0.6"),
    F1("absorb", "1.2"), F1("thickmax", "2.0"), F1("shininess", "60.0"), F1("specint", "0.9"),
    F1("vnear", "2.0"), F1("vfar", "14.0"),
    V3("absorbcol", "0.55 0.15 0.06"), V3("watercol", "0.04 0.22 0.36"), V3("bg", "0.04 0.05 0.07"),
    V3("skyzen", "0.35 0.55 0.85"), V3("skyhor", "0.75 0.85 0.95"), V3("objcol", "1.0 0.82 0.1"),
    V3("lightdir", "0.4 0.7 0.6"),
    V3("camright", "1.0 0.0 0.0"), V3("camup", "0.0 1.0 0.0"), V3("camback", "0.0 0.0 1.0"),
    '<param name="alphaout" type="int" default="0" />', F1("fluidalpha", "0.75")]
shade_names = [p.split('"')[1] for p in shade_params]
files["fc_ssf_shade.jxs"] = g.jxs("fc_ssf_shade",
    "Screen-space fluid shading. tex0 = combined depth (r chosen, g smoothed particle depth, b object depth, a hit), tex1 = blurred thickness. view: 0 shaded, 1 depth, 2 normals, 3 thickness.",
    g.QUAD + shade_params, ["MVP", "textureMatrix0", "pos", "uv"], shade_names, g.QUAD_VP,
    f'''#version 330 core
{HELP}
{FPIN}
uniform {SAMP} tex0;
uniform {SAMP} tex1;
uniform int view;
uniform int flipy;
uniform float aspect;    // width / height of the camera view
uniform float tanhalf;   // tan(vertical fov / 2); 0.41421 for the default 45 degree camera
uniform float emptyd;
uniform float jump;      // depth step (metres) treated as a silhouette when estimating normals
uniform float absorb;
uniform float thickmax;
uniform float shininess;
uniform float specint;
uniform float vnear;
uniform float vfar;
uniform vec3 absorbcol;
uniform vec3 watercol;
uniform vec3 bg;
uniform vec3 skyzen;
uniform vec3 skyhor;
uniform vec3 objcol;
uniform vec3 lightdir;     // world space
uniform vec3 camright;     // camera axes in world space (identity: camera looking down -z)
uniform vec3 camup;
uniform vec3 camback;
uniform int alphaout;     // 1: overlay mode, empty and object pixels transparent, fluid partly see-through
uniform float fluidalpha; // fluid opacity in overlay mode (Fresnel and thickness raise it)

bool useObj;
float D(vec2 t) {{ vec4 s = texture(tex0, t); return useObj ? s.b : s.g; }}

// view-space position (camera looks down -z) of normalised screen position n at distance d
vec3 vpos(vec2 n, float d) {{
    vec2 ndc = n * 2.0 - 1.0;
    if (flipy == 1) ndc.y = -ndc.y;
    return vec3(ndc.x * tanhalf * aspect, ndc.y * tanhalf, -1.0) * d;
}}

vec3 normalAt(vec2 t, float dc) {{
    vec2 px = TEXEL(tex0);
    vec2 sx = vec2(px.x, 0.0);
    vec2 sy = vec2(0.0, px.y);
    float dl = D(t - sx), dr = D(t + sx), du = D(t + sy), dd = D(t - sy);
    bool lok = dl < emptyd && abs(dl - dc) < jump;
    bool rok = dr < emptyd && abs(dr - dc) < jump;
    bool uok = du < emptyd && abs(du - dc) < jump;
    bool dok = dd < emptyd && abs(dd - dc) < jump;
    if (!(lok || rok) || !(uok || dok)) return vec3(0.0, 0.0, 1.0);
    vec3 pc = vpos(UVN(t, tex0), dc);
    // one-sided difference toward the smaller depth change keeps silhouettes clean
    vec3 vx = (rok && (!lok || abs(dr - dc) < abs(dl - dc))) ? vpos(UVN(t + sx, tex0), dr) - pc
                                                              : pc - vpos(UVN(t - sx, tex0), dl);
    vec3 vy = (uok && (!dok || abs(du - dc) < abs(dd - dc))) ? vpos(UVN(t + sy, tex0), du) - pc
                                                              : pc - vpos(UVN(t - sy, tex0), dd);
    vec3 n = normalize(cross(vx, vy));
    return (n.z < 0.0) ? -n : n;
}}

void main(){{
    vec2 t = jit_in.texcoord0;
    vec4 s = texture(tex0, t);
    if (s.a < 0.5) {{ outColor = (alphaout == 1) ? vec4(0.0) : vec4(bg, 1.0); return; }}
    useObj = (s.r == s.b);
    float dc = s.r;
    vec2 un = UVN(t, tex0);
    vec3 n = normalAt(t, dc);
    float th = texture(tex1, TC(un, tex1)).r;
    if (view == 1) {{
        float gr = 1.0 - clamp((dc - vnear) / max(vfar - vnear, 0.001), 0.0, 1.0);
        vec3 tint = useObj ? vec3(1.0, 0.65, 0.3) : vec3(0.45, 0.85, 1.0);
        outColor = vec4(tint * (0.15 + 0.85 * gr), 1.0); return;
    }}
    if (view == 2) {{ outColor = vec4(n * 0.5 + 0.5, 1.0); return; }}
    if (view == 3) {{ outColor = vec4(vec3(clamp(th / thickmax, 0.0, 1.0)), 1.0); return; }}
    vec3 P = vpos(un, dc);
    vec3 V = normalize(-P);
    vec3 L = normalize(vec3(dot(lightdir, camright), dot(lightdir, camup), dot(lightdir, camback)));  // into view space
    vec3 H = normalize(L + V);
    float spec = pow(max(dot(n, H), 0.0), shininess) * specint;
    if (useObj && alphaout == 1 && view == 0) {{ outColor = vec4(0.0); return; }}  // the real object shows through
    if (useObj) {{
        outColor = vec4(objcol * (0.2 + 0.8 * max(dot(n, L), 0.0)) + vec3(spec * 0.4), 1.0);
        return;
    }}
    float nv = clamp(dot(n, V), 0.0, 1.0);
    float fres = 0.02 + 0.98 * pow(1.0 - nv, 5.0);
    vec3 R = reflect(-V, n);
    float upness = R.x * camright.y + R.y * camup.y + R.z * camback.y;  // world-space height of the reflection
    vec3 sky = mix(skyhor, skyzen, clamp(upness * 0.5 + 0.5, 0.0, 1.0));
    vec3 trans = exp(-absorb * th * absorbcol);
    vec3 body = bg * trans + watercol * (vec3(1.0) - trans);
    vec3 col = mix(body, sky, fres) + vec3(spec);
    float dense = 1.0 - (trans.r + trans.g + trans.b) / 3.0;
    float a = (alphaout == 1) ? clamp(fluidalpha * max(fres, dense) + spec, 0.0, 1.0) : 1.0;
    outColor = vec4(col, a);
}}''')

# ---- patcher ---------------------------------------------------------------
obj, msg, com, wire, box = g.obj, g.msg, g.com, g.wire, g.box
W = "fcs_world"
M = "fluid_positions_ssf"
com("title", "fluid.compute phases 3+4: screen-space fluid (smoothed depth, normals, Fresnel, absorption) with thickness, objects composited by depth", [20, 10, 1000, 20])
box("tog", "toggle", None, [20, 40, 24, 24], 1, 1, ["int"], parameter_enable=0)
com("c-run", "1. click to run", [50, 42, 120, 20])
obj("qm", "qmetro 16", [20, 70, 80, 22], 2)
obj("lb", "loadbang", [330, 40, 60, 22])
msg("setup", "backend gpu, dt 0.02, param substeps 3, bounds -2.5 2.5, reset, objects 300, shapes 1, param viscosity 200., param object_scale 0.06, shape_offset 0 0. 0. 0., info", [330, 70, 760, 22])
obj("fc", f"fluid.compute 20000 {M}", [20, 105, 420, 22], 1, 6, [""] * 6)
obj("mat", f"jit.matrix 3 float32 20000 1 @name {M} @thru 0", [460, 105, 330, 22], 1, 2, ["jit_matrix", ""])
obj("prt", "print fluid", [800, 105, 80, 22])
obj("world", f"jit.world {W} @enable 1 @floating 1 @size 960 540 @erase_color 0.04 0.05 0.07 1.", [900, 105, 560, 22], 1, 3, ["jit_gl_texture", "bang", ""])

# three offscreen targets
NODE = "jit.gl.node " + W + " @name {n} @capture 1 @type float32 @adapt 0 @dim {w} {h} @erase_color {e} @depth_enable {d}"
com("c-n", "Offscreen float targets: P = particle depth, O = object depth, T = thickness (half size).", [20, 145, 700, 20])
obj("nodeP", NODE.format(n="fcs_p", w=640, h=360, e="100. 100. 100. 1.", d=1), [20, 170, 560, 22], 1, 3, ["jit_gl_texture", "", ""])
obj("nodeO", NODE.format(n="fcs_o", w=640, h=360, e="100. 100. 100. 1.", d=1), [20, 330, 560, 22], 1, 3, ["jit_gl_texture", "", ""])
obj("nodeT", NODE.format(n="fcs_t", w=320, h=180, e="0. 0. 0. 0.", d=0), [20, 460, 560, 22], 1, 3, ["jit_gl_texture", "", ""])
obj("shP", "jit.gl.shader fcs_p @name fcs_sh_p @file fc_depth_points.jxs", [20, 198, 380, 22], 1, 2)
obj("meshP", "jit.gl.mesh fcs_p @draw_mode points @point_mode user_shader @shader fcs_sh_p @depth_enable 1 @blend_enable 0", [20, 226, 560, 22], 2, 2, ["jit_matrix", ""])
obj("shO", "jit.gl.shader fcs_o @name fcs_sh_o @file fc_depth_mesh.jxs", [20, 358, 380, 22], 1, 2)
obj("mult", "jit.gl.multiple fcs_o 3 @targetname duck @glparams position rotate scale", [20, 386, 470, 22], 3, 2)
obj("shape", "jit.gl.gridshape fcs_o @name duck @shape cone @dim 16 16 @automatic 0 @shader fcs_sh_o", [20, 414, 560, 22], 1, 2, ["jit_matrix", ""])
obj("shT", "jit.gl.shader fcs_t @name fcs_sh_t @file fc_thick_points.jxs", [20, 488, 380, 22], 1, 2)
obj("meshT", "jit.gl.mesh fcs_t @draw_mode points @point_mode user_shader @shader fcs_sh_t @depth_enable 0 @blend_enable 1 @blend_mode 1 1", [20, 516, 600, 22], 2, 2, ["jit_matrix", ""])
for k, y in (("P", 170), ("O", 330), ("T", 460)):
    obj("cam" + k, f"jit.gl.camera fcs_{k.lower()} @position 0. 0. 9. @lookat 0. -1. 0.", [600, y, 330, 22], 1, 2)
com("c-cam", "All three cameras share one pose and the default 45 degree lens (the shaders assume it).", [940, 170, 420, 34])
msg("cam-a", "position 0. 0. 9., lookat 0. -1. 0.", [940, 215, 220, 22])
msg("cam-b", "position 6. 3. 7., lookat 0. -1. 0.", [1170, 215, 220, 22])

# smoothing and compositing
com("c-s", "Particle depth: bilateral blur H then V. Thickness: plain Gaussian (dsigma 1000) H then V. Then combine with object depth and shade.", [20, 560, 900, 20])
SL = "jit.gl.slab " + W + " @file {f} @inputs {i} @type float32 @adapt 0 @dim {w} {h}"
obj("bhP", SL.format(f="fc_ssf_blur_h.jxs", i=1, w=640, h=360), [20, 590, 560, 22], 1, 2, ["jit_gl_texture", ""])
obj("bvP", SL.format(f="fc_ssf_blur_v.jxs", i=1, w=640, h=360), [20, 620, 560, 22], 1, 2, ["jit_gl_texture", ""])
obj("bhT", SL.format(f="fc_ssf_blur_h.jxs", i=1, w=320, h=180), [620, 590, 560, 22], 1, 2, ["jit_gl_texture", ""])
obj("bvT", SL.format(f="fc_ssf_blur_v.jxs", i=1, w=320, h=180), [620, 620, 560, 22], 1, 2, ["jit_gl_texture", ""])
obj("comb", SL.format(f="fc_depth_combine.jxs", i=2, w=640, h=360), [20, 655, 560, 22], 2, 2, ["jit_gl_texture", ""])
obj("shade", SL.format(f="fc_ssf_shade.jxs", i=2, w=640, h=360), [20, 690, 560, 22], 2, 2, ["jit_gl_texture", ""])
obj("vp", f"jit.gl.videoplane {W} @transform_reset 2 @depth_enable 0 @blend_enable 1 @layer 10", [20, 725, 420, 22], 2, 2)

# controls
com("c-ctl", "2. Controls (all optional)", [620, 655, 300, 20])
box("viewm", "umenu", None, [620, 680, 120, 22], 1, 3, ["int", "", ""], items=["shaded", ",", "depth", ",", "normals", ",", "thickness"], parameter_enable=0)
obj("viewp", "prepend param view", [620, 710, 120, 22])
box("srcm", "umenu", None, [760, 680, 120, 22], 1, 3, ["int", "", ""], items=["particles", ",", "objects", ",", "combined"], parameter_enable=0)
obj("srcp", "prepend param mode", [760, 710, 120, 22])
msg("two", "2", [900, 680, 30, 22])
msg("sig", "param dsigma 1000., param dstep 3.", [940, 680, 220, 22])
msg("psz", "param pointsize 0.1", [620, 745, 140, 22])
msg("tsz", "param pointsize 0.14", [770, 745, 140, 22])
msg("abs", "param absorb 1.2, param thickmax 2.", [920, 745, 200, 22])
msg("flip", "param flipy 1", [1130, 745, 100, 22])
msg("flip0", "param flipy 0", [1240, 745, 100, 22])
msg("bl1", "param dstep 1.", [620, 780, 100, 22])
msg("bl3", "param dstep 3.", [730, 780, 100, 22])
msg("ds2", "param dsigma 0.3", [840, 780, 120, 22])
com("c-note", "Doc: README 'Screen-space fluid'. Not run in Max; see the checklist there if the surface is black, flat or inverted.", [20, 760, 580, 34])

W_ = [("tog",0,"qm",0),("qm",0,"fc",0),("lb",0,"setup",0),("lb",0,"two",0),("setup",0,"fc",0),
  ("fc",0,"meshP",0),("fc",0,"meshT",0),("fc",5,"prt",0),("fc",1,"mult",0),("fc",2,"mult",1),("fc",3,"mult",2),
  ("nodeP",0,"bhP",0),("bhP",0,"bvP",0),("bvP",0,"comb",0),("nodeO",0,"comb",1),
  ("nodeT",0,"bhT",0),("bhT",0,"bvT",0),("bvT",0,"shade",1),("comb",0,"shade",0),("shade",0,"vp",0),
  ("viewm",0,"viewp",0),("viewp",0,"shade",0),("srcm",0,"srcp",0),("srcp",0,"comb",0),("two",0,"srcm",0),
  ("lb",0,"sig",0),("sig",0,"bhT",0),("sig",0,"bvT",0),
  ("psz",0,"shP",0),("tsz",0,"shT",0),("abs",0,"shade",0),("flip",0,"shade",0),("flip0",0,"shade",0),
  ("bl1",0,"bhP",0),("bl1",0,"bvP",0),("bl3",0,"bhP",0),("bl3",0,"bvP",0),("ds2",0,"bhP",0),("ds2",0,"bvP",0),
  ("cam-a",0,"camP",0),("cam-a",0,"camO",0),("cam-a",0,"camT",0),
  ("cam-b",0,"camP",0),("cam-b",0,"camO",0),("cam-b",0,"camT",0)]
for a in W_: wire(*a)

pat = {"patcher": {"fileversion": 1,
    "appversion": {"major": 9, "minor": 0, "revision": 0, "architecture": "x64", "modernui": 1},
    "classnamespace": "box", "rect": [60.0, 60.0, 1480.0, 830.0], "boxes": g.boxes, "lines": g.lines}}

if __name__ == "__main__":
    from patch_fixes import explicit_multiple, quiet_status
    explicit_multiple(pat["patcher"])
    quiet_status(pat["patcher"])
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    for n, t in files.items():
        open(os.path.join(root, "examples", "shaders", n), "w", newline="\n").write(t)
    with open(os.path.join(root, "examples", "fluid_ssf.maxpat"), "w") as f:
        json.dump(pat, f, indent=1); f.write("\n")
    print("wrote", len(files), "shaders and fluid_ssf.maxpat")
