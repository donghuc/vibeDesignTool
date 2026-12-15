# Migration plan: vibeDesignTool foundation and components → headless-design-system

Written 2026-12-15. A plan only: nothing in either repo was changed except this file.

Goal: PMs can use what vibeDesignTool has built and measured in their own AI flows, through headless-design-system (`donghuc/headless-design-system`, local clone `~/Documents/Claude/Projects/KinShield/Headless Design System (KinShield)`). KChat stays out; it gets its own repo later. headless-design-system keeps only KChat's brand tokens.

Read for this plan: this repo's `design-system/`, `docs/context.md`, `docs/formats.md`, `docs/notes/kchat-component-inventory.md`, and the Swift that draws the Headless components (`player/Player/Player/Spike/Components.swift`), because most measured values are only written there. In headless-design-system: `SKILL.md`, `PROTOTYPING.md`, `readme.md`, `CHANGELOG.md`, `core/`, `products/`. The GitHub `main` (last commit 44b43e5, 2026-10-28) has the same files as the local clone.

## 0. Corrections to the brief

Check these before you read the rest. Each one changes what the plan does.

1. **headless-design-system has no `products/kinshield` and no recipes folder.** KinShield became `products/pyffe` on 2026-10-27, and the old layer is in `_to_delete/`. The rule "a pattern only if it anchors a tab, recurs, has product-specific shape or carries states" comes from `products/pyffe/PLAN.md`. Recipes used to be a section of `SKILL.md`. The Pyffe rewrite removed that section: `SKILL.md` no longer says "recipe" anywhere, and `products/pyffe/README.md` lists its recipes under "Not built — recipes or deprecated".
2. **Two of the three named examples are not good examples.**
   - **Checkbox.** This repo has no Headless Checkbox. Its only `Checkbox` is KChat Mobile's (`systems/kchat-mobile/components/Checkbox.json`), so it is excluded. The one Headless checkbox measured here sits inside KinShield's `SelectCard` (ds-checkbox M: 24, radius 6). headless-design-system's core `Checkbox` already uses radius 6. So for Checkbox there is nothing to migrate, only a value to check.
   - **Sheet and Badge** exist in both repos. Their KChat versions are excluded. The Headless versions here are measurements that extend or correct components headless-design-system already has. Neither is new.
3. **In headless-design-system, "pattern" means a product-level screen block** (`products/<product>/patterns/`). Product-agnostic work has two outcomes: a **core component** (`core/components/…`) or a **recipe** (a composition written in `SKILL.md`). One of the four pattern criteria, product-specific shape, can never apply to product-agnostic work. Section 4 applies the other three to decide between a core component and a recipe.
4. **Most of what this repo built is product work** (KinShield: 38 components and 224 screens; KinSense: 275 screens), and KChat Mobile (71 components and 100 screens). The product-agnostic part is small: 28 Headless component manifests, the foundation primitives, the Headless icon pack and the token pipeline. All 28 manifests are `status: draft`, and most cover only the variants that one product's screens used. **This migration mostly corrects and extends specs. It does not bring in a library.**

## 1. What is product-agnostic and what is KChat-specific

### Product-agnostic: candidates to migrate

| Here | What it is | Migrate? |
|---|---|---|
| `design-system/systems/headless/components/*.json` (28) | Headless DS components (`ds-*` in Figma `HopREkS8bhWTD5FZ9OH0cj`), measured on KinSense and KinShield screens; the values are in `Components.swift` | Yes, as spec changes (section 2) |
| `design-system/systems/headless/icons/` | 3,145 SVGs from the Headless Assets file, plus `colors.json` | Only the 9 SVGs headless-design-system lacks |
| `products/*/generated/tokens-*.json` (Headless products only) | Tokens from the production token repo (`DS Token repo/headless`) via `tools/token-generator/generate.py` | Only the names and values that are missing or wrong (section 2.1) |
| `design-system/foundation/primitives.json` | Player layout vocabulary: Stack, RawText, Image, Icon, Shape, Spacer, Scroll, Free, Overlay, Keyboard | No: on the web this is CSS. The Keyboard and status bar are a separate question (section 6, Q7) |
| `docs/formats.md` | The Player's screen, flow, manifest and icon-pack contracts | No: headless-design-system has its own contract (`.d.ts`, `.prompt.md`, `.card.html`, `data-mode`) |
| Rules in `docs/context.md` ("Design system rules", the override-or-local-component test, the promotion rule) | Governance | Already the same in spirit as headless-design-system's promotion rule. Nothing to move |

Product layers: KinShield (Pyffe brand) and KinSense are not product-agnostic and are **not in this migration**. Section 3 lists where they collide with headless-design-system, because those collisions block token decisions.

### KChat-specific: excluded

- `design-system/systems/kchat-mobile/`: all 71 manifests, the README, and `KChatMobile.swift`. This includes the generic-looking ones (Checkbox, Badge, Sheet, Radio, Tabs, Tooltip, Skeleton, Hint, ProgressBar, Stepper, BottomDock, Toggle, Modal, SnackBar). They are built to the KChat Mobile Library on KChat's token files. `context.md` (2026-12-09) says KChat "does not extend Headless". If Headless wants a Skeleton or a Hint, build it from Headless Figma, not from these.
- `design-system/products/kchat/`: 100 screens, icons, images, generated tokens beyond the brand ramp, `product.json`.
- `docs/notes/kchat-component-inventory.md`, `docs/notes/kchat-ds-survey.md`, and the KChat entries in `docs/context.md`.
- **Kept, already in headless-design-system:** `data-mode="kchat"`, a brand ramp and fonts in `core/tokens/brand-modes.css`. The ramp is wrong (section 3, C1).

## 2. How each piece is translated

The two repos describe a component differently:

| vibeDesignTool (Player) | headless-design-system (web, Claude Design) |
|---|---|
| Manifest JSON: `props` with types text, number, boolean, enum, icon, image, token, length; `children`/`slots`; `events`; `overridable` | `.d.ts` (React props) + `.jsx` (inline styles on `var(--…)`) + `.prompt.md` (one usage example) + a `*.card.html` specimen |
| Values measured in points, written in Swift comments and code | px with tokens: `calc(var(--spacing-md) * 1px)`; never a literal colour |
| Token names with dots: `sem.surface.primary`, `spacing.12`, `radius.12`, `heading-m` | CSS variables: `--sem-surface-primary`, `--spacing-12` (unitless), `--unit-border-radius-12`, `--font-size-heading-m` / `--font-line-height-heading-m` |
| Figma property names and spellings as enum values (`"Hug Content"`, `"Suplementary"`) | lower-case prop values (`height="hug"`), Figma names noted in the JSDoc |
| Events (`tap`, `dismiss`, `tapScrim`) emitted to a flow file | React callbacks (`onClick`, `onClose`) |
| Product overrides through `overridable` + `overrides/components.json` | Brand ramp per `data-mode`. A product that reshapes a component gets its own (`Py*`) |
| Screen and flow JSON | Not translated. The nearest things are `templates/*.dc.html` and `ui_kit/`, both per product |

So for each component the translation is: read the manifest and the Swift view, list every measured value, compare it with the current `.jsx`, and change the `.jsx` / `.d.ts` / `.prompt.md` / card only where Figma backs the difference. **Merge into what is there. Never replace it.** The headless-design-system APIs are often wider than these drafts (for example, its Sheet already has `full` and fixed heights, which this repo never built).

### 2.1 Tokens

The two repos take tokens from different sources. headless-design-system reads Figma Variables (`fig-tokens.css`, 1,880 variables). This repo reads the production token repo. Its stated sync order is Figma → token repo → foundation (`context.md`, "Design system rules"). Whichever source wins (Q1), the work is:

- **Semantic colours.** 153 `sem` names here, 148 of them in headless-design-system. Missing: `sem-border-outer-base-alt`, `sem-effect-shadow`, `sem-icon-quaternary`, `sem-surface-base-alt`, `sem-text-quaternary`. Add them to `core/tokens/headless-additions.css`, light and dark, with values from Figma.
- **Component colours.** 73 `comp` names here, 54 in headless-design-system. List the other 19 and add only the ones a migrated component uses.
- **Text styles.** All 15 type styles (heading, subheading, body, caption, hint) exist as CSS variables. `action.*` (the button label styles) and `avatar.size-*` do not. The Button and Avatar work needs them, so add them as `--font-size-action-*` and similar.
- **Spacing and radius.** Every name maps one to one (`spacing.12` → `--spacing-12`, `radius.24` → `--unit-border-radius-24`). Nothing to add.
- **Not migrated:** `palette` (Figma primitives the screens bind directly; headless-design-system already has the primitives) and KinSense's overrides (`strazee-override.json`, the per-heading letter spacing), which belong to the product.

### 2.2 Icons

This repo's Headless icon SVGs are a superset of headless-design-system's 3,136: 9 more files. They are `face-kid` and `list-x` in all four styles, plus `asset-avatar-location-pointer.svg`. Copy those 9 into `core/assets/icons/svg/<style>/` and run `node core/assets/icons/build-icons.mjs`. Do not copy `icons.json` or `colors.json`: they are the Player's format. The `ic-solid-2t-face-kid` black-fill defect (`context.md`, task P-10) comes with the file, so fix it in Figma first or note it in CHANGELOG.

## 3. Conflicts and duplicates with what headless-design-system has

Duplicates: 22 of this repo's 28 Headless components already exist there. Two more have equivalents under another name (InputVerify ≈ `CodeInput`, SystemAlert ≈ `IntroLayout`'s `PermissionDialog`). Text has no component counterpart (CSS type styles cover it). That leaves three new components: AvatarImage, InputTextarea, Tooltip.

Conflicts found while reading. Each needs Figma to decide; neither repo is right by default.

| # | Where | vibeDesignTool says | headless-design-system says |
|---|---|---|---|
| C1 | KChat brand ramp | From KChat's token repo: brand-500 `#6549F2`, brand-600 `#553BD8`, brand-400 `#8578FF`; `sem.surface.brand` = `#553BD8` | brand-500 `#553BD8`, brand-400 `#7C68E3`, brand-600 `#4933B9`. Every step except 50 and 950 differs; it looks shifted by one step and re-interpolated |
| C2 | Pyffe brand ramp | Pyffe brand file in the token repo | 5 steps differ slightly (150, 200, 250, 750, 850): e.g. 850 `#08576E` vs `#0D566E`. 400, 500 and 600 agree |
| C3 | KinSense brand | KinSense 2.0: Strazee lime (`#B4E544` surface, `#91BF35` base), Brygada 1918 / Hanken Grotesk, Figma `9bZr7WmE3EjEGAye9R6ZdU` | KinSense blue `#4081F1`, Zalando Sans, Figma `o2bnGtVcSTu3zZLfr2hY5t`. These are two generations of the product. No Strazee mode exists there |
| C4 | Pill rule vs Badge | ds-badge M and L at radius 4 (L: 26 high, 2 pt border) | "pill (9999) on every button, chip, badge"; `Badge.jsx` uses 9999 |
| C5 | Pill rule vs Chip | ds-chip Square=True: 40 high, radius 8 (KinSense Feedback) | pill only; no `square` prop |
| C6 | Callout | radius 8, styles Neutral, Warning, Critical | radius 12 |
| C7 | Divider | 0.5 pt, `sem.border.base` | 1 px, `black-a8` |
| C8 | Tabs | Pills (a grey track, white selected pill) | underline only (radius 2 indicator) |
| C9 | Names | InputVerify (Figma `ds-input-verify`), InputTextarea, Sheet `type` Modal/Suplementary | `CodeInput`; no textarea; Sheet is always modal |
| C10 | Checkbox colour | ds-checkbox inside KinShield `SelectCard`: chosen = `sem.icon.info` | brand. Could be a Pyffe choice, not the library's: check before changing core |
| C11 | Stale docs there | — | `SKILL.md` "Not in the system yet" still lists OTP input, status badge, progress bar, grid item and link, which now exist. `_ds_manifest.json` still lists retired ToDoItem, ReportStatus, FloatingButton. `readme.md` row for `brand-modes.css` says "six" modes; there are seven |

Product-layer collisions, outside scope but worth knowing:
- This repo names the product `kinshield` and uses the Pyffe brand. headless-design-system names it `pyffe`.
- headless-design-system has 30+ `Py*` components for the same Figma file (`PBk4F1PFus8LNKwIQgOMdf`) that this repo's 38 KinShield components were measured on.
- Bringing KinShield over later is a reconciliation, not a copy.

## 4. Core component or recipe

The criteria, adapted to product-agnostic work: a **core component** when it recurs, or carries states (variants, sizes, selection, focus, error). It also qualifies when it anchors a whole screen layer, as Sheet and Modal do. Otherwise it is a **recipe**: a few lines in `SKILL.md` naming the existing parts and tokens to compose.

### Extend an existing core component (they carry states)

| Component | What this repo adds | Conflict to settle first |
|---|---|---|
| **Sheet** | `type="inline"` (Figma Suplementary: no scrim, sits on the screen, a pulled-up state keeps a header slot fixed while content scrolls). SheetHeader lead button (title then body-l semibold), `titleSize` M, subtitle 70-high header. Content padding: 20 at the sides; 8 under a header or 20 without; 20 above a dock or 32 without. Full screen starts 40 below the top. Grabber 52 × 4 and radius 24 agree | C9 |
| **Badge** | `size` M and L, `square`. L: 13/18 semibold, 10 × 4 padding, 2 pt inside border | C4 |
| **Tabs** | `variant="pills"` beside the current underline | C8 |
| **Chip** | `square` (radius 8, 40 high), selected fill and border | C5 |
| **Callout** | `tone` neutral, warning, critical | C6 |
| **Divider** | thickness and colour | C7 |
| **Button** | Compare variant lists: this repo built Primary, Secondary, Critical, White, Ghost and Outline families, XS–XL | `action.*` text styles (2.1) |
| **Modal** | Dialog-Simple, stacked buttons, Loading type | — |
| **ListItem** | Type "Setting: Single-Select" (a choice row with a check) | — |
| **NavTop, ButtonDock, Snackbar, Switch, Radio, SearchBar, SectionTitle (S), Link (XS), InputInline (labelled form version), CodeInput, Card, Avatar, AvatarLocation, Scrim** | Value check only; change what Figma backs | — |

### New core components

| Component | Why a component |
|---|---|
| **Tooltip** (`core/components/feedback/Tooltip.*`) | Carries states: arrow up, down or left with an offset; step dots; buttons. Listed as missing in headless-design-system's `SKILL.md`. This repo built only Type=Complex: read Type=Simple and the right arrow from Figma before building |
| **InputTextarea** (`core/components/forms/InputTextarea.*`) | A form control with states. This repo built only Size L, enabled, so read focus, invalid, disabled and the counter from Figma first. Listed as missing ("textarea") |

### Recipes (add a "Recipes" section back to `SKILL.md`)

- **Avatar image with a fade** (this repo's AvatarImage, `ds-avatar-image`): one variant (Image=Custom), no states, used on a few KinSense screens. An `<img>` with a bottom gradient to the scrim token.
- **System alert** (this repo's SystemAlert): not a DS component, by its own manifest note. Point to `IntroLayout`'s `PermissionDialog`. Generalise that only if a second case appears.
- **Text styles** (this repo's Text): write the style-to-variable mapping (`heading-m` → `--font-size-heading-m` + line height + tracking) instead of adding a component.
- Restore the KinShield-era product-agnostic recipes that the Pyffe rewrite dropped from `SKILL.md`, if they still hold: pull-to-refresh, consent or limit-reached dialogs as Modal.

### Not migrated

Foundation primitives (CSS covers them), screen and flow files, Player-only props (`scrollY` as a number, `x`/`y` placement, `when`, `layoutFrom`), and everything KChat.

## 5. Proposed files and order of work

Everything below is in headless-design-system. Nothing changes in this repo beyond this plan. Each step ends with its card rendered in `data-mode="default"`, `"pyffe"` and `"kinsense"`, light and dark, and compared with the Figma node.

1. **Decisions.** Answers to section 6, Q1–Q4. Nothing is built until C1–C3 have a source of truth.
2. **Tokens.**
   - `core/tokens/brand-modes.css`: fix the `kchat` ramp (C1) and the Pyffe steps (C2); add a Strazee mode if Q3 says yes.
   - `core/tokens/headless-additions.css`: the 5 semantic colours, the `action.*` and avatar text sizes, and the comp colours the components below need.
   - Update `core/guidelines/colors-brand.card.html`.
3. **Icons.** The 9 SVGs into `core/assets/icons/svg/`; regenerate `icon-data.js` with `build-icons.mjs`; update `icons.card.html`.
4. **Extend core components**, most used first:
   - Sheet and SheetHeader (`feedback/Sheet.*`, `feedback.card.html`)
   - Badge (`core/Badge.*`, `badge-chip.card.html`)
   - Tabs (`navigation/Tabs.*`, `navigation.card.html`)
   - Chip
   - Callout
   - Divider
   - Button
   - Modal
   - ListItem
   - then the value-check list
5. **New core components.** `feedback/Tooltip.{jsx,d.ts,prompt.md}`, `forms/InputTextarea.{jsx,d.ts,prompt.md}`, each shown in its group's card.
6. **Docs.**
   - `SKILL.md`: the component list, a restored Recipes section, and the stale "Not in the system yet" list fixed (C11).
   - `readme.md`: index table and mode count.
   - `CHANGELOG.md`: an entry naming this repo as the source of each measured value, with its Figma node.
   - `PROTOTYPING.md`: only if PMs' flows need new instructions (Q5).
7. **Sync.** Commit and push headless-design-system (Hien's call), then re-sync Claude Design with the prompt in `PROTOTYPING.md` §7. That rebuilds `_ds_bundle.js` and `_ds_manifest.json`. Do not hand-edit either; the manifest is already stale (C11).
8. **Record here.** One dated entry in this repo's `docs/context.md`: what moved, and that this repo's Headless manifests stay the Player's contract. Without that entry, the two will drift.

Rough size: steps 2–3 are about a session; step 4 is one or two sessions (about 10 components, each a Figma read plus a JSX change); steps 5–6 one session.

## 6. Open questions for Hien

1. **Token source of truth.** Figma Variables, as headless-design-system does, or the production token repo, as this repo does? C1 and C2 come from this split. For KChat, whose numbers are right: brand-500 `#6549F2` (token repo) or `#553BD8` (headless-design-system and the token repo's `sem.surface.brand`)?
2. **KChat's brand in headless-design-system.** Only the 15-step ramp and the font, as now? Or also the semantic and dark-mode values that differ from Headless (94 KChat-only colour-mode keys)? "Brand tokens only" suggests the ramp and font. Confirm.
3. **KinSense generation.** headless-design-system documents KinSense 1 (blue, `o2bnGtVcSTu3zZLfr2hY5t`); this repo built KinSense 2.0 (Strazee lime). Does headless-design-system get a Strazee mode now, or does KinSense wait for its product-layer migration?
4. **Badge, Chip and Callout shapes (C4–C6).** If Figma confirms radius 4 and 8 variants, the "pill on every badge and chip" rule in `SKILL.md` and `readme.md` must change. Is that acceptable for a rule PMs are told is the signature shape?
5. **PMs' AI flows.** Claude Design with this skill, Claude Code with `SKILL.md`, or something else (another model, a non-React tool)? If not Claude Design, a plain spec per component (props, values, tokens, Figma node) may serve them better than JSX. That would be a different deliverable.
6. **Product layers.** Is reconciling this repo's KinShield (38 components) with headless-design-system's Pyffe (`Py*`) a later phase, or is headless-design-system's Pyffe layer now legacy? `context.md` (2026-12-09) says the Claude Design setup and the old DS repo "stay untouched as legacy". This plan revives that repo, so that decision is reversed at least in part. Confirm.
7. **Device chrome.** Status bar, home indicator and keyboard are product-agnostic and needed on every prototype. Pyffe has its own (`PyStatusBar`, `PyHomeIndicator`), and `SKILL.md` lists "status bar" as missing. Promote them to core, from Pyffe's or from this repo's Player (iOS and Android status bars)?
8. **Checkbox colour (C10).** Is "chosen = `sem.icon.info`" the library's ds-checkbox, or a Pyffe override?
