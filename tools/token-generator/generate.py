#!/usr/bin/env python3
"""Resolve a product's token stack into the token files the Player and the validator read.

Usage (from the repo root):
    python3 tools/token-generator/generate.py [product] [token folder] [--mode dark]
    python3 tools/token-generator/generate.py --brand brand/skytrack-brand-tokens.json --out <file> [--mode dark]

The product (default kinsense) names its token stack in its product.json, under "tokenSource":
the folder under "../DS Token repo", the brand file, and override files delivered there. Light
mode unless --mode names another mode of color-mode.json (dark). Colours, spacing, radius, text
styles. The Swift fallback is written for KinSense light only.
Writes:
    design-system/products/<product>/generated/tokens-<mode>.json   (what the Player reads per product)
    tools/token-generator/out/resolved-<product>-<mode>.json   (the validator's fallback)
    tools/token-generator/out/report[-<product>][-<mode>].md   (KinSense light: report.md)
    player/Player/Player/Generated/Tokens.swift   (the Player's fallback values; KinSense light only)
"""
import json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT_DIR = os.path.join(HERE, "out")
SWIFT_OUT = os.path.join(REPO, "player", "Player", "Player", "Generated", "Tokens.swift")

_args = sys.argv[1:]
_MODE_ARG = None
if "--mode" in _args:
    _i = _args.index("--mode")
    _MODE_ARG = _args[_i + 1]
    del _args[_i:_i + 2]
# --brand <file> resolves a brand of the token repo that no product here uses (default, skytrack,
# shieldnet), with no overrides, and writes only to --out <file>: no product folder, no Swift, no
# report. Used by export-specs.py for the specs published to headless-design-system.
_BRAND_ARG = _OUT_ARG = None
for _flag in ("--brand", "--out"):
    if _flag in _args:
        _i = _args.index(_flag)
        if _flag == "--brand":
            _BRAND_ARG = _args[_i + 1]
        else:
            _OUT_ARG = _args[_i + 1]
        del _args[_i:_i + 2]
if _BRAND_ARG and not _OUT_ARG:
    sys.exit("--brand needs --out <file>")
PRODUCT = _args[0] if _args and not os.path.isdir(_args[0]) else "kinsense"
_folder = [a for a in _args if os.path.isdir(a)]
if _BRAND_ARG:
    PRODUCT = "brand"
    SOURCE = {"repo": "headless", "brand": _BRAND_ARG, "overrides": []}
else:
    SOURCE = json.load(open(os.path.join(REPO, "design-system", "products", PRODUCT, "product.json"))).get("tokenSource", {})
ROOT = _folder[0] if _folder else os.path.join(REPO, "..", "DS Token repo", SOURCE.get("repo", "headless"))

# The product's stack. DS files are locked; overrides belong to the product.
BRAND = SOURCE.get("brand", "brand/strazee-brand-tokens.json")
OVERRIDES = SOURCE.get("overrides", [])                 # delivered in the token repo, belong to the product
PRODUCT_OVERRIDES = [] if _BRAND_ARG else [f"design-system/products/{PRODUCT}/overrides/tokens.json"]   # in this repo
MODE = _MODE_ARG or SOURCE.get("mode", "light")

# Rules for references the token repo leaves undefined.
GENERATOR_RULES = {"font.family.subheading": "font.family.heading"}


def load(name):
    text = open(os.path.join(ROOT, name)).read()
    return json.loads(text) if text.strip() else {}


def merge(base, over):
    """Apply an override by key. Later wins."""
    for key, value in over.items():
        if isinstance(value, dict) and isinstance(base.get(key), dict):
            merge(base[key], value)
        else:
            base[key] = value
    return base


def flat(node, prefix=""):
    if not isinstance(node, dict):
        return {prefix: node}
    out = {}
    for key, value in node.items():
        out.update(flat(value, f"{prefix}.{key}" if prefix else key))
    return out


# ---- load the stack -------------------------------------------------------
primitive_tree = {"primitive": load("primitive.json").get("primitive", {})}
applied = []
for name in OVERRIDES:
    over = load(name)
    for key in flat(over):
        applied.append(f"{name}: {key}")
    merge(primitive_tree, over)

TYPO = load("typography.json")["typography"]

# Product overrides in this repo. The top-level key says which layer they change:
# "primitive" -> primitives; "font", "color", "unit" -> the brand layer; "typography" -> text styles.
brand_tree = load(BRAND)
for name in PRODUCT_OVERRIDES:
    path = os.path.join(REPO, name)
    if not os.path.exists(path):
        continue
    over = json.load(open(path))
    for key in flat(over):
        applied.append(f"{name}: {key}")
    for root, value in over.items():
        if root == "primitive":
            merge(primitive_tree, {"primitive": value})
        elif root in ("font", "color", "unit"):
            merge(brand_tree, {root: value})
        elif root == "typography":
            merge(TYPO, value)

PRIM = flat(primitive_tree["primitive"])          # color.black.a5, unit.spacing.12 ...
BRAND_T = flat(brand_tree)                        # font.*, color.*, unit.*
MODE_T = flat(load("color-mode.json")["color-mode"][MODE])   # sem.*, comp.*
SCALE = flat(load("text-scale.json")["text-scale"])          # text.size.*, text.line-height.*

problems = []

# ---- value grammar --------------------------------------------------------
HEX = re.compile(r"^#([0-9A-Fa-f]{6})([0-9A-Fa-f]{2})?$")
WITH_ALPHA = re.compile(r"^(.+?),\s*([0-9.]+)$")
PX = re.compile(r"^(-?[0-9.]+)px$")
NUM = re.compile(r"^-?[0-9.]+$")
PCT = re.compile(r"^(-?[0-9.]+)%$")


def lookup(ref, current_key, layer):
    """Find a reference. A brand key may point at a primitive with the same path."""
    ref = GENERATOR_RULES.get(ref, ref)
    if layer in ("mode", "component") and ref in MODE_T:
        return MODE_T[ref], ref, "mode"
    if ref in BRAND_T and not (layer == "brand" and ref == current_key):
        return BRAND_T[ref], ref, "brand"
    if ref in PRIM:
        return PRIM[ref], ref, "primitive"
    if ref in SCALE:
        return SCALE[ref], ref, "scale"
    return None, ref, None


def colour(value, key="", layer="mode", depth=0):
    """Return (r, g, b, a) in 0..1, or None."""
    if depth > 12 or not isinstance(value, str) or value == "":
        return None
    value = value.strip()
    m = WITH_ALPHA.match(value)
    if m:
        base = colour(m.group(1), key, layer, depth + 1)
        if base is None:
            return None
        return (base[0], base[1], base[2], base[3] * float(m.group(2)))
    m = HEX.match(value)
    if m:
        h = m.group(1)
        a = int(m.group(2), 16) / 255 if m.group(2) else 1.0
        return (int(h[0:2], 16) / 255, int(h[2:4], 16) / 255, int(h[4:6], 16) / 255, a)
    found, ref, where = lookup(value, key, layer)
    if found is None:
        problems.append(f"unresolved colour reference `{value}` at `{key}`")
        return None
    return colour(found, ref, where, depth + 1)


def number(value, key="", layer="brand", depth=0):
    """Return a float in points, or None."""
    if depth > 12 or not isinstance(value, str) or value == "":
        return None
    value = value.strip()
    m = PX.match(value)
    if m:
        return float(m.group(1))
    if NUM.match(value):
        return float(value)
    found, ref, where = lookup(value, key, layer)
    if found is None:
        problems.append(f"unresolved number reference `{value}` at `{key}`")
        return None
    return number(found, ref, where, depth + 1)


def text(value, key=""):
    found, ref, where = lookup(value, key, "brand")
    if found is None:
        return value if "." not in value else None
    return found


# ---- resolve --------------------------------------------------------------
sem = {}
for key, value in MODE_T.items():
    if key.startswith("sem."):
        c = colour(value, key, "mode")
        if c is not None:
            sem[key] = c

# Component colours of the colour mode (comp.nav.fill ...): only in the JSON file the Player
# reads, not in the compiled fallback. Some do not resolve to a colour; those are left out.
comp = {}
_before = len(problems)
for key, value in MODE_T.items():
    if key.startswith("comp."):
        c = colour(value, key, "mode")
        if c is not None:
            comp[key] = c
del problems[_before:]

ramps = {}
for key, value in BRAND_T.items():
    parts = key.split(".")
    if parts[0] == "color" and len(parts) == 3 and parts[2].isdigit():
        c = colour(value, key, "brand")
        if c is not None:
            ramps[key] = c

# The primitive palette (color.yellow.500, color.white.a80, ...): Figma layers bind to these
# directly too (chart bars, translucent cards). A brand ramp of the same name wins.
palette = {}
for key, value in PRIM.items():
    if key.startswith("color.") and key not in ramps:
        c = colour(value, key, "primitive")
        if c is not None:
            palette[key] = c

spacing = {k.split(".")[-1]: number(v) for k, v in PRIM.items() if k.startswith("unit.spacing.")}
radius = {k[len("unit.border.radius."):]: number(v) for k, v in PRIM.items() if k.startswith("unit.border.radius.")}

styles = {}


def walk_styles(node, path):
    if isinstance(node, dict) and "font-size" in node:
        name = ".".join(path)
        family = text(node.get("font-family", ""), name)
        size = number(node.get("font-size", ""), name)
        line = number(node.get("line-height", ""), name) if node.get("line-height") else None
        spacing_raw = node.get("letter-spacing")
        tracking = 0.0
        if spacing_raw:
            raw = text(spacing_raw, name) or spacing_raw
            m = PCT.match(str(raw))
            if m and size:
                tracking = size * float(m.group(1)) / 100
            elif NUM.match(str(raw)):
                tracking = float(raw)
        weight = None
        if node.get("font-weight"):
            w = text(node["font-weight"], name)
            weight = int(w) if w and NUM.match(str(w)) else None
        if family is None or size is None:
            problems.append(f"text style `{name}` could not be resolved")
            return
        styles[name] = {"family": family, "size": size, "lineHeight": line, "tracking": round(tracking, 3), "weight": weight}
    elif isinstance(node, dict):
        for k, v in node.items():
            walk_styles(v, path + [k])


walk_styles(TYPO, [])

# ---- checks against Figma (values read from the map screen on 2026-12-02) --
def hex8(c):
    return "#" + "".join(f"{round(x * 255):02x}" for x in c[:3]) + (f"{round(c[3] * 255):02x}" if c[3] < 0.999 else "")

# Only KinSense has values read from Figma so far.
EXPECTED_COLOURS = {} if PRODUCT != "kinsense" else {
    "sem.text.primary": "#191a16", "sem.text.secondary": "#40423c", "sem.text.tertiary": "#73766e",
    "sem.surface.cont": "#ffffff", "sem.surface.primary": "#ffffff", "sem.surface.base-alt": "#ffffff",
    "sem.border.subtle": "#0708060d", "sem.border.base": "#0708061a", "sem.border.boldest": "#191a16",
    "sem.effect.shadow": "#0708060d", "sem.icon.primary": "#191a16", "sem.surface.alpha-bolder": "#0708061a",
    "sem.accent.brand.subtle": "#b4e544", "sem.accent.brand.subtlest": "#e9f8bb", "sem.misc.system-bar": "#070806",
}
EXPECTED_STYLES = {} if PRODUCT != "kinsense" else {
    "heading-m": (24, 32), "subheading-m": (20, 28), "body-l": (18, 26),
    "body-m": (16, 24), "body-s": (15, 22), "caption-l": (14, 20),
}
checks = []
for key, want in EXPECTED_COLOURS.items():
    got = hex8(sem[key]) if key in sem else "missing"
    checks.append((key, want, got, got == want))
for key, (size, line) in EXPECTED_STYLES.items():
    s = styles.get(key)
    got = f"{s['size']:g}/{s['lineHeight']:g}" if s and s["lineHeight"] else "missing"
    want = f"{size}/{line}"
    checks.append((f"typography.{key} size/line", want, got, got == want))

# ---- Swift ----------------------------------------------------------------
def ident(*parts):
    words = []
    for part in parts:
        words += [w for w in re.split(r"[^A-Za-z0-9]+", part) if w]
    name = words[0].lower() + "".join(w[:1].upper() + w[1:] for w in words[1:])
    return name if not name[0].isdigit() else "_" + name


def swift_colour(c):
    return f"Color(.sRGB, red: {c[0]:.4f}, green: {c[1]:.4f}, blue: {c[2]:.4f}, opacity: {c[3]:.4f})"


def num_ident(prefix, key):
    return prefix + key.replace(".", "_").replace("-", "_")


# The Swift file holds the values the Player falls back on. While the Player draws a product
# whose folder holds generated/tokens-light.json (written below), the values come from that
# file, so a product's tokens need no rebuild of the Player and one Player draws any product.
L = []
L.append("// GENERATED by tools/token-generator/generate.py. Do not edit.")
L.append("// Product: kinsense. Brand: strazee. Mode: light.")
L.append("// These are the values the Player falls back on. While it draws a product whose folder holds")
L.append("// generated/tokens-light.json, every value is read from that file instead (see TokenStore).")
L.append("")
L.append("import SwiftUI")
L.append("")
L.append("nonisolated struct TokenTextStyle: Sendable {")
L.append("    let family: String")
L.append("    let size: CGFloat")
L.append("    let lineHeight: CGFloat?")
L.append("    let tracking: CGFloat")
L.append("    let weight: Int?")
L.append("}")
L.append("")


def colour_enum(name, group, entries):
    """entries: [(token name, Swift name, colour)]"""
    L.append(f"nonisolated enum {name} {{")
    L.append("    private static let defaults: [(name: String, color: Color)] = [")
    for key, _swift, value in entries:
        L.append(f"        (\"{key}\", {swift_colour(value)}),")
    L.append("    ]")
    L.append("")
    L.append(f"    static var all: [(name: String, color: Color)] {{ TokenStore.colors(\"{group}\", defaults) }}")
    L.append("")
    for index, (key, swift, _value) in enumerate(entries):
        L.append(f"    static var {swift}: Color {{ TokenStore.color(\"{key}\") ?? defaults[{index}].color }}")
    L.append("}")
    L.append("")


def number_enum(name, group, prefix, values):
    keys = sorted(values, key=lambda k: values[k])
    L.append(f"nonisolated enum {name} {{")
    L.append("    private static let defaults: [(name: String, value: CGFloat)] = [")
    for key in keys:
        L.append(f"        (\"{key}\", {values[key]:g}),")
    L.append("    ]")
    L.append("")
    L.append(f"    static var all: [(name: String, value: CGFloat)] {{ TokenStore.numbers(\"{group}\", defaults) }}")
    L.append("")
    for index, key in enumerate(keys):
        L.append(f"    static var {num_ident(prefix, key)}: CGFloat {{ TokenStore.number(\"{group}\", \"{key}\") ?? defaults[{index}].value }}")
    L.append("}")
    L.append("")


colour_enum("SemColor", "sem", [(key, ident(*key.split(".")[1:]), sem[key]) for key in sorted(sem)])
colour_enum("BrandColor", "ramps", [(key, ident(*key.split(".")[1:]), ramps[key])
                                    for key in sorted(ramps, key=lambda k: (k.split(".")[1], int(k.split(".")[2])))])
number_enum("Spacing", "spacing", "s", spacing)
number_enum("Radius", "radius", "r", radius)

L.append("nonisolated enum TextStyles {")
L.append("    private static let defaults: [(name: String, style: TokenTextStyle)] = [")
for key in styles:
    s = styles[key]
    line = f"{s['lineHeight']:g}" if s["lineHeight"] is not None else "nil"
    weight = str(s["weight"]) if s["weight"] is not None else "nil"
    L.append(f"        (\"{key}\", TokenTextStyle(family: \"{s['family']}\", size: {s['size']:g}, lineHeight: {line}, tracking: {s['tracking']:g}, weight: {weight})),")
L.append("    ]")
L.append("")
L.append("    static var all: [(name: String, style: TokenTextStyle)] { TokenStore.textStyles(defaults) }")
L.append("")
for index, key in enumerate(styles):
    L.append(f"    static var {ident(*key.split('.'))}: TokenTextStyle {{ TokenStore.textStyle(\"{key}\") ?? defaults[{index}].style }}")
L.append("}")
L.append("")

if _BRAND_ARG:
    out = {
        "sem": {k: hex8(v) for k, v in sorted(sem.items())},
        "ramps": {k: hex8(v) for k, v in sorted(ramps.items())},
        "palette": {k: hex8(v) for k, v in sorted(palette.items())},
        "comp": {k: hex8(v) for k, v in sorted(comp.items())},
        "spacing": spacing, "radius": radius, "textStyles": styles,
    }
    json.dump(out, open(_OUT_ARG, "w"), indent=2)
    print(f"{_BRAND_ARG} {MODE}: sem {len(sem)}, ramps {len(ramps)}, styles {len(styles)}; problems: {len(set(problems))}")
    for p in sorted(set(problems)):
        print("  " + p)
    sys.exit(0)

os.makedirs(OUT_DIR, exist_ok=True)
if PRODUCT == "kinsense" and MODE == "light":
    # The compiled fallback stays KinSense's: the Player's values when a product has no file.
    os.makedirs(os.path.dirname(SWIFT_OUT), exist_ok=True)
    open(SWIFT_OUT, "w").write("\n".join(L))

resolved = {
    "sem": {k: hex8(v) for k, v in sorted(sem.items())},
    "ramps": {k: hex8(v) for k, v in sorted(ramps.items())},
    "palette": {k: hex8(v) for k, v in sorted(palette.items())},
    "comp": {k: hex8(v) for k, v in sorted(comp.items())},
    "spacing": spacing, "radius": radius, "textStyles": styles,
}
json.dump(resolved, open(os.path.join(OUT_DIR, f"resolved-{PRODUCT}-{MODE}.json"), "w"), indent=2)
# The same values where the Player reads them while it draws this product.
PRODUCT_OUT = os.path.join(REPO, "design-system", "products", PRODUCT, "generated")
os.makedirs(PRODUCT_OUT, exist_ok=True)
json.dump(resolved, open(os.path.join(PRODUCT_OUT, f"tokens-{MODE}.json"), "w"), indent=2)

passed = sum(1 for c in checks if c[3])
R = ["# Token generator spike: report", "",
     f"- Semantic colours resolved: {len(sem)} of {sum(1 for k in MODE_T if k.startswith('sem.'))}",
     f"- Brand ramp colours: {len(ramps)}", f"- Spacing: {len(spacing)}", f"- Radius: {len(radius)}",
     f"- Text styles: {len(styles)}", f"- Overrides applied: {len(applied)} keys from {', '.join(OVERRIDES + PRODUCT_OVERRIDES)}",
     f"- Generator rules used: {GENERATOR_RULES}", f"- Problems: {len(problems)}", ""]
R += ["## Check against Figma values", "", f"{passed} of {len(checks)} match.", "",
      "| Token | Figma | Generated | Match |", "|---|---|---|---|"]
R += [f"| `{k}` | {w} | {g} | {'yes' if ok else 'NO'} |" for k, w, g, ok in checks]
if problems:
    R += ["", "## Problems", ""] + [f"- {p}" for p in sorted(set(problems))]
_report = "report.md" if PRODUCT == "kinsense" else f"report-{PRODUCT}.md"
if MODE != "light":
    _report = _report.replace(".md", f"-{MODE}.md")
open(os.path.join(OUT_DIR, _report), "w").write("\n".join(R) + "\n")

print(f"sem colours {len(sem)}, ramps {len(ramps)}, spacing {len(spacing)}, radius {len(radius)}, styles {len(styles)}")
print(f"checks: {passed}/{len(checks)} match; problems: {len(set(problems))}")
for k, w, g, ok in checks:
    if not ok:
        print("  MISMATCH", k, "figma", w, "generated", g)
for p in sorted(set(problems))[:20]:
    print("  PROBLEM", p)
