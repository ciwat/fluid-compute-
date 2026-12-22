// fc_builder.js: the scene builder for fluid_builder.maxpat. Holds the whole scene, the preset lists,
// randomizers, movement macros and the saved scenes. Camera, stirring rod, rocking and dancer are
// left to fc_director.js.
//   in : init | apply | restart | bang (one frame) | pick key index | dice key | ctl key value
//        keep name... | recall index | forget | modelfile slot path
//   out: destination followed by a message; the patch splits it with [route ...]
autowatch = 1;
outlets = 1;

var DT = 0.02, COUNT = 8000;
var data = { compounds: [], families: {}, first: [] };
var saved = {};           // name -> scene
var time = 0, ready = false, current = -1;   // current: scene menu row last recalled or saved
var SLOTS = ["A", "B", "C"];
var LOOKKEYS = ["r", "g", "b", "op", "metal", "rough", "glow"];

var FILLS = ["layers", "columns", "mixed", "core", "diagonal", "slabs", "sectors", "stripes", "checker"];
var MODELS = ["sphere", "pebble", "gem", "cube", "torus", "cylinder", "duck", "my model"];
var SHAPES = { "sphere": ["sphere", 10, 10], "pebble": ["sphere", 6, 5], "gem": ["sphere", 4, 3],
               "cube": ["cube", 4, 4], "torus": ["torus", 10, 8], "cylinder": ["cylinder", 8, 3] };
var SIZES = [["fine", 0.045], ["medium", 0.06], ["chunky", 0.08], ["huge", 0.105]];
var AGITATORS = ["none", "stir rod", "hidden stir", "dancer", "carousel", "wave maker", "plunger", "orbiting pair"];
var FORCES = ["none", "vortex", "heartbeat", "roaming well", "planet", "black hole"];
var GRAVITY = ["normal", "rocking", "ceiling flip", "bounce", "compass", "earthquake", "weightless", "low gravity"];
var POURS = ["none", "stream", "double stream", "rain", "fountain", "sweep", "drip"];
var BODIES = ["none", "ball", "box", "raft", "handful"];
var CAMERAS = [["still", "cam orbit 0 6 1.8"], ["slow orbit", "cam orbit 8 6 2"], ["fast orbit", "cam orbit 35 6 2.5"],
               ["top down", "cam orbit 6 2.5 6"], ["low angle", "cam orbit 10 6.5 0.3"], ["wide path", "cam path 5"],
               ["quick path", "cam path 2"]];
// opacity, level, rgb, blend index, depth test, wireframe
var ISOS = [["off", null], ["glass", [0.3, 0.5, 0.7, 0.85, 1.0, 0, 1, 0]], ["skin", [0.8, 0.5, 0.95, 0.6, 0.55, 0, 1, 0]],
            ["ghost", [0.35, 0.35, 0.8, 0.9, 1.0, 1, 0, 0]], ["neon", [0.6, 0.6, 0.2, 1.0, 0.7, 2, 0, 0]],
            ["ink", [0.7, 0.5, 0.2, 0.15, 0.5, 3, 1, 0]], ["cage", [0.8, 0.45, 0.4, 0.9, 1.0, 0, 1, 1]]];
var LOOKS = [["chrome", [0.75, 0.78, 0.82, 1, 1, 0.15, 0]], ["gold", [1, 0.77, 0.3, 1, 1, 0.2, 0]],
             ["copper", [0.95, 0.55, 0.38, 1, 1, 0.3, 0]], ["clear water", [0.15, 0.5, 0.95, 0.45, 0, 0.05, 0]],
             ["honey", [1, 0.62, 0.08, 0.92, 0, 0.12, 0.05]], ["olive oil", [0.72, 0.7, 0.15, 0.7, 0.1, 0.08, 0]],
             ["candy paint", [0.95, 0.12, 0.42, 1, 0.1, 0.25, 0]], ["matte chalk", [0.92, 0.9, 0.82, 1, 0, 0.9, 0]],
             ["obsidian", [0.05, 0.05, 0.08, 1, 0.3, 0.08, 0]], ["jade", [0.2, 0.7, 0.45, 0.85, 0, 0.2, 0.08]],
             ["pearl", [0.96, 0.92, 0.95, 1, 0.45, 0.3, 0.05]], ["toxic glow", [0.3, 1, 0.2, 1, 0, 0.4, 0.7]],
             ["ember", [1, 0.32, 0.05, 1, 0, 0.5, 0.6]], ["ultraviolet", [0.55, 0.2, 1, 0.9, 0, 0.3, 0.55]],
             ["milk", [0.97, 0.97, 0.94, 1, 0, 0.55, 0]], ["smoke glass", [0.45, 0.48, 0.52, 0.3, 0.2, 0.05, 0]]];

function defaults() {
    return { n: 3, fill: "layers", separation: 0.6, size: 1,
             fluids: [fluid(1.4, 150, 1, LOOKS[4][1], "sphere", "custom"), fluid(1.0, 20, 1, LOOKS[3][1], "duck", "custom"),
                      fluid(0.75, 40, 1, LOOKS[6][1], "cube", "custom")],
             agitator: 0, force: 0, gravity: 0, pour: 0, bodies: 0, camera: 1, iso: 0,
             isoCtl: [0.45, 0.5, 0.6, 0.75, 0.95, 0, 1, 0] };
}
function fluid(d, v, f, look, model, name) {
    return { name: name, density: d, viscosity: v, flow: f, look: look.slice(), model: model, liquid: 0, file: "" };
}
var scene = defaults();

// scenes that ship with the builder: name, fluids (compound family or look), then the macro choices by name
var BUILTIN = {
    "Lava lamp":      ["mixed", 2, ["oil", "syrup"], "none", "none", "normal", "none", "none", "slow orbit"],
    "Reactor core":   ["core", 3, ["metal", "glow", "water"], "none", "vortex", "weightless", "none", "none", "fast orbit"],
    "Candy storm":    ["sectors", 3, ["paint", "paint", "foam"], "stir rod", "none", "normal", "none", "none", "top down"],
    "Tar pit":        ["layers", 2, ["slurry", "syrup"], "plunger", "none", "normal", "none", "raft", "low angle"],
    "Deep sea":       ["layers", 3, ["gel", "water", "oil"], "wave maker", "none", "normal", "none", "none", "low angle"],
    "Alchemy":        ["checker", 3, ["metal", "glow", "oil"], "hidden stir", "heartbeat", "low gravity", "none", "none", "slow orbit"],
    "Monsoon":        ["layers", 3, ["water", "water", "oil"], "none", "none", "rocking", "rain", "none", "wide path"],
    "Zero-g bakery":  ["stripes", 3, ["syrup", "foam", "paint"], "none", "planet", "weightless", "none", "none", "slow orbit"],
    "Fountain court": ["slabs", 2, ["water", "gel"], "carousel", "none", "normal", "fountain", "ball", "slow orbit"],
    "Aftershock":     ["diagonal", 3, ["slurry", "paint", "water"], "none", "none", "earthquake", "none", "handful", "still"]
};

function here() { return this.patcher.filepath.replace(/[^\/]*$/, ""); }
function readtext(path) {
    var f = new File(path, "read"), s = "";
    if (!f.isopen) return null;
    while (f.position < f.eof) s += f.readstring(4000);
    f.close();
    return s;
}
function writetext(path, s) {
    var f = new File(path, "write");
    if (!f.isopen) { post("fc_builder: cannot write " + path + "\n"); return; }
    for (var i = 0; i < s.length; i += 4000) f.writestring(s.substr(i, 4000));
    f.eof = f.position;
    f.close();
}
function out() { outlet(0, Array.prototype.slice.call(arguments)); }
function choose(a) { return a[Math.floor(Math.random() * a.length)]; }
function rnd(a, b) { return a + (b - a) * Math.random(); }
function pickint(n) { return Math.floor(Math.random() * n); }
function names(list) { var r = [], i; for (i = 0; i < list.length; i++) r.push(typeof list[i] === "string" ? list[i] : list[i][0]); return r; }
function menu(dest, items) {
    out(dest, "clear");
    for (var i = 0; i < items.length; i++) out(dest, "append", items[i]);
}
function sceneNames() {
    var r = [], k;
    for (k in BUILTIN) r.push(k);
    for (k in saved) r.push(k);
    return r;
}

function init() {
    var s = readtext(here() + "fc_compounds.json");
    if (s) data = JSON.parse(s); else post("fc_builder: fc_compounds.json not found next to the patch\n");
    var u = readtext(here() + "fc_scenes.json");
    if (u) { try { saved = JSON.parse(u); } catch (e) { post("fc_builder: fc_scenes.json is damaged; not loaded\n"); } }
    var cn = names0(data.compounds), i;
    for (i = 0; i < 3; i++) {
        menu("mC" + i, cn);
        menu("mL" + i, names(LOOKS));
        menu("mM" + i, MODELS);
    }
    menu("mFill", FILLS); menu("mSize", names(SIZES)); menu("mAg", AGITATORS); menu("mFo", FORCES);
    menu("mGr", GRAVITY); menu("mPo", POURS); menu("mBo", BODIES); menu("mCam", names(CAMERAS));
    menu("mIso", names(ISOS)); menu("mN", ["one fluid", "two fluids", "three fluids"]);
    menu("mScene", sceneNames());
    ready = true;
    apply();
}
function names0(list) { var r = [], i; for (i = 0; i < list.length; i++) r.push(list[i].name); return r; }

// ---- sending the scene ------------------------------------------------------------------------
function sendFluid(k) {
    var f = scene.fluids[k];
    out("u" + k, f.density, f.viscosity, f.flow);
    out("lk" + k, f.look[0], f.look[1], f.look[2], f.look[3], f.look[4], f.look[5], f.look[6]);
    out("sf" + k, f.liquid);
    sendModel(k);
}
function sendModel(k) {
    var f = scene.fluids[k], slot = SLOTS[k];
    if (SHAPES[f.model]) {
        out("g" + k, "shape", SHAPES[f.model][0]);
        out("g" + k, "dim", SHAPES[f.model][1], SHAPES[f.model][2]);
        out("m" + k, "targetname", "shape_" + slot);
    } else {
        var file = f.model === "duck" ? "duck.dae" : f.file;
        if (!file) { post("fc_builder: fluid " + slot + " has no model file yet; use its load button\n"); return; }
        out("d" + k, "read", file);
        out("m" + k, "targetname", "model_" + slot);
    }
}
function showMenus() {
    var i, j;
    for (i = 0; i < 3; i++) {
        var f = scene.fluids[i];
        for (j = 0; j < data.compounds.length; j++) if (data.compounds[j].name === f.name) out("mC" + i, "set", j);
        out("mM" + i, "set", MODELS.indexOf(f.model));
    }
    out("mFill", "set", FILLS.indexOf(scene.fill)); out("mSize", "set", scene.size); out("mAg", "set", scene.agitator);
    out("mFo", "set", scene.force); out("mGr", "set", scene.gravity); out("mPo", "set", scene.pour);
    out("mBo", "set", scene.bodies); out("mCam", "set", scene.camera); out("mIso", "set", scene.iso);
    out("mN", "set", scene.n - 1);
}
// everything, without restarting the fluid
function sendLive() {
    var i;
    out("shade", "param", "nf", scene.n);
    for (i = 0; i < 3; i++) sendFluid(i);
    out("sep", scene.separation);
    sendMotion();
    sendCamera();
    sendIso();
    showMenus();
}
function sendPhases() {
    var i;
    out("fc", "phases", scene.n);
    for (i = 0; i < 3; i++) out("fc", "phase", i, scene.fluids[i].density, scene.fluids[i].viscosity, scene.fluids[i].flow);
    out("fc", "param", "separation", scene.separation);
}
function apply() {
    if (!ready) return;
    out("fc", "backend", "gpu"); out("fc", "dt", DT); out("fc", "param", "substeps", 6);
    out("fc", "bounds", -1.6, 1.6); out("fc", "shapes", 5);
    sendLive();
    restart();
}
function restart() {
    if (!ready) return;
    time = 0;
    sendPhases();
    out("fc", "fill", scene.fill);
    out("fc", "clearbodies");
    out("fc", "reset");
    out("fc", "objects", COUNT);
    out("fc", "param", "object_scale", SIZES[scene.size][1]);
    sendBodies();
}

// ---- movement macros --------------------------------------------------------------------------
function quiet() {  // stop every tool, so a new choice starts clean
    out("fc", "stirrer", "off"); out("fc", "ghost", "off"); out("fc", "pour", "off"); out("fc", "param", "pour_phase", -1);
    out("fc", "well", 0, 0, 0, 0, 1, 0); out("fc", "gravity", 0, -9.81, 0);
    out("dir", "stir", "off"); out("dir", "rock", "off"); out("dir", "dance", "off");
}
function sendMotion() {
    quiet();
    var a = AGITATORS[scene.agitator], g = GRAVITY[scene.gravity];
    if (a === "stir rod") out("dir", "stir", 0.25, 0.8, 1.6);
    if (a === "hidden stir") out("dir", "stir", 0.3, 0.8, 1.3, 1);
    if (a === "dancer") out("dir", "dance", 0.9, 1.4, -0.9);
    if (g === "rocking") out("dir", "rock", 18, 3.5);
    if (g === "weightless") out("fc", "gravity", 0, 0, 0);
    if (g === "low gravity") out("fc", "gravity", 0, -2.5, 0);
    if (FORCES[scene.force] === "planet") out("fc", "well", 0, -0.4, 0, 14, 0.7, 0.8);
    if (FORCES[scene.force] === "black hole") out("fc", "well", 0, -0.8, 0, 22, 0.3, 2.5);
    stepMacros(0);
}
function ghost(i, x, y, z, r) { out("fc", "ghost", i, x, y, z, r); }
function pour(x, y, z, vx, vy, vz, r) { out("fc", "pour", x, y, z, vx, vy, vz, r); }
function every(period) { return time === 0 || Math.floor(time / period) !== Math.floor((time - DT) / period); }

function stepMacros(t) {
    var a = AGITATORS[scene.agitator], f = FORCES[scene.force], g = GRAVITY[scene.gravity], p = POURS[scene.pour], i, q;
    if (a === "carousel")
        for (i = 0; i < 4; i++) { q = 1.1 * t + i * Math.PI / 2; ghost(1 + i, 0.95 * Math.cos(q), -1.15, 0.95 * Math.sin(q), 0.28); }
    if (a === "wave maker")
        for (i = 0; i < 4; i++) ghost(1 + i, -1.35 + 0.35 * Math.sin(2.6 * t), -1.25, -1.05 + 0.7 * i, 0.38);
    if (a === "plunger") ghost(1, 0, -0.55 - 0.85 * Math.abs(Math.sin(0.9 * t)), 0, 0.55);
    if (a === "orbiting pair")
        for (i = 0; i < 2; i++) { q = 1.7 * t + i * Math.PI; ghost(1 + i, 0.7 * Math.cos(q), -1.1 + 0.3 * Math.sin(2 * q), 0.7 * Math.sin(q), 0.35); }
    if (f === "vortex") out("fc", "well", 0, -1.2, 0, 7, 1.7, 3.5);
    if (f === "heartbeat") out("fc", "well", 0, -0.9, 0, 4 + 14 * Math.max(0, Math.pow(Math.sin(3.6 * t), 9)) - 6 * Math.max(0, Math.pow(Math.sin(3.6 * t - 0.8), 9)), 1.4, 0);
    if (f === "roaming well") out("fc", "well", 0.9 * Math.sin(0.7 * t), -0.6 + 0.5 * Math.sin(1.3 * t), 0.9 * Math.cos(0.9 * t), 12, 0.8, 1.2);
    if (g === "ceiling flip") out("fc", "gravity", 0, (t % 9) > 5 ? 9.81 : -9.81, 0);
    if (g === "bounce") out("fc", "gravity", 0, -9.81 * Math.cos(2.2 * t), 0);
    if (g === "compass") out("fc", "gravity", 6 * Math.cos(0.8 * t), -7, 6 * Math.sin(0.8 * t));
    if (g === "earthquake") out("fc", "gravity", rnd(-7, 7), -9.81 + rnd(-3, 3), rnd(-7, 7));
    var last = scene.n - 1;
    if (p === "stream") { out("fc", "param", "pour_phase", last); pour(-0.7, 1.3, 0, 0.8, -1.5, 0, 0.15); }
    if (p === "double stream") {
        var side = (Math.floor(t / 4) % 2) ? 1 : -1;
        out("fc", "param", "pour_phase", side < 0 ? 0 : last); pour(0.7 * side, 1.3, 0, -0.8 * side, -1.5, 0, 0.15);
    }
    if (p === "rain" && every(0.1)) { out("fc", "param", "pour_phase", last); pour(rnd(-1.2, 1.2), 1.4, rnd(-1.2, 1.2), 0, -3, 0, 0.09); }
    if (p === "fountain") { out("fc", "param", "pour_phase", -1); pour(0, -1.35, 0, 0.5 * Math.sin(3 * t), 5.5, 0.5 * Math.cos(3 * t), 0.14); }
    if (p === "sweep") { out("fc", "param", "pour_phase", Math.floor(t / 3) % scene.n); pour(1.1 * Math.sin(1.2 * t), 1.3, 0.6 * Math.sin(2.4 * t), 0, -2, 0, 0.14); }
    if (p === "drip") {
        out("fc", "param", "pour_phase", last);
        if ((t % 1.2) < 0.18) pour(0, 1.4, 0, 0, -1, 0, 0.16); else out("fc", "pour", "off");
    }
}
function bang() {
    if (!ready) return;
    time += DT;
    stepMacros(time);
}
function sendBodies() {
    var b = BODIES[scene.bodies];
    if (b === "ball") out("fc", "body", "sphere", 0.32, -0.4, 1.3, 0, 0.8, 3);
    if (b === "box") out("fc", "body", "box", 0.3, 0.22, 0.28, 0.4, 1.3, 0.2, 0.7, 4);
    if (b === "raft") out("fc", "body", "box", 0.6, 0.08, 0.5, 0, 1.2, 0, 0.45, 4);
    if (b === "handful") {
        out("fc", "body", "sphere", 0.2, -0.8, 1.3, -0.4, 1.4, 3);
        out("fc", "body", "sphere", 0.2, 0.7, 1.45, 0.5, 0.6, 3);
        out("fc", "body", "box", 0.18, 0.18, 0.18, 0, 1.2, -0.7, 0.5, 4);
        out("fc", "body", "box", 0.22, 0.12, 0.16, -0.5, 1.45, 0.7, 1.8, 4);
    }
}
function sendCamera() {
    var w = CAMERAS[scene.camera][1].split(" ");
    out("dir", "aim", 0, -0.6, 0);
    outlet(0, ["dir"].concat([w[0], w[1]], w.slice(2).map(Number)));
}
function sendIso() {
    var preset = ISOS[scene.iso][1], c = scene.isoCtl;
    out("isoA", c[0]); out("isoL", c[1]); out("isoR", c[2]); out("isoGn", c[3]); out("isoB", c[4]);
    out("blendm", c[5]); out("isoD", c[6]); out("isoW", c[7]);
    out("isoT", preset ? 1 : 0);
}

// ---- menus, dice and manual edits -------------------------------------------------------------
function useCompound(k, c) {
    var f = scene.fluids[k];
    f.name = c.name; f.density = c.density; f.viscosity = c.viscosity; f.flow = c.flow;
    f.look = c.look.slice(); f.model = c.model;
}
function set(key, i) {
    var k = Number(key.charAt(key.length - 1)), head = key.substr(0, key.length - 1);
    if (head === "compound") useCompound(k, data.compounds[i]);
    else if (head === "look") scene.fluids[k].look = LOOKS[i][1].slice();
    else if (head === "model") scene.fluids[k].model = MODELS[i];
    else if (key === "fill") scene.fill = FILLS[i];
    else if (key === "count") scene.n = i + 1;
    else if (key === "iso") { scene.iso = i; if (ISOS[i][1]) scene.isoCtl = ISOS[i][1].slice(); }
    else scene[key] = i;
}
function refresh(key) {
    var head = key.substr(0, key.length - 1), k = Number(key.charAt(key.length - 1));
    if (head === "compound" || head === "look") { sendFluid(k); out("fc", "phase", k, scene.fluids[k].density, scene.fluids[k].viscosity, scene.fluids[k].flow); }
    else if (head === "model") sendModel(k);
    else if (key === "fill") out("fc", "fill", scene.fill);
    else if (key === "count") { out("shade", "param", "nf", scene.n); sendPhases(); out("fc", "fill", scene.fill); sendMotion(); }
    else if (key === "size") out("fc", "param", "object_scale", SIZES[scene.size][1]);
    else if (key === "agitator" || key === "force" || key === "gravity" || key === "pour") sendMotion();
    else if (key === "bodies") restart();
    else if (key === "camera") sendCamera();
    else if (key === "iso") sendIso();
    showMenus();
}
function pick(key, i) { if (ready) { set(key, i); refresh(key); } }

var SIZEOF = { fill: FILLS, agitator: AGITATORS, force: FORCES, gravity: GRAVITY, pour: POURS, bodies: BODIES,
               camera: CAMERAS, iso: ISOS, size: SIZES };
function roll(key) {
    var head = key.substr(0, key.length - 1);
    if (head === "compound") return pickint(data.compounds.length);
    if (head === "look") return pickint(LOOKS.length);
    if (head === "model") return pickint(MODELS.length - 1);   // never "my model": it may not be loaded
    if (key === "count") return 1 + pickint(2);
    if (key === "size") return pickint(3);
    // calm choices come up more often, so random scenes stay readable
    if (key === "force" || key === "bodies" || key === "pour") return Math.random() < 0.6 ? 0 : 1 + pickint(SIZEOF[key].length - 1);
    if (key === "iso") return Math.random() < 0.65 ? 0 : 1 + pickint(ISOS.length - 1);
    return pickint(SIZEOF[key].length);
}
function rollScene() {
    var i;
    set("count", roll("count"));
    for (i = 0; i < 3; i++) set("compound" + i, roll("compound" + i));
    var keys = ["fill", "size", "agitator", "force", "gravity", "pour", "bodies", "camera", "iso"];
    for (i = 0; i < keys.length; i++) set(keys[i], roll(keys[i]));
    scene.separation = Math.round(rnd(0.2, 1.4) * 100) / 100;
}
// invent a compound that is in no list: a family's ranges, rolled afresh
function invent(k) {
    var kinds = [], n;
    for (n in data.families) kinds.push(n);
    var family = choose(kinds), r = data.families[family];
    function u(x) { return Math.round(rnd(x[0], x[1]) * 100) / 100; }
    var h = (rnd(r.hue[0], r.hue[1]) % 360) / 60, s = (family === "metal" || family === "foam") ? 0.15 : rnd(0.6, 0.95);
    var v = rnd(0.75, 1), c = v * s, x = c * (1 - Math.abs(h % 2 - 1)), m = v - c;
    var rgb = [[c, x, 0], [x, c, 0], [0, c, x], [0, x, c], [x, 0, c], [c, 0, x]][Math.floor(h) % 6];
    useCompound(k, { name: choose(data.first) + " " + choose(r.nouns) + "*", density: u(r.density),
        viscosity: Math.round(rnd(r.viscosity[0], r.viscosity[1])), flow: u(r.flow),
        look: [rgb[0] + m, rgb[1] + m, rgb[2] + m, u(r.opacity), u(r.metal), u(r.rough), u(r.glow)], model: choose(r.models) });
    post("invented " + scene.fluids[k].name + " (" + family + "): density " + scene.fluids[k].density + ", viscosity " +
         scene.fluids[k].viscosity + ", flow " + scene.fluids[k].flow + "\n");
}
function dice(key) {
    if (!ready) return;
    if (key === "all") { rollScene(); sendLive(); restart(); return; }
    if (key === "looks") { for (var i = 0; i < 3; i++) set("look" + i, roll("look" + i)); sendLive(); return; }
    if (key === "movement") {
        var keys = ["agitator", "force", "gravity", "pour", "camera"];
        for (i = 0; i < keys.length; i++) set(keys[i], roll(keys[i]));
        sendMotion(); sendCamera(); showMenus(); return;
    }
    if (key.substr(0, 6) === "invent") { var k = Number(key.charAt(6)); invent(k); refresh("compound" + k); return; }
    set(key, roll(key));
    refresh(key);
}
// a number box or toggle in the patch changed: keep the scene in step so it saves what you see
function ctl(key, value) {
    var k = Number(key.charAt(key.length - 1)), head = key.substr(0, key.length - 1);
    if (head === "density" || head === "viscosity" || head === "flow") scene.fluids[k][head] = value;
    else if (LOOKKEYS.indexOf(head) >= 0) scene.fluids[k].look[LOOKKEYS.indexOf(head)] = value;
    else if (head === "liquid") scene.fluids[k].liquid = value;
    else if (key === "separation") scene.separation = value;
    else {
        var iso = ["isoA", "isoL", "isoR", "isoGn", "isoB", "blendm", "isoD", "isoW"].indexOf(key);
        if (iso >= 0) scene.isoCtl[iso] = value;
    }
}
function modelfile() {
    var a = arrayfromargs(arguments), k = a.shift();
    scene.fluids[k].file = a.join(" ");
    scene.fluids[k].model = "my model";
    showMenus();
}

// ---- saved scenes -----------------------------------------------------------------------------
function copy(o) { return JSON.parse(JSON.stringify(o)); }
function keep() {
    var name = arrayfromargs(arguments).join(" ");
    if (!name || name === "text") return;
    if (BUILTIN[name]) { post("fc_builder: '" + name + "' is a built-in scene; choose another name\n"); return; }
    saved[name] = copy(scene);
    writetext(here() + "fc_scenes.json", JSON.stringify(saved));
    menu("mScene", sceneNames());
    current = sceneNames().indexOf(name);
    out("mScene", "set", current);
    post("saved scene: " + name + "\n");
}
function forget() {
    var name = sceneNames()[current];
    if (!saved[name]) { post("fc_builder: recall a scene you saved, then delete it\n"); return; }
    current = -1;
    delete saved[name];
    writetext(here() + "fc_scenes.json", JSON.stringify(saved));
    menu("mScene", sceneNames());
}
// a built-in scene picks a compound from each named family: a fresh variation every time
function builtin(b) {
    var i, j;
    scene = defaults();
    scene.fill = b[0]; scene.n = b[1];
    for (i = 0; i < b[2].length; i++) {
        var pool = [];
        for (j = 0; j < data.compounds.length; j++) if (data.compounds[j].family === b[2][i]) pool.push(data.compounds[j]);
        if (pool.length) useCompound(i, choose(pool));
    }
    scene.agitator = AGITATORS.indexOf(b[3]); scene.force = FORCES.indexOf(b[4]); scene.gravity = GRAVITY.indexOf(b[5]);
    scene.pour = POURS.indexOf(b[6]); scene.bodies = BODIES.indexOf(b[7]); scene.camera = names(CAMERAS).indexOf(b[8]);
}
function recall(i) {
    if (!ready) return;
    current = i;
    var name = sceneNames()[i];
    if (BUILTIN[name]) builtin(BUILTIN[name]);
    else if (saved[name]) scene = copy(saved[name]);
    else return;
    apply();
}
