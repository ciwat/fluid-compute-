// fc_props.js: the object library of the scene builder (included by fc_builder.js).
// An object is a list of parts. Each part is one solid the fluid collides with (fluid.compute "prim")
// and the same part is turned into triangles, so what you see is what the fluid hits.
// Units are those of an object of size 1; parts sit around the origin, +y up.
var SPHERE = 0, BOX = 1, CAPSULE = 2, CONE = 3, SHELL = 4, TORUS = 5, BOWL = 6, ELLIPSOID = 7;
var FLOOR = -1.6, MAXPRIMS = 256, MINWALL = 0.06;

// part(type, [x,y,z], [a,b,c], {rot:[x,y,z] degrees, th:wall, col:[r,g,b], spin:1, pull:n, swirl:n})
function part(type, pos, dims, more) {
    var p = { t: type, p: pos, d: [dims[0], dims[1] === undefined ? dims[0] : dims[1], dims[2] === undefined ? 0 : dims[2]],
              rot: [0, 0, 0], th: 0.06, col: null, spin: 0, pull: 0, swirl: 0 }, k;
    for (k in more) p[k] = more[k];
    return p;
}
function cylinder(pos, r, half, more) { return part(CONE, pos, [r, half, r], more); }
function slab(pos, hx, hy, hz, more) { return part(BOX, pos, [hx, hy, hz], more); }

// name -> { col, parts, spin: [axis, rad/s], emit: {at, dir, speed, every, lasts} }
var LIBRARY = {};
function define(name, col, parts, more) {
    var o = { col: col, parts: parts }, k;
    for (k in more) o[k] = more[k];
    LIBRARY[name] = o;
}
(function () {
    var grey = [0.7, 0.72, 0.76], skin = [0.92, 0.66, 0.52], wood = [0.6, 0.4, 0.22], dark = [0.14, 0.14, 0.16],
        green = [0.2, 0.55, 0.18], red = [0.75, 0.15, 0.12], steel = [0.82, 0.84, 0.88], yellow = [1, 0.82, 0.1];
    var i, a, parts;
    // basic shapes
    define("sphere", grey, [part(SPHERE, [0, 0, 0], [0.5])]);
    define("cube", grey, [slab([0, 0, 0], 0.4, 0.4, 0.4)]);
    define("cylinder", grey, [cylinder([0, 0, 0], 0.35, 0.45)]);
    define("cone", grey, [part(CONE, [0, 0, 0], [0.5, 0.5, 0.02])]);
    define("capsule", grey, [part(CAPSULE, [0, 0, 0], [0.22, 0.35])]);
    define("torus", grey, [part(TORUS, [0, 0, 0], [0.45, 0.13])]);
    define("ellipsoid", grey, [part(ELLIPSOID, [0, 0, 0], [0.55, 0.3, 0.4])]);
    define("disc", grey, [cylinder([0, 0, 0], 0.7, 0.06)]);
    define("ramp", wood, [slab([0, 0, 0], 0.75, 0.06, 0.45, { rot: [0, 0, 24] })]);
    define("tube", steel, [part(SHELL, [0, 0, 0], [0.45, 0.45, 0.45])]);
    define("bowl", steel, [part(BOWL, [0, 0, 0], [0.6])]);
    define("funnel", steel, [part(SHELL, [0, 0.2, 0], [0.13, 0.35, 0.65]), part(SHELL, [0, -0.37, 0], [0.13, 0.22, 0.13])]);
    // things
    define("cup", [0.9, 0.9, 0.95], [
        part(SHELL, [0, 0, 0], [0.34, 0.42, 0.42]), cylinder([0, -0.42, 0], 0.36, 0.06),
        part(TORUS, [0.52, 0, 0], [0.2, 0.065], { rot: [90, 0, 0] })]);
    define("goblet", [0.95, 0.75, 0.3], [
        part(BOWL, [0, 0.3, 0], [0.38]), part(CAPSULE, [0, -0.3, 0], [0.065, 0.2]), cylinder([0, -0.55, 0], 0.28, 0.05)]);
    var shade = [0.8, 0.52, 0.4], white = [0.96, 0.96, 0.98];
    define("nose", skin, [     // on a face, so that it reads as one
        part(ELLIPSOID, [0, -0.02, -0.14], [0.5, 0.6, 0.1], { col: [0.96, 0.74, 0.6] }),
        part(CONE, [0, 0.03, 0.02], [0.15, 0.22, 0.055], { rot: [-22, 0, 0] }),
        part(ELLIPSOID, [0, -0.17, 0.11], [0.13, 0.1, 0.12]),
        part(ELLIPSOID, [-0.13, -0.19, 0.04], [0.09, 0.075, 0.09]), part(ELLIPSOID, [0.13, -0.19, 0.04], [0.09, 0.075, 0.09]),
        part(ELLIPSOID, [-0.065, -0.265, 0.09], [0.045, 0.045, 0.045], { col: dark }),
        part(ELLIPSOID, [0.065, -0.265, 0.09], [0.045, 0.045, 0.045], { col: dark }),
        part(SPHERE, [-0.22, 0.2, -0.04], [0.075], { col: white }), part(SPHERE, [0.22, 0.2, -0.04], [0.075], { col: white }),
        part(SPHERE, [-0.22, 0.2, 0.035], [0.045], { col: dark }), part(SPHERE, [0.22, 0.2, 0.035], [0.045], { col: dark }),
        part(CAPSULE, [-0.22, 0.32, -0.04], [0.045, 0.09], { rot: [0, 0, 80], col: shade }),
        part(CAPSULE, [0.22, 0.32, -0.04], [0.045, 0.09], { rot: [0, 0, 100], col: shade }),
        part(CAPSULE, [0, -0.43, -0.02], [0.045, 0.15], { rot: [0, 0, 90], col: [0.72, 0.28, 0.3] })],
        { emit: { at: [0, -0.34, 0.13], dir: [0, -0.8, 0.6], speed: 5, every: 4, lasts: 0.16 } });
    define("tear duct", skin, [
        part(SPHERE, [0, 0, 0], [0.34], { col: [0.96, 0.96, 0.98] }), part(SPHERE, [0, 0, 0.29], [0.13], { col: [0.2, 0.45, 0.75] }),
        part(SPHERE, [0, 0, 0.39], [0.055], { col: dark }),
        part(TORUS, [0, 0, 0.17], [0.42, 0.08], { rot: [90, 0, 0] }),
        part(CAPSULE, [0, 0.33, 0.1], [0.08, 0.28], { rot: [0, 0, 90] }),
        part(CONE, [-0.47, -0.07, 0.17], [0.11, 0.11, 0.045], { rot: [0, 0, 62] }),
        part(BOWL, [-0.55, -0.2, 0.19], [0.15], { col: [0.85, 0.45, 0.42] })],
        { emit: { at: [-0.62, -0.13, 0.28], dir: [-0.2, -0.9, 0.4], speed: 1.6, every: 1.2, lasts: 0.14 } });
    define("wheelbarrow", red, [
        slab([0, 0, 0], 0.42, 0.05, 0.28), slab([0, 0.15, 0.32], 0.46, 0.17, 0.05, { rot: [20, 0, 0] }),
        slab([0, 0.15, -0.32], 0.46, 0.17, 0.05, { rot: [-20, 0, 0] }), slab([0.47, 0.15, 0], 0.05, 0.19, 0.31, { rot: [0, 0, -28] }),
        slab([-0.45, 0.15, 0], 0.05, 0.17, 0.31, { rot: [0, 0, 18] }),
        part(TORUS, [0.44, -0.27, 0], [0.16, 0.07], { rot: [90, 0, 0], col: dark }),
        part(CAPSULE, [0.44, -0.27, 0], [0.05, 0.22], { rot: [90, 0, 0], col: steel }),
        part(CAPSULE, [-0.6, -0.02, 0.25], [0.05, 0.3], { rot: [0, 0, 94], col: wood }),
        part(CAPSULE, [-0.6, -0.02, -0.25], [0.05, 0.3], { rot: [0, 0, 94], col: wood }),
        part(CAPSULE, [-0.3, -0.23, 0.23], [0.05, 0.19], { col: steel }),
        part(CAPSULE, [-0.3, -0.23, -0.23], [0.05, 0.19], { col: steel })]);
    parts = [part(SHELL, [0, 0, 0], [0.55, 0.11, 0.49], { col: green }), part(CONE, [0, 0.15, 0], [0.5, 0.05, 0.22], { col: green }),
             slab([0, 0.29, 0], 0.17, 0.11, 0.15, { col: dark }), cylinder([0.02, 0.44, 0], 0.07, 0.05, { col: red }),
             part(CAPSULE, [-0.68, 0.38, 0.22], [0.05, 0.36], { rot: [0, 0, 48], col: steel }),
             part(CAPSULE, [-0.68, 0.38, -0.22], [0.05, 0.36], { rot: [0, 0, 48], col: steel }),
             part(CAPSULE, [-0.96, 0.63, 0], [0.055, 0.22], { rot: [90, 0, 0], col: dark }),
             slab([0, -0.08, 0], 0.41, 0.045, 0.065, { spin: 1, col: steel }), slab([0, -0.08, 0], 0.065, 0.045, 0.41, { spin: 1, col: steel })];
    for (i = 0; i < 4; i++)
        parts.push(part(TORUS, [(i < 2 ? 0.48 : -0.48), -0.1, (i % 2 ? 0.56 : -0.56)], [0.11, 0.055], { rot: [90, 0, 0], col: dark }));
    define("lawnmower", green, parts, { spin: [[0, 1, 0], 14] });
    define("gravity crystal", [0.62, 0.35, 1], [
        part(CONE, [0, 0.3, 0], [0.3, 0.3, 0.02], { spin: 1, pull: 14, swirl: 5 }),
        part(CONE, [0, -0.2, 0], [0.02, 0.2, 0.3], { spin: 1 }),
        part(ELLIPSOID, [0.42, 0, 0], [0.07, 0.16, 0.07], { spin: 1, col: [0.4, 0.9, 1] }),
        part(ELLIPSOID, [-0.42, 0.1, 0], [0.07, 0.16, 0.07], { spin: 1, col: [1, 0.45, 0.85] })],
        { spin: [[0, 1, 0], 1.4], lift: 0.7 });
    parts = [cylinder([0, 0, 0], 0.14, 0.27, { rot: [90, 0, 0], spin: 1, col: dark })];
    for (i = 0; i < 8; i++) {
        a = i * Math.PI / 4;
        parts.push(slab([0.4 * Math.cos(a), 0.4 * Math.sin(a), 0], 0.2, 0.045, 0.22, { rot: [0, 0, i * 45], spin: 1, col: wood }));
    }
    define("water wheel", wood, parts, { spin: [[0, 0, 1], 3], lift: 0 });
    define("egg beater", steel, [
        part(CAPSULE, [0, 0.1, 0], [0.055, 0.55], { spin: 1 }),
        part(CAPSULE, [0, -0.45, 0], [0.06, 0.4], { rot: [0, 0, 90], spin: 1 }),
        part(CAPSULE, [0, -0.3, 0], [0.06, 0.4], { rot: [90, 0, 0], spin: 1 })], { spin: [[0, 1, 0], 9] });
    parts = [part(CONE, [0, -0.25, -0.12], [0.22, 0.55, 0.12], { col: [0.9, 0.86, 0.78] }),
             part(SPHERE, [0, 0.32, 0.04], [0.11], { spin: 1, col: dark })];
    for (i = 0; i < 4; i++) {
        a = i * Math.PI / 2;
        parts.push(slab([0.34 * Math.cos(a), 0.32 + 0.34 * Math.sin(a), 0.08], 0.3, 0.08, 0.045, { rot: [0, 0, i * 90], spin: 1, col: red }));
    }
    define("windmill", red, parts, { spin: [[0, 0, 1], 2.5], pivot: [0, 0.32, 0.08] });
    parts = [];
    for (i = 0; i < 4; i++) parts.push(slab([-0.45 + 0.3 * i, -0.45 + 0.1 * i, 0], 0.15, 0.1 * (i + 1), 0.4));
    define("staircase", grey, parts);
    define("hoop", [0.95, 0.55, 0.1], [part(TORUS, [0, 0, 0], [0.55, 0.11], { rot: [90, 0, 0] })]);
    define("duck", yellow, [
        part(ELLIPSOID, [0, 0, 0], [0.42, 0.28, 0.31]), part(SPHERE, [0.27, 0.34, 0], [0.19]),
        part(ELLIPSOID, [0.48, 0.3, 0], [0.13, 0.055, 0.11], { col: [1, 0.45, 0.05] }),
        part(CONE, [-0.44, 0.13, 0], [0.12, 0.14, 0.02], { rot: [0, 0, 62] }),
        part(ELLIPSOID, [-0.04, 0.03, 0.29], [0.23, 0.13, 0.06]), part(ELLIPSOID, [-0.04, 0.03, -0.29], [0.23, 0.13, 0.06]),
        part(SPHERE, [0.41, 0.4, 0.1], [0.04], { col: dark }), part(SPHERE, [0.41, 0.4, -0.1], [0.04], { col: dark })]);
})();
var OBJECTS = [];
(function () { for (var k in LIBRARY) OBJECTS.push(k); OBJECTS.push("loaded model"); })();

// ---- quaternions ------------------------------------------------------------------------------
function qmul(a, b) {
    return [a[3] * b[0] + a[0] * b[3] + a[1] * b[2] - a[2] * b[1], a[3] * b[1] - a[0] * b[2] + a[1] * b[3] + a[2] * b[0],
            a[3] * b[2] + a[0] * b[1] - a[1] * b[0] + a[2] * b[3], a[3] * b[3] - a[0] * b[0] - a[1] * b[1] - a[2] * b[2]];
}
function qaxis(axis, angle) {
    var s = Math.sin(angle / 2);
    return [axis[0] * s, axis[1] * s, axis[2] * s, Math.cos(angle / 2)];
}
// yaw about y, then pitch about x, then roll about z (degrees)
function qeuler(x, y, z) {
    var k = Math.PI / 180;
    return qmul(qmul(qaxis([0, 1, 0], y * k), qaxis([1, 0, 0], x * k)), qaxis([0, 0, 1], z * k));
}
function qrot(q, v) {
    var tx = 2 * (q[1] * v[2] - q[2] * v[1]), ty = 2 * (q[2] * v[0] - q[0] * v[2]), tz = 2 * (q[0] * v[1] - q[1] * v[0]);
    return [v[0] + q[3] * tx + q[1] * tz - q[2] * ty, v[1] + q[3] * ty + q[2] * tx - q[0] * tz, v[2] + q[3] * tz + q[0] * ty - q[1] * tx];
}

// ---- triangles --------------------------------------------------------------------------------
// every vertex: x y z  s t  nx ny nz  r g b a
function vert(out, p, n, col, uv) { out.push(p[0], p[1], p[2], uv ? uv[0] : 0, uv ? uv[1] : 0, n[0], n[1], n[2], col[0], col[1], col[2], 1); }
// spin a profile of [r, y, nr, ny] points about the y axis; a null breaks the surface (sharp corner)
function revolve(profile, sides) {
    var tris = [], i, j, a, b;
    function at(pt, k) {
        var w = 2 * Math.PI * k / sides, c = Math.cos(w), s = Math.sin(w);
        return { p: [pt[0] * c, pt[1], pt[0] * s], n: [pt[2] * c, pt[3], pt[2] * s] };
    }
    for (i = 0; i + 1 < profile.length; i++) {
        a = profile[i]; b = profile[i + 1];
        if (!a || !b) continue;
        for (j = 0; j < sides; j++) {
            var p = at(a, j), q = at(a, j + 1), r = at(b, j + 1), s = at(b, j);
            tris.push(p, s, r, p, r, q);
        }
    }
    return tris;
}
function arc(out, cr, cy, radius, from, to, steps, inward) {
    for (var i = 0; i <= steps; i++) {
        var w = from + (to - from) * i / steps, c = Math.cos(w), s = Math.sin(w), k = inward ? -1 : 1;
        out.push([cr + radius * c, cy + radius * s, k * c, k * s]);
    }
}
function line(out, r0, y0, r1, y1) {   // flat piece; normal points to the right of the direction of travel
    var dr = r1 - r0, dy = y1 - y0, l = Math.sqrt(dr * dr + dy * dy) || 1;
    out.push(null, [r0, y0, dy / l, -dr / l], [r1, y1, dy / l, -dr / l], null);
}
function shapeTris(type, a, b, c, th) {
    var P = [], H = Math.PI / 2, i, out = [];
    if (type === BOX) {
        for (i = 0; i < 6; i++) {
            var axis = i >> 1, sign = i & 1 ? 1 : -1, u = (axis + 1) % 3, v = (axis + 2) % 3, h = [a, b, c], q = [], n = [0, 0, 0], k;
            n[axis] = sign;
            var corners = [[-1, -1], [1, -1], [1, 1], [-1, 1]];
            for (k = 0; k < 4; k++) {
                var p = [0, 0, 0];
                p[axis] = sign * h[axis]; p[u] = corners[k][0] * h[u]; p[v] = corners[k][1] * h[v];
                q.push({ p: p, n: n });
            }
            out.push(q[0], q[1], q[2], q[0], q[2], q[3]);
        }
        return out;
    }
    if (type === SPHERE || type === ELLIPSOID) {
        arc(P, 0, 0, 1, -H, H, 8);
        out = revolve(P, 16);
        var r = type === SPHERE ? [a, a, a] : [a, b, c];
        return out.map(function (w) {
            var n = [w.n[0] / r[0], w.n[1] / r[1], w.n[2] / r[2]], l = Math.sqrt(n[0] * n[0] + n[1] * n[1] + n[2] * n[2]) || 1;
            return { p: [w.p[0] * r[0], w.p[1] * r[1], w.p[2] * r[2]], n: [n[0] / l, n[1] / l, n[2] / l] };
        });
    }
    if (type === CAPSULE) { arc(P, 0, -b, a, -H, 0, 4); arc(P, 0, b, a, 0, H, 4); return revolve(P, 12); }
    if (type === CONE) { line(P, 0, -b, a, -b); line(P, a, -b, c, b); line(P, c, b, 0, b); return revolve(P, 20); }
    if (type === SHELL) {
        line(P, Math.max(a - th, 0), -b, a + th, -b); line(P, a + th, -b, c + th, b); line(P, c + th, b, Math.max(c - th, 0), b);
        line(P, Math.max(c - th, 0), b, Math.max(a - th, 0), -b);
        return revolve(P, 24);
    }
    if (type === TORUS) { arc(P, a, 0, b, 0, 4 * H, 10); return revolve(P, 24); }
    // bowl: outer wall up, rounded rim, inner wall back down
    arc(P, 0, 0, a + th, -H, 0, 8); arc(P, a, 0, th, 0, 2 * H, 6); arc(P, 0, 0, a - th, 0, -H, 8, true);
    return revolve(P, 24);
}

// ---- an object placed in the tank -------------------------------------------------------------
// t = { shape, x, z, lift, size, yaw, pitch, roll, spin, obj }
// Returns parts in world orientation about the object's origin, its spin and its lowest point.
function build(t, loaded) {
    var def = LIBRARY[t.shape] || (t.obj ? loaded : null);
    if (!def) return null;
    var q = qeuler(t.pitch, t.yaw, t.roll), size = t.size, parts = [], tris = [], turning = [], i, j, low = 1e9;
    var spinning = def.spin && t.spin !== 0;
    var pivot = def.pivot ? qrot(q, [def.pivot[0] * size, def.pivot[1] * size, def.pivot[2] * size]) : [0, 0, 0];
    var axis = def.spin ? qrot(q, def.spin[0]) : [0, 1, 0];
    for (i = 0; i < def.parts.length; i++) {
        var p = def.parts[i];
        var w = { t: p.t, pos: qrot(q, [p.p[0] * size, p.p[1] * size, p.p[2] * size]),
                  q: qmul(q, qeuler(p.rot[0], p.rot[1], p.rot[2])),
                  d: [p.d[0] * size, p.d[1] * size, p.d[2] * size], th: Math.max(MINWALL, p.th * size),
                  spin: spinning && p.spin ? 1 : 0, pull: p.pull, swirl: p.swirl };
        // nothing thinner than the fluid can feel
        if (p.t === BOX || p.t === ELLIPSOID) for (j = 0; j < 3; j++) w.d[j] = Math.max(w.d[j], 0.045);
        if (p.t === CAPSULE || p.t === SPHERE) w.d[0] = Math.max(w.d[0], 0.045);
        if (p.t === TORUS) w.d[1] = Math.max(w.d[1], 0.045);
        if (p.t === CONE) w.d[1] = Math.max(w.d[1], 0.045);
        parts.push(w);
        var mesh = shapeTris(p.t, w.d[0], w.d[1], w.d[2], w.th), col = p.col || def.col;
        for (j = 0; j < mesh.length; j++) {
            var v = qrot(w.q, mesh[j].p), n = qrot(w.q, mesh[j].n);
            v = [v[0] + w.pos[0], v[1] + w.pos[1], v[2] + w.pos[2]];
            low = Math.min(low, v[1]);
            if (w.spin) vert(turning, [v[0] - pivot[0], v[1] - pivot[1], v[2] - pivot[2]], n, col);
            else vert(tris, v, n, col);
        }
    }
    if (def.mesh) for (i = 0; i < def.mesh.length; i++) {       // a loaded model draws its own triangles
        var m = def.mesh[i], mp = qrot(q, [m.p[0] * size, m.p[1] * size, m.p[2] * size]);
        low = Math.min(low, mp[1]);
        vert(tris, mp, qrot(q, m.n), m.c || def.col, m.t);
    }
    if (def.mesh) tris = tris.slice(tris.length - def.mesh.length * 12);   // the collision boxes are not drawn
    return { parts: parts, tris: tris, turning: turning, pivot: pivot, axis: axis,
             rate: spinning ? def.spin[1] * t.spin : 0, low: low, emit: def.emit || null, q: q, size: size };
}
// the turn that takes direction a to direction b (both unit length)
function qfrom(a, b) {
    var w = 1 + a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
    if (w < 1e-6) return [1, 0, 0, 0];
    var x = a[1] * b[2] - a[2] * b[1], y = a[2] * b[0] - a[0] * b[2], z = a[0] * b[1] - a[1] * b[0];
    var l = Math.sqrt(x * x + y * y + z * z + w * w);
    return [x / l, y / l, z / l, w / l];
}
// height of the object's origin when it rests `lift` above the floor
function restingY(b, t) { return FLOOR - b.low + t.lift; }

// the 24 numbers of each "prim" message, for an object at `origin` turned `angle` about its spin axis
// `s` shrinks the whole object about its origin (1 = as built); `tip` turns it all about its origin
function prims(b, origin, angle, velocity, s, tip) {
    var out = [], i, turn = qaxis(b.axis, angle);
    if (s === undefined) s = 1;
    function tipped(v) { return tip ? qrot(tip, v) : v; }
    var arm = tipped(b.pivot), axis = tipped(b.axis);
    var piv = [origin[0] + s * arm[0], origin[1] + s * arm[1], origin[2] + s * arm[2]];
    for (i = 0; i < b.parts.length; i++) {
        var p = b.parts[i], pos = p.pos, q = p.q;
        if (p.spin) {
            var r = qrot(turn, [pos[0] - b.pivot[0], pos[1] - b.pivot[1], pos[2] - b.pivot[2]]);
            pos = [b.pivot[0] + r[0], b.pivot[1] + r[1], b.pivot[2] + r[2]];
            q = qmul(turn, q);
        }
        var w = p.spin ? b.rate : 0;
        if (tip) { pos = qrot(tip, pos); q = qmul(tip, q); }
        function sz(v) { return s === 1 ? v : Math.max(v * s, v > 0 ? 0.04 : 0); }
        out.push([p.t, origin[0] + s * pos[0], origin[1] + s * pos[1], origin[2] + s * pos[2], q[0], q[1], q[2], q[3],
                  sz(p.d[0]), sz(p.d[1]), sz(p.d[2]), sz(p.th), axis[0] * w, axis[1] * w, axis[2] * w, piv[0], piv[1], piv[2],
                  p.pull, p.swirl, velocity[0], velocity[1], velocity[2]]);
    }
    return out;
}

// ---- loading a model (OBJ or GLB): its triangles are drawn, boxes around its surface collide -----
var DRAWTRIS = 20000, READTRIS = 300000;
var PLAIN = [0.75, 0.76, 0.8];

// merge vertices that share a cell, and drop the triangles that collapse
function thin(verts, faces, cells) {
    var map = {}, sum = [], to = [], out = [], i, k;
    for (i = 0; i < verts.length; i++) {
        var v = verts[i], key = Math.round(v[0] * cells) + "," + Math.round(v[1] * cells) + "," + Math.round(v[2] * cells);
        if (map[key] === undefined) { map[key] = sum.length; sum.push([0, 0, 0, 0]); }
        to[i] = map[key];
        for (k = 0; k < 3; k++) sum[to[i]][k] += v[k];
        sum[to[i]][3]++;
    }
    for (i = 0; i < faces.length; i++) {
        var a = to[faces[i][0]], b = to[faces[i][1]], c = to[faces[i][2]];
        if (a !== b && b !== c && a !== c) out.push([a, b, c, faces[i][3], faces[i][4]]);
    }
    return { verts: sum.map(function (q) { return [q[0] / q[3], q[1] / q[3], q[2] / q[3]]; }), faces: out };
}

// faces are [a, b, c, colour, texture coordinates of the three corners (v upward) or nothing]; the model is centred and its longest side made 1
function modelFrom(verts, faces) {
    var i, k;
    if (!verts.length || !faces.length) return null;
    var lo = [1e30, 1e30, 1e30], hi = [-1e30, -1e30, -1e30];
    for (i = 0; i < faces.length; i++) for (var j = 0; j < 3; j++) {      // only vertices that are drawn
        var p = verts[faces[i][j]];
        for (k = 0; k < 3; k++) { lo[k] = Math.min(lo[k], p[k]); hi[k] = Math.max(hi[k], p[k]); }
    }
    var scale = 1 / (Math.max(hi[0] - lo[0], hi[1] - lo[1], hi[2] - lo[2]) || 1);
    for (i = 0; i < verts.length; i++) for (k = 0; k < 3; k++) verts[i][k] = (verts[i][k] - (lo[k] + hi[k]) / 2) * scale;
    var detail;
    for (detail = 96; faces.length > DRAWTRIS && detail >= 12; detail = Math.floor(detail * 0.75)) {
        var t = thin(verts, faces, detail);
        if (t.faces.length <= DRAWTRIS) { verts = t.verts; faces = t.faces; }
    }
    var mesh = [];
    for (i = 0; i < faces.length; i++) {
        var a = verts[faces[i][0]], b = verts[faces[i][1]], c = verts[faces[i][2]], col = faces[i][3];
        var u = [b[0] - a[0], b[1] - a[1], b[2] - a[2]], v = [c[0] - a[0], c[1] - a[1], c[2] - a[2]];
        var nx = u[1] * v[2] - u[2] * v[1], ny = u[2] * v[0] - u[0] * v[2], nz = u[0] * v[1] - u[1] * v[0];
        var l = Math.sqrt(nx * nx + ny * ny + nz * nz) || 1, nn = [nx / l, ny / l, nz / l];
        var t = faces[i][4];
        mesh.push({ p: a, n: nn, c: col, t: t && [t[0], t[1]] }, { p: b, n: nn, c: col, t: t && [t[2], t[3]] },
                  { p: c, n: nn, c: col, t: t && [t[4], t[5]] });
    }
    var boxes = null, cells;
    for (cells = 10; cells >= 3; cells--) { boxes = voxelBoxes(verts, faces, cells); if (boxes.length <= 48) break; }
    return { col: PLAIN, parts: boxes.slice(0, 48), mesh: mesh };
}

function parseObj(text) {
    var verts = [], faces = [], lines = text.split("\n"), i, k;
    for (i = 0; i < lines.length; i++) {
        var w = lines[i].replace(/^\s+|\s+$/g, "").split(/\s+/);
        if (w[0] === "v") verts.push([Number(w[1]), Number(w[2]), Number(w[3])]);
        else if (w[0] === "f") {
            var ids = [];
            for (k = 1; k < w.length; k++) { var n = parseInt(w[k], 10); ids.push(n < 0 ? verts.length + n : n - 1); }
            for (k = 2; k < ids.length; k++) if (verts[ids[0]] && verts[ids[k - 1]] && verts[ids[k]]) faces.push([ids[0], ids[k - 1], ids[k]]);
        }
        if (faces.length > READTRIS) return null;
    }
    return modelFrom(verts, faces);
}

// ---- GLB (binary glTF 2.0). `read(offset, count)` returns that many bytes of the file -------------
function u32(b, o) { return ((b[o] & 255) | (b[o + 1] & 255) << 8 | (b[o + 2] & 255) << 16 | (b[o + 3] & 255) << 24) >>> 0; }
var COMPONENT = { 5120: 1, 5121: 1, 5122: 2, 5123: 2, 5125: 4, 5126: 4 };
function component(b, o, type, normalized) {
    var x, max;
    if (type === 5126) {                                   // IEEE float, little endian
        var u = u32(b, o), e = (u >>> 23) & 255, m = u & 0x7fffff, sign = u >>> 31 ? -1 : 1;
        return e === 0 ? sign * m * Math.pow(2, -149) : sign * (m + 0x800000) * Math.pow(2, e - 150);
    }
    if (type === 5125) return u32(b, o);
    if (type === 5121 || type === 5120) { x = b[o] & 255; max = 255; }
    else { x = (b[o] & 255) | (b[o + 1] & 255) << 8; max = 65535; }
    if (type === 5120 || type === 5122) { if (x > max >> 1) x -= max + 1; max >>= 1; }
    return normalized ? Math.max(x / max, -1) : x;
}

// column-major 4x4, as glTF stores them
function mmul(a, b) {
    var r = [], i, j;
    for (j = 0; j < 4; j++) for (i = 0; i < 4; i++)
        r[4 * j + i] = a[i] * b[4 * j] + a[4 + i] * b[4 * j + 1] + a[8 + i] * b[4 * j + 2] + a[12 + i] * b[4 * j + 3];
    return r;
}
var IDENTITY = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1];
function nodeMatrix(n) {
    if (n.matrix) return n.matrix;
    var q = n.rotation || [0, 0, 0, 1], s = n.scale || [1, 1, 1], t = n.translation || [0, 0, 0];
    var x = q[0], y = q[1], z = q[2], w = q[3];
    return [(1 - 2 * (y * y + z * z)) * s[0], 2 * (x * y + z * w) * s[0], 2 * (x * z - y * w) * s[0], 0,
            2 * (x * y - z * w) * s[1], (1 - 2 * (x * x + z * z)) * s[1], 2 * (y * z + x * w) * s[1], 0,
            2 * (x * z + y * w) * s[2], 2 * (y * z - x * w) * s[2], (1 - 2 * (x * x + y * y)) * s[2], 0,
            t[0], t[1], t[2], 1];
}

// returns a model, or a string saying why the file cannot be used
function parseGlb(read, size) {
    var head = read(0, 12);
    if (size < 20 || u32(head, 0) !== 0x46546c67) return "not a GLB file";
    if (u32(head, 4) !== 2) return "only glTF 2.0 is supported";
    var at = 12, json = null, bin = -1, i, j;
    while (at + 8 <= size) {
        var h = read(at, 8), len = u32(h, 0), type = u32(h, 4);
        if (type === 0x4e4f534a && json === null) {
            if (len > 4000000) return "its scene description is too large";
            var bytes = read(at + 8, len), text = "";
            for (i = 0; i < bytes.length; i += 4000) text += String.fromCharCode.apply(String, bytes.slice(i, i + 4000).map(function (c) { return c & 255; }));
            json = JSON.parse(text.replace(/[\s\u0000]+$/, ""));
        }
        else if (type === 0x004e4942 && bin < 0) bin = at + 8;
        at += 8 + len;
    }
    if (!json || bin < 0 || !json.meshes) return "no mesh data inside";
    var required = json.extensionsRequired || [];
    for (i = 0; i < required.length; i++) {
        if (required[i] === "KHR_draco_mesh_compression") return "it is Draco compressed; export it again with compression off";
        if (required[i] === "EXT_meshopt_compression") return "it is meshopt compressed; export it again with compression off";
    }

    function values(index, width) {                        // an accessor as a flat array of numbers
        var a = json.accessors[index];
        if (a.sparse || a.bufferView === undefined) throw "uses sparse data, which is not supported";
        var v = json.bufferViews[a.bufferView], c = COMPONENT[a.componentType];
        if (v.buffer || (json.buffers[0] && json.buffers[0].uri)) throw "keeps its data in another file";
        if (a.count > 3 * READTRIS) throw "has too many triangles; reduce it first";
        var stride = v.byteStride || c * width;
        var data = read(bin + (v.byteOffset || 0) + (a.byteOffset || 0), stride * (a.count - 1) + c * width);
        var out = [], n, k;
        for (n = 0; n < a.count; n++) for (k = 0; k < width; k++) out.push(component(data, n * stride + k * c, a.componentType, a.normalized));
        return out;
    }

    var verts = [], faces = [], uses = {};                   // triangles drawn with each image
    // the base colour texture of a material, if it is one Jitter can read
    function textureOf(mat) {
        var info = mat && mat.pbrMetallicRoughness && mat.pbrMetallicRoughness.baseColorTexture;
        if (!info) return null;
        var tex = json.textures && json.textures[info.index], img = tex && json.images && json.images[tex.source];
        if (!img || img.bufferView === undefined || !/image\/(png|jpeg)/.test(img.mimeType)) return null;
        var move = info.extensions && info.extensions.KHR_texture_transform || {};
        return { image: tex.source, set: move.texCoord !== undefined ? move.texCoord : info.texCoord || 0, move: move };
    }
    function add(mesh, m) {
        // a mirrored node turns its triangles inside out
        var flip = m[0] * (m[5] * m[10] - m[6] * m[9]) - m[4] * (m[1] * m[10] - m[2] * m[9]) + m[8] * (m[1] * m[6] - m[2] * m[5]) < 0;
        mesh.primitives.forEach(function (pr) {
            var mode = pr.mode === undefined ? 4 : pr.mode;
            if (mode < 4 || pr.attributes.POSITION === undefined) return;     // points and lines
            var p = values(pr.attributes.POSITION, 3), base = verts.length, k;
            for (k = 0; k < p.length; k += 3)
                verts.push([m[0] * p[k] + m[4] * p[k + 1] + m[8] * p[k + 2] + m[12],
                            m[1] * p[k] + m[5] * p[k + 1] + m[9] * p[k + 2] + m[13],
                            m[2] * p[k] + m[6] * p[k + 1] + m[10] * p[k + 2] + m[14]]);
            var idx = [];
            if (pr.indices !== undefined) idx = values(pr.indices, 1);
            else for (k = 0; k < p.length / 3; k++) idx.push(k);
            var mat = pr.material !== undefined && json.materials ? json.materials[pr.material] : null;
            var f = mat && mat.pbrMetallicRoughness && mat.pbrMetallicRoughness.baseColorFactor;
            // the factor is linear light; a white one usually means the colour is in a texture
            var col = f && (f[0] < 0.99 || f[1] < 0.99 || f[2] < 0.99) ? [Math.pow(f[0], 1 / 2.2), Math.pow(f[1], 1 / 2.2), Math.pow(f[2], 1 / 2.2)] : PLAIN;
            var tex = textureOf(mat), uv = null, corner = null;
            if (tex && pr.attributes["TEXCOORD_" + tex.set] !== undefined) {
                uv = values(pr.attributes["TEXCOORD_" + tex.set], 2);
                if (col === PLAIN) col = [1, 1, 1];          // the texture supplies the colour
                var o = tex.move.offset || [0, 0], z = tex.move.scale || [1, 1], r = tex.move.rotation || 0;
                corner = function (i) {                       // glTF counts v downward, Jitter upward
                    var u = uv[2 * i] * z[0], v = uv[2 * i + 1] * z[1];
                    return [o[0] + Math.cos(r) * u + Math.sin(r) * v, 1 - (o[1] - Math.sin(r) * u + Math.cos(r) * v)];
                };
            }
            var count = mode === 4 ? Math.floor(idx.length / 3) : idx.length - 2;
            for (k = 0; k < count; k++) {
                var a, b, c;
                if (mode === 4) { a = idx[3 * k]; b = idx[3 * k + 1]; c = idx[3 * k + 2]; }
                else if (mode === 5) { a = idx[k]; b = idx[k + 1 + (k & 1)]; c = idx[k + 2 - (k & 1)]; }     // strip
                else { a = idx[0]; b = idx[k + 1]; c = idx[k + 2]; }                                          // fan
                if (a === b || b === c || a === c) continue;
                if (flip) { var swap = b; b = c; c = swap; }
                var face = [base + a, base + b, base + c, col];
                if (corner) {
                    face.push(corner(a).concat(corner(b), corner(c)));
                    face.image = tex.image;
                    uses[tex.image] = (uses[tex.image] || 0) + 1;
                }
                faces.push(face);
            }
            if (faces.length > READTRIS) throw "has too many triangles; reduce it first";
        });
    }
    var seen = 0, world = [], meshNodes = [];
    function walk(index, parent) {
        var n = json.nodes[index];
        if (++seen > 10000) throw "has a node loop";
        var m = world[index] = mmul(parent, nodeMatrix(n));
        if (n.mesh !== undefined) meshNodes.push(index);
        (n.children || []).forEach(function (c) { walk(c, m); });
    }
    // A rigged mesh is placed by its skeleton, not its own node: in the bind pose every joint
    // gives the same placement, so the first one serves.
    function placed(n, m) {
        if (n.skin === undefined) return m;
        var skin = json.skins[n.skin], joint = world[skin.joints[0]];
        if (!joint) return IDENTITY;
        return skin.inverseBindMatrices === undefined ? joint : mmul(joint, values(skin.inverseBindMatrices, 16).slice(0, 16));
    }
    try {
        var scene = json.scenes && json.scenes[json.scene || 0];
        if (scene && scene.nodes) {
            scene.nodes.forEach(function (r) { walk(r, IDENTITY); });
            meshNodes.forEach(function (i) { add(json.meshes[json.nodes[i].mesh], placed(json.nodes[i], world[i])); });
        }
        else json.meshes.forEach(function (mesh) { add(mesh, IDENTITY); });
    } catch (e) { return String(e); }
    // one texture per model: the image that covers the most triangles
    var best = null, key;
    for (key in uses) if (best === null || uses[key] > uses[best]) best = key;
    for (i = 0; i < faces.length; i++) if (faces[i].image !== undefined && String(faces[i].image) !== best) faces[i][4] = null;
    var def = modelFrom(verts, faces);
    if (!def) return "no triangles inside";
    if (best !== null) {
        var img = json.images[Number(best)], view = json.bufferViews[img.bufferView];
        def.image = { offset: bin + (view.byteOffset || 0), length: view.byteLength, ext: img.mimeType === "image/png" ? ".png" : ".jpg" };
        def.images = Object.keys(uses).length;
    }
    return def;
}

function voxelBoxes(verts, faces, cells) {
    var s = 1 / cells, full = {}, i, j, k, f;
    function cell(v) { return Math.min(cells - 1, Math.max(0, Math.floor((v + 0.5) / s))); }
    for (f = 0; f < faces.length; f++) {
        var a = verts[faces[f][0]], b = verts[faces[f][1]], c = verts[faces[f][2]], edge = 0;
        for (k = 0; k < 3; k++) edge = Math.max(edge, Math.abs(b[k] - a[k]), Math.abs(c[k] - a[k]), Math.abs(c[k] - b[k]));
        var n = Math.max(1, Math.ceil(2 * edge / s));
        for (i = 0; i <= n; i++) for (j = 0; j <= n - i; j++) {
            var u = i / n, v = j / n, key = [0, 1, 2].map(function (d) { return cell(a[d] + u * (b[d] - a[d]) + v * (c[d] - a[d])); });
            full[key.join(",")] = 1;
        }
    }
    function filled(x0, x1, y0, y1, z0, z1) {
        for (var x = x0; x <= x1; x++) for (var y = y0; y <= y1; y++) for (var z = z0; z <= z1; z++) if (full[x + "," + y + "," + z] !== 1) return false;
        return true;
    }
    var out = [];
    for (i = 0; i < cells; i++) for (j = 0; j < cells; j++) for (k = 0; k < cells; k++) {
        if (full[i + "," + j + "," + k] !== 1) continue;
        var x1 = i, y1 = j, z1 = k, x, y, z;
        while (x1 + 1 < cells && filled(x1 + 1, x1 + 1, j, j, k, k)) x1++;
        while (y1 + 1 < cells && filled(i, x1, y1 + 1, y1 + 1, k, k)) y1++;
        while (z1 + 1 < cells && filled(i, x1, j, y1, z1 + 1, z1 + 1)) z1++;
        for (x = i; x <= x1; x++) for (y = j; y <= y1; y++) for (z = k; z <= z1; z++) full[x + "," + y + "," + z] = 2;
        out.push(slab([(i + x1 + 1) * s / 2 - 0.5, (j + y1 + 1) * s / 2 - 0.5, (k + z1 + 1) * s / 2 - 0.5],
                     (x1 - i + 1) * s / 2, (y1 - j + 1) * s / 2, (z1 - k + 1) * s / 2));
    }
    return out;
}
