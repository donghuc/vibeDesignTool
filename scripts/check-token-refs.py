#!/usr/bin/env python3
"""Check that every token reference in a token folder points at something that exists.

Usage:
    python3 scripts/check-token-refs.py "DS Token repo/headless"
    python3 scripts/check-token-refs.py "DS Token repo/headless" --out reviews/tokens/broken.md

Exit code is 0 when there are no broken references, 1 otherwise.
It checks existence only, not whether a resolved value is the right one.
"""
import collections, glob, json, os, re, sys

ROOTS = "primitive|color|unit|font|sem|comp|typography|effect|text|component"
REF = re.compile(r"(?<![A-Za-z0-9-])(?:" + ROOTS + r")\.[A-Za-z0-9+\-.]*[A-Za-z0-9+\-]")


def load(path):
    text = open(path).read()
    return json.loads(text) if text.strip() else {}


def flat(node, prefix=""):
    if not isinstance(node, dict):
        return {prefix: node}
    out = {}
    for key, value in node.items():
        out.update(flat(value, f"{prefix}.{key}" if prefix else key))
    return out


def groups(keys):
    found = set()
    for key in keys:
        parts = key.split(".")
        for i in range(1, len(parts) + 1):
            found.add(".".join(parts[:i]))
    return found


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if not args:
        sys.exit(__doc__)
    root = args[0]
    out = sys.argv[sys.argv.index("--out") + 1] if "--out" in sys.argv else None
    j = lambda name: load(os.path.join(root, name))

    prim = flat(j("primitive.json").get("primitive", {}))
    modes = {m: flat(v) for m, v in j("color-mode.json").get("color-mode", {}).items()}
    comp = flat(j("component.json"))
    typ = flat(j("typography.json"))
    eff = flat(j("effect.json"))
    scale = flat(j("text-scale.json").get("text-scale", {}))
    brands = {
        os.path.basename(p).replace("-brand-tokens.json", ""): flat(load(p))
        for p in sorted(glob.glob(os.path.join(root, "brand", "*-brand-tokens.json")))
    }

    g_prim, g_typ, g_eff, g_scale, g_comp = map(groups, (prim, typ, eff, scale, comp))
    g_modes = set().union(*[groups(m) for m in modes.values()]) if modes else set()
    broken = collections.OrderedDict()

    def check(file, key, value, spaces, brand=""):
        if not isinstance(value, str):
            return
        for ref in REF.findall(value):
            if not any(ref in space for space in spaces):
                broken.setdefault((file, key, value, ref), set()).add(brand)

    for name, brand in brands.items():
        g_brand = groups(brand)
        for k, v in brand.items():
            check(f"brand/{name}-brand-tokens.json", k, v, [g_prim, g_brand])
        for mode, tokens in modes.items():
            for k, v in tokens.items():
                check("color-mode.json", f"{mode}.{k}", v, [g_brand, g_prim], name)
        for k, v in comp.items():
            check("component.json", k, v, [g_modes, g_brand, g_prim, g_typ, g_eff, g_scale, g_comp], name)
        for k, v in typ.items():
            check("typography.json", k, v, [g_brand, g_scale, g_prim], name)
    for k, v in eff.items():
        check("effect.json", k, v, [g_modes])

    targets = collections.Counter((f, r) for (f, _, _, r) in broken)
    print(f"Brands checked: {', '.join(brands) or 'none'}")
    print(f"Broken references: {len(broken)} ({len(targets)} missing targets)")
    for (file, ref), count in sorted(targets.items()):
        print(f"  {file}: {ref}  x{count}")

    if out:
        lines = ["# Broken token references", "", f"{len(broken)} broken references, {len(targets)} missing targets.", "",
                 "| File | Token | Value | Missing target |", "|---|---|---|---|"]
        lines += [f"| {f} | `{k}` | `{v}` | `{r}` |" for (f, k, v, r) in broken]
        open(out, "w").write("\n".join(lines) + "\n")
        print(f"Report written to {out}")
    sys.exit(1 if broken else 0)


if __name__ == "__main__":
    main()
