#!/usr/bin/env python3
"""Writes examples/fc_compounds.json (read by fc_builder.js) and docs/COMPOUNDS.md: invented fluids in families.
Values are chosen to look and behave differently in this solver; they are not measurements of real materials."""
import colorsys, json, pathlib, random

ROOT = pathlib.Path(__file__).resolve().parent.parent
# family: density, viscosity, flow index, opacity, metalness, roughness, glow (ranges), hues, models, name words
F = {
 "water":   ((0.9, 1.1), (8, 30),   (1.0, 1.0), (0.3, 0.6), (0, 0),    (0.02, 0.12), (0, 0),     (170, 225), ["sphere", "pebble"],
             ["Tide", "Spring", "Rain", "Lagoon", "Dew", "Brine", "Melt", "Shoal"]),
 "oil":     ((0.65, 0.85), (30, 90), (1.0, 1.0), (0.6, 0.85), (0, 0.15), (0.05, 0.15), (0, 0),   (30, 70),   ["sphere", "pebble"],
             ["Amber Oil", "Lamp Oil", "Seed Oil", "Balm", "Varnish", "Resin Thinner", "Essence", "Tincture"]),
 "syrup":   ((1.2, 1.5), (150, 300), (1.0, 1.0), (0.8, 0.97), (0, 0),    (0.08, 0.2),  (0, 0.08), (5, 50),    ["sphere", "torus"],
             ["Honey", "Molasses", "Nectar", "Treacle", "Caramel", "Sap", "Glaze", "Cordial"]),
 "paint":   ((1.0, 1.25), (80, 200), (0.4, 0.65), (1.0, 1.0), (0, 0.1),  (0.35, 0.6),  (0, 0),    (0, 360),   ["cube", "cylinder"],
             ["Gouache", "Enamel", "Lacquer", "Tempera", "Latex", "Pigment", "Dye", "Ink"]),
 "slurry":  ((1.1, 1.4), (30, 100),  (1.5, 1.9), (1.0, 1.0), (0, 0),     (0.6, 0.9),   (0, 0),    (20, 60),   ["cube", "gem"],
             ["Oobleck", "Starch", "Clay Slip", "Grout", "Wet Sand", "Plaster", "Mortar", "Paste"]),
 "metal":   ((1.55, 1.8), (15, 60),  (1.0, 1.0), (1.0, 1.0), (0.9, 1.0), (0.08, 0.3),  (0, 0),    (0, 360),   ["sphere", "gem"],
             ["Quicksilver", "Molten Brass", "Liquid Copper", "Gallium", "Chrome", "Solder", "Pewter", "Gold"]),
 "glow":    ((0.8, 1.2), (20, 80),   (0.8, 1.0), (0.8, 1.0), (0, 0),     (0.3, 0.5),   (0.4, 0.8), (60, 320), ["gem", "torus"],
             ["Plasma", "Lumen", "Ectoplasm", "Phosphor", "Aurora", "Ember", "Isotope", "Nectar Lamp"]),
 "foam":    ((0.6, 0.72), (60, 160), (0.7, 1.0), (0.85, 1.0), (0, 0),    (0.7, 0.95),  (0, 0.1),  (0, 360),   ["sphere", "torus"],
             ["Meringue", "Lather", "Soda Froth", "Mousse", "Cloud Milk", "Spume", "Whip", "Sea Foam"]),
 "gel":     ((0.95, 1.2), (120, 260), (0.6, 1.3), (0.35, 0.7), (0, 0.1), (0.05, 0.25), (0, 0.2),  (80, 340),  ["pebble", "duck"],
             ["Aspic", "Agar", "Slime", "Jelly", "Serum", "Mucilage", "Gelatin", "Ooze"]),
}
FIRST = ["Abyssal", "Saffron", "Cobalt", "Verdant", "Rose", "Obsidian", "Ivory", "Citrine", "Ultraviolet", "Copperleaf",
         "Midnight", "Coral", "Glacial", "Volcanic", "Orchid", "Lunar", "Solar", "Moss", "Vermilion", "Opaline"]


def make(family, rng, first, noun):
    d, v, f, op, mt, rg, gl, hue, models, _ = F[family]
    u = lambda r: round(rng.uniform(*r), 2)
    sat = 0.15 if family in ("metal", "foam") else rng.uniform(0.6, 0.95)
    rgb = colorsys.hsv_to_rgb((rng.uniform(*hue) % 360) / 360.0, sat, rng.uniform(0.75, 1.0))
    return {"name": f"{first} {noun}", "family": family, "density": u(d), "viscosity": round(rng.uniform(*v)), "flow": u(f),
            "look": [round(c, 2) for c in rgb] + [u(op), u(mt), u(rg), u(gl)], "model": rng.choice(models)}


def build(per_family=10, seed=2026):
    rng, out, used = random.Random(seed), [], set()
    for family, spec in F.items():
        for i in range(per_family):
            while True:
                first, noun = rng.choice(FIRST), spec[9][i % len(spec[9])]
                if f"{first} {noun}" not in used:
                    break
            used.add(f"{first} {noun}")
            out.append(make(family, rng, first, noun))
    return out


if __name__ == "__main__":
    compounds = build()
    ranges = {k: {"density": v[0], "viscosity": v[1], "flow": v[2], "opacity": v[3], "metal": v[4], "rough": v[5],
                  "glow": v[6], "hue": v[7], "models": v[8], "nouns": v[9]} for k, v in F.items()}
    (ROOT / "examples" / "fc_compounds.json").write_text(json.dumps({"compounds": compounds, "families": ranges, "first": FIRST}))
    md = ["# Generated compounds", "", "Invented fluids for the scene builder. The values are tuned for looks and behaviour in this",
          "solver, not measured from real materials. Density above 1 sinks; flow below 1 thins when stirred, above 1 thickens.", ""]
    for family in F:
        md += [f"## {family.title()}", "", "| Name | Density | Viscosity | Flow | Model |", "|---|---|---|---|---|"]
        md += [f"| {c['name']} | {c['density']} | {c['viscosity']} | {c['flow']} | {c['model']} |"
               for c in compounds if c["family"] == family] + [""]
    (ROOT / "docs").mkdir(exist_ok=True)
    (ROOT / "docs" / "COMPOUNDS.md").write_text("\n".join(md))
    print(len(compounds), "compounds")
