// Blend a loaded model's mesh toward a sphere ("droplet"), for use with jit.gl.multiple.
// In: jit_matrix from [jit.gl.model @matrixoutput 1] (unshared triangle vertices), "shape f".
// Out: jit_matrix NAME triangles, for [jit.gl.mesh @draw_mode triangles].
autowatch = 1;
inlets = 1;
outlets = 1;

var verts = [];   // cached source vertices, one array of plane values each
var planes = 0;
var mix = 1.0;    // 0 = sphere, 1 = original model
var out = null;

function jit_matrix(name) {
    var m = new JitterMatrix(name);
    planes = m.planecount;
    var n = typeof m.dim === "number" ? m.dim : m.dim[0];
    verts = [];
    for (var i = 0; i < n; i++) verts.push([].concat(m.getcell(i)));
    out = new JitterMatrix(planes, "float32", n);
    build();
}

function shape(v) {
    mix = Math.max(0, Math.min(1, v));
    build();
}

// centre of the bounding box and mean vertex distance from it
function sphereFit(v) {
    var lo = [1e9, 1e9, 1e9], hi = [-1e9, -1e9, -1e9], i, a, r = 0;
    for (i = 0; i < v.length; i++)
        for (a = 0; a < 3; a++) { lo[a] = Math.min(lo[a], v[i][a]); hi[a] = Math.max(hi[a], v[i][a]); }
    var c = [(lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, (lo[2] + hi[2]) / 2];
    for (i = 0; i < v.length; i++) r += Math.sqrt(dist2(v[i], c));
    return { c: c, r: r / Math.max(1, v.length) };
}

function dist2(p, c) {
    var x = p[0] - c[0], y = p[1] - c[1], z = p[2] - c[2];
    return x * x + y * y + z * z;
}

function morph(src, fit, t) {
    var p = src.slice(), d = Math.sqrt(dist2(src, fit.c)) || 1, a;
    for (a = 0; a < 3; a++) {
        var dir = (src[a] - fit.c[a]) / d;
        var ball = fit.c[a] + dir * fit.r;
        p[a] = ball + (src[a] - ball) * t;
    }
    if (p.length >= 8) {   // planes 5..7 are the normal
        var len = 0;
        for (a = 0; a < 3; a++) {
            var s = (src[a] - fit.c[a]) / d;
            p[5 + a] = s + (src[5 + a] - s) * t;
            len += p[5 + a] * p[5 + a];
        }
        len = Math.sqrt(len) || 1;
        for (a = 0; a < 3; a++) p[5 + a] /= len;
    }
    return p;
}

function build() {
    if (!out || !verts.length) return;
    var fit = sphereFit(verts);
    for (var i = 0; i < verts.length; i++)
        out.setcell1d.apply(out, [i].concat(morph(verts[i], fit, mix)));
    outlet(0, "jit_matrix", out.name, "triangles");
}
