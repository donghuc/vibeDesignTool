#!/usr/bin/env python3
"""Build an icon pack from a folder of SVG files exported from Figma.

  python3 tools/icon-pack/build.py <icon source folder> [--tokens resolved.json]

The source folder holds:
  svg/**/*.svg   one file per icon; the path under svg/ without ".svg" is the icon's id,
                 which is its Figma name unchanged (for example svg/icon/24/pro.svg -> "icon/24/pro")
  colors.json    optional colour rules (see docs/formats.md, "Icon pack")

It writes, in the same folder:
  icons.json     the pack the Player reads at run time
  report.md      what was built and anything that needs attention

Every shape becomes a path that uses only M, L, C and Z with absolute coordinates, so the
Player needs no SVG reader. Each layer has one paint: a fill or a stroke. Shapes that share
one opacity in the SVG (a group) stay together as a group layer, so overlaps do not darken.
"""
import fnmatch
import json
import math
import os
import re
import sys
import xml.etree.ElementTree as ET

FORMAT = "vdt-icons/1"
SVG_NS = "{http://www.w3.org/2000/svg}"
NAMED = {"black": "#000000", "white": "#ffffff", "red": "#ff0000", "currentcolor": "currentColor"}


# ---------- matrices: (a, b, c, d, e, f) maps (x, y) -> (a*x + c*y + e, b*x + d*y + f)

IDENTITY = (1.0, 0.0, 0.0, 1.0, 0.0, 0.0)


def mat_mul(m, n):
    a, b, c, d, e, f = m
    a2, b2, c2, d2, e2, f2 = n
    return (a * a2 + c * b2, b * a2 + d * b2, a * c2 + c * d2, b * c2 + d * d2,
            a * e2 + c * f2 + e, b * e2 + d * f2 + f)


def mat_apply(m, x, y):
    a, b, c, d, e, f = m
    return (a * x + c * y + e, b * x + d * y + f)


def mat_scale(m):
    a, b, c, d, _, _ = m
    return math.sqrt(abs(a * d - b * c))


def parse_transform(text):
    m = IDENTITY
    for name, args in re.findall(r"(\w+)\s*\(([^)]*)\)", text or ""):
        v = [float(x) for x in re.split(r"[\s,]+", args.strip()) if x]
        if name == "matrix" and len(v) == 6:
            t = tuple(v)
        elif name == "translate":
            t = (1, 0, 0, 1, v[0], v[1] if len(v) > 1 else 0)
        elif name == "scale":
            t = (v[0], 0, 0, v[1] if len(v) > 1 else v[0], 0, 0)
        elif name == "rotate":
            r = math.radians(v[0])
            t = (math.cos(r), math.sin(r), -math.sin(r), math.cos(r), 0, 0)
            if len(v) == 3:
                t = mat_mul(mat_mul((1, 0, 0, 1, v[1], v[2]), t), (1, 0, 0, 1, -v[1], -v[2]))
        else:
            raise ValueError(f"transform {name} is not supported")
        m = mat_mul(m, t)
    return m


# ---------- path data -> absolute M / L / C / Z

def read_path(d):
    """Yields (command letter, [numbers]) with arc flags read correctly."""
    i, n = 0, len(d)
    number = re.compile(r"[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?")
    counts = {"m": 2, "l": 2, "h": 1, "v": 1, "c": 6, "s": 4, "q": 4, "t": 2, "a": 7, "z": 0}

    def skip():
        nonlocal i
        while i < n and d[i] in " \t\r\n,":
            i += 1

    command = None
    while True:
        skip()
        if i >= n:
            return
        if d[i].isalpha():
            command = d[i]
            i += 1
            if command.lower() not in counts:
                raise ValueError(f"path command {command} is not known")
            if command.lower() == "z":
                yield command, []
                continue
        elif command is None:
            raise ValueError("path data does not start with a command")
        elif command.lower() == "z":
            raise ValueError("numbers after Z")
        args = []
        for index in range(counts[command.lower()]):
            skip()
            if command.lower() == "a" and index in (3, 4):
                if i >= n or d[i] not in "01":
                    raise ValueError("bad arc flag")
                args.append(float(d[i]))
                i += 1
                continue
            match = number.match(d, i)
            if not match:
                raise ValueError(f"expected a number at position {i}")
            args.append(float(match.group()))
            i = match.end()
        yield command, args
        if command == "M":
            command = "L"
        elif command == "m":
            command = "l"


def arc_to_cubics(x1, y1, rx, ry, phi_deg, large, sweep, x2, y2):
    """SVG elliptical arc -> list of (c1x, c1y, c2x, c2y, x, y). Follows the SVG spec's notes."""
    if (x1, y1) == (x2, y2):
        return []
    rx, ry = abs(rx), abs(ry)
    if rx == 0 or ry == 0:
        return [(x1, y1, x2, y2, x2, y2)]
    phi = math.radians(phi_deg)
    cos_p, sin_p = math.cos(phi), math.sin(phi)
    dx, dy = (x1 - x2) / 2, (y1 - y2) / 2
    xp, yp = cos_p * dx + sin_p * dy, -sin_p * dx + cos_p * dy
    lam = xp * xp / (rx * rx) + yp * yp / (ry * ry)
    if lam > 1:
        rx, ry = rx * math.sqrt(lam), ry * math.sqrt(lam)
    num = rx * rx * ry * ry - rx * rx * yp * yp - ry * ry * xp * xp
    den = rx * rx * yp * yp + ry * ry * xp * xp
    coef = math.sqrt(max(0.0, num / den)) if den else 0.0
    if bool(large) == bool(sweep):
        coef = -coef
    cxp, cyp = coef * rx * yp / ry, -coef * ry * xp / rx
    cx = cos_p * cxp - sin_p * cyp + (x1 + x2) / 2
    cy = sin_p * cxp + cos_p * cyp + (y1 + y2) / 2

    def angle(ux, uy, vx, vy):
        return math.atan2(ux * vy - uy * vx, ux * vx + uy * vy)

    theta = angle(1, 0, (xp - cxp) / rx, (yp - cyp) / ry)
    delta = angle((xp - cxp) / rx, (yp - cyp) / ry, (-xp - cxp) / rx, (-yp - cyp) / ry)
    if not sweep and delta > 0:
        delta -= 2 * math.pi
    elif sweep and delta < 0:
        delta += 2 * math.pi
    pieces = max(1, int(math.ceil(abs(delta) / (math.pi / 2) - 1e-9)))
    step = delta / pieces
    k = 4 / 3 * math.tan(step / 4)
    out = []
    for index in range(pieces):
        t1 = theta + index * step
        t2 = t1 + step

        def point(t):
            return (cx + rx * math.cos(t) * cos_p - ry * math.sin(t) * sin_p,
                    cy + rx * math.cos(t) * sin_p + ry * math.sin(t) * cos_p)

        def tangent(t):
            return (-rx * math.sin(t) * cos_p - ry * math.cos(t) * sin_p,
                    -rx * math.sin(t) * sin_p + ry * math.cos(t) * cos_p)

        p1, p2 = point(t1), point(t2)
        d1, d2 = tangent(t1), tangent(t2)
        out.append((p1[0] + k * d1[0], p1[1] + k * d1[1], p2[0] - k * d2[0], p2[1] - k * d2[1], p2[0], p2[1]))
    if out:
        last = out[-1]
        out[-1] = (last[0], last[1], last[2], last[3], x2, y2)
    return out


def normalise(d):
    """Path data -> list of ("M"|"L"|"C"|"Z", [absolute numbers])."""
    out = []
    x = y = sx = sy = 0.0
    prev_cubic = prev_quad = None
    for command, a in read_path(d):
        lower, rel = command.lower(), command.islower()
        ox, oy = (x, y) if rel else (0.0, 0.0)
        cubic = quad = None
        if lower == "m":
            x, y = a[0] + ox, a[1] + oy
            sx, sy = x, y
            out.append(("M", [x, y]))
        elif lower == "l":
            x, y = a[0] + ox, a[1] + oy
            out.append(("L", [x, y]))
        elif lower == "h":
            x = a[0] + ox
            out.append(("L", [x, y]))
        elif lower == "v":
            y = a[0] + oy
            out.append(("L", [x, y]))
        elif lower == "c":
            pts = [a[0] + ox, a[1] + oy, a[2] + ox, a[3] + oy, a[4] + ox, a[5] + oy]
            cubic = (pts[2], pts[3])
            x, y = pts[4], pts[5]
            out.append(("C", pts))
        elif lower == "s":
            c1 = (2 * x - prev_cubic[0], 2 * y - prev_cubic[1]) if prev_cubic else (x, y)
            pts = [c1[0], c1[1], a[0] + ox, a[1] + oy, a[2] + ox, a[3] + oy]
            cubic = (pts[2], pts[3])
            x, y = pts[4], pts[5]
            out.append(("C", pts))
        elif lower in ("q", "t"):
            if lower == "q":
                qx, qy, ex, ey = a[0] + ox, a[1] + oy, a[2] + ox, a[3] + oy
            else:
                qx, qy = (2 * x - prev_quad[0], 2 * y - prev_quad[1]) if prev_quad else (x, y)
                ex, ey = a[0] + ox, a[1] + oy
            quad = (qx, qy)
            out.append(("C", [x + 2 / 3 * (qx - x), y + 2 / 3 * (qy - y),
                              ex + 2 / 3 * (qx - ex), ey + 2 / 3 * (qy - ey), ex, ey]))
            x, y = ex, ey
        elif lower == "a":
            ex, ey = a[5] + ox, a[6] + oy
            curves = arc_to_cubics(x, y, a[0], a[1], a[2], a[3], a[4], ex, ey)
            for curve in curves:
                out.append(("C", list(curve)))
            x, y = ex, ey
        elif lower == "z":
            out.append(("Z", []))
            x, y = sx, sy
        prev_cubic, prev_quad = cubic, quad
    return out


def ellipse_path(cx, cy, rx, ry):
    k = 0.5522847498307936
    return [("M", [cx + rx, cy]),
            ("C", [cx + rx, cy + k * ry, cx + k * rx, cy + ry, cx, cy + ry]),
            ("C", [cx - k * rx, cy + ry, cx - rx, cy + k * ry, cx - rx, cy]),
            ("C", [cx - rx, cy - k * ry, cx - k * rx, cy - ry, cx, cy - ry]),
            ("C", [cx + k * rx, cy - ry, cx + rx, cy - k * ry, cx + rx, cy]),
            ("Z", [])]


def shape_commands(tag, at):
    def num(name, default=0.0):
        return float(at.get(name, default))

    if tag == "path":
        return normalise(at.get("d", ""))
    if tag == "circle":
        return ellipse_path(num("cx"), num("cy"), num("r"), num("r"))
    if tag == "ellipse":
        return ellipse_path(num("cx"), num("cy"), num("rx"), num("ry"))
    if tag == "line":
        return [("M", [num("x1"), num("y1")]), ("L", [num("x2"), num("y2")])]
    if tag in ("polyline", "polygon"):
        v = [float(p) for p in re.split(r"[\s,]+", at.get("points", "").strip()) if p]
        cmds = [("M" if i == 0 else "L", [v[i], v[i + 1]]) for i in range(0, len(v) - 1, 2)]
        return cmds + ([("Z", [])] if tag == "polygon" else [])
    if tag == "rect":
        x, y, w, h = num("x"), num("y"), num("width"), num("height")
        rx = float(at["rx"]) if "rx" in at else (float(at["ry"]) if "ry" in at else 0.0)
        ry = float(at["ry"]) if "ry" in at else rx
        rx, ry = min(rx, w / 2), min(ry, h / 2)
        if rx == 0 or ry == 0:
            return [("M", [x, y]), ("L", [x + w, y]), ("L", [x + w, y + h]), ("L", [x, y + h]), ("Z", [])]
        d = (f"M{x + rx} {y}H{x + w - rx}A{rx} {ry} 0 0 1 {x + w} {y + ry}V{y + h - ry}"
             f"A{rx} {ry} 0 0 1 {x + w - rx} {y + h}H{x + rx}A{rx} {ry} 0 0 1 {x} {y + h - ry}"
             f"V{y + ry}A{rx} {ry} 0 0 1 {x + rx} {y}Z")
        return normalise(d)
    return None


def fmt(value):
    text = f"{value:.4f}".rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text


def write_d(commands, matrix):
    parts = []
    for letter, nums in commands:
        pts = []
        for i in range(0, len(nums), 2):
            pts.extend(mat_apply(matrix, nums[i], nums[i + 1]))
        parts.append(" ".join([letter] + [fmt(p) for p in pts]))
    return " ".join(parts)


# ---------- colours

def colour(value):
    """SVG colour -> "#rrggbb", "currentColor", None for none. Raises for anything else."""
    v = (value or "").strip()
    if v == "" or v.lower() == "none":
        return None
    if v.lower() in NAMED:
        return NAMED[v.lower()]
    if re.fullmatch(r"#[0-9a-fA-F]{6}", v):
        return v.lower()
    if re.fullmatch(r"#[0-9a-fA-F]{3}", v):
        return "#" + "".join(ch * 2 for ch in v[1:]).lower()
    raise ValueError(f"paint {v} is not supported")


class Rules:
    def __init__(self, path):
        self.rules = []
        if os.path.exists(path):
            self.rules = json.load(open(path)).get("rules", [])

    def rule_for(self, icon_id):
        for rule in self.rules:
            if fnmatch.fnmatchcase(icon_id, rule["match"]):
                return rule
        return None

    @staticmethod
    def apply(rule, value):
        """Returns (value to store, kind) where kind is container | token | literal."""
        if value == "currentColor":
            return "container", "container"
        if rule is None:
            return value, "literal"
        colors = {k.lower(): v for k, v in rule.get("colors", {}).items()}
        target = colors.get(value, colors.get("*", "keep"))
        if target == "keep":
            return value, "literal"
        if target == "container":
            return "container", "container"
        return target, "token"


# ---------- one icon

INHERITED = ["fill", "stroke", "stroke-width", "stroke-linecap", "stroke-linejoin",
             "stroke-miterlimit", "fill-rule", "fill-opacity", "stroke-opacity"]


def attributes(el):
    at = dict(el.attrib)
    for part in at.pop("style", "").split(";"):
        if ":" in part:
            key, value = part.split(":", 1)
            at[key.strip()] = value.strip()
    return at


def convert(svg_path, icon_id, rules, tokens, notes):
    root = ET.parse(svg_path).getroot()
    if root.tag != SVG_NS + "svg":
        raise ValueError("not an SVG file")
    view = [float(v) for v in re.split(r"[\s,]+", root.get("viewBox", "").strip()) if v]
    if len(view) != 4:
        view = [0, 0, float(root.get("width")), float(root.get("height"))]
    width, height = view[2], view[3]
    base = (1, 0, 0, 1, -view[0], -view[1])
    rule = rules.rule_for(icon_id)
    if rule is None:
        notes.append("no colour rule matches; colours kept as exported")
    top = []
    seen = set()

    def paint(value, kind_counts):
        seen.add(value)
        stored, kind = Rules.apply(rule, value)
        kind_counts[kind] = kind_counts.get(kind, 0) + 1
        if kind == "token" and tokens is not None and stored not in tokens:
            raise ValueError(f"colour rule points to {stored}, which is not a token")
        if kind == "token" and tokens is not None and tokens[stored].lower() != value:
            notes.append(f"{value} is drawn as {stored}, whose value is {tokens[stored]}")
        return stored

    kinds = {}

    def walk(el, state, matrix, opacity, layers):
        tag = el.tag.replace(SVG_NS, "")
        if tag in ("defs", "title", "desc", "metadata", "clipPath"):
            if tag == "clipPath":
                ok = len(el) == 1 and el[0].tag == SVG_NS + "rect" and \
                    float(el[0].get("width", 0)) >= width and float(el[0].get("height", 0)) >= height and \
                    float(el[0].get("x", 0)) <= 0 and float(el[0].get("y", 0)) <= 0
                if not ok:
                    notes.append("has a clip path that is not the icon's own box; the clip is ignored")
            if tag == "defs":
                for child in el:
                    walk(child, state, matrix, opacity, layers)
            return
        at = attributes(el)
        if tag in ("mask", "filter", "linearGradient", "radialGradient", "pattern", "image", "text", "use", "symbol"):
            raise ValueError(f"<{tag}> is not supported")
        if "mask" in at or "filter" in at:
            raise ValueError("mask and filter are not supported")
        state = dict(state)
        for key in INHERITED:
            if key in at:
                state[key] = at[key]
        if "transform" in at:
            matrix = mat_mul(matrix, parse_transform(at["transform"]))
        own_opacity = float(at.get("opacity", 1))
        if tag in ("svg", "g"):
            if own_opacity != 1:
                inner = []
                for child in el:
                    walk(child, state, matrix, 1.0, inner)
                if len(inner) == 1 and "layers" not in inner[0]:
                    inner[0]["opacity"] = round(inner[0].get("opacity", 1) * opacity * own_opacity, 4)
                    layers.append(inner[0])
                elif inner:
                    layers.append({"opacity": round(opacity * own_opacity, 4), "layers": inner})
                return
            for child in el:
                walk(child, state, matrix, opacity, layers)
            return
        commands = shape_commands(tag, at)
        if commands is None:
            raise ValueError(f"<{tag}> is not supported")
        if not commands:
            return
        d = write_d(commands, matrix)
        alpha = opacity * own_opacity
        fill = colour(state.get("fill", "#000000"))
        if fill is not None and tag != "line":
            layer = {"d": d, "fill": paint(fill, kinds)}
            if state.get("fill-rule", "nonzero") == "evenodd":
                layer["rule"] = "evenodd"
            a = alpha * float(state.get("fill-opacity", 1))
            if a != 1:
                layer["opacity"] = round(a, 4)
            layers.append(layer)
        stroke = colour(state.get("stroke"))
        if stroke is not None:
            a, b, c, dd, _, _ = matrix
            if abs(a * a + b * b - (c * c + dd * dd)) > 1e-6 or abs(a * c + b * dd) > 1e-6:
                notes.append("stroke under an uneven scale; the width is approximate")
            if "stroke-dasharray" in at and at["stroke-dasharray"] != "none":
                notes.append("dashed stroke drawn solid")
            layer = {"d": d, "stroke": paint(stroke, kinds),
                     "width": round(float(state.get("stroke-width", 1)) * mat_scale(matrix), 4)}
            cap, join = state.get("stroke-linecap", "butt"), state.get("stroke-linejoin", "miter")
            if cap != "butt":
                layer["cap"] = cap
            if join != "miter":
                layer["join"] = join
            elif float(state.get("stroke-miterlimit", 4)) != 4:
                layer["miter"] = float(state["stroke-miterlimit"])
            a = alpha * float(state.get("stroke-opacity", 1))
            if a != 1:
                layer["opacity"] = round(a, 4)
            layers.append(layer)

    walk(root, {}, base, 1.0, top)
    if not top:
        raise ValueError("no drawable shapes")
    opacities = sorted({l["opacity"] for l in top if "opacity" in l})
    if any(o != 0.4 for o in opacities) and icon_id.startswith("ic-"):
        notes.append("second tone is not 40%: opacity " + ", ".join(fmt(o) for o in opacities))
    if len(seen) > 1 and icon_id.startswith("ic-"):
        notes.append("more than one colour in the SVG: " + ", ".join(sorted(seen)))
    return {"w": round(width, 4), "h": round(height, 4), "layers": top}, kinds


def main():
    args = sys.argv[1:]
    tokens_path = None
    force = "--force" in args
    args = [a for a in args if a != "--force"]
    if "--tokens" in args:
        at = args.index("--tokens")
        if at + 1 >= len(args):
            print(__doc__)
            return 2
        tokens_path = args[at + 1]
        del args[at:at + 2]
    if len(args) != 1 or args[0].startswith("--"):
        print(__doc__)
        return 2
    source = args[0].rstrip("/")
    # Up to date: icons.json is newer than every input (the SVGs and their folders, so a deleted
    # file counts too; the colour rules; the tokens; this script). Then nothing is rebuilt.
    out_path = os.path.join(source, "icons.json")
    if not force and os.path.exists(out_path):
        inputs = [os.path.join(source, "colors.json"), os.path.abspath(__file__)] + ([tokens_path] if tokens_path else [])
        for dp, _, fs in os.walk(os.path.join(source, "svg")):
            inputs.append(dp)
            inputs += [os.path.join(dp, f) for f in fs if f.endswith(".svg")]
        built = os.path.getmtime(out_path)
        if all(os.path.getmtime(p) <= built for p in inputs if os.path.exists(p)):
            print(f"{source}: up to date")
            return 0
    tokens = None
    if tokens_path:
        resolved = json.load(open(tokens_path))
        tokens = {}
        for group in ("sem", "ramps"):
            tokens.update(resolved.get(group, {}))
    svg_root = os.path.join(source, "svg")
    rules = Rules(os.path.join(source, "colors.json"))
    icons, failed, attention, rows = {}, [], [], []
    files = sorted(os.path.join(dp, f) for dp, _, fs in os.walk(svg_root) for f in fs if f.endswith(".svg"))
    for path in files:
        icon_id = os.path.relpath(path, svg_root)[:-4].replace(os.sep, "/")
        notes = []
        try:
            icon, kinds = convert(path, icon_id, rules, tokens, notes)
        except Exception as error:  # one bad file must not stop the pack
            failed.append((icon_id, str(error)))
            continue
        icons[icon_id] = icon
        mode = " + ".join(f"{k} x{v}" for k, v in sorted(kinds.items()))
        rows.append((icon_id, f"{fmt(icon['w'])} x {fmt(icon['h'])}", len(icon["layers"]), mode))
        for note in dict.fromkeys(notes):
            attention.append((icon_id, note))
    pack = {"format": FORMAT, "icons": icons}
    with open(os.path.join(source, "icons.json"), "w") as out:
        json.dump(pack, out, separators=(",", ":"), sort_keys=True)
        out.write("\n")
    lines = [f"# Icon pack report: {source}", "",
             f"- Icons built: {len(icons)}", f"- Files that could not be built: {len(failed)}",
             f"- Icons needing attention: {len(set(i for i, _ in attention))}", ""]
    if failed:
        lines += ["## Could not be built", "", "| Icon | Reason |", "|---|---|"]
        lines += [f"| `{i}` | {r} |" for i, r in failed] + [""]
    if attention:
        lines += ["## Needs attention", "", "| Icon | Note |", "|---|---|"]
        lines += [f"| `{i}` | {n} |" for i, n in attention] + [""]
    if len(rows) <= 200:
        lines += ["## Icons", "", "| Icon | Size | Layers | Colours |", "|---|---|---|---|"]
        lines += [f"| `{i}` | {s} | {n} | {m} |" for i, s, n, m in rows] + [""]
    open(os.path.join(source, "report.md"), "w").write("\n".join(lines))
    print(f"{source}: built {len(icons)}, failed {len(failed)}, attention {len(set(i for i, _ in attention))}")
    for icon_id, reason in failed:
        print(f"  FAILED {icon_id}: {reason}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
