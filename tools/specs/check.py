#!/usr/bin/env python3
"""Check the component specs against the manifests and the tokens.

Usage (from the repo root):
    python3 tools/specs/check.py [spec.md ...]

With no arguments, checks every spec under design-system/specs. For each spec:
- the headings are the template's, in its order (docs/notes/component-spec-template.md)
- every manifest prop and slot is in the Props table, or named under Source as left out
- every token name it writes exists in the exported tokens (design-system/specs/tokens)
Exits 1 when a spec fails, so a manifest change that is not carried into its spec is caught.
"""
import glob, json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
DS = os.path.join(REPO, "design-system")
SPECS = os.path.join(DS, "specs")

HEADINGS = ["What it is", "Props", "Anatomy and values", "States", "Not measured yet", "Examples", "Source"]

# Spec folder -> manifest folders, searched in order.
MANIFESTS = {
    "components": [os.path.join(DS, "systems", "headless", "components")],
    "pyffe": [os.path.join(DS, "products", "kinshield", "components")],
    "kinsense": [os.path.join(DS, "products", "kinsense", "components")],
}

TOKEN_RE = re.compile(r"(?<![\w./-])((?:sem|comp|color|effect)\.[a-z0-9][a-z0-9.-]*[a-z0-9]|spacing\.\d+|radius\.[a-z0-9]+)(?:@\d+)?")


def token_names(mode="*"):
    names = set()
    for path in glob.glob(os.path.join(SPECS, "tokens", f"{mode}-*.json")):
        data = json.load(open(path))
        for group in ("sem", "comp", "ramps", "palette", "effects"):
            names.update(data.get(group, {}))
        names.update(f"spacing.{k}" for k in data.get("spacing", {}))
        names.update(f"radius.{k}" for k in data.get("radius", {}))
    return names


def sections(text):
    parts, current = {}, None
    for line in text.splitlines():
        m = re.match(r"^## (.+?)\s*$", line)
        if m:
            current = m.group(1)
            parts[current] = []
        elif current:
            parts[current].append(line)
    return {k: "\n".join(v) for k, v in parts.items()}


def props_in_table(props_text):
    names = set()
    for line in props_text.splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) >= 2 and cells[0] and cells[0] not in ("Prop",) and not set(cells[0]) <= set("-: "):
            names.add(cells[0].strip("`"))
    return names


def manifest_for(spec_path):
    folder = os.path.basename(os.path.dirname(spec_path))
    if folder == "components":
        folder = os.path.basename(os.path.dirname(os.path.dirname(spec_path)))
        folder = "components" if folder == "specs" else folder
    name = os.path.splitext(os.path.basename(spec_path))[0]
    for d in MANIFESTS.get(folder, []):
        path = os.path.join(d, name + ".json")
        if os.path.exists(path):
            return json.load(open(path))
    return None


def check(path, tokens):
    errors = []
    text = open(path).read()
    parts = sections(text)
    order = [h for h in parts if h in HEADINGS]
    missing = [h for h in HEADINGS if h not in parts]
    if missing:
        errors.append(f"missing headings: {', '.join(missing)}")
    elif order != HEADINGS:
        errors.append(f"headings out of order: {', '.join(order)}")
    for field in ("Figma:", "Status:", "Measured on:"):
        if field not in text.split("## ")[0]:
            errors.append(f"header block has no '{field}'")

    manifest = manifest_for(path)
    if manifest is None:
        source = parts.get("Source", "").lower()
        if "no manifest" not in source and "manifest:** none" not in source:
            errors.append("no manifest found, and Source does not say so")
    else:
        table = props_in_table(parts.get("Props", ""))
        source = parts.get("Source", "")
        wanted = list(manifest.get("props", {})) + list((manifest.get("slots") or {}))
        for prop in wanted:
            if prop not in table and f"`{prop}`" not in source:
                errors.append(f"manifest prop or slot `{prop}` is neither in Props nor named under Source")

    for m in TOKEN_RE.finditer(text):
        name = m.group(1)
        if name.endswith((".json", ".md", ".swift")):  # a file name, not a token
            continue
        if text[m.end(1):m.end(1) + 2] == ".*":  # a group written as comp.avatar.*
            continue
        if name not in tokens:
            errors.append(f"unknown token `{name}`")
    return errors


def main():
    paths = sys.argv[1:] or sorted(glob.glob(os.path.join(SPECS, "**", "components", "*.md"), recursive=True))
    tokens = token_names()
    by_product = {}
    if not tokens:
        sys.exit("no tokens: run tools/token-generator/export-specs.py first")
    failed = 0
    for path in paths:
        # A product's pattern may only name its own product's tokens.
        m = re.search(r"/specs/products/([^/]+)/", path)
        if m and m.group(1) not in by_product:
            by_product[m.group(1)] = token_names(m.group(1)) or tokens
        errors = check(path, by_product[m.group(1)] if m else tokens)
        rel = os.path.relpath(path, REPO)
        if errors:
            failed += 1
            print(f"FAIL {rel}")
            for e in sorted(set(errors)):
                print(f"  {e}")
        else:
            print(f"ok   {rel}")
    print(f"{len(paths) - failed} of {len(paths)} specs pass")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
