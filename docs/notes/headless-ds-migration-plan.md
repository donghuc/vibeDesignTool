# Migration plan: vibeDesignTool foundation and components → headless-design-system

Written 2026-12-15, revised three times the same day after Hien's answers (section 0). A plan only: nothing in either repo was changed except this file.

Goal: PMs can use what vibeDesignTool has built and measured in their own AI flows, through headless-design-system (`donghuc/headless-design-system`, local clone `~/Documents/Claude/Projects/KinShield/Headless Design System (KinShield)`). KChat stays out; it gets its own repo later. headless-design-system keeps only KChat's brand tokens.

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

What follows from them:
- Conflicts C1–C9 (section 4) are settled in this repo's favour. What is left is writing the change down, plus fixing the headless-design-system rules that contradict it (the "pill on every badge and chip" rule).
- The JSX work in the first version of this plan moves to the last phase (section 6, step 9). Specs go in a new top-level `specs/` folder in headless-design-system.
- The spec says plainly what was not measured. This repo's 28 Headless components are drafts that cover only the variants one product used, and the spec must not hide that.

## 1. Corrections to the brief (from the first version, still true)

1. **headless-design-system has no `products/kinshield` and no recipes folder.** KinShield became `products/pyffe` on 2026-10-27 (old layer in `_to_delete/`). The rule "a pattern only if it anchors a tab, recurs, has product-specific shape or carries states" comes from `products/pyffe/PLAN.md`. Recipes were a section of `SKILL.md`, removed in the Pyffe rewrite.
2. **Checkbox is a poor example.** This repo has no Headless Checkbox; its only `Checkbox` is KChat Mobile's, which is excluded. The one Headless checkbox measured here sits inside KinShield's `SelectCard` (ds-checkbox M: 24, radius 6, chosen `sem.icon.info`, not chosen white with a 1.5 `sem.border.bolder` edge). Its size, radius and unchecked edge go into a partial Checkbox spec. The checked colour is Pyffe's (decision 7), so the spec lists it under "Not measured yet", to be read from `ds-checkbox` in Headless Figma.
3. **Sheet and Badge are not new.** Both exist in headless-design-system; this repo adds measured values and variants.
4. **"Pattern" in headless-design-system means a product-level screen block.** Product-agnostic work ends as a **component spec** or a **recipe**. The criterion "product-specific shape" cannot apply to it, so section 5 uses the other three.
5. **The product-agnostic part is small:** 28 Headless component manifests (all `status: draft`), the foundation primitives, the Headless icon pack and the token pipeline. KinShield (38 components, 224 screens), KinSense (275 screens) and KChat Mobile (71 components, 100 screens) are product work.

## 2. What is product-agnostic and what is KChat-specific

### Product-agnostic: migrated

| Here | What it is | Becomes |
|---|---|---|
| `design-system/systems/headless/components/*.json` (28) + `Components.swift` | Headless DS components (`ds-*`, Figma `HopREkS8bhWTD5FZ9OH0cj`), measured on KinSense and KinShield screens | One spec each in `specs/components/`, or a recipe (section 5) |
| `products/kinshield/generated/tokens-{light,dark}.json`, `products/kinsense/generated/tokens-light.json` | Resolved tokens: `sem`, `ramps`, `palette`, `comp`, `spacing`, `radius`, `textStyles` | `specs/tokens/` (section 3.2) |
| `design-system/systems/headless/icons/svg/` | 3,145 SVGs from the Headless Assets file | The 9 SVGs headless-design-system lacks (section 3.3) |
| `docs/formats.md` §2 (manifest prop types) | The vocabulary of props | The spec's prop table uses the same types, so a later script can check specs against manifests |

### Product-agnostic: not migrated

- `foundation/primitives.json` (Stack, RawText, Image, Icon, Shape, Spacer, Scroll, Free, Overlay, Keyboard): the Player's layout vocabulary, not design system parts. Any target (HTML, SwiftUI, Figma) has its own.
- Status bar, home indicator and keyboard (decision 8). The Player draws them for iOS and Android; AI tools draw their own. `specs/README.md` says so in one line.
- Screen and flow files, and Player-only props (`x`/`y`, `when`, `layoutFrom`, `scrollY` as a number, `overrides`).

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

Product-layer collisions (out of scope): this repo's `kinshield` is headless-design-system's `pyffe`. Its 38 KinShield components and the 30-odd `Py*` components were measured on the same Figma file (`PBk4F1PFus8LNKwIQgOMdf`). Bringing KinShield over later means reconciling the two sets, not copying one.

## 5. Component spec or recipe

A **spec** when the part carries states (variants, sizes, selection, focus, error), recurs, or anchors a screen layer (Sheet, Modal). Otherwise a **recipe**: a short entry in `specs/recipes.md` naming the specs and tokens to compose.

### Specs (26: the 25 manifests that are not recipes, plus Checkbox)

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

### Recipes (in `specs/recipes.md`)

- **Avatar image with a fade** (AvatarImage): one variant, no states, a few KinSense screens. A picture with a bottom fade for text on top.
- **System alert** (SystemAlert): by its own manifest note it is not a DS component; it shows where iOS asks for a permission.
- **Text styles** (Text): the table of text styles and weights lives in `specs/tokens/README.md`. No component.
- Recipes from the old KinShield `SKILL.md` that are product-agnostic, if they still hold: pull-to-refresh; consent and limit-reached dialogs as Modal.

## 6. Files and order of work

Most of the work is in this repo, because the specs are written from its manifests and Swift. Only the copy step touches headless-design-system.

1. **Template, here.** Add `docs/notes/component-spec-template.md` with the Sheet spec as its worked example. Review it with Hien before writing the other 25; the format is the costly thing to change later.
2. **Tokens, here.**
   - `generate.py`: a `--brand <file>` option, for default, shieldnet-360 and skytrack. Product runs stay byte-identical (check KinSense, KinShield and KChat output before and after).
   - New `tools/token-generator/export-specs.py`: writes `specs/tokens/*.json` and fills the README's tables.
   - Dark for strazee only if KinSense has a dark design (it has none today).
3. **Specs, here,** in `design-system/specs/` (decision 4), most used first:
   1. Sheet, Modal, Button, ListItem, NavTop, ButtonDock
   2. Badge, Chip, Tabs, Callout, Divider, Card
   3. the fields
   4. the rest
4. **Checker, here.** A short script that reads each spec's Props table and compares it with the manifest's `props`. A manifest change then flags its spec. Without this, the specs drift the first time a component gains a prop.
5. **Copy into headless-design-system** with a new `tools/specs/publish.mjs` (or `.py`): it copies `design-system/specs/` to the checkout's `specs/`, the 9 icon SVGs, and stops if a spec there was edited by hand since the last copy. What it copies:
   - `specs/README.md`: the index. It says what a spec is and lists the components, recipes and token modes, then states the rules: sentence case, tokens only, the corrected pill rule, and one product's parts never in another's screens.
   - `specs/components/*.md` (26), `specs/recipes.md`, `specs/tokens/`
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
   - Core components first built for KinSense 1 (AvatarLocation, AvatarStack, BadgeStatus, GridItem, Indicator, SettingsList, IntroLayout, PlanPicker, ProgressBar, Chart) stay in core. Several are in no spec yet; they wait for the JSX rebuild (step 9).
   - Note in `CHANGELOG.md` that KinSense 2.0 has no product layer there yet; it comes with the product-layer migration.
8. **Record here.** A dated entry in `docs/context.md`: specs are generated from this repo, which is upstream, and headless-design-system is a published copy. Also update the "Old DS repo" finding, which now calls it outdated without saying what replaces it.

9. **Later: rebuild the JSX from the specs** (decision 3), in headless-design-system:
   - one `.jsx` / `.d.ts` / `.prompt.md` per spec, values only from `specs/tokens/`
   - CSS variables generated from `specs/tokens/*.json`, replacing `fig-tokens.css` and `brand-modes.css`
   - the cards regenerated
   - Claude Design re-synced (`PROTOTYPING.md` §7)

   Components the old JSX has and no spec covers (BottomNav, StatCard, PlanPicker, IntroLayout, Chart and others) stay as they are until they get a spec. List them when this step starts.

Rough size: the template and Sheet take one session. Then about 6 specs a session (each needs a Swift read), so about 4 sessions. Tokens, `--brand` and export take one session, and the publish script and docs another. The JSX rebuild (step 9) is sized when it starts.

## 7. Open questions for Hien

Answered 2026-12-15: the JSX layer (decision 3), where specs are written (4), the unused brands (5), the old KinSense folder (6), the checkbox colour (7), device chrome (8).

1. **Product layers.** Is reconciling this repo's KinShield with headless-design-system's Pyffe a later phase? Do product specs, as opposed to component specs, also move there eventually? KinSense 2.0 has no product layer there once KinSense 1 is retired, so the same question now applies to it. Not blocking: nothing in sections 3 to 6 depends on it.
