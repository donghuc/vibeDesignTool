#!/usr/bin/env python3
"""Check an icon pack against its SVG files.

  python3 tools/icon-pack/check.py <icon source folder> --tokens resolved.json [--sheet out.png name ...]

Draws every icon twice at 240 x 240, once from icons.json and once from the SVG, and counts
the pixels that differ. Needs: pip install cairosvg pycairo pillow. Exit code 1 if any icon differs.
"""
import io
import json
import os
import sys

import cairo
import cairosvg
from PIL import Image, ImageChops

CELL = 240


def rgb(value, tokens, container):
    if value == "container":
        value = container
    elif not value.startswith("#"):
        value = tokens[value]
    return tuple(int(value[i:i + 2], 16) / 255 for i in (1, 3, 5))


def draw_layers(ctx, layers, tokens, container):
    for layer in layers:
        alpha = layer.get("opacity", 1)
        if "layers" in layer:
            ctx.push_group()
            draw_layers(ctx, layer["layers"], tokens, container)
            ctx.pop_group_to_source()
            ctx.paint_with_alpha(alpha)
            continue
        parts, i = layer["d"].split(), 0
        ctx.new_path()
        while i < len(parts):
            if parts[i] == "M":
                ctx.move_to(float(parts[i + 1]), float(parts[i + 2])); i += 3
            elif parts[i] == "L":
                ctx.line_to(float(parts[i + 1]), float(parts[i + 2])); i += 3
            elif parts[i] == "C":
                ctx.curve_to(*[float(v) for v in parts[i + 1:i + 7]]); i += 7
            elif parts[i] == "Z":
                ctx.close_path(); i += 1
            else:
                raise ValueError("bad path data")
        if "fill" in layer:
            ctx.set_source_rgba(*rgb(layer["fill"], tokens, container), alpha)
            ctx.set_fill_rule(cairo.FILL_RULE_EVEN_ODD if layer.get("rule") == "evenodd" else cairo.FILL_RULE_WINDING)
            ctx.fill()
        else:
            ctx.set_source_rgba(*rgb(layer["stroke"], tokens, container), alpha)
            ctx.set_line_width(layer["width"])
            ctx.set_miter_limit(layer.get("miter", 4))
            ctx.set_line_cap({"round": cairo.LINE_CAP_ROUND, "square": cairo.LINE_CAP_SQUARE}.get(layer.get("cap"), cairo.LINE_CAP_BUTT))
            ctx.set_line_join({"round": cairo.LINE_JOIN_ROUND, "bevel": cairo.LINE_JOIN_BEVEL}.get(layer.get("join"), cairo.LINE_JOIN_MITER))
            ctx.stroke()


def draw(icon, tokens, container):
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, CELL, CELL)
    ctx = cairo.Context(surface)
    scale = min(CELL / icon["w"], CELL / icon["h"])
    ctx.translate((CELL - icon["w"] * scale) / 2, (CELL - icon["h"] * scale) / 2)
    ctx.scale(scale, scale)
    draw_layers(ctx, icon["layers"], tokens, container)
    buffer = io.BytesIO()
    surface.write_to_png(buffer)
    return on_white(Image.open(buffer))


def on_white(image):
    return Image.alpha_composite(Image.new("RGBA", (CELL, CELL), "white"), image.convert("RGBA")).convert("RGB")


def main():
    args = sys.argv[1:]
    source = args[0].rstrip("/")
    resolved = json.load(open(args[args.index("--tokens") + 1]))
    tokens = {**resolved.get("sem", {}), **resolved.get("ramps", {})}
    sheet_names, sheet_path = [], None
    if "--sheet" in args:
        at = args.index("--sheet")
        sheet_path, sheet_names = args[at + 1], args[at + 2:]
    icons = json.load(open(os.path.join(source, "icons.json")))["icons"]
    worst, differing = [], 0
    for name in sorted(icons):
        svg = open(os.path.join(source, "svg", name + ".svg")).read()
        # The SVG's own colour stands in for the container colour, so both drawings use the same one.
        container = "#0f131e" if "#0F131E" in svg or "#0f131e" in svg else "#191a16"
        mine = draw(icons[name], tokens, container)
        ref = on_white(Image.open(io.BytesIO(cairosvg.svg2png(bytestring=svg.encode(), output_width=CELL, output_height=CELL))))
        diff = ImageChops.difference(mine, ref).convert("L")
        bad = sum(diff.histogram()[25:])
        if bad:
            differing += 1
            worst.append((bad, name))
    print(f"{source}: {len(icons)} icons checked, {differing} differ from their SVG")
    for bad, name in sorted(worst, reverse=True)[:20]:
        print(f"  {name}: {bad} of {CELL * CELL} pixels")
    if sheet_path and sheet_names:
        sheet = Image.new("RGB", ((CELL + 10) * len(sheet_names) + 10, CELL * 2 + 30), "white")
        for i, name in enumerate(sheet_names):
            svg = open(os.path.join(source, "svg", name + ".svg")).read()
            ref = on_white(Image.open(io.BytesIO(cairosvg.svg2png(bytestring=svg.encode(), output_width=CELL, output_height=CELL))))
            sheet.paste(ref, (10 + i * (CELL + 10), 10))
            sheet.paste(draw(icons[name], tokens, "#c0392b"), (10 + i * (CELL + 10), 20 + CELL))
        sheet.save(sheet_path)
    return 1 if differing else 0


if __name__ == "__main__":
    sys.exit(main())
