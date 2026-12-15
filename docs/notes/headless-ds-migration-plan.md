# Migration plan: vibeDesignTool foundation and components → headless-design-system

Written 2026-12-15, revised four times the same day after Hien's answers (section 0). A plan only: nothing in either repo was changed except this file.

Goal: PMs can use what vibeDesignTool has built and measured in their own AI flows, through headless-design-system (`donghuc/headless-design-system`, local clone `~/Documents/Claude/Projects/KinShield/Headless Design System (KinShield)`). That covers the product-agnostic foundation and components, and (since decisions 9 and 10) the KinShield/Pyffe and KinSense 2.0 product layers. KChat stays out; it gets its own repo later. headless-design-system keeps only KChat's brand tokens.

Read for this plan: this repo's `design-system/`, `docs/context.md`, `docs/formats.md`, `docs/notes/kchat-component-inventory.md`, `tools/token-generator/generate.py`, and the Swift that draws the Headless components (`player/Player/Player/Spike/Components.swift`), because most measured values are only written there. In headless-design-system: `SKILL.md`, `PROTOTYPING.md`, `readme.md`, `CHANGELOG.md`, `core/`, `products/`. The GitHub `main` (last commit 44b43e5, 2026-10-28) has the same files as the local clone.

## 0. Decisions (Hien, 2026-12-15)

1. **This repo holds the latest tokens and foundation; headless-design-system is out of date.** Where the two differ, this repo wins. Tokens are exported from this repo's generator output (`products/<product>/generated/tokens-*.json`, which comes from the production token repo `DS Token repo/headless`). headless-design-system's `fig-tokens.css` and `brand-modes.css` are no longer the reference.
2. **The deliverable is a plain spec per component**, not React. Each component gets one Markdown file: what it is, its props and states, every measured value as a token, the Figma node, what is not measured yet, and a usage example. Any AI tool can read it (Claude Design, Claude Code, ChatGPT, a PM's own prompt), and it is not tied to JSX.
3. **The existing JSX is rebuilt from the specs later.** Until then `core/components/*.jsx`, the cards, `_ds_bundle.js` and the Claude Design project stay as they are, and `SKILL.md` and `readme.md` say the specs win where the two differ.
4. **Specs are written in this repo** (`design-system/specs/`) and copied into headless-design-system by a script. This repo stays the one upstream.
5. **The brands no product here uses are kept:** `default`, `shieldnet-360` and `skytrack` get token files from the token repo, which needs a `--brand` option in the generator.
6. **headless-design-system's `products/kinsense` (KinSense 1, blue) is retired.** KinSense there means KinSense 2.0 from this repo, on the Strazee tokens.
7. **The checked colour in KinShield's SelectCard (`sem.icon.info`) is Pyffe's choice, not the library's.** This repo is the reference: the colour belongs to the KinShield/Pyffe product layer, and the Checkbox spec does not take it.
8. **Status bar, home indicator and keyboard are left to each AI tool.** No spec.
9. **Pyffe is KinShield.** headless-design-system's Pyffe layer is replaced by this repo's KinShield foundation and design: its 38 components, product overrides, 224 screens, images and icons. The old `Py*` components, patterns, templates and UI kit there are retired.
10. **KinSense 2.0 is the latest KinSense.** This repo's `products/kinsense` (Figma `9bZr7WmE3EjEGAye9R6ZdU`, Strazee brand) replaces the retired KinSense 1 layer.

Folders in headless-design-system (my call, as asked):
- **KinSense 2.0 → `products/kinsense/`.** The product's name did not change, so the folder keeps its name. KinSense 1 moves to `_to_delete/` first (step 7).
- **This repo's `products/kinshield/` → `products/pyffe/`**, and the brand mode stays `data-mode="pyffe"`. The app's screens, its Figma file ("Pyffe") and its brand file (`pyffe-brand-tokens.json`) all say Pyffe; only this repo still says KinShield (`products/kinshield/context.md`, "Name"). PMs already write `Product: Pyffe`, and keeping the name avoids breaking that. The publish script maps `kinshield` → `pyffe`, and every product spec says "KinShield in vibeDesignTool" once. Renaming this repo's folder to `pyffe` would remove the mapping, but it touches the Player, the app and 224 screen files, so it is not part of this plan.

What follows from them:
- Conflicts C1–C9 (section 4) are settled in this repo's favour. What is left is writing the change down, plus fixing the headless-design-system rules that contradict it (the "pill on every badge and chip" rule).
- The JSX work in the first version of this plan moves to the last phase (section 6, step 12). Specs go in a new top-level `specs/` folder in headless-design-system.
- The spec says plainly what was not measured. This repo's 28 Headless components are drafts that cover only the variants one product used, and the spec must not hide that.

## 1. Corrections to the brief (from the first version, still true)

1. **headless-design-system has no `products/kinshield` and no recipes folder.** KinShield became `products/pyffe` on 2026-10-27 (old layer in `_to_delete/`). The rule "a pattern only if it anchors a tab, recurs, has product-specific shape or carries states" comes from `products/pyffe/PLAN.md`. Recipes were a section of `SKILL.md`, removed in the Pyffe rewrite.
2. **Checkbox is a poor example.** This repo has no Headless Checkbox; its only `Checkbox` is KChat Mobile's, which is excluded. The one Headless checkbox measured here sits inside KinShield's `SelectCard` (ds-checkbox M: 24, radius 6, chosen `sem.icon.info`, not chosen white with a 1.5 `sem.border.bolder` edge). Its size, radius and unchecked edge go into a partial Checkbox spec. The checked colour is Pyffe's (decision 7), so the spec lists it under "Not measured yet", to be read from `ds-checkbox` in Headless Figma.
3. **Sheet and Badge are not new.** Both exist in headless-design-system; this repo adds measured values and variants.
4. **"Pattern" in headless-design-system means a product-level screen block.** Product-agnostic work ends as a **component spec** or a **recipe**. The criterion "product-specific shape" cannot apply to it, so section 5 uses the other three.
5. **The product-agnostic part is small:** 28 Headless component manifests (all `status: draft`), the foundation primitives, the Headless icon pack and the token pipeline. The bulk is product work: KinShield (38 components, 224 screens) and KinSense 2.0 (1 component, 273 screens plus 2 specimens), both migrated since decisions 9 and 10. KChat Mobile (71 components, 100 screens) stays out.

## 2. What is product-agnostic and what is KChat-specific

### Product-agnostic: migrated

| Here | What it is | Becomes |
|---|---|---|
| `design-system/systems/headless/components/*.json` (28) + `Components.swift` | Headless DS components (`ds-*`, Figma `HopREkS8bhWTD5FZ9OH0cj`), measured on KinSense and KinShield screens | One spec each in `specs/components/`, or a recipe (section 5) |
| `products/kinshield/generated/tokens-{light,dark}.json`, `products/kinsense/generated/tokens-light.json` | Resolved tokens: `sem`, `ramps`, `palette`, `comp`, `spacing`, `radius`, `textStyles` | `specs/tokens/` (section 3.2) |
| `design-system/systems/headless/icons/svg/` | 3,145 SVGs from the Headless Assets file | The 9 SVGs headless-design-system lacks (section 3.3) |
| `docs/formats.md` §2 (manifest prop types) | The vocabulary of props | The spec's prop table uses the same types, so a later script can check specs against manifests |

### Product layers: migrated (decisions 9 and 10)

| Here | Becomes in headless-design-system |
|---|---|
| `products/kinshield/context.md`, `product.json` | `products/pyffe/README.md`: what the product is, brand, fonts, platforms (iOS and Android), Figma files, voice |
| `products/kinshield/components/*.json` (38) + `KinShield.swift` | `products/pyffe/components/<Name>.md`, one pattern spec each (section 5) |
| `products/kinshield/overrides/components.json` | `products/pyffe/overrides.md`: Pyffe's values for core components (Button fills, ListItem gaps), plus the Checkbox checked colour (decision 7) |
| `products/kinshield/screens/` (224, 20 flows) | `products/pyffe/screens.md`: a generated catalogue, the screen-level recipes (section 3.4) |
| `products/kinshield/images/` (72 files, 7 MB), `icons/svg/` | `products/pyffe/assets/`, same subfolders |
| `products/kinsense/context.md`, `product.json` | `products/kinsense/README.md` |
| `products/kinsense/components/MapPin.json` | `products/kinsense/components/MapPin.md` |
| `products/kinsense/overrides/components.json`, `tokens.json` | `products/kinsense/overrides.md` (the token overrides are already inside the exported tokens; listed for reference) |
| `products/kinsense/screens/` (273, specimens left out) | `products/kinsense/screens.md` |
| `products/kinsense/images/` (77 files, 12 MB), `icons/svg/` | `products/kinsense/assets/` |

### Product-agnostic: not migrated

- `foundation/primitives.json` (Stack, RawText, Image, Icon, Shape, Spacer, Scroll, Free, Overlay, Keyboard): the Player's layout vocabulary, not design system parts. Any target (HTML, SwiftUI, Figma) has its own.
- Status bar, home indicator and keyboard (decision 8). The Player draws them for iOS and Android; AI tools draw their own. `specs/README.md` says so in one line.
- Screen and flow JSON files themselves (the screens go over as a generated catalogue, 3.4), and Player-only props (`x`/`y`, `when`, `layoutFrom`, `scrollY` as a number, `overrides`).

### KChat-specific: excluded

- `design-system/systems/kchat-mobile/` (all 71 manifests and the README) and `KChatMobile.swift`. This includes the generic-looking ones (Checkbox, Badge, Sheet, Radio, Tabs, Tooltip, Skeleton, Hint, ProgressBar, Stepper, BottomDock, Toggle, Modal, SnackBar): they are KChat Mobile Library specs on KChat's tokens, and KChat "does not extend Headless" (`context.md`, 2026-12-09).
- `design-system/products/kchat/` (screens, icons, images, generated tokens), `docs/notes/kchat-component-inventory.md`, `docs/notes/kchat-ds-survey.md`, KChat entries in `docs/context.md`.
- **Kept:** KChat's brand ramp and font, exported from `products/kchat/generated/tokens-light.json` (section 3.2). That replaces headless-design-system's current `kchat` ramp, which is wrong (C1).

## 3. Translation

### 3.1 Component spec format

One file per component: `specs/components/<Name>.md`. The name is this repo's manifest name. The sections are fixed, so an AI tool can rely on them:

```markdown
# Sheet

Figma: ds-sheet, Headless DS HopREkS8bhWTD5FZ9OH0cj (key 18cf455e…). Status: draft.
Measured on: KinSense Family details, Places, add-place form (2026-12-04 to 12-07).

## What it is
A bottom sheet with a handle and a content area. Use it for pickers, explainers and
forms that keep the screen behind them. Use Modal for a short centred decision.

## Props
| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| type | enum | modal, inline | modal | Type (Modal, Suplementary) |
| height | enum | hug, full | hug | Height (Hug Content, Full Screen) |
| title | text | | | Header |
| subtitle | text | | | |
| titleSize | enum | S, M | S | |
| headerLead | icon | | | |
| buttons | slot | Button | | Button Dock |

## Anatomy and values (modal)
- Scrim over the whole screen (sem.surface.scrim). Sheet: sem.surface.primary,
  top corners radius.24, shadow up 200.
- Handle: 52 × 4 pill, black at 10%, 8 above and below (a 20 row).
- Header (with title): 56 high, title heading-s semibold, sem.text.primary, one line.
  With subtitle: 70 high, subtitle caption-l sem.text.tertiary. titleSize M: heading-m.
  With headerLead: a Ghost-Secondary M icon button, then the title in body-l semibold.
- Content: 20 at the sides; 8 above under a header, 20 without; 20 below above a
  button dock, 32 without. Children spacing.12 apart.
- Button dock, then 20 for the home indicator.
- height full: the sheet's top sits 40 below the screen's top.

## States
modal hug, modal full, inline (resting), inline (pulled up: header stays, content scrolls).

## Not measured yet
Fixed height, the scrollbar, the header's trail button.

## Example
Sheet type=modal title="Choose a language" buttons=[Button "Save" Primary L fullWidth],
content: ListItem type=Setting: Single-Select × 4.
```

Translation rules, from the Player manifest and Swift to the spec:
- **Props** come from the manifest. Figma spellings become lower-case values, with the Figma name in the last column (`"Suplementary"` → `inline`). Events become one line: "Emits: dismiss, tapScrim".
- **Values** come from `Components.swift`: the code and its comments, which say what was measured and where. Every colour, space, radius and text style is written as a token name from `specs/tokens/`. A literal is written only where the Swift uses one, and marked as a literal (the handle's 10% black above).
- **`overridable`** becomes a line under Props: what a product may change. Product overrides themselves (KinShield's Button fills) go to the product layer, not the spec.
- **`note`** ("Not built: …") becomes "Not measured yet".
- Where headless-design-system's old JSX has a prop this repo never built (Sheet `height` as a number, SheetHeader trailing), it goes under "Not measured yet", not into Props, until it is read from Figma.

Token names in specs use this repo's dotted form (`sem.surface.primary`, `spacing.12`, `radius.24`, `heading-m`). `specs/tokens/README.md` gives the CSS spelling once (`--sem-surface-primary`), for anyone building HTML.

### 3.2 Tokens

`specs/tokens/` holds:
- `<mode>-light.json` and `<mode>-dark.json`, copied from this repo's generator output in its current shape (`sem`, `ramps`, `palette`, `comp`, `spacing`, `radius`, `textStyles`). Each is resolved: plain values, no references.
- `README.md`: what each group is, how to name a token, which file to use per product, and that the files are generated here and never edited there.

Which modes:

| Mode | Source here | Status |
|---|---|---|
| pyffe | `products/kinshield/generated/` light and dark | Ready |
| kinsense (KinSense 2.0, Strazee brand) | `products/kinsense/generated/` light | Ready; no dark file yet. Replaces the old blue `kinsense` mode (decision 6) |
| kchat | `products/kchat/generated/` light and dark | Ship `ramps` (brand, brand-alt) and the font only |
| default, shieldnet-360, skytrack | Brand files in `DS Token repo/headless/brand/` (`default-`, `shieldnet-`, `skytrack-brand-tokens.json`); no product here uses them | Kept (decision 5): needs the generator's `--brand` option. Light and dark from the token repo's color-mode; no product overrides |

The generator takes a product name, not a brand file. To export a brand no product uses, it needs a `--brand <file>` option (a small change in `tools/token-generator/generate.py`, in this repo). An export script (`tools/token-generator/export-specs.py`, new) copies the files into a headless-design-system checkout.

KinSense's overrides (`strazee-override.json`, the per-heading letter spacing) are already applied in its generated file. That is right for the strazee mode, but it means the file is KinSense's, not a clean Strazee brand. Say so in the README.

### 3.3 Icons

This repo's Headless SVGs are a superset of headless-design-system's 3,136, with 9 more files: `face-kid` and `list-x` in all four styles, and `asset-avatar-location-pointer.svg`. Copy those 9 into `core/assets/icons/svg/<style>/`. The SVGs are already plain, so no icon spec is needed beyond a README line on naming. `icons.json` and `colors.json` are the Player's format and stay here. Fix `ic-solid-2t-face-kid` (black fills, task P-10) in Figma first, or note it.

### 3.4 Product layers

A product spec folder has four parts:
- **`README.md`**, written by hand from `context.md` and `product.json`.
- **`components/<Name>.md`**, the same template as the core specs (3.1). Values come from `KinShield.swift` (or MapPin's view), with core component names where a pattern is built from one (AlertItem is a ListItem with a DeviceAvatar lead).
- **`overrides.md`**, generated from `overrides/components.json`: one table of component, key and token, with the manifest's note as text.
- **`screens.md`**, generated by a new script (`tools/specs/screens-catalogue.py`) from the screen files. One entry per screen state, grouped by `flow`, with:
  - the title, the Figma node and `source.note`
  - the component tree in short form, e.g. `PageSheet > MascotTitle, ChatColumn [ChatBubble ×3, ScanResult], AskBar`
  - the sample `data` text that matters, such as headings and button labels

  Generated, so it never drifts from the screens. These are the screen-level recipes: a PM asks for "Scam Check, high risk", and the catalogue says which patterns make it.

KinSense's 273 screens have no `title` or `flow` (`docs/formats.md` says so). Its catalogue can group by folder (family, home, onboarding, places, pricing, settings) for now. Adding titles and flows is a separate task here, which makes the catalogue searchable.

## 4. Conflicts with headless-design-system

All settled by decision 1 (this repo wins). The column says what the spec states and what in headless-design-system must change.

| # | Where | Spec says (this repo) | Out of date in headless-design-system |
|---|---|---|---|
| C1 | KChat ramp | brand-500 `#6549F2`, brand-600 `#553BD8`, brand-400 `#8578FF` | `brand-modes.css` kchat: every step but 50 and 950 differs |
| C2 | Pyffe ramp | Pyffe brand file | 5 steps off (150, 200, 250, 750, 850) |
| C3 | KinSense | Strazee lime, Brygada 1918 / Hanken Grotesk, Figma `9bZr7WmE3EjEGAye9R6ZdU` | Blue `#4081F1`, Zalando Sans, Figma `o2bnGtVcSTu3zZLfr2hY5t` (KinSense 1) |
| C4 | Badge | M and L at radius 4; L 26 high with a 2 pt border | Pill rule; `Badge.jsx` radius 9999 |
| C5 | Chip | Square=True: 40 high, radius 8 | Pill only |
| C6 | Callout | radius 8; Neutral, Warning, Critical | radius 12 |
| C7 | Divider | 0.5, `sem.border.base` | 1 px `black-a8` |
| C8 | Tabs | Pills type | Underline only |
| C9 | Names | InputVerify, InputTextarea, Sheet type modal/inline | CodeInput; no textarea; Sheet always modal |
| C10 | Checkbox colour | Settled (decision 7): `sem.icon.info` is Pyffe's; the library's checked colour is not measured here | `Checkbox.jsx` uses brand, also unconfirmed. The spec leaves it open until `ds-checkbox` is read |
| C11 | Stale docs | — | `SKILL.md` "Not in the system yet" lists parts that exist; `_ds_manifest.json` lists retired parts; `readme.md` counts six modes, there are seven |

C4 and C5 break a written rule: `SKILL.md` and `readme.md` call the pill on every badge and chip "the signature shape". The spec index states the real rule instead: pills on buttons, avatars and search fields; badges and square chips per their specs.

Product layers, settled by decisions 9 and 10:

| # | Where | This repo (wins) | headless-design-system (retired) |
|---|---|---|---|
| C12 | Pyffe components | 38 KinShield components, measured on Figma `PBk4F1PFus8LNKwIQgOMdf` in 2026-12 | About 36 `Py*` components and 6 pattern files from the same file, 2026-10 |
| C13 | Pyffe pictures | 19 mascot poses, 17 illustrations, 24 permission screenshots, backgrounds, app icons | 45 mascot and hero PNGs, 5 logo SVGs. About 25 have no file of the same name here. Some are the same picture under another name (`risk-detected` / `high-risk`), some are poses no screen here uses |
| C14 | KinSense | 1 component (MapPin), 273 screens of KinSense 2.0 | 18 patterns of KinSense 1 |

C13: before retiring, compare the 45 pictures by eye. Keep the ones this repo lacks in `products/pyffe/assets/extra/`, listed as "not on any screen here", so PMs still have the poses. Logos: the Pyffe SVG logos there are vectors and this repo has only `brand/lockup.png`, so keep the SVGs.

**A risk in the core specs:** most Headless components here were first measured on KinSense screens. KinShield's overrides note says the Player's Button "otherwise draws KinSense's values". So some values in the core specs may be KinSense's, not the library's. Each spec says which product it was measured on, and Button's defaults get one read against `ds-button` in Headless Figma before its spec is final. A KinSense-only value found that way moves to `products/kinsense/overrides.md`.

## 5. Component spec or recipe

A **spec** when the part carries states (variants, sizes, selection, focus, error), recurs, or anchors a screen layer (Sheet, Modal). Otherwise a **recipe**: a short entry in `specs/recipes.md` naming the specs and tokens to compose.

### Core specs (27: the 26 manifests that are not recipes, plus Checkbox)

| Spec | Notes |
|---|---|
| Sheet, Modal, Scrim, Snackbar | Screen layers; Sheet as in 3.1. Modal: Dialog, Dialog-Simple, stacked buttons, Loading |
| Button | Primary, Secondary, Critical, White, Ghost, Outline families; XS–XL; `action.*` text styles |
| ButtonDock, NavTop | Screen chrome |
| Badge | M, L, square (C4) |
| Chip | Square M, enabled and selected (C5) |
| Tabs | Pills only so far (C8) |
| Callout | Neutral, Warning, Critical (C6) |
| Divider | Horizontal line (C7) |
| Card | Alpha, Border, Shadow; selected via overrides |
| ListItem | Default; Setting: Single-Select |
| Avatar, AvatarLocation | Image, initials, icon; map pin (Count=1 only) |
| Switch, Radio | Size L / M, on and off |
| Checkbox | Partial: size M 24, radius 6, unchecked white with a 1.5 `sem.border.bolder` edge, measured inside SelectCard. Checked colour not measured (C10) |
| SearchBar, InputInline, InputVerify, InputTextarea | Fields; each lists its unmeasured states |
| SectionTitle, Link | Size S; size XS |
| Tooltip | Type=Complex, arrow up, down, left |
| AvatarImage | Image=Custom only. A spec, not a recipe: it is on 18 KinSense screens (the first version of this plan said "a few"; counted wrong) |

### Recipes (in `specs/recipes.md`)

- **System alert** (SystemAlert): by its own manifest note it is not a DS component; it shows where iOS asks for a permission.
- **Text styles** (Text): the table of text styles and weights lives in `specs/tokens/README.md`. No component.
- Recipes from the old KinShield `SKILL.md` that are product-agnostic, if they still hold: pull-to-refresh; consent and limit-reached dialogs as Modal.

### Product patterns

The full rule applies here: a pattern spec when the part anchors a screen or recurs on 2+ screens, has product-specific shape, or carries states. Screen counts, from this repo's screen files:

- **KinShield: all 38 pass.** 34 are on 3 or more screens (SingleCard 114, TopBar and PageSheet 107, AskBar 45, ChatBubble 43, AlertItem 33 …). ProgressRing and SelectCard are on 2 and carry states. CallAlert (1 screen) has the product's own shape and states. Rings (1 screen, the onboarding Hello) is a product-specific shape with no states; it gets the shortest spec and goes last.
- **KinSense: MapPin** (40 screens).
- **Screens are recipes**, generated (3.4). No screen becomes a pattern.

## 6. Files and order of work

Most of the work is in this repo, because the specs are written from its manifests and Swift. Only the copy step touches headless-design-system.

1. **Template, here.** Done 2026-12-15: `docs/notes/component-spec-template.md` (sections, rules, example notation, checks) and the first spec, `design-system/specs/components/Sheet.md`. Waiting for Hien's review before the other 26 and the 39 product specs; the format is the costly thing to change later.
2. **Tokens, here.**
   - `generate.py`: a `--brand <file>` option, for default, shieldnet-360 and skytrack. Product runs stay byte-identical (check KinSense, KinShield and KChat output before and after).
   - New `tools/token-generator/export-specs.py`: writes `specs/tokens/*.json` and fills the README's tables.
   - Dark for strazee only if KinSense has a dark design (it has none today).
   - Export the effect tokens too. Specs name shadows as `effect.shadow.up.200` and so on, but the generator does not output `effect.json` today (found while writing Sheet).
2b. **Done 2026-12-15 (steps 2 to 4):**
   - **Tokens.** `generate.py --brand <file> --out <file>`. Product output is byte-identical before and after (checked with shasum on all 16 generated files). `tools/token-generator/export-specs.py` writes `design-system/specs/tokens/`: 11 files (pyffe light/dark, kinsense light, kchat light/dark brand only, default, shieldnet-360 and skytrack light/dark) with `effects` and `fonts`, plus a README.
   - **Specs.** All 27 core specs are in `design-system/specs/components/`, plus `specs/README.md` (the index) and `specs/recipes.md` (text, text with bold or linked words, the system alert).
   - **Checker.** `tools/specs/check.py`: 27 of 27 pass.
   - **Screen catalogue script.** `tools/specs/screens-catalogue.py` (for steps 8 and 10) writes `specs/products/pyffe/screens.md` (224 screens) and `specs/products/kinsense/screens.md` (273).
   - **The main finding: many "library" values are one product's.** Writing the specs confirmed the risk in section 4. The core components were drawn first for KinSense, and many defaults are KinSense's values or literals. The specs say so value by value. The ones that most need a read of Headless Figma:
     - Button: the Primary fill default is KinSense's older green; the Secondary, Critical and Primary-Alt fills are literals equal to KinSense's `comp.button.*`.
     - Badge, Chip, Radio and Switch: the colours are KinSense's.
     - Avatar: the initials font is hard-coded to Brygada 1918, and which fill is the library's is unclear.
     - SectionTitle: two different looks are both called Size=S (KinSense subheading-m vs KinShield caption-m).
     - Radio and Switch: Pyffe's Figma draws them blue. Already decided (Hien, 2026-12-15, `docs/kinshield-plan.md`): they stay in the product's cyan.
     - Tabs and Link: measured on KinShield only.
     - Many props are in manifests but not drawn. Each spec names them under Source.

   These are Player and manifest issues as much as spec issues. Fixing the Player's defaults (KinSense values into KinSense's overrides) is a separate task here.
3. **Specs, here,** in `design-system/specs/` (decision 4), most used first:
   1. Sheet, Modal, Button, ListItem, NavTop, ButtonDock
   2. Badge, Chip, Tabs, Callout, Divider, Card
   3. the fields
   4. the rest
4. **Checker, here.** A short script that reads each spec's Props table and compares it with the manifest's `props`. A manifest change then flags its spec. Without this, the specs drift the first time a component gains a prop.
5. **Copy into headless-design-system** with a new `tools/specs/publish.mjs` (or `.py`): it copies `design-system/specs/` to the checkout's `specs/` (product specs under `specs/products/<p>/` go to `products/<p>/`, and the products' images and icons into `products/<p>/assets/`), plus the 9 icon SVGs. It stops if a file there was edited by hand since the last copy. What it copies:
   - `specs/README.md`: the index. It says what a spec is and lists the components, recipes and token modes, then states the rules: sentence case, tokens only, the corrected pill rule, and one product's parts never in another's screens.
   - `specs/components/*.md` (27), `specs/recipes.md`, `specs/tokens/`
   - the 9 icon SVGs and the regenerated `icon-data.js`
6. **Docs there:**
   - `readme.md` and `SKILL.md` point to `specs/` as the current reference.
   - Fix the stale lists (C11).
   - Add a `CHANGELOG.md` entry naming this repo as the source.
   - `SKILL.md` and `readme.md` say: where a `.jsx` and its spec differ, the spec is right; the JSX will be rebuilt from it (decision 3).
7. **Retire KinSense 1 there** (decision 6), the way KinShield was retired on 2026-10-27:
   - Move `products/kinsense/` to `_to_delete/kinsense-retired-<date>/`.
   - Remove its patterns from `SKILL.md`, `readme.md` and `PROTOTYPING.md`. That includes the KinSense prompt examples and the KinSense-App Figma link `o2bnGtVcSTu3zZLfr2hY5t`.
   - The `kinsense` mode in `brand-modes.css` becomes the Strazee ramp and fonts (Brygada 1918, Hanken Grotesk) from `specs/tokens/`.
   - Core components first built for KinSense 1 (AvatarLocation, AvatarStack, BadgeStatus, GridItem, Indicator, SettingsList, IntroLayout, PlanPicker, ProgressBar, Chart) stay in core. Several are in no spec yet; they wait for the JSX rebuild (step 12).
   - `CHANGELOG.md` notes that `products/kinsense/` now means KinSense 2.0 (step 10).
8. **Product specs for Pyffe, here** (decision 9). **Done 2026-12-15:** `README.md` (with the pattern index and Pyffe's choices for core components), 38 pattern specs, `overrides.md` (from `tools/specs/overrides.py`) and `screens.md`. 65 of 65 specs pass `check.py`; it now limits a product's specs to that product's tokens. Every link and `assets/` path resolves. Bugs and loose ends found here, outside the specs:
   - QuoteBox: the `**…**` markup eats the masked email "abc***@email.com" on 5 screens.
   - PermissionRow: "Enable" and "Enabled" are fixed English in Swift.
   - ScanResult: the copy says "What KinShield found", and CallAlert's eyebrow says "Detected by KinShield". The app is called Pyffe.
   - DeviceAvatars critical: every avatar draws a red badge that the next avatar covers.
   - TextField: the caret is drawn before the typed value.
   - BarChart: indigo means SMS in the chart but web in the MiniStat under it.
   - Two slips in screen copy: "Before your turn this on", and a double space in the Caller ID guide.

   The original outline for this step:
   - `README.md` from `context.md`
   - 38 pattern specs, most used first (SingleCard, TopBar, PageSheet, AskBar, ChatBubble, AlertItem, MascotTitle, Stat, IconBox, TextField …), Rings last
   - `overrides.md`, generated
   - `screens.md`, from the catalogue script (written once, used by both products)
   - assets copied by the publish script
9. **Retire the old Pyffe layer there:**
   - Move `products/pyffe/` to `_to_delete/pyffe-retired-<date>/`, except the pictures and logos kept by C13.
   - Remove the Py* sections from `SKILL.md`, `readme.md` and `PROTOTYPING.md` (prompt examples, the Py* chrome rules), and point them to `products/pyffe/` specs.
   - `PyButton` and the other `Py*` names stop existing. The pattern spec names are this repo's (`TopBar`, `PageSheet`). Note in `CHANGELOG.md` that PMs' old prompts with `Py*` names need rewriting.
10. **Product specs for KinSense 2.0, here** (decision 10): `README.md`, `MapPin.md`, `overrides.md`, `screens.md`, assets. Publish into `products/kinsense/`. **Done 2026-12-15.**

**Steps 5, 6, 7, 9 and 11 done 2026-12-15.**
- `tools/specs/publish.py` copied 316 files into headless-design-system. In that repo:
  - The old Pyffe and KinSense 1 folders moved to its `_to_delete/`, which is not tracked. The old Pyffe pictures are kept in `products/pyffe/assets/extra/illus/` and its logos in `assets/logo/`.
  - The Pyffe, KinSense and KChat ramps and KinSense's fonts were updated in `brand-modes.css` and `fonts.css`.
  - The 8 icons were added and `icon-data.js` rebuilt.
  - SKILL.md, readme.md, PROTOTYPING.md and CHANGELOG were rewritten, and the brand cards point at the KinSense 2.0 app icon.
  - Commit `d94d7bf`, pushed.
- Left: re-sync Claude Design (`PROTOTYPING.md` §7, DS owner). Then step 12, the React rebuild.
11. **Record here.** A dated entry in `docs/context.md`: specs are generated from this repo, which is upstream, and headless-design-system is a published copy. Also update the "Old DS repo" finding, which now calls it outdated without saying what replaces it.

12. **Later: rebuild the JSX from the specs** (decision 3), in headless-design-system:
   - one `.jsx` / `.d.ts` / `.prompt.md` per spec, values only from `specs/tokens/`
   - CSS variables generated from `specs/tokens/*.json`, replacing `fig-tokens.css` and `brand-modes.css`
   - the cards regenerated
   - Claude Design re-synced (`PROTOTYPING.md` §7)

   Components the old JSX has and no spec covers (BottomNav, StatCard, PlanPicker, IntroLayout, Chart and others) stay as they are until they get a spec. List them when this step starts.

Rough size: the template and Sheet take one session. Then about 6 specs a session (each needs a Swift read), so about 4 sessions. Tokens, `--brand` and export take one session, and the publish script and docs another. Pyffe's 38 pattern specs take about 6 sessions (KinShield.swift is 2,259 lines to read); the catalogue script one; KinSense one. The JSX rebuild (step 12) is sized when it starts.

## 7. Open questions for Hien

Answered 2026-12-15: the JSX layer (decision 3), where specs are written (4), the unused brands (5), the old KinSense folder (6), the checkbox colour (7), device chrome (8), Pyffe (9), KinSense (10).

None open. Two things to look at when they come up, not now:
- C13: the Pyffe pictures to keep, by eye, before the old layer is retired.
- Button's library values (the risk under section 4), at the Button spec.
