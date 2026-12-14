# File formats

The rules for every file format are in `docs/formats.md`; the validator (`tools/vdt/vdt.mjs`) is the working definition, and the files under `design-system/` are the live examples. This page only points to them (until 2026-12-14 it repeated the rules and had fallen behind).

| Format | Live example |
|---|---|
| Product file | `design-system/products/kchat/product.json` |
| Component manifest entry | `design-system/systems/kchat-mobile/components/Button.json` |
| Primitives (layout building blocks) | `design-system/foundation/primitives.json` |
| Screen file | `design-system/products/kchat/screens/home/chats@default.json` |
| Flow file | a project's `flows/main.json` (projects live outside the repo, in `../projects`) |
| Icon pack | `design-system/products/kchat/icons/icons.json`, built by `tools/icon-pack/build.py` |

Check a file: `node tools/vdt/vdt.mjs validate <file or folder>`.
