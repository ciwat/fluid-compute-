"""Shared post-processing for the generated .maxpat files.

explicit_multiple: jit.gl.multiple has only two inlets unless its second argument
says otherwise, so scale wired to a third inlet never arrived. Send every instance
matrix to the left inlet as a named message (position_matrix NAME, ...) instead.

Run directly to apply it to a hand-kept patch:  python3 tools/patch_fixes.py FILE.maxpat
"""
import json, sys

ATTR = ("position_matrix", "rotate_matrix", "scale_matrix")


def explicit_multiple(patcher):
    boxes, lines = patcher["boxes"], patcher["lines"]
    text = {b["box"]["id"]: b["box"].get("text", "") for b in boxes}
    mults = {i for i, t in text.items() if t.startswith("jit.gl.multiple")}
    x = max(b["box"]["patching_rect"][0] + b["box"]["patching_rect"][2] for b in boxes) + 30
    made, keep, new = {}, [], []

    def add(bid, label, rect, outlets):
        boxes.append({"box": {"id": bid, "maxclass": "newobj", "text": label, "patching_rect": rect,
                              "numinlets": 1, "numoutlets": outlets, "outlettype": [""] * outlets}})

    def line(a, ao, b, bi):
        new.append({"patchline": {"source": [a, ao], "destination": [b, bi]}})

    for ln in lines:
        (src, so), (dst, di) = ln["patchline"]["source"], ln["patchline"]["destination"]
        if dst not in mults or not text[src].startswith(("route ", "fluid.compute")):
            keep.append(ln)
            continue
        key = (src, so, di)
        if key not in made:
            n = len(made)
            y = 20 + 26 * n
            add(f"xr{n}", "route jit_matrix", [x, y, 100, 22], 2)
            add(f"xp{n}", "prepend " + ATTR[di], [x + 110, y, 140, 22], 1)
            line(src, so, f"xr{n}", 0)
            line(f"xr{n}", 0, f"xp{n}", 0)
            made[key] = f"xp{n}"
        line(made[key], 0, dst, 0)
    patcher["lines"][:] = keep + new


def quiet_status(patcher):
    """Keep fluid.compute's per-frame "emitted N" status out of the Max window."""
    boxes, lines = patcher["boxes"], patcher["lines"]
    text = {b["box"]["id"]: b["box"].get("text", "") for b in boxes}
    x = max(b["box"]["patching_rect"][0] + b["box"]["patching_rect"][2] for b in boxes) + 30
    n = 0
    for ln in list(lines):
        src, dst = ln["patchline"]["source"], ln["patchline"]["destination"]
        if not (text[src[0]].startswith("fluid.compute") and text[dst[0]].startswith("print")):
            continue
        bid = f"quiet{n}"
        boxes.append({"box": {"id": bid, "maxclass": "newobj", "text": "route emitted", "patching_rect": [x + 280, 20 + 26 * n, 90, 22],
                              "numinlets": 1, "numoutlets": 2, "outlettype": ["", ""]}})
        lines.remove(ln)
        lines.append({"patchline": {"source": src, "destination": [bid, 0]}})
        lines.append({"patchline": {"source": [bid, 1], "destination": dst}})
        n += 1


if __name__ == "__main__":
    for path in sys.argv[1:]:
        d = json.load(open(path))
        explicit_multiple(d["patcher"])
        quiet_status(d["patcher"])
        with open(path, "w") as f:
            json.dump(d, f, indent=1)
            f.write("\n")
        print("updated", path)
