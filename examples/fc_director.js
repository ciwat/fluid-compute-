// fc_director.js: drives the camera (orbit / path), the stirring rod and tank rocking
// from one clock, and tells the screen-space shader where the camera is looking.
//   bang                      advance one frame (send before banging fluid.compute)
//   cam static|orbit [deg_per_s] [radius] [height]|path [seconds_per_leg]
//   aim x y z                 point the camera looks at
//   stir rod_radius orbit_radius rad_per_s [hidden]   |  stir off
//   dance size speed height   hidden sphere on a figure-eight   |  dance off
//   hand u v (0..127, XY pad) / lift w (0..127 height)          |  hand off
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
var BALL = 0.5, handheight = -1.3, handat = null;
// path keyframes: camera positions on a closed Catmull-Rom loop
var keys = [[0, 0, 9], [6.5, 2, 6], [5, 5, 3], [0, 7, 5], [-6, 2.5, 5.5], [-4, -0.5, 7.5]];

function cam(name, a, b, c) {
    if (name !== "static" && name !== "orbit" && name !== "path") return;
    mode = name;
    time = 0;
    if (name === "orbit") {
        angle = 0;
        speed = a === undefined ? 15 : a;
        radius = b === undefined ? 9 : b;
        height = c === undefined ? 1 : c;
    }
    if (name === "path") leg = a > 0 ? a : 4;
    send_camera();
}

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
        if (handat) outlet(2, "ghost", 0, "off");
        handat = null;
        return;
    }
    dance("off");
    handat = [(u / 127 - 0.5) * 4, (0.5 - v / 127) * 4];
    outlet(2, "ghost", 0, handat[0], handheight, handat[1], BALL);
}

function lift(w) {
    handheight = -2.3 + 2.3 * w / 127;
    if (handat) outlet(2, "ghost", 0, handat[0], handheight, handat[1], BALL);
}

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
function basis(pos) {
    var back = unit([pos[0] - target[0], pos[1] - target[1], pos[2] - target[2]]);
    var right = unit([back[2], 0, -back[0]]);                 // up x back
    var up = [back[1] * right[2] - back[2] * right[1], back[2] * right[0] - back[0] * right[2],
              back[0] * right[1] - back[1] * right[0]];       // back x right
    return { right: right, up: up, back: back };
}

function send_camera() {
    var p = position(), b = basis(p);
    outlet(1, "param", "camright", b.right[0], b.right[1], b.right[2]);
    outlet(1, "param", "camup", b.up[0], b.up[1], b.up[2]);
    outlet(1, "param", "camback", b.back[0], b.back[1], b.back[2]);
    outlet(0, "position", p[0], p[1], p[2]);
    outlet(0, "lookat", target[0], target[1], target[2]);
}

function bang() {
    time += DT;
    angle += speed * Math.PI / 180 * DT;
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
