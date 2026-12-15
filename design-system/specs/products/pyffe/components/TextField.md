# TextField

Figma: `ds-input-inline (Size=L, as KinShield draws it)` in Pyffe `PBk4F1PFus8LNKwIQgOMdf` (component key not in the manifest)
Status: draft
Measured on: Pyffe only, 2026-12-15. With a label, a flag and a chevron: Family setup (`onboarding/family@typing`, `7006:120293`). With a country code and an error: Block number, invalid (`family/block-number@invalid`, `7102:154212`). Without a label: Login, email (`onboarding/login@email`, `7911:20637`), and the blocklist's search (`family/blocklist@list`, `7102:131906`). Error with a hint: Delete account, wrong email (`settings/account@delete-email-wrong`, `1490:99770`). All on iOS screens.

## What it is

A filled text field: a label above (with a red "*" when required), a grey box with the value, an optional flag, icon or country code before the value, a chevron when it opens a list, and a hint under it. vibeDesignTool calls the product KinShield; it is Pyffe here.

It is the core InputInline ([InputInline](../../../specs/components/InputInline.md)) as Pyffe draws it: a filled box with a label and hint, not the core's line under the value. Its values are all Pyffe's, below. For the AI message field at the bottom of a chat, use AskBar. For a one-time code, use InputVerify.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| label | text | | none | not read |
| required | boolean | true, false | false | not read |
| placeholder | text | | empty | not read |
| value | text | | none | not read |
| focus | boolean | true, false | false | not read |
| leadIcon | icon | an icon name | none | not read |
| prefix | text | | none | not read |
| select | boolean | true, false | false | not read |
| hint | text | | none | not read |
| error | boolean | true, false | false | not read |

`prefix` is a country code (+84), with a line after it. `select` adds a chevron: the field opens a list (a country).

Emits:
- `tap`: a tap anywhere on the field. No screen names one.

Products may change: None (the manifest lists no overridable keys).

Placement: full width of its column. In forms, fields are `spacing.24` apart (Family setup).

## Anatomy and values

From the top:

- **Label row**: only with a `label`. The label in `caption-m` medium, `sem.text.tertiary`, one line. With `required`, a "*" right after it with no space, `caption-m` medium, `sem.text.critical`.
- **Field**: 6 under the label row. Full width, 48 high.
  - Fill `comp.input.fill`, corners `radius.8`.
  - Edge 1, inside the field: none when idle; `sem.border.active` with `focus`; `sem.border.critical` with `error` (error wins over focus).
  - 16 at the sides. Its parts are 12 apart, centred on the height:
    - **Lead icon**: with `leadIcon`, at 24. The code gives it no colour: a flag keeps its own colours.
    - **Prefix**: with `prefix`, the code in `body-s` medium, `sem.text.primary`, then a 1 × 20 line in `sem.border.base`.
    - **Caret**: with `focus`, a 2 × 22 line in `sem.border.brand`, at the start of the text, before the value or placeholder.
    - **Value**: `body-s` regular, `sem.text.primary`, one line, cut with "…". While there is no value, the placeholder in its place, `body-s` regular, `sem.text.quaternary`. It takes the width the other parts leave.
    - **Chevron**: with `select`, `ic-line-chevron-down` at 16, `sem.icon.secondary`, at the end.
- **Hint**: with a `hint`, 6 under the field. `caption-s` regular, `sem.text.tertiary`; with `error`, `sem.text.critical`. It wraps onto as many lines as it needs.

## States

- **Idle, empty**: placeholder, no edge. Family setup, empty.
- **Idle, filled**: the value, no edge. Family country with its flag and chevron.
- **Focused**: a 1 `sem.border.active` edge and the caret. Family name while typing; login email.
- **Error**: a 1 `sem.border.critical` edge and the hint in `sem.text.critical`. With `focus` the caret stays. Block number, invalid ("Invalid phone number"); delete account, wrong email.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Figma's property names and the component key. The manifest names `ds-input-inline` Size=L, but only Pyffe's drawing was read, not the Headless component's properties.
- Where the caret sits when there is a value. The Player draws it before the value; a caret usually follows the typed text. Compare with the Figma frames before copying it.
- The lead icon's colour for a line icon (the blocklist's `ic-line-search`). The code sets none.
- Disabled, pressed and a success state.
- A clear button. The core InputInline has one; no Pyffe screen draws it.
- A value on two lines.
- A focused field's edge colour against Figma: the code uses `sem.border.active` for the edge and `sem.border.brand` for the caret, two different cyans in Pyffe light.
- Android. Every TextField is on an iOS screen.
- Dark mode. Pyffe has no dark design; the tokens' dark values were not compared with anything.

## Examples

Family setup, typing the name. Pyffe `onboarding/family@typing`, Figma `7006:120293`:

```
column gap=spacing.24, full width
  TextField label="Input family name" required placeholder="Alex family" focus
  TextField label="Family country" required value="Vietnam" leadIcon=icc-flag-vietnam select hint="KinShield uses your country to detect local scams and set right protection."
```

Block number, the number is too short. Pyffe `family/block-number@invalid`, Figma `7102:154212`:

```
TextField label="Phone number" required prefix="+84" placeholder="Enter phone number" value="111" focus error hint="Invalid phone number"
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSTextField`. How the props reach it: `KinShieldNode`, case `"TextField"`. The tap is put on the whole field by `ScreenRenderer.swift` (`TapEmit`).
- **Manifest:** `design-system/products/kinshield/components/TextField.json`.
- **Screens:** 29 TextFields on 25 screens in `onboarding/`, `family/` (blocklist, block a number) and `settings/` (delete account). 16 have a label, 11 are focused, 10 a lead icon, 8 a hint, 5 a prefix, 3 `select`, 3 `error`.
- **Platforms:** the manifest lists iOS only. All 25 screens are iOS; none of Pyffe's 14 Android screens uses it.
- **Core spec:** `design-system/specs/components/InputInline.md`, measured on KinSense: a field with no box and a line under it. None of its values apply here.

Where these disagree with this spec:
- The code's comment does not give the caret's size or colour. The code draws it 2 × 22 in `sem.border.brand`, before the text.
- The code's comment says "a 24 lead icon (a flag)". The blocklist uses it for a search icon too.
- The manifest lists `tap`, but no screen file gives a TextField a tap.
- `comp.input.fill` is Pyffe's black at 3%. The core InputInline does not use it (its spec says so).
