#!/usr/bin/env python3
"""Write a product's screen catalogue for the specs published to headless-design-system.

Usage (from the repo root):
    python3 tools/specs/screens-catalogue.py kinshield     # writes design-system/specs/products/pyffe/screens.md
    python3 tools/specs/screens-catalogue.py kinsense

One entry per screen state, grouped by flow (or by folder when a screen has no flow): the title,
the Figma node, the note, the components it is built from in short form, and the copy on it.
Generated from the screen files, so it never drifts from them. Plan: docs/notes/headless-ds-migration-plan.md, 3.4.
"""
import glob, json, os, re, sys
from collections import OrderedDict

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
DS = os.path.join(REPO, "design-system")
PUBLISHED_NAME = {"kinshield": "pyffe"}            # plan, section 0
FLATTEN = {"Stack", "Free", "Overlay", "Scroll", "Spacer"}   # layout only: their children are listed instead
SKIP = {"Spacer", "Keyboard", "Shape"}
TEXT_KEYS = ("title", "text", "label", "subtitle", "placeholder", "value", "message")
PLACEHOLDER = re.compile(r"\{([^}]+)\}")


def lookup(data, path, item=None):
    node = item if path.startswith("item.") and item is not None else data
    for part in (path[5:] if path.startswith("item.") else path).split("."):
        if isinstance(node, dict):
            node = node.get(part)
        elif isinstance(node, list) and part.isdigit() and int(part) < len(node):
            node = node[int(part)]
        elif isinstance(node, list) and part == "count":
            node = len(node)
        else:
            return None
    return node


def fill(text, data, item=None):
    def sub(m):
        v = lookup(data, m.group(1), item)
        return str(v) if isinstance(v, (str, int, float)) else m.group(0)
    return PLACEHOLDER.sub(sub, text)


def shown(node, data, item):
    when = node.get("when")
    if not when:
        return True
    v = lookup(data, when, item)
    return bool(v)


def tree(nodes, data, item=None):
    """Short form: Name [children], repeated siblings as Name ×n."""
    out = []
    for node in nodes:
        if not isinstance(node, dict) or not shown(node, data, item):
            continue
        use = node.get("use", "?")
        if use in SKIP:
            continue
        count = 1
        if node.get("each"):
            items = lookup(data, node["each"], item)
            count = len(items) if isinstance(items, list) else 1
            item_for_children = items[0] if isinstance(items, list) and items else None
        else:
            item_for_children = item
        children = tree(node.get("children", []), data, item_for_children)
        for slot in (node.get("slots") or {}).values():
            children += tree(slot, data, item_for_children)
        if use in FLATTEN or use in ("RawText", "Text"):
            out += children
            continue
        label = use
        if use == "Image" and node.get("src"):
            label = f"Image {fill(str(node['src']), data, item)}"
        part = f"{label} [{', '.join(children)}]" if children else label
        if count > 1:
            part = f"{part} ×{count}"
        if out and out[-1] == part:
            out[-1] = f"{part} ×2"
        elif out and re.fullmatch(re.escape(part) + r" ×(\d+)", out[-1]):
            n = int(out[-1].rsplit("×", 1)[1]) + 1
            out[-1] = f"{part} ×{n}"
        else:
            out.append(part)
    return out


def texts(nodes, data, found, item=None):
    for node in nodes:
        if not isinstance(node, dict) or not shown(node, data, item):
            continue
        sub_item = item
        if node.get("each"):
            items = lookup(data, node["each"], item)
            sub_item = items[0] if isinstance(items, list) and items else None
        for key in TEXT_KEYS:
            v = node.get(key)
            if isinstance(v, str) and v.strip():
                t = fill(v, data, sub_item).replace("**", "").replace("[[", "").replace("]]", "").replace("\n", " ").strip()
                if t and "{" not in t and t not in found:
                    found.append(t)
        texts(node.get("children", []), data, found, sub_item)
        for slot in (node.get("slots") or {}).values():
            texts(slot, data, found, sub_item)
    return found


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    product = sys.argv[1]
    root = os.path.join(DS, "products", product, "screens")
    name = json.load(open(os.path.join(DS, "products", product, "product.json")))["name"]
    figma = json.load(open(os.path.join(DS, "products", product, "product.json"))).get("figma", {}).get("screens")
    groups = OrderedDict()
    files = sorted(f for f in glob.glob(os.path.join(root, "**", "*.json"), recursive=True) if "/specimen/" not in f)
    for path in files:
        screen = json.load(open(path))
        rel = os.path.relpath(path, root)[:-5]
        group = screen.get("flow") or rel.split("/")[0].replace("-", " ").capitalize()
        groups.setdefault(group, []).append((rel, screen))
    published = PUBLISHED_NAME.get(product, product)
    heading = f"Pyffe ({name} in vibeDesignTool)" if published != product else name
    L = [f"# {heading}: screens", "",
         f"Every screen state built in vibeDesignTool for {name}, {len(files)} in all, grouped by flow. "
         f"Generated from the screen files by `tools/specs/screens-catalogue.py {product}`; do not edit by hand.", "",
         "Each entry gives the screen's name in vibeDesignTool, its Figma frame"
         + (f" (in file `{figma}` unless noted)" if figma else "")
         + ", what it is, the components it is built from (outermost first, `[…]` holds what is inside, `×n` repeats), and the copy on it. "
         "Use it to find the screen a request means and the parts to build it from. Component specs: `components/` here and the core `specs/components/`.", ""]
    for group, entries in groups.items():
        L += [f"## {group}", ""]
        for rel, s in entries:
            data = s.get("data", {})
            title = s.get("title") or rel.replace("/", " / ").replace("@", " · ")
            source = s.get("source") or {}
            node = source.get("figma")
            where = f"Figma `{node}`" + (f" in file `{source['file']}`" if source.get("file") else "") if node else "no Figma frame"
            flags = []
            if s.get("platform") and s.get("platform") != "ios":
                flags.append(s["platform"])
            if s.get("appearance") == "dark":
                flags.append("dark")
            if s.get("variantOf"):
                flags.append(f"option of {s['variantOf']}")
            L.append(f"### {title}")
            L.append("")
            L.append(f"`{rel}` · {where}" + (f" · {', '.join(flags)}" if flags else ""))
            L.append("")
            if source.get("note"):
                L += [source["note"].strip(), ""]
            parts = tree(s.get("body", []), data)
            L += ["Built from: " + (", ".join(parts) if parts else "primitives only"), ""]
            copy = texts(s.get("body", []), data, [])
            if copy:
                shown_copy = copy[:12]
                L += ["Copy: " + " · ".join(f"\"{t}\"" for t in shown_copy) + (" …" if len(copy) > 12 else ""), ""]
    out_dir = os.path.join(DS, "specs", "products", published)
    os.makedirs(out_dir, exist_ok=True)
    out = os.path.join(out_dir, "screens.md")
    open(out, "w").write("\n".join(L).rstrip() + "\n")
    print(f"{os.path.relpath(out, REPO)}: {len(files)} screens in {len(groups)} groups")


if __name__ == "__main__":
    main()
