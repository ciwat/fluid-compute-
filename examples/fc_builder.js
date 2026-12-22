// fc_builder.js: the scene builder for fluid_builder.maxpat. Holds the whole scene, the preset lists,
// randomizers, movement macros, the timeline and the saved scenes. Camera motion, stirring rod,
// rocking and dancer are left to fc_director.js.
//   scene = what you set up (and save). live = what is playing, which timed events change.
//   A restart or loop puts live back to the scene.
//   in : init | apply | restart | bang (one frame) | pick key index | dice key | ctl key value
//        keep name... | recall index | forget | modelfile slot path
//   out: destination followed by a message; the patch splits it with [route ...]
autowatch = 1;
outlets = 1;
include("fc_props.js");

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
function view(spin, dist, height, more) {
    var c = { mode: "orbit", spin: spin, dist: dist, height: height, angle: 0, aim: -0.6, leg: 5, lens: 45, shake: 0 }, k;
    for (k in more) c[k] = more[k];
    return c;
}
function move(secs, from, to) { to.from = from; to.move = secs; return to; }
var CAMERAS = [["still", view(0, 6, 1.8)], ["slow orbit", view(8, 6, 2)], ["fast orbit", view(35, 6, 2.5)],
               ["top down", view(6, 2.5, 6)], ["low angle", view(10, 6.5, 0.3)],
               ["wide path", view(0, 7, 2, { mode: "path", leg: 5 })], ["quick path", view(0, 7, 2, { mode: "path", leg: 2 })],
               ["close up", view(5, 3.2, 1, { aim: -1.1, lens: 40 })], ["side on", view(0, 6, 0.4, { angle: 90, aim: -0.8 })],
               ["overhead spin", view(25, 0.6, 7, { aim: -1 })], ["handheld", view(3, 5, 1.2, { shake: 1 })],
               ["dolly in", move(9, view(4, 11, 3), view(4, 3.6, 1.1, { aim: -1 }))],
               ["pull back", move(9, view(6, 3, 0.8, { aim: -1 }), view(6, 9, 3))],
               ["crane up", move(10, view(8, 5.5, -0.2), view(8, 3, 6))],
               ["vertigo", move(8, view(0, 4.2, 0.8, { lens: 65 }), view(0, 9.5, 1.8, { lens: 29 }))]];
var DROPKEYS = { dx: "x", dz: "z", dlift: "lift", dsize: "size", dyaw: "yaw", dpitch: "pitch", droll: "roll", dspin: "spin", dfall: "fall", dphys: "physical", dweight: "weight" };
var CAMKEYS = { cdist: "dist", chgt: "height", cang: "angle", cspin: "spin", caim: "aim", clens: "lens", cshake: "shake" };

// timed events: what can happen, and the choices for each
var WHAT = ["pour", "agitator", "force", "gravity", "bodies", "camera", "isosurface", "re-deal", "drop object", "remove", "melt", "evaporate", "condense",
            "compound A", "compound B", "compound C", "look A", "look B", "look C"];
function choices(what) {
    if (what === "pour") return POURS;
    if (what === "agitator") return AGITATORS;
    if (what === "force") return FORCES;
    if (what === "gravity") return GRAVITY;
    if (what === "bodies") return ["clear"].concat(BODIES.slice(1));
    if (what === "camera") return ["this view"].concat(names(CAMERAS));
    if (what === "isosurface") return names(ISOS);
    if (what === "re-deal") return FILLS;
    if (what === "drop object") return OBJECTS;
    if (what === "remove" || what === "melt" || what === "evaporate") return ["last object", "all objects"];
    if (what === "condense") return ["rain back down"];
    if (what.substr(0, 8) === "compound") return names0(data.compounds);
    return names(LOOKS);
}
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
             isoCtl: [0.45, 0.5, 0.6, 0.75, 0.95, 0, 1, 0],
             cam: view(8, 6, 2), glide: 2, timeline: [], loop: 0, timed: 1, props: [] };
}
function fluid(d, v, f, look, model, name) {
    return { name: name, density: d, viscosity: v, flow: f, look: look.slice(), model: model, liquid: 0, file: "" };
}
var scene = defaults();
var live = null;          // what is playing now
var muted = 0;            // above zero while we are writing to the patch, so its echoes are ignored
var next = 0;             // first timeline event not yet fired
var recording = 0, frame = 0, evsel = -1;
var draft = { at: 5, what: 0, value: 0 };
// the dropper: what the next drop will be, and the objects now in the tank
var POOL = 24;
var dropper = { object: 0, x: 0, z: 0, lift: 0, size: 1, yaw: 0, pitch: 0, roll: 0, spin: 1, fall: 1, physical: 0, weight: 0.6 };
var tank = [];               // per placed object: { t, b, angle, speed, height, rest, landed }
var FLUIDONLY = 8, canStir = false, oldWarned = false;   // the external says which it is with each pose
var unheard = 0, noBodies = false;    // frames since the external answered "poses"
var vapourAlpha = 0.3, condensed = false;
var tags = 0, white = null, flipTex = 0, shown = [];    // shown: the texture each mesh slot holds
var loadedObj = null, objPath = "", objCache = {};
var meshes = [], picked = -1, dripping = false, opacity = 1, uid = 0;
var models = ["", "", ""];
// objects turning into fluid (into = 0..2) or vapour; the vapour is the fourth fluid
var VAPOUR = 3, effect = { into: 0, dur: 4, amount: 400 };
var melting = [], vaporous = false;   // last model sent to each fluid, so a loop does not reread files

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
    "Aftershock":     ["diagonal", 3, ["slurry", "paint", "water"], "none", "none", "earthquake", "none", "handful", "still"],
    "Lawn day":       ["layers", 2, ["paint", "water"], "none", "none", "normal", "none", "none", "slow orbit"],
    "Crying shame":   ["layers", 2, ["water", "syrup"], "none", "none", "normal", "none", "none", "slow orbit"],
    "Crystal well":   ["mixed", 3, ["metal", "glow", "water"], "none", "none", "low gravity", "none", "none", "fast orbit"],
    "Gardening":      ["layers", 2, ["slurry", "water"], "none", "none", "normal", "stream", "none", "slow orbit"]
};

function here() { return this.patcher.filepath.replace(/[^\/]*$/, ""); }
function readtext(path) {
    var f = new File(path, "read"), s = "";
    if (!f.isopen) return null;
    while (f.position < f.eof) {
        var at = f.position, piece = f.readstring(4000);
        if (!piece || f.position <= at) break;       // binary data can stall a text read
        s += piece;
    }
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
function out() { muted++; outlet(0, Array.prototype.slice.call(arguments)); muted--; }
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
    menu("mObj", OBJECTS);
    menu("mInto", ["fluid A", "fluid B", "fluid C"]);
    out("fxdur", "set", effect.dur); out("fxamt", "set", effect.amount);
    out("dweight", "set", dropper.weight);
    out("opv", "set", vapourAlpha);
    showDropper();
    menu("mWhat", WHAT); menu("mVal", choices(WHAT[draft.what])); out("eAt", "set", draft.at);
    ready = true;
    apply();
}
function names0(list) { var r = [], i; for (i = 0; i < list.length; i++) r.push(list[i].name); return r; }

// ---- sending the scene ------------------------------------------------------------------------
function sendLook(k, look) { out("lk" + k, look[0], look[1], look[2], look[3], look[4], look[5], look[6]); }
function sendFluid(k, f) {
    out("u" + k, f.density, f.viscosity, f.flow);
    sendLook(k, f.look);
    out("sf" + k, f.liquid);
    sendModel(k, f);
}
function sendModel(k, f) {
    var slot = SLOTS[k], file = f.model === "duck" ? "duck.dae" : f.file, key = f.model + " " + (SHAPES[f.model] ? "" : file);
    if (models[k] === key) return;
    if (SHAPES[f.model]) {
        out("g" + k, "shape", SHAPES[f.model][0]);
        out("g" + k, "dim", SHAPES[f.model][1], SHAPES[f.model][2]);
        out("m" + k, "targetname", "shape_" + slot);
    } else {
        if (!file) { post("fc_builder: fluid " + slot + " has no model file yet; use its load button\n"); return; }
        out("d" + k, "read", file);
        out("m" + k, "targetname", "model_" + slot);
    }
    models[k] = key;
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
function showCamera() {
    var k;
    for (k in CAMKEYS) out(k, "set", live.cam[CAMKEYS[k]]);
    out("cglide", "set", scene.glide);
}
function showTimeline() {
    var i, t = scene.timeline;
    out("mEv", "clear");
    for (i = 0; i < t.length; i++) out("mEv", "append", t[i].at.toFixed(1) + " s - " + t[i].what + " - " + t[i].value);
    out("eLoop", "set", scene.loop);
    out("eOn", "set", scene.timed);
    evsel = t.length ? 0 : -1;
}
function fresh() {      // live state as the scene describes it
    for (var i = 0; i < scene.props.length; i++) scene.props[i].id = ++uid;   // to find an object again after others melt
    return { agitator: scene.agitator, force: scene.force, gravity: scene.gravity, pour: scene.pour,
             iso: scene.iso, isoCtl: scene.isoCtl.slice(), cam: copy(scene.cam), props: copy(scene.props) };
}
// put everything back to the scene, without restarting the fluid
function sendLive() {
    var i;
    live = fresh();
    out("shade", "param", "nf", scene.n);
    for (i = 0; i < 3; i++) sendFluid(i, scene.fluids[i]);
    out("sep", scene.separation);
    sendMotion();
    sendCamera(0);
    sendIso();
    showMenus();
    showCamera();
    placeAll();
}
function sendPhases() {
    var i;
    out("fc", "phases", 4, scene.n);
    for (i = 0; i < 3; i++) out("fc", "phase", i, scene.fluids[i].density, scene.fluids[i].viscosity, scene.fluids[i].flow);
    vapour(vaporous ? "rising" : "idle");
    out("fc", "param", "separation", scene.separation);
}
function apply() {
    if (!ready) return;
    models = ["", "", ""];
    out("fc", "backend", "gpu"); out("fc", "dt", DT); out("fc", "param", "substeps", 24);  // a cap: only extreme settings need them
    out("fc", "bounds", -1.6, 1.6); out("fc", "shapes", 6);
    out("dir", "room", 1.6);
    shown = [];
    noBodies = false;
    canStir = false;
    oldWarned = false;
    showTimeline();
    restart();
}
function restart() {
    if (!ready) return;
    time = 0;
    next = 0;
    melting = [];
    vaporous = false;
    condensed = false;
    vapourColour();
    sendPhases();
    out("fc", "fill", scene.fill);
    tank = [];                        // the reset drops their bodies; they are made again with the scene
    out("fc", "clearbodies");
    out("fc", "reset");
    out("fc", "objects", COUNT);
    out("fc", "param", "object_scale", SIZES[scene.size][1]);
    sendLive();
    sendBodies(scene.bodies);
}

// ---- movement macros --------------------------------------------------------------------------
function sendAgitator() {
    var a = AGITATORS[live.agitator];
    out("fc", "stirrer", "off"); out("fc", "ghost", "off"); out("dir", "stir", "off"); out("dir", "dance", "off");
    if (a === "stir rod") out("dir", "stir", 0.25, 0.8, 1.6);
    if (a === "hidden stir") out("dir", "stir", 0.3, 0.8, 1.3, 1);
    if (a === "dancer") out("dir", "dance", 0.9, 1.4, -0.9);
}
function sendForce() {
    out("fc", "well", 0, 0, 0, 0, 1, 0);
    if (FORCES[live.force] === "planet") out("fc", "well", 0, -0.4, 0, 14, 0.7, 0.8);
    if (FORCES[live.force] === "black hole") out("fc", "well", 0, -0.8, 0, 22, 0.3, 2.5);
}
function sendGravity() {
    var g = GRAVITY[live.gravity];
    out("dir", "rock", "off"); out("fc", "gravity", 0, -9.81, 0);
    if (g === "rocking") out("dir", "rock", 18, 3.5);
    if (g === "weightless") out("fc", "gravity", 0, 0, 0);
    if (g === "low gravity") out("fc", "gravity", 0, -2.5, 0);
}
function sendPour() { out("fc", "pour", "off"); out("fc", "param", "pour_phase", -1); }
function sendMotion() {
    sendAgitator(); sendForce(); sendGravity(); sendPour();
    stepMacros(time);
}
function ghost(i, x, y, z, r) { out("fc", "ghost", i, x, y, z, r); }
function pour(x, y, z, vx, vy, vz, r) { out("fc", "pour", x, y, z, vx, vy, vz, r); }
function every(period) { return time === 0 || Math.floor(time / period) !== Math.floor((time - DT) / period); }

function stepMacros(t) {
    var a = AGITATORS[live.agitator], f = FORCES[live.force], g = GRAVITY[live.gravity], p = POURS[live.pour], i, q;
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
    if (scene.timed) {
        if (scene.loop > 0 && time >= scene.loop) { restart(); return; }
        while (next < scene.timeline.length && scene.timeline[next].at <= time) fire(scene.timeline[next++]);
    }
    stepMacros(time);
    stepObjects();
    if (++frame % 10 === 0) out("eClk", "set", Math.round(time * 10) / 10);
}
function sendBodies(n) {
    var b = BODIES[n];
    if (b === "ball") out("fc", "body", "sphere", 0.32, -0.4, 1.3, 0, 0.8, 4);
    if (b === "box") out("fc", "body", "box", 0.3, 0.22, 0.28, 0.4, 1.3, 0.2, 0.7, 5);
    if (b === "raft") out("fc", "body", "box", 0.6, 0.08, 0.5, 0, 1.2, 0, 0.45, 5);
    if (b === "handful") {
        out("fc", "body", "sphere", 0.2, -0.8, 1.3, -0.4, 1.4, 4);
        out("fc", "body", "sphere", 0.2, 0.7, 1.45, 0.5, 0.6, 4);
        out("fc", "body", "box", 0.18, 0.18, 0.18, 0, 1.2, -0.7, 0.5, 5);
        out("fc", "body", "box", 0.22, 0.12, 0.16, -0.5, 1.45, 0.7, 1.8, 5);
    }
}
function camView(c, secs, keep) {
    out("dir", "glide", secs);
    out("dir", "lens", c.lens);
    out("dir", "shake", c.shake);
    if (c.mode === "path") out("dir", "path", c.leg, c.aim);
    else out("dir", "view", c.spin, c.dist, c.height, c.aim, keep ? "keep" : c.angle);
}
// send live.cam; a moving shot cuts to its start, then glides to where it ends
function sendCamera(secs) {
    var c = live.cam;
    if (c.from) { camView(c.from, 0); camView(c, c.move, true); }
    else camView(c, secs);
}
function sendIso() {
    var c = live.isoCtl;
    out("isoA", c[0]); out("isoL", c[1]); out("isoR", c[2]); out("isoGn", c[3]); out("isoB", c[4]);
    out("blendm", c[5]); out("isoD", c[6]); out("isoW", c[7]);
    out("isoT", ISOS[live.iso][1] ? 1 : 0);
}

// ---- objects ----------------------------------------------------------------------------------
function readGlb(path) {
    var f = new File(path, "read");
    if (!f.isopen) return "cannot open it";
    function read(offset, count) {
        var out = [];
        f.position = offset;
        while (out.length < count) {
            var piece = f.readbytes(Math.min(4096, count - out.length));
            if (!piece || !piece.length) throw "the file ends early";
            out.push.apply(out, piece);
        }
        return out;
    }
    var def;
    try {
        def = parseGlb(read, f.eof);
        if (def.image) def.texture = saveImage(read, def.image, path);
    } catch (e) { def = String(e); }
    f.close();
    return def;
}
// Jitter reads images from files, so the texture is copied out of the GLB to beside the patch
function saveImage(read, image, path) {
    var name = path.replace(/^.*[\/\\]/, "").replace(/\.glb$/i, "").replace(/[^A-Za-z0-9_-]/g, "_");
    var to = here() + "fc_texture_" + name + image.ext, f = new File(to, "write"), done, i;
    if (!f.isopen) { post("fc_builder: cannot write " + to + "; the model loads without its texture\n"); return null; }
    for (done = 0; done < image.length; done += 4096) {
        var piece = read(image.offset + done, Math.min(4096, image.length - done));
        for (i = 0; i < piece.length; i++) piece[i] &= 255;
        f.writebytes(piece);
    }
    f.eof = f.position;
    f.close();
    return to;
}
function loadObj(path) {                       // a model for the dropper: .glb or .obj
    if (objCache[path] !== undefined) return objCache[path];
    var def = null, why = "only .glb and .obj files can be loaded";
    if (/\.glb$/i.test(path)) {
        def = readGlb(path);
        if (typeof def === "string") { why = def; def = null; }
    }
    else if (/\.obj$/i.test(path)) {
        var text = readtext(path);
        def = text ? parseObj(text) : null;
        why = "it needs faces, and at most 300000 triangles";
    }
    if (!def) post("fc_builder: cannot use " + path + " (" + why + ")\n");
    else post("fc_builder: loaded " + path + ": " + def.mesh.length / 3 + " triangles, " + def.parts.length + " collision boxes"
              + (def.texture ? (def.images > 1 ? ", one of its " + def.images + " textures" : ", textured") : ", no texture") + "\n");
    return (objCache[path] = def);
}
function primCount(extra) {
    var n = extra || 0, i;
    for (i = 0; i < tank.length; i++) n += tank[i].b.parts.length;
    return n;
}
// add one object to the tank; false if there is no room for it
function admit(t, fall) {
    var b = build(t, t.obj ? loadObj(t.obj) : null);
    if (!b) return false;
    if (tank.length >= POOL || primCount(b.parts.length) > MAXPRIMS) {
        post("fc_builder: no room for another " + t.shape + " (limit " + POOL + " objects, " + MAXPRIMS + " parts)\n");
        return false;
    }
    var rest = restingY(b, t), high = Math.max(rest, 1.5);
    var o = { t: t, b: b, angle: 0, scale: 1, sink: 0, speed: 0, height: fall ? high : rest, rest: rest, landed: !fall || high === rest,
              said: JSON.stringify(t), image: t.obj && objCache[t.obj] ? objCache[t.obj].texture : null };
    tank.push(o);
    if (t.physical && !noBodies) {
        o.landed = true;
        o.tag = ++tags;
        // a body is let go above the liquid, not inside it
        o.pose = { p: [t.x, fall ? Math.max(rest, Math.min(1.0, rest + 2.0)) : rest, t.z], q: [0, 0, 0, 1] };
        o.base = [0, 0, 0, 1];
        makeBody(o);
    }
    return true;
}
// ---- physical objects: rigid bodies in the external, drawn here --------------------------------
function moving(o) { return canStir && o.b.parts.some(function (p) { return p.spin; }); }
// the parts that do not turn make the floating body; the rest stir
function hull(o) {
    var still = o.b.parts.filter(function (p) { return !p.spin; }), i;
    if (still.length) return still;
    // nothing but moving parts: a small core along the axle to float on
    var a = o.b.axis, reach = 0, q = qfrom([0, 1, 0], a);
    for (i = 0; i < o.b.parts.length; i++) {
        var p = o.b.parts[i].pos, v = o.b.pivot;
        reach = Math.max(reach, Math.abs((p[0] - v[0]) * a[0] + (p[1] - v[1]) * a[1] + (p[2] - v[2]) * a[2]));
    }
    return [{ t: CAPSULE, pos: o.b.pivot, q: q, d: [0.14 * o.b.size, reach, 0], th: 0, spin: 0, pull: 0, swirl: 0 }];
}
function makeBody(o) {
    var core = { parts: hull(o), pivot: o.b.pivot, axis: o.b.axis, rate: 0 };
    var i, list = prims(core, [0, 0, 0], 0, [0, 0, 0], o.scale, o.base);
    for (i = 0; i < list.length; i++) toFc("bodypart", list[i].slice(0, 12));
    toFc("bodymake", [o.tag, Math.max(0.1, Math.min(20, o.t.weight || 0.6)), o.pose.p[0], o.pose.p[1], o.pose.p[2]]);
}
function toFc(name, numbers) { muted++; outlet(0, ["fc", name].concat(numbers)); muted--; }
function isBody(o) { return o.tag !== undefined && !o.frozen; }
// after the floating bodies are cleared, put the physical objects back as they were
function remakeBodies() {
    var i;
    for (i = 0; i < tank.length; i++) if (isBody(tank[i])) {
        tank[i].base = qmul(tank[i].pose.q, tank[i].base);
        tank[i].pose.q = [0, 0, 0, 1];
        makeBody(tank[i]);
    }
}
// the external's answer to "poses"
function pose(tag, x, y, z, qx, qy, qz, qw, version) {
    var i;
    unheard = 0;
    if (version >= 2) canStir = true;
    else if (!oldWarned) {
        oldWarned = true;
        post("fc_builder: this fluid.compute cannot stir with floating objects; replace it with the newest build\n");
    }
    for (i = 0; i < tank.length; i++) if (tank[i].tag === tag && !tank[i].frozen) {
        var was = tank[i].pose.p;
        tank[i].vel = [x, y, z].map(function (v, k) { return Math.max(-4, Math.min(4, (v - was[k]) / DT)); });
        tank[i].pose = { p: [x, y, z], q: [qx, qy, qz, qw] };
    }
}
// how an object that is not upright is turned
function attitude(o) { return o.frozen || (isBody(o) ? qmul(o.pose.q, o.base) : null); }
function turnTo(dest, q) {
    var w = Math.max(-1, Math.min(1, q[3])), s = Math.sqrt(1 - w * w);
    if (s < 1e-4) out(dest, "rotate", 0, 0, 1, 0);
    else out(dest, "rotate", 2 * Math.acos(w) * 180 / Math.PI, q[0] / s, q[1] / s, q[2] / s);
}
function sendPrims() {
    var i, j, n = 0;
    out("fc", "prim", "off");
    for (i = 0; i < tank.length; i++) {
        var o = tank[i], list, k;
        if (isBody(o)) {                       // only its moving parts, carried along by the body
            if (!moving(o)) continue;
            list = prims(o.b, o.pose.p, o.angle, o.vel || [0, 0, 0], o.scale, attitude(o));
            for (k = 0; k < list.length; k++) if (o.b.parts[k].spin) { list[k][0] += FLUIDONLY; outlet_prim(n++, list[k]); }
            continue;
        }
        list = prims(o.b, originOf(o), o.angle, [0, o.landed ? 0 : -o.speed, 0], o.scale, o.frozen);
        for (j = 0; j < list.length; j++) outlet_prim(n++, list[j]);
    }
}
function outlet_prim(i, numbers) { muted++; outlet(0, ["fc", "prim", i].concat(numbers)); muted--; }
function meshFor(dest, data, at, turn) {
    var n = data.length / 12, i;
    if (!n) { out(dest, "enable", 0); return; }
    var k = Number(dest.substr(2)) + (dest.charAt(1) === "s" ? POOL : 0);
    var m = meshes[k] || (meshes[k] = new JitterMatrix(12, "float32", n));
    m.dim = n;
    for (i = 0; i < n; i++) {
        var v = data.slice(12 * i, 12 * i + 12);
        v[11] = opacity;
        if (flipTex) v[4] = 1 - v[4];
        m.setcell1d.apply(m, [i].concat(v));
    }
    out(dest, "position", at[0], at[1], at[2]);
    out(dest, "rotate", turn, 0, 1, 0);
    out(dest, "jit_matrix", m.name);
    out(dest, "enable", 1);
}
// a melting object keeps its foot where it stands; an evaporating one shrinks in place
function originOf(o) {
    if (o.frozen || isBody(o)) return o.pose.p;
    return [o.t.x, o.height + o.sink * o.b.low * (1 - o.scale), o.t.z];
}
function moveMesh(k) {
    var o = tank[k], at = originOf(o), s = o.scale, q = attitude(o);
    out("om" + k, "position", at[0], at[1], at[2]);
    out("om" + k, "scale", s, s, s);
    if (q) turnTo("om" + k, q);
    if (o.b.turning.length) {
        var arm = q ? qrot(q, o.b.pivot) : o.b.pivot;
        out("os" + k, "position", at[0] + s * arm[0], at[1] + s * arm[1], at[2] + s * arm[2]);
        out("os" + k, "scale", s, s, s);
        if (q) turnTo("os" + k, isBody(o) && !moving(o) ? q : qmul(q, qaxis(o.b.axis, o.angle)));
        else out("os" + k, "rotate", o.angle * 180 / Math.PI % 360, o.b.axis[0], o.b.axis[1], o.b.axis[2]);
    }
}
// each mesh slot has a texture; plain objects get a white one
function texture(slot, file) {
    var want = file || "";
    if (shown[slot] === want) return;
    shown[slot] = want;
    if (file) out("tx" + slot, "read", file);
    else {
        if (!white) { white = new JitterMatrix(4, "char", 4, 4); white.setall(255); }
        out("tx" + slot, "jit_matrix", white.name);
    }
}
function drawTank() {
    var i;
    for (i = 0; i < POOL; i++) {
        var o = tank[i];
        if (!o) { out("om" + i, "enable", 0); out("os" + i, "enable", 0); continue; }
        texture(i, o.image);
        meshFor("om" + i, o.b.tris, [o.t.x, o.height, o.t.z], 0);
        meshFor("os" + i, o.b.turning, [o.t.x, o.height, o.t.z], 0);
        moveMesh(i);
    }
}
function showObjects() {
    var i;
    out("mPlaced", "clear");
    for (i = 0; i < tank.length; i++)
        out("mPlaced", "append", (i + 1) + ". " + tank[i].t.shape + " at " + tank[i].t.x.toFixed(1) + " " + tank[i].t.z.toFixed(1));
    picked = tank.length - 1;
    if (picked >= 0) out("mPlaced", "set", picked);
}
function refreshTank() { sendPrims(); drawTank(); showObjects(); if (dripping) { dripping = false; sendPour(); } }
// rebuild the tank from the live list (restart, recall): everything already landed
function placeAll() {
    var i, j, fitted = [], old = tank;
    tank = [];
    if (melting.length) sendPour();
    melting = [];
    for (i = 0; i < live.props.length; i++) {
        var t = live.props[i], kept = null;
        for (j = 0; j < old.length && !kept; j++)          // a floating object stays where it has got to
            if (old[j] && isBody(old[j]) && old[j].said === JSON.stringify(t)) { kept = old[j]; old[j] = null; }
        if (kept) { kept.t = t; tank.push(kept); fitted.push(t); }
        else if (admit(t, false)) fitted.push(t);
    }
    live.props = fitted;
    dropBodies(old);
    refreshTank();
}
// an external from before physical objects never answers: leave the objects static and say so once
function staticOnly() {
    var i;
    noBodies = true;
    unheard = 0;
    post("fc_builder: this fluid.compute does not support physical objects. Quit Max, replace fluid.compute.mxe64 "
         + "with the newest build, and remove any other copies from Max's search path.\n");
    for (i = 0; i < tank.length; i++) if (isBody(tank[i])) { tank[i].tag = undefined; tank[i].height = tank[i].rest; }
    sendPrims();
    drawTank();
}
function dropBodies(list) {
    var i;
    for (i = 0; i < list.length; i++) if (list[i] && isBody(list[i])) out("fc", "bodydrop", list[i].tag);
}
function dropObject(t, fall) {
    if (!admit(copy(t), fall)) return false;
    live.props.push(copy(t));
    refreshTank();
    return true;
}
// ---- melting, evaporating, condensing ----------------------------------------------------------
function vapour(state) {     // idle: weightless placeholder, rising, or raining back
    if (state === "rising") out("fc", "phase", VAPOUR, 0.45, 1, 1, -0.35);
    else if (state === "raining") out("fc", "phase", VAPOUR, 1.1, 5, 1, 1);
    else out("fc", "phase", VAPOUR, 1, 1, 1, 1);    // no particles yet
}
function vapourColour() {
    if (condensed) out("g3", "color", 0.65, 0.82, 1, Math.min(1, 2.5 * vapourAlpha));
    else out("g3", "color", 0.85, 0.92, 1, vapourAlpha);
}
function condense() {
    vaporous = false;
    vapour("raining");
    condensed = true;
    vapourColour();
}
// turn a placed object into `into` (0..2 a fluid, VAPOUR) over `secs`, releasing about `amount` particles
function dissolve(o, into, secs, amount) {
    var i;
    for (i = 0; i < melting.length; i++) if (melting[i].o === o) return;
    if (into !== VAPOUR) into = Math.min(into, scene.n - 1);
    else {
        if (!vaporous) { condensed = false; vapourColour(); }
        vaporous = true;
        vapour("rising");
    }
    if (isBody(o)) {                                     // it stops floating and dissolves where it is
        o.frozen = qmul(o.pose.q, o.base);
        out("fc", "bodydrop", o.tag);
    }
    o.sink = into === VAPOUR || o.frozen ? 0 : 1;
    o.landed = true;
    melting.push({ o: o, into: into, age: 0, secs: Math.max(0.1, secs), amount: Math.max(1, Math.min(8000, amount)) });
}
// pour from a random spot inside one of the melting objects, shrinking them as they go
function stepMelting() {
    var i, m, gone = false;
    if (!melting.length) return;
    for (i = 0; i < melting.length; i++) {
        m = melting[i];
        m.age += DT;
        m.o.scale = Math.max(0.2, 1 - 0.8 * m.age / m.secs);
    }
    m = melting[frame % melting.length];                     // one source a frame, taken in turn
    var o = m.o, part = o.b.parts[pickint(o.b.parts.length)], at = originOf(o);
    var up = m.into === VAPOUR, speed = up ? 1.0 : 0.8;
    var rate = m.amount * melting.length * DT / m.secs;      // particles this frame
    var spacing = 0.12, radius = Math.max(0.04, Math.min(1.5, Math.sqrt(rate * spacing * spacing * spacing / (Math.PI * speed * DT))));
    out("fc", "param", "pour_phase", m.into);
    var from = o.frozen ? qrot(o.frozen, part.pos) : part.pos;
    pour(at[0] + o.scale * from[0], at[1] + o.scale * from[1], at[2] + o.scale * from[2], 0, up ? speed : -speed, 0, radius);
    for (i = melting.length - 1; i >= 0; i--) {
        m = melting[i];
        if (m.age < m.secs) continue;
        var k = tank.indexOf(m.o);
        melting.splice(i, 1);
        if (k >= 0) { tank.splice(k, 1); live.props.splice(k, 1); gone = true; }
    }
    if (gone) { refreshTank(); if (!melting.length) sendPour(); }
    else {
        sendPrims();
        for (i = 0; i < tank.length; i++) moveMesh(i);
    }
}
function fx(cmd) {
    if (!ready) return;
    if (cmd === "condense") {
        if (recording) fire(addEvent(time, "condense", "rain back down")); else condense();
        return;
    }
    if (picked < 0 || picked >= tank.length) { post("fc_builder: drop an object first, then choose it under 'placed'\n"); return; }
    var into = cmd === "evaporate" ? VAPOUR : effect.into;
    if (recording) {
        var e = addEvent(time, cmd, "last object");
        e.index = picked;
        fire(e);
    }
    else dissolve(tank[picked], into, effect.dur, effect.amount);
}

// what the dropper controls describe
function sceneIndex(id) {
    for (var i = 0; i < scene.props.length; i++) if (scene.props[i].id === id) return i;
    return -1;
}
function described(shape) {
    var t = copy(dropper);
    delete t.object; delete t.fall;
    t.shape = shape || OBJECTS[dropper.object];
    if (t.shape === "loaded model") t.obj = objPath;
    return t;
}
function showDropper() {
    var k;
    for (k in DROPKEYS) out(k, "set", dropper[DROPKEYS[k]]);
    out("mObj", "set", dropper.object);
}
function prop(cmd) {
    if (!ready) return;
    var t = described();
    if (cmd === "drop") {
        if (t.shape === "loaded model" && !objPath) { post("fc_builder: load a model first\n"); return; }
        if (recording) { fire(addEvent(time, "drop object", t.shape)); return; }
        t.id = ++uid;
        if (dropObject(t, dropper.fall)) scene.props.push(copy(t));
    }
    else if (cmd === "move" && picked >= 0 && picked < tank.length) {
        t.shape = tank[picked].t.shape;
        if (tank[picked].t.obj) t.obj = tank[picked].t.obj;
        t.id = live.props[picked].id;
        live.props[picked] = t;
        if (sceneIndex(t.id) >= 0) scene.props[sceneIndex(t.id)] = copy(t);
        var keep = picked;
        placeAll();
        picked = keep; out("mPlaced", "set", keep);
    }
    else if (cmd === "remove" && picked >= 0 && picked < tank.length) {
        var si = sceneIndex(live.props[picked].id);
        live.props.splice(picked, 1);
        if (si >= 0) scene.props.splice(si, 1);
        placeAll();
    }
    else if (cmd === "clear") { live.props = []; scene.props = []; placeAll(); }
    else if (cmd === "roll") {
        rollObject();
        showDropper();
    }
}
function rollObject() {
    dropper.object = pickint(OBJECTS.length - 1);          // never the OBJ slot
    var d = LIBRARY[OBJECTS[dropper.object]];
    dropper.x = Math.round(rnd(-0.8, 0.8) * 10) / 10; dropper.z = Math.round(rnd(-0.8, 0.8) * 10) / 10;
    dropper.lift = d.lift || 0;
    dropper.size = Math.round(rnd(0.8, 1.3) * 10) / 10;
    dropper.yaw = 15 * pickint(24); dropper.pitch = 0; dropper.roll = 0; dropper.spin = 1;
}
function objfile() {
    var path = arrayfromargs(arguments).join(" ");
    delete objCache[path];
    if (!loadObj(path)) return;
    objPath = path;
    dropper.object = OBJECTS.length - 1;
    showDropper();
}
function propdrag(u, v) {
    dropper.x = Math.round((u / 127 * 3 - 1.5) * 20) / 20;
    dropper.z = Math.round((v / 127 * 3 - 1.5) * 20) / 20;
    out("dx", "set", dropper.x); out("dz", "set", dropper.z);
}
function stepObjects() {
    var i, falling = false, drips = [];
    for (i = 0; i < tank.length; i++) {
        var o = tank[i];
        if (!o.landed) {
            falling = true;
            o.speed += 9.81 * DT;
            o.height -= o.speed * DT;
            if (o.height <= o.rest) { o.height = o.rest; o.landed = true; }
        }
        if (o.b.emit && o.landed && !o.frozen && !isBody(o)) drips.push(o);
    }
    var floating = tank.filter(isBody).length > 0;
    if (floating) {
        unheard++;
        out("fc", "poses");            // answered through pose()
        if (unheard > 30) staticOnly();
    }
    stepMelting();                     // runs after the pour macros, so it wins the stream while it lasts
    if (falling || tank.some(function (o) { return isBody(o) && moving(o); })) sendPrims();   // prims carry the present spin angle, so resending keeps them in step
    for (i = 0; i < tank.length; i++) {
        tank[i].angle += tank[i].b.rate * DT;
        if (!tank[i].landed || tank[i].b.turning.length || falling || isBody(tank[i])) moveMesh(i);
    }
    // tear ducts drip and noses sneeze, unless a pour is already running
    if (drips.length && !melting.length && POURS[live.pour] === "none") {
        var e = drips[0].b.emit, which = Math.floor(time / e.every) % drips.length;
        o = drips[which]; e = o.b.emit;
        dripping = true;
        if (time % e.every < e.lasts) {
            var at = qrot(o.b.q, [e.at[0] * o.b.size, e.at[1] * o.b.size, e.at[2] * o.b.size]), dir = qrot(o.b.q, e.dir);
            out("fc", "param", "pour_phase", scene.n - 1);
            pour(o.t.x + at[0], o.height + at[1], o.t.z + at[2], dir[0] * e.speed, dir[1] * e.speed, dir[2] * e.speed, 0.09);
        } else out("fc", "pour", "off");
    }
}

// ---- timeline ---------------------------------------------------------------------------------
function fire(e) {
    var what = e.what, v = e.value, i = choices(what).indexOf(v), k = "ABC".indexOf(what.charAt(what.length - 1));
    if (i < 0) return;
    if (what === "pour") { live.pour = i; sendPour(); }
    else if (what === "agitator") { live.agitator = i; sendAgitator(); }
    else if (what === "force") { live.force = i; sendForce(); }
    else if (what === "gravity") { live.gravity = i; sendGravity(); }
    else if (what === "bodies") { if (i === 0) { out("fc", "clearbodies"); remakeBodies(); } else sendBodies(i); }
    else if (what === "camera") {
        live.cam = copy(i === 0 ? e.cam || scene.cam : CAMERAS[i - 1][1]);
        sendCamera(scene.glide);
        showCamera();
    }
    else if (what === "isosurface") { live.iso = i; if (ISOS[i][1]) live.isoCtl = ISOS[i][1].slice(); sendIso(); }
    else if (what === "re-deal") out("fc", "fill", v);
    else if (what === "condense") condense();
    else if (what === "melt" || what === "evaporate") {
        var p = e.effect || effect, into = what === "evaporate" ? VAPOUR : p.into, list = [];
        if (i === 1) list = tank.slice();
        else if (tank.length) list = [tank[e.index !== undefined && e.index < tank.length ? e.index : tank.length - 1]];
        for (var j = 0; j < list.length; j++) dissolve(list[j], into, p.dur, p.amount);
    }
    else if (what === "drop object") { if (e.prop) dropObject(e.prop, true); }
    else if (what === "remove") {
        if (i === 0) live.props.pop(); else live.props = [];
        placeAll();
    }
    else if (what.substr(0, 8) === "compound") {
        var c = data.compounds[i], old = scene.fluids[k];
        var f = { density: c.density, viscosity: c.viscosity, flow: c.flow, look: c.look, model: c.model,
                  liquid: old.liquid, file: old.file };
        sendFluid(k, f);
        out("fc", "phase", k, f.density, f.viscosity, f.flow);
    }
    else sendLook(k, LOOKS[i][1]);
}
function sortTimeline() {
    scene.timeline.sort(function (a, b) { return a.at - b.at; });
    next = 0;       // carry on from the present time; what is past stays fired
    while (next < scene.timeline.length && scene.timeline[next].at <= time) next++;
}
function addEvent(at, what, value) {
    var e = { at: Math.max(0, Math.round(at * 10) / 10), what: what, value: value };
    if (what === "drop object") e.prop = described(value);
    if (what === "melt" || what === "evaporate") e.effect = copy(effect);
    if (what === "camera" && value === "this view") { e.cam = copy(live.cam); delete e.cam.from; }
    scene.timeline.push(e);
    sortTimeline();
    showTimeline();
    out("mEv", "set", scene.timeline.indexOf(e));
    evsel = scene.timeline.indexOf(e);
    return e;
}
function event(cmd) {
    if (!ready) return;
    var what = WHAT[draft.what], value = choices(what)[draft.value];
    if (cmd === "add") addEvent(draft.at, what, value);
    else if (cmd === "now") addEvent(time, what, value);
    else if (cmd === "delete" && evsel >= 0 && evsel < scene.timeline.length) {
        scene.timeline.splice(evsel, 1); sortTimeline(); showTimeline();
    }
    else if (cmd === "clear") { scene.timeline = []; scene.loop = 0; next = 0; showTimeline(); sendLive(); }
    else if (cmd === "roll") { rollTimeline(); showTimeline(); restart(); }
}
// a handful of changes over 40 seconds; whatever is switched on is switched off again later
function rollTimeline() {
    var t = [], at = 3 + pickint(3);
    function push(when, what, value) { t.push({ at: when, what: what, value: value }); }
    function other(list) { return list[1 + pickint(list.length - 1)]; }
    while (at < 34) {
        var kind = choose(["pour", "force", "gravity", "camera", "camera", "agitator", "bodies", "compound"]);
        if (kind === "pour") { push(at, "pour", other(POURS)); push(at + 4, "pour", "none"); }
        else if (kind === "force") { push(at, "force", other(FORCES)); push(at + 5, "force", "none"); }
        else if (kind === "gravity") { push(at, "gravity", other(GRAVITY)); push(at + 4, "gravity", "normal"); }
        else if (kind === "camera") push(at, "camera", choose(names(CAMERAS)));
        else if (kind === "agitator") { push(at, "agitator", other(AGITATORS)); push(at + 5, "agitator", "none"); }
        else if (kind === "bodies") push(at, "bodies", other(BODIES));
        else push(at, "compound " + "ABC".charAt(pickint(scene.n)), choose(data.compounds).name);
        at += 5 + pickint(3);
    }
    t.sort(function (a, b) { return a.at - b.at; });
    scene.timeline = t; scene.loop = 40; scene.timed = 1;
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
    else if (key === "camera") { scene.camera = i; scene.cam = copy(CAMERAS[i][1]); }
    else scene[key] = i;
}
function refresh(key) {
    var head = key.substr(0, key.length - 1), k = Number(key.charAt(key.length - 1)), f;
    if (head === "compound" || head === "look") {
        f = scene.fluids[k];
        sendFluid(k, f);
        out("fc", "phase", k, f.density, f.viscosity, f.flow);
    }
    else if (head === "model") sendModel(k, scene.fluids[k]);
    else if (key === "fill") out("fc", "fill", scene.fill);
    else if (key === "count") { out("shade", "param", "nf", scene.n); sendPhases(); out("fc", "fill", scene.fill); sendPour(); }
    else if (key === "size") out("fc", "param", "object_scale", SIZES[scene.size][1]);
    else if (key === "agitator") { live.agitator = scene.agitator; sendAgitator(); }
    else if (key === "force") { live.force = scene.force; sendForce(); }
    else if (key === "gravity") { live.gravity = scene.gravity; sendGravity(); }
    else if (key === "pour") { live.pour = scene.pour; sendPour(); }
    else if (key === "bodies") restart();
    else if (key === "camera") { live.cam = copy(scene.cam); sendCamera(scene.glide); showCamera(); }
    else if (key === "iso") { live.iso = scene.iso; live.isoCtl = scene.isoCtl.slice(); sendIso(); }
    showMenus();
}
// the timeline name of a panel choice, or null if it cannot be timed
function eventFor(key, i) {
    var head = key.substr(0, key.length - 1), letter = "ABC".charAt(Number(key.charAt(key.length - 1)));
    if (head === "compound") return ["compound " + letter, data.compounds[i].name];
    if (head === "look") return ["look " + letter, LOOKS[i][0]];
    if (key === "agitator" || key === "force" || key === "gravity" || key === "pour") return [key, SIZEOF[key][i]];
    if (key === "bodies") return ["bodies", i === 0 ? "clear" : BODIES[i]];
    if (key === "camera") return ["camera", CAMERAS[i][0]];
    if (key === "iso") return ["isosurface", ISOS[i][0]];
    if (key === "fill") return ["re-deal", FILLS[i]];
    return null;
}
function pick(key, i) {
    if (!ready) return;
    if (key === "object") { dropper.object = i; dropper.lift = LIBRARY[OBJECTS[i]] ? LIBRARY[OBJECTS[i]].lift || 0 : 0; showDropper(); return; }
    if (key === "placed") { picked = i; return; }
    if (key === "into") { effect.into = i; return; }
    if (key === "what") { draft.what = i; draft.value = 0; menu("mVal", choices(WHAT[i])); return; }
    if (key === "value") { draft.value = i; return; }
    if (key === "event") { evsel = i; return; }
    var e = recording ? eventFor(key, i) : null;
    if (e) { fire(addEvent(time, e[0], e[1])); return; }   // recording leaves the scene itself alone
    set(key, i);
    refresh(key);
}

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
    if (key === "all") {
        rollScene(); scene.timeline = []; scene.loop = 0; showTimeline();
        scene.props = [];
        for (var n = pickint(3); n > 0; n--) { rollObject(); scene.props.push(described()); }
        showDropper(); restart(); return;
    }
    if (key === "looks") { for (var i = 0; i < 3; i++) { set("look" + i, roll("look" + i)); refresh("look" + i); } return; }
    if (key === "movement") {
        var keys = ["agitator", "force", "gravity", "pour", "camera"];
        for (i = 0; i < keys.length; i++) { set(keys[i], roll(keys[i])); refresh(keys[i]); }
        return;
    }
    if (key.substr(0, 6) === "invent") { var k = Number(key.charAt(6)); invent(k); refresh("compound" + k); return; }
    set(key, roll(key));
    refresh(key);
}
// a number box or toggle in the patch changed: keep the scene in step so it saves what you see
function ctl(key, value) {
    if (muted || !live) return;          // our own values echoing back from the patch
    if (DROPKEYS[key]) { dropper[DROPKEYS[key]] = key === "dsize" ? Math.max(0.1, Math.min(5, value)) : value; return; }
    if (key === "opv") { vapourAlpha = Math.max(0.02, Math.min(1, value)); vapourColour(); return; }
    if (key === "dflip") { flipTex = value ? 1 : 0; drawTank(); return; }
    if (key === "fxdur") { effect.dur = Math.max(0.1, value); return; }
    if (key === "fxamt") { effect.amount = Math.max(1, value); return; }
    if (key === "opacity") { opacity = Math.max(0.05, Math.min(1, value)); drawTank(); return; }
    if (CAMKEYS[key]) { camEdit(CAMKEYS[key], value); return; }
    if (key === "cglide") { scene.glide = Math.max(0, value); return; }
    if (key === "eAt") { draft.at = value; return; }
    if (key === "eLoop") { scene.loop = Math.max(0, value); return; }
    if (key === "eRec") { recording = value; return; }
    if (key === "eOn") { scene.timed = value; if (!value) sendLive(); else sortTimeline(); return; }
    var k = Number(key.charAt(key.length - 1)), head = key.substr(0, key.length - 1);
    if (head === "density" || head === "viscosity" || head === "flow") scene.fluids[k][head] = value;
    else if (LOOKKEYS.indexOf(head) >= 0) scene.fluids[k].look[LOOKKEYS.indexOf(head)] = value;
    else if (head === "liquid") scene.fluids[k].liquid = value;
    else if (key === "separation") scene.separation = value;
    else {
        var iso = ["isoA", "isoL", "isoR", "isoGn", "isoB", "blendm", "isoD", "isoW"].indexOf(key);
        if (iso >= 0) scene.isoCtl[iso] = live.isoCtl[iso] = value;
    }
}
// hand control of the camera: from here on it is a plain orbit you have set yourself
function camEdit(key, value) {
    var c = live.cam;
    delete c.from; delete c.move;
    c[key] = value;
    if (key !== "lens" && key !== "shake" && key !== "aim") c.mode = "orbit";
    scene.cam = copy(c);
    camView(c, 0, key !== "angle");
}
function camdrag(u, v) {
    if (!ready) return;
    live.cam.angle = Math.round(u / 127 * 360 - 180);
    live.cam.spin = 0;
    camEdit("height", Math.round(((127 - v) / 127 * 8 - 1) * 10) / 10);
    camEdit("angle", live.cam.angle);
    showCamera();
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
// scenes saved before the timeline and camera controls existed
function upgrade(s) {
    var d = defaults(), k;
    if (!s.cam) s.cam = copy(CAMERAS[s.camera || 0][1]);
    for (k in d) if (s[k] === undefined) s[k] = d[k];
    return s;
}
// objects in the tank of some built-in scenes: [shape, x, z, lift, size, yaw]
var TANKS = {
    "Lawn day":     [["lawnmower", 0.1, 0, 0, 1.5, 0]],
    "Crying shame": [["tear duct", 0.2, -0.2, 1.0, 1.4, 0], ["cup", -0.6, 0.3, 0, 1.0, 0]],
    "Crystal well": [["gravity crystal", 0, 0, 0.9, 1.1, 0]],
    "Gardening":    [["wheelbarrow", -0.5, 0.1, 0, 1.3, 20], ["water wheel", 0.8, -0.3, 0, 1.1, 0]]
};
// timed events for some of the built-in scenes: [loop, [seconds, what, value]...]
var SCRIPTS = {
    "Lava lamp":    [40, [12, "camera", "close up"], [26, "camera", "crane up"]],
    "Reactor core": [30, [6, "force", "heartbeat"], [12, "camera", "handheld"], [18, "force", "black hole"], [24, "force", "vortex"]],
    "Tar pit":      [30, [8, "bodies", "handful"], [10, "camera", "dolly in"], [20, "agitator", "stir rod"]],
    "Monsoon":      [36, [8, "camera", "low angle"], [14, "gravity", "normal"], [16, "pour", "none"], [20, "camera", "top down"],
                     [24, "pour", "rain"], [24, "gravity", "rocking"]],
    "Aftershock":   [24, [0, "gravity", "normal"], [5, "gravity", "earthquake"], [5, "camera", "handheld"], [11, "gravity", "normal"],
                     [12, "camera", "pull back"]]
};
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
    scene.pour = POURS.indexOf(b[6]); scene.bodies = BODIES.indexOf(b[7]);
    set("camera", names(CAMERAS).indexOf(b[8]));
}
function recall(i) {
    if (!ready) return;
    current = i;
    var name = sceneNames()[i];
    if (BUILTIN[name]) {
        builtin(BUILTIN[name]);
        var list = TANKS[name] || [];
        for (var k = 0; k < list.length; k++)
            scene.props.push({ shape: list[k][0], x: list[k][1], z: list[k][2], lift: list[k][3], size: list[k][4],
                               yaw: list[k][5], pitch: 0, roll: 0, spin: 1 });
        var script = SCRIPTS[name];
        if (script) {
            scene.loop = script[0];
            for (var j = 1; j < script.length; j++) scene.timeline.push({ at: script[j][0], what: script[j][1], value: script[j][2] });
        }
    }
    else if (saved[name]) scene = upgrade(copy(saved[name]));
    else return;
    apply();
}
