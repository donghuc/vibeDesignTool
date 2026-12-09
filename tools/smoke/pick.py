#!/usr/bin/env python3
"""Pick the fewest library screens that together use every component, every value of the main
enum props (type, size, style, state, height, kind, titleSize), the common flags and the
screen-level options. The result, player/smoke-screens.txt, is what player/smoke-test.sh draws.

    python3 tools/smoke/pick.py [product]      (default kinsense)

Run it again when the library gains new components or variants.
"""
import json, glob, os, sys

PRODUCT = sys.argv[1] if len(sys.argv) > 1 else "kinsense"
REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
LIB = os.path.join(REPO, "design-system", "products", PRODUCT, "screens")


def walk(nodes, acc):
    for n in nodes:
        if not isinstance(n, dict) or "use" not in n:
            continue
        u = n["use"]
        acc.add(u)
        for k in ("type", "size", "style", "state", "height", "kind", "titleSize"):
            v = n.get(k)
            if isinstance(v, str) and not v.startswith("{"):
                acc.add(f"{u}.{k}={v}")
        for k in ("iconOnly", "fullWidth", "leadIcon", "trailIcon", "each", "when", "over", "wrap"):
            if k in n:
                acc.add(f"{u}.{k}")
        if n.get("overrides"):
            acc.add(f"{u}.overrides")
        walk(n.get("children") or [], acc)
        for slot in (n.get("slots") or {}).values():
            if isinstance(slot, list):
                walk(slot, acc)


features = {}
for f in sorted(glob.glob(os.path.join(LIB, "*", "*.json"))):
    d = json.load(open(f))
    acc = set()
    if d.get("layoutFrom"):
        base = os.path.join(os.path.dirname(f), d["screen"].split("/")[-1] + "@" + d["layoutFrom"] + ".json")
        if os.path.exists(base):
            walk(json.load(open(base)).get("body", []), acc)
    walk(d.get("body", []), acc)
    for k in ("systemBars", "background"):
        if k in d:
            acc.add("screen." + k)
    features[f] = acc

left = set().union(*features.values()) if features else set()
total = len(left)
chosen = []
while left:
    best = max(features, key=lambda f: len(features[f] & left))
    if not features[best] & left:
        break
    chosen.append(best)
    left -= features[best]

out = os.path.join(REPO, "player", "smoke-screens.txt")
with open(out, "w") as fh:
    fh.write(f"# {PRODUCT}: {len(chosen)} of {len(features)} screens cover all {total} features. Made by tools/smoke/pick.py.\n")
    for f in chosen:
        fh.write(os.path.relpath(f, REPO) + "\n")
print(f"{len(chosen)} of {len(features)} screens cover all {total} features -> {os.path.relpath(out, REPO)}")
