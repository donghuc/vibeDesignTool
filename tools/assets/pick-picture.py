#!/usr/bin/env python3
"""Saves a Figma illustration (a mascot pose) from the raw images download_assets lists.

    python3 tools/assets/pick-picture.py <out.png> <url> [<url> ...]

Of the raw images, it keeps the largest one with a transparent corner (Figma's components often
carry the same picture on black, or smaller copies) and scales it to 300 px square, for a 100 pt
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
best.convert("RGBA").resize((300, 300), Image.LANCZOS).save(out, optimize=True)
print("saved", out, "from", best.size)
