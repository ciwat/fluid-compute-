// Screen shape for the fluid patches: sizes jit.world and the screen-space liquid buffers together.
//   preset i        choose from PRESETS          wide w / high h   custom output size
//   preview h       tallest window to open (the output keeps its full size inside a smaller window)
//   detail q        liquid surface resolution (1 = the usual 230k pixels)
//   full 0|1        fullscreen                   winsize w h       the window's size, from getsize
// Outlets: 0 jit.world, 1 full-size capture and filter buffers, 2 thickness buffer, 3 composite shader,
//          4 particle shaders, 5 fc_director.js, 6 status text
autowatch = 1;
outlets = 7;

var PRESETS = [[1280, 720], [1920, 1080], [1080, 1920], [1080, 1350], [1080, 1080], [1440, 1080],
               [1920, 1200], [2560, 1440], [3440, 1440], "custom", "follow window"];
var out_w = 1280, out_h = 720, maxhigh = 900, quality = 1, choice = 0;
var customw = 1080, customh = 1920, seen = "", poll = null;

function even(v) { return Math.max(64, 2 * Math.round(v / 2)); }

function buffers(w, h) {
    var a = w / h;
    var bh = even(Math.sqrt(230400 / a) * quality), bw = even(bh * a);
    outlet(5, "aspect", a);
    outlet(4, "param", "viewheight", bh);
    outlet(3, "param", "aspect", bw / bh);
    outlet(2, "dim", even(bw / 2), even(bh / 2));
    outlet(1, "dim", bw, bh);
    outlet(6, "set", w + " x " + h + ", liquid at " + bw + " x " + bh);
}

function apply() {
    if (PRESETS[choice] === "follow window") { seen = ""; return; }
    var w = out_w, h = out_h;
    var fit = Math.min(1, maxhigh / h, 1800 / w);
    outlet(0, "dim", w, h);                                  // what is rendered
    outlet(0, "size", Math.round(w * fit), Math.round(h * fit));   // what fits on the monitor
    buffers(w, h);
}

function preset(i) {
    if (i < 0 || i >= PRESETS.length) return;
    choice = i;
    if (poll) { poll.cancel(); poll = null; }
    if (PRESETS[i] === "custom") { out_w = customw; out_h = customh; }
    else if (PRESETS[i] === "follow window") {
        poll = new Task(function () { outlet(0, "getsize"); });
        poll.interval = 500;
        poll.repeat();
    }
    else { out_w = PRESETS[i][0]; out_h = PRESETS[i][1]; }
    apply();
}

function winsize(w, h) {
    if (PRESETS[choice] !== "follow window" || !(w > 0 && h > 0) || w + "x" + h === seen) return;
    seen = w + "x" + h;
    outlet(0, "dim", w, h);
    buffers(w, h);
}

function wide(w) { customw = even(Math.min(8192, w)); if (PRESETS[choice] === "custom") { out_w = customw; apply(); } }
function high(h) { customh = even(Math.min(8192, h)); if (PRESETS[choice] === "custom") { out_h = customh; apply(); } }
function preview(h) { maxhigh = Math.max(240, h); apply(); }
function detail(q) {
    quality = Math.max(0.25, Math.min(3, q));
    seen = "";
    if (PRESETS[choice] !== "follow window") buffers(out_w, out_h);
}
function full(v) { outlet(0, "fullscreen", v ? 1 : 0); }
