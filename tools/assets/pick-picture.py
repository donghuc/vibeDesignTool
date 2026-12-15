#!/usr/bin/env python3
"""Saves a Figma illustration (a mascot pose) from the raw images download_assets lists.

    python3 tools/assets/pick-picture.py <out.png> <url> [<url> ...]

Of the raw images, it keeps the largest one with a transparent corner (Figma's components often
carry the same picture on black, or smaller copies) and fits it, proportions kept, in a clear 300 px square, for a 100 pt
box at 3x. Prints what it chose.
"""
import io, subprocess, sys
from PIL import Image

out, urls = sys.argv[1], sys.argv[2:]
best = None
for url in urls:
    data = subprocess.run(["curl", "-sfL", url], capture_output=True, check=True).stdout   # curl: Python's own fetch gets a different answer from Figma
    image = Image.open(io.BytesIO(data))
    clear = image.mode == "RGBA" and image.getpixel((0, 0))[3] == 0
    print(f"{image.size} {image.mode} transparent={clear}")
    if clear and (best is None or image.size[0] > best.size[0]):
        best = image
if best is None:
    sys.exit("no transparent picture among them")
# Keep the proportions: the longer side becomes 300, centred on a clear 300 square.
image = best.convert("RGBA")
scale = 300 / max(image.size)
image = image.resize((round(image.size[0] * scale), round(image.size[1] * scale)), Image.LANCZOS)
square = Image.new("RGBA", (300, 300), (0, 0, 0, 0))
square.paste(image, ((300 - image.size[0]) // 2, (300 - image.size[1]) // 2))
square.save(out, optimize=True)
print("saved", out, "from", best.size)
