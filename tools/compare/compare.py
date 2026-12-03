#!/usr/bin/env python3
"""Compare a Player screenshot with Figma's image of one node.

  python3 tools/compare/compare.py <player.png> <figma.png> --frames <frames.json> --node <id>
                                   [--scale 3] [--out side-by-side.png] [--regions]

The Player screenshot is the whole screen at <scale>x; frames.json says where the node is.
Figma's image is the node alone at the same scale and may be cut short or carry a margin,
so the script slides it a few points up and down and keeps the best fit. A pixel "differs"
when any channel is more than 24 apart (of 255). With --regions it also lists, for every
node in frames.json inside the compared area, the share of its pixels that differ.
Needs: pip install pillow numpy.
"""
import json
import sys

import numpy as np
from PIL import Image

THRESHOLD = 24


def arg(name, default=None):
    return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else default


def main():
    player = Image.open(sys.argv[1]).convert("RGB")
    figma_rgba = Image.open(sys.argv[2]).convert("RGBA")
    frames = json.load(open(arg("--frames")))
    node = arg("--node")
    scale = int(arg("--scale", "3"))
    f = frames[node]
    x0, y0 = round(f["x"] * scale), round(f["y"] * scale)
    fig = np.asarray(figma_rgba).astype(int)
    alpha = fig[:, :, 3]
    best = None
    for shift in range(-30 * scale, 30 * scale + 1):
        # Figma row r is compared with Player row y0 + shift + r.
        top = y0 + shift
        r0 = max(0, -top)
        r1 = min(fig.shape[0], player.height - top)
        w = min(fig.shape[1], player.width - x0)
        if r1 - r0 < fig.shape[0] * 0.8:
            continue
        mine = np.asarray(player.crop((x0, top + r0, x0 + w, top + r1))).astype(int)
        theirs = fig[r0:r1, :w, :3]
        solid = alpha[r0:r1, :w] > 250
        # Rows of Figma's image above the node's own top (shadow margin) are not compared.
        above = max(0, -shift - r0)
        solid[:above, :] = False
        differs = (np.abs(mine - theirs).max(axis=2) > THRESHOLD) & solid
        share = differs.sum() / max(1, solid.sum())
        if best is None or share < best[0]:
            best = (share, shift, r0, r1, w, differs, solid, mine, theirs)
    share, shift, r0, r1, w, differs, solid, mine, theirs = best
    print(f"best fit: Figma image sits {shift / scale:.2f} pt from the node's top; "
          f"compared {w / scale:.0f} x {(r1 - r0) / scale:.0f} pt at {scale}x")
    print(f"pixels that differ: {100 * share:.2f}%")
    if "--regions" in sys.argv:
        rows = []
        for name, g in frames.items():
            gx0, gy0 = round(g["x"] * scale) - x0, round(g["y"] * scale) - (y0 + shift) - r0
            gx1, gy1 = gx0 + round(g["width"] * scale), gy0 + round(g["height"] * scale)
            if gx0 < 0 or gy0 < 0 or gx1 > w or gy1 > (r1 - r0) or gx1 <= gx0 or gy1 <= gy0:
                continue
            area = solid[gy0:gy1, gx0:gx1].sum()
            if area:
                rows.append((differs[gy0:gy1, gx0:gx1].sum() / area, differs[gy0:gy1, gx0:gx1].sum(), name))
        for part, count, name in sorted(rows, reverse=True)[:25]:
            print(f"  {100 * part:5.1f}%  {count:7d} px  {name}")
    out = arg("--out")
    if out:
        h = r1 - r0
        marked = mine.copy()
        marked[differs] = (255, 0, 80)
        sheet = Image.new("RGB", (w * 3 + 40, h), "white")
        for i, a in enumerate((theirs, mine, marked)):
            sheet.paste(Image.fromarray(a.astype("uint8")), (i * (w + 20), 0))
        sheet.save(out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
