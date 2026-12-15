# InputInline

Figma: `ds-input-inline` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `eed8d311ffc24dca9ac1d93e4cee5fc64f2df575`)
Status: draft
Measured on: KinSense only, Size=L only. Plain field: Edit nickname (2026-12-04; `25938:133119`, empty `25938:133658`), and the invite code on the home map (2026-12-02). Form field with a label: the add-place form (2026-12-07; `26296:271542`). KinShield does not use this component; it draws its inputs with its own `TextField` (see Source).

## What it is

A value typed or shown on the page itself, with no box around it: a line under it shows where it is. It comes in two builds:
- **Plain**: the value centred, alone in a dialog or on a page (a name, a nickname, a code to copy).
- **Form** (when a `label` is given): a label above, the value at the start, a line under the field. For forms with several fields.

For a search, use SearchBar. For several lines of text, use InputTextarea. For a one-time code, use InputVerify.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| value | text | | empty | Text Value |
| placeholder | text | | none | |
| focus | boolean | | false | Focus |
| clear | boolean | | false | Clear |
| trailIcon | icon | an icon name | none | Swap Trail |
| label | text | | none | |
| required | boolean | | false | |
| disabled | boolean | | false | |

A `label` makes the field the form build. `trailIcon` applies to the plain build only. `required` and `disabled` apply to the form build only.

Emits:
- `tapClear`: a tap on the clear button. In a played prototype the value is also emptied.
- `tapTrail`: a tap on the trail icon (plain build).

Products may change (all set per screen on KinSense; none is a product-wide override):
- `valueStyle`, `valueWeight`, `valueColor`: the value's text style, weight and colour. KinSense's invite code (home map, Family details; 24 instances) uses `subheading-m` bold, `color.brand.950`. `valueWeight` also applies to the form build: KinSense's add-place form uses semibold (20 instances).
- `underlineColor`: a 1 line under the value only (not the whole field). The invite code uses `color.brand.400`. Without it there is none.
- `paddingHorizontal`: space at the field's sides. The invite code uses `spacing.16`. Without it, 0.
- `trailIconSize`: the trail icon's size. One instance (Family details invite) uses 16.
- `lineColor`: a 1 line under the whole field while it is not focused. KinSense's set-name, create-family and email screens use literal `#0708061a` (14 instances). Without it there is none.

All but `valueWeight` apply to the plain build only.

Placement: nothing special.

## Anatomy and values

### Plain

From the start to the end:

- **Field**: full width, 48 high, no fill. Its parts sit together in the middle of the width, centred vertically.
- **Value**: `body-l` regular, `sem.text.primary`, on one line.
  - While the value is empty, the placeholder in its place, `sem.text.quaternary`.
  - With `clear`, the value takes all the width the clear button leaves and is centred in it.
- **Caret**: with `focus`, a 1 × 22 line in `sem.border.brand`, right after the value (before the placeholder when there is no value).
- **Clear button**: with `clear`, `spacing.8` after the value. A 24 circle filled `sem.surface.alpha`, with `ic-line-x-mark` at 16 in `sem.icon.primary`.
- **Trail icon**: `spacing.12` after the value (and the clear button), 20, `sem.icon.primary`.
- **Line**: with `focus`, 1.5 high in `sem.border.brand` across the whole width, centred on the field's bottom edge. Without `focus`, no line (a product may add one with `lineColor`).

### Form (with a label)

From the top:

- **Label row**: 20 high. The label in `caption-l` regular, `sem.text.secondary`. With `required`, a "*" right after it, 13 medium in the same font, `sem.text.critical` (no text style for this size and weight).
- **Field**: right under the label row, full width, 48 high, no fill.
  - **Value**: at the start, `body-l` in `sem.text.primary`, regular unless the product changes `valueWeight`. On one line, cut with "…" at the end when too long.
  - While the value is empty, the placeholder, `body-l` regular, `sem.text.quaternary`.
  - **Caret**: with `focus`, a 1 × 22 line in `sem.border.active` after the value (before the placeholder when there is none).
  - **Clear button**: with `clear`, at the end, `spacing.8` after the value; as in the plain build.
- **Line**: 1 high, along the field's bottom edge inside it, full width.
  - With `focus` (and not `disabled`): `sem.border.active`.
  - Otherwise: literal `#070806` at 15%. It has no token in the code, so it has no dark value yet.
- **Disabled**: the field's value row at 30% opacity. The label and the line stay as they are.

## States

- **Plain, empty, focused**: placeholder, caret before it, the 1.5 focus line, no clear button. Edit nickname, empty.
- **Plain, typed, focused, clear**: value centred, caret after it, clear button, focus line. Edit nickname; edit family name; edit place name.
- **Plain, not focused, with a line**: KinSense's set-name and email screens give a `lineColor` (screen overrides).
- **Plain, with a trail icon**: the invite code with a copy icon (screen overrides restyle the value).
- **Form, focused, clear**: add-place, Place name.
- **Form, disabled**: add-place, Address, faded with the 15% line.
- **Typing (played)**: in a played prototype the value is a real text field and the keyboard comes up. The Player does this; it is not read from Figma.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The hint under the field. The manifest and Figma have it; nothing draws it.
- Prefix, suffix, a lead icon, and the rest of the 26 Figma properties not listed in Props.
- The other sizes (only L is measured).
- Error, invalid and other states besides Enabled. Disabled is measured for the form build only.
- A plain value too long for the field. The Player keeps it on one line and does not cut it.
- A form field with a trail icon.
- The token for the form build's unfocused line. The Player uses literal `#070806` at 15%. In KinSense light that is the value of `sem.border.bold`, but no Figma binding was read.
- Which focus colour is the library's: the plain build uses `sem.border.brand`, the form build `sem.border.active`. Both were read from KinSense frames.
- Dark mode against Figma.

## Examples

Edit nickname, in a dialog. KinSense `family/family-details@edit-nickname-edited`, Figma `25938:134249`:

```
Modal type=Dialog
  InputInline value="Angry hawk" placeholder="Enter a nickname" focus clear
  buttons: Button type=Secondary size=L "Cancel" fullWidth
           Button type=Primary size=L "Save" fullWidth
```

Add a place, the form build. KinSense `places/add-place@home-default`, Figma `26296:271542`:

```
InputInline label="Place name" required value="Home" placeholder="e.g home, work, school" focus clear valueWeight=semibold
InputInline label="Address" required value="456 Elm Street, Vehicle Bay" disabled valueWeight=semibold
```

`valueWeight=semibold` is a screen override, not a prop.

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSInputInline` for the plain build, `DSInputLabeled` for the form build. How the props reach them: `ScreenRenderer.swift`, cases `"InputInline" where node.props["label"] != nil` and `"InputInline"`.
- **Manifest:** `design-system/systems/headless/components/InputInline.json`.
- **Screens:** 70 InputInlines on 60 KinSense screen files: 50 plain (24 invite codes, 14 with a screen `lineColor`, 12 edit fields in dialogs) and 20 form fields (10 add-place screens, two fields each). None on KinShield screens.
- **Related product pattern:** KinShield's `TextField` (`design-system/products/kinshield/components/TextField.json`, "ds-input-inline as KinShield draws it"): a filled field with a label, hint and prefix. It has its own spec under the KinShield (Pyffe) product; its values are not part of this spec.

Where these disagree with this spec:
- The manifest's note says the label is not built. The code draws it (`DSInputLabeled`), the manifest's own description says so, and 20 KinSense fields use it. The note is stale.
- The manifest's `size` (L only), `state` (Enabled only) and `filled` change nothing in the drawing: whether the value is empty decides the placeholder. They are left out of Props.
- The manifest's `hint` is not drawn. It is left out of Props and listed under "Not measured yet".
- The manifest lists `change` as an event. Nothing emits it.
- The manifest's `tokens` names `component.input-inline`. The Player uses no component token here; the generated `comp.input.fill` and `comp.input.border` are not used by this component.
- `DSInputInline` has two doc comments. The first (the invite code, 2026-12-02) describes one screen's restyle, which is now set per screen through the overrides above.
- The screens' `lineColor` literal `#0708061a` is KinSense's value of `sem.border.base`, and the form build's 15% line is a `#070806` literal. `#070806` is KinSense's dark neutral (KinShield's neutrals are based on `#000000`), so both may be KinSense's values rather than the library's.
