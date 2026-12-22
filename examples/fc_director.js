// fc_director.js: drives the camera (orbit / path), the stirring rod and tank rocking
// from one clock, and tells the screen-space shader where the camera is looking.
//   bang                      advance one frame (send before banging fluid.compute)
//   cam static|orbit [deg_per_s] [radius] [height]|path [seconds_per_leg]
//   cam orbit ... [start_deg]
//   view spin radius height aim_y [start_deg|keep]   orbit, gliding from the present view
//   path seconds_per_leg aim_y                       the same for the keyframed path
//   glide seconds             length of the glide used by cam, view and path (0 = cut)
//   lens degrees / shake amount
//   aim x y z                 point the camera looks at
//   stir rod_radius orbit_radius rad_per_s [hidden]   |  stir off
//   dance size speed height   hidden sphere on a figure-eight   |  dance off
//   hand u v (0..127, XY pad) / lift w (0..127 height)          |  hand off
//   room h   half width of the container the hand moves in (default 2)
//   aspect a screen width / height; narrow screens move the camera back so the box still fits
//   level v                   isosurface threshold
//   breathe lo hi seconds     sweep that threshold              |  breathe off
//   rock degrees period_seconds              |  rock off
// outlets: 0 cameras, 1 SSF shade params, 2 fluid.compute, 3 rod drawing, 4 isosurface
autowatch = 1;
outlets = 5;

var DT = 0.02;                   // matches "dt 0.02" sent to fluid.compute
var mode = "static", time = 0, angle = 0;
var speed = 15, radius = 9, height = 1, leg = 4;
var target = [0, -1, 0];
var rod = null, rocking = null, dancer = null, breath = null;
var BALL = 0.5, HAND = 1, handheight = -1.3, handat = null, roomhalf = 2;   // the hand has its own ghost
var back = 1;                                                  // how far back a narrow screen puts the camera
var glidetime = 0, from = null, blend = 1, blendtime = 1, shaking = 0;
// path keyframes: camera positions on a closed Catmull-Rom loop
var keys = [[0, 0, 9], [6.5, 2, 6], [5, 5, 3], [0, 7, 5], [-6, 2.5, 5.5], [-4, -0.5, 7.5]];

function cam(name, a, b, c, d) {
    if (name !== "static" && name !== "orbit" && name !== "path") return;
    start_glide();
    mode = name;
    time = 0;
    if (name === "orbit") {
        angle = d === undefined ? 0 : d * Math.PI / 180;
        speed = a === undefined ? 15 : a;
        radius = b === undefined ? 9 : b;
        height = c === undefined ? 1 : c;
    }
    if (name === "path") leg = a > 0 ? a : 4;
    send_camera();
}

// orbit coordinates of a view, relative to what it looks at
function around(p, t) {
    var x = p[0] - t[0], z = p[2] - t[2];
    return [Math.atan2(x, z), Math.sqrt(x * x + z * z), p[1] - t[1]];
}

// where the camera is now, part way through a glide or not
function pose() {
    var p = position(), t = target;
    if (blend < 1 && from) {
        var s = blend * blend * (3 - 2 * blend), a = around(from.p, from.t), b = around(p, t);
        var turn = b[0] - a[0];
        turn -= 2 * Math.PI * Math.round(turn / (2 * Math.PI));          // the short way round
        var yaw = a[0] + turn * s, r = a[1] + (b[1] - a[1]) * s, h = a[2] + (b[2] - a[2]) * s;
        t = [from.t[0] + (t[0] - from.t[0]) * s, from.t[1] + (t[1] - from.t[1]) * s, from.t[2] + (t[2] - from.t[2]) * s];
        p = [t[0] + r * Math.sin(yaw), t[1] + h, t[2] + r * Math.cos(yaw)];
    }
    return { p: p, t: t };
}

function start_glide() {
    if (glidetime > 0) {
        from = pose();
        blend = 0;
        blendtime = glidetime;
    } else
        blend = 1;
}

function glide(seconds) { glidetime = seconds > 0 ? seconds : 0; }

function view(spin, r, h, aimy, start) {
    var now = pose();
    start_glide();
    if (start !== undefined && start !== "keep")
        angle = start * Math.PI / 180;
    else if (mode !== "orbit")
        angle = around(now.p, now.t)[0];
    mode = "orbit";
    speed = spin;
    radius = Math.max(0.3, r);              // straight overhead has no "right" direction
    height = h;
    target = [0, aimy, 0];
    send_camera();
}

function path(seconds, aimy) {
    start_glide();
    if (mode !== "path") time = 0;
    mode = "path";
    leg = seconds > 0 ? seconds : 4;
    target = [0, aimy, 0];
    send_camera();
}

function lens(degrees) {
    var d = Math.max(10, Math.min(100, degrees));
    outlet(0, "lens_angle", d);
    outlet(1, "param", "tanhalf", Math.tan(d * Math.PI / 360));
}

function shake(amount) { shaking = amount > 0 ? amount : 0; send_camera(); }

function aspect(a) { if (a > 0) { back = Math.max(1, 0.75 / a); send_camera(); } }

function aim(x, y, z) { target = [x, y, z]; send_camera(); }

function stir(r, orbit, w, hidden) {
    if (r === "off" || !(r > 0)) {
        rod = null;
        outlet(2, "stirrer", "off");
        outlet(3, "enable", 0);
        return;
    }
    rod = { r: r, orbit: orbit === undefined ? 1.2 : orbit, w: w === undefined ? 1.5 : w, a: 0 };
    outlet(3, "enable", hidden ? 0 : 1);
    outlet(3, "scale", 2.5, r, r);
}

function rock(deg, period) {
    if (deg === "off" || !(deg > 0)) {
        if (rocking) outlet(2, "tilt", 0, 0, 9.81);
        rocking = null;
        return;
    }
    rocking = { deg: deg, period: period > 0 ? period : 3, t: 0 };
}

function dance(size, speed, height) {
    if (size === "off" || !(size > 0)) {
        if (dancer) outlet(2, "ghost", 0, "off");
        dancer = null;
        return;
    }
    dancer = { size: size, speed: speed === undefined ? 1 : speed, height: height === undefined ? -1.2 : height, a: 0 };
}

function hand(u, v) {
    if (u === "off") {
        if (handat) outlet(2, "ghost", HAND, "off");
        handat = null;
        return;
    }
    handat = [(u / 127 - 0.5) * 2 * roomhalf, (0.5 - v / 127) * 2 * roomhalf];
    hold();
}
// sent again every frame: a restart or a change of agitator clears all ghosts
function hold() {
    if (handat) outlet(2, "ghost", HAND, handat[0], Math.max(handheight, 0.1 - roomhalf), handat[1], BALL);
}

function lift(w) {
    handheight = -2.3 + 2.3 * w / 127;
    hold();
}

function room(half) { if (half > 0) roomhalf = half; }

function level(v) { outlet(4, "isolevel", v); }

function breathe(lo, hi, period) {
    breath = (lo === "off") ? null : { lo: lo, hi: hi, period: period > 0 ? period : 6, t: 0 };
}

function catmull(p0, p1, p2, p3, t) {
    var out = [], i;
    for (i = 0; i < 3; i++)
        out[i] = 0.5 * (2 * p1[i] + (p2[i] - p0[i]) * t + (2 * p0[i] - 5 * p1[i] + 4 * p2[i] - p3[i]) * t * t +
                        (3 * p1[i] - p0[i] - 3 * p2[i] + p3[i]) * t * t * t);
    return out;
}

function position() {
    if (mode === "orbit")
        return [target[0] + radius * Math.sin(angle), target[1] + height, target[2] + radius * Math.cos(angle)];
    if (mode === "path") {
        var s = time / leg, n = keys.length, i = Math.floor(s) % n;
        return catmull(keys[(i + n - 1) % n], keys[i], keys[(i + 1) % n], keys[(i + 2) % n], s - Math.floor(s));
    }
    return [0, 0, 9];
}

function unit(v) {
    var l = Math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]) || 1;
    return [v[0] / l, v[1] / l, v[2] / l];
}

// camera axes in world space, for a camera with world +y kept upright
function basis(pos, look) {
    var back = unit([pos[0] - look[0], pos[1] - look[1], pos[2] - look[2]]);
    var right = unit([back[2], 0, -back[0]]);                 // up x back
    var up = [back[1] * right[2] - back[2] * right[1], back[2] * right[0] - back[0] * right[2],
              back[0] * right[1] - back[1] * right[0]];       // back x right
    return { right: right, up: up, back: back };
}

function send_camera() {
    var now = pose(), p = now.p, look = now.t;
    if (shaking > 0) {
        var j = [Math.sin(11.3 * time) + Math.sin(23.7 * time + 1), Math.sin(13.1 * time + 2) + Math.sin(29.9 * time),
                 Math.sin(17.9 * time + 4) + Math.sin(31.3 * time + 3)];
        p = [p[0] + 0.02 * shaking * j[0], p[1] + 0.02 * shaking * j[1], p[2] + 0.02 * shaking * j[2]];
        look = [look[0] + 0.015 * shaking * j[2], look[1] + 0.015 * shaking * j[0], look[2]];
    }
    if (back > 1) p = [look[0] + (p[0] - look[0]) * back, look[1] + (p[1] - look[1]) * back, look[2] + (p[2] - look[2]) * back];
    var b = basis(p, look);
    outlet(1, "param", "camright", b.right[0], b.right[1], b.right[2]);
    outlet(1, "param", "camup", b.up[0], b.up[1], b.up[2]);
    outlet(1, "param", "camback", b.back[0], b.back[1], b.back[2]);
    outlet(0, "position", p[0], p[1], p[2]);
    outlet(0, "lookat", look[0], look[1], look[2]);
}

function bang() {
    time += DT;
    angle += speed * Math.PI / 180 * DT;
    if (blend < 1) blend = Math.min(1, blend + DT / blendtime);
    if (rod) {
        rod.a += rod.w * DT;
        var x = rod.orbit * Math.cos(rod.a), z = rod.orbit * Math.sin(rod.a);
        outlet(2, "stirrer", x, z, rod.r);
        outlet(3, "position", x, 0, z);
    }
    if (dancer) {
        dancer.a += dancer.speed * DT;
        var a = dancer.a, s = dancer.size;
        outlet(2, "ghost", 0, s * Math.sin(a), dancer.height + 0.7 * Math.sin(3 * a), s * Math.sin(2 * a) / 1.5, BALL);
    }
    hold();
    if (breath) {
        breath.t += DT;
        level(breath.lo + (breath.hi - breath.lo) * (0.5 - 0.5 * Math.cos(2 * Math.PI * breath.t / breath.period)));
    }
    if (rocking) {
        rocking.t += DT;
        outlet(2, "tilt", rocking.deg * Math.sin(2 * Math.PI * rocking.t / rocking.period), 0, 9.81);
    }
    send_camera();
}
