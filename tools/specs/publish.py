#!/usr/bin/env python3
"""Copy the specs, tokens, product pictures and missing icons into a headless-design-system checkout.

Usage (from the repo root):
    python3 tools/specs/publish.py "<path to headless-design-system>" [--dry-run]

What goes where:
    design-system/specs/{README.md, recipes.md, components/, tokens/}    -> specs/
    design-system/specs/products/<p>/                                  -> products/<p>/
    design-system/products/<source>/images/<sub>/                      -> products/<p>/assets/<sub>/
    design-system/products/<source>/icons/svg/                         -> products/<p>/assets/icons/
    Headless ic-* icons missing there (systems/headless/icons/svg/)   -> core/assets/icons/svg/<style>/
KinShield's folder here publishes as pyffe there (plan, section 0). Keyboard pictures are left
out: device chrome is left to each AI tool (decision 8).

The checkout keeps a record of what was published (specs/.published.json: path and hash). The
script stops, writing nothing, if a file it published was changed there since, so an edit made
there is not overwritten unseen. It never deletes or commits; run git there yourself.
After copying icons, run `node core/assets/icons/build-icons.mjs` there.
"""
import hashlib, json, os, shutil, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
DS = os.path.join(REPO, "design-system")
SPECS = os.path.join(DS, "specs")
PRODUCTS = {"kinshield": "pyffe", "kinsense": "kinsense"}   # source here -> folder there
RECORD = os.path.join("specs", ".published.json")


def sha(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()


def plan(target, record):
    """[(source, destination relative to target)]"""
    pairs = []

    def tree(src_dir, dst_dir, skip=lambda name: False):
        for root, _dirs, files in os.walk(src_dir):
            for name in sorted(files):
                if name.startswith(".") or skip(name):
                    continue
                src = os.path.join(root, name)
                pairs.append((src, os.path.join(dst_dir, os.path.relpath(src, src_dir))))

    for name in ("README.md", "recipes.md"):
        pairs.append((os.path.join(SPECS, name), os.path.join("specs", name)))
    tree(os.path.join(SPECS, "components"), os.path.join("specs", "components"))
    tree(os.path.join(SPECS, "tokens"), os.path.join("specs", "tokens"))
    for source, published in PRODUCTS.items():
        tree(os.path.join(SPECS, "products", published), os.path.join("products", published))
        tree(os.path.join(DS, "products", source, "images"), os.path.join("products", published, "assets"),
             skip=lambda n: "keyboard" in n)
        tree(os.path.join(DS, "products", source, "icons", "svg"), os.path.join("products", published, "assets", "icons"))
    # Headless icons the checkout lacks. Existing ones are theirs; they are not replaced.
    ours = os.path.join(DS, "systems", "headless", "icons", "svg")
    for root, _dirs, files in os.walk(ours):
        for name in sorted(files):
            if not name.endswith(".svg"):
                continue
            style = name.split("-")[1] if name.startswith("ic-") else None
            style_dir = {"line": "ic-line", "solid": "ic-solid"}.get(style)
            if name.startswith(("ic-line-2t-", "ic-solid-2t-")):
                style_dir = name[:len("ic-line-2t")] if name.startswith("ic-line-2t") else name[:len("ic-solid-2t")]
            if not style_dir:
                continue
            dst = os.path.join("core", "assets", "icons", "svg", style_dir, name)
            if not os.path.exists(os.path.join(target, dst)) or dst in record:  # ours to keep in step
                pairs.append((os.path.join(root, name), dst))
    return pairs


def main():
    args = [a for a in sys.argv[1:] if a != "--dry-run"]
    dry = "--dry-run" in sys.argv
    if len(args) != 1 or not os.path.isdir(args[0]):
        sys.exit(__doc__)
    target = os.path.abspath(args[0])
    if not os.path.exists(os.path.join(target, "SKILL.md")):
        sys.exit(f"{target} does not look like headless-design-system (no SKILL.md)")
    record_path = os.path.join(target, RECORD)
    record = json.load(open(record_path)) if os.path.exists(record_path) else {}

    edited = [p for p, h in record.items() if os.path.exists(os.path.join(target, p)) and sha(os.path.join(target, p)) != h]
    if edited:
        print("Stopped: these published files were changed in the checkout since the last publish:")
        for p in edited:
            print("  " + p)
        print("Move the change into vibeDesignTool, or restore the file there, then publish again.")
        sys.exit(1)

    pairs = plan(target, record)
    new, changed, same = [], [], 0
    for src, dst in pairs:
        full = os.path.join(target, dst)
        if not os.path.exists(full):
            new.append(dst)
        elif sha(full) != sha(src):
            changed.append(dst)
        else:
            same += 1
    gone = sorted(set(record) - {dst for _src, dst in pairs})
    print(f"{len(new)} new, {len(changed)} changed, {same} unchanged" + (f", {len(gone)} no longer published" if gone else ""))
    if dry:
        for d in new[:40]:
            print("  new     " + d)
        for d in changed[:40]:
            print("  changed " + d)
        for d in gone:
            print("  gone    " + d + " (left in place; delete it there if it should go)")
        return
    for src, dst in pairs:
        full = os.path.join(target, dst)
        os.makedirs(os.path.dirname(full), exist_ok=True)
        shutil.copyfile(src, full)
        record[dst] = sha(full)
    for d in gone:
        record.pop(d, None)
    os.makedirs(os.path.dirname(record_path), exist_ok=True)
    json.dump(dict(sorted(record.items())), open(record_path, "w"), indent=1)
    print(f"Published to {target}. Record: {RECORD}.")
    if any(d.startswith("core/assets/icons/") for d in new):
        print("Icons were added: run `node core/assets/icons/build-icons.mjs` there.")


if __name__ == "__main__":
    main()
