# Checkbox

Figma: `ds-checkbox` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (component key not read)
Status: draft. There is no manifest and no Headless view in the Player yet: the only `ds-checkbox` measured is drawn inside KinShield's SelectCard.
Measured on: KinShield (Pyffe) only, size M, inside SelectCard on the device setup's protection step: none chosen (`7908:234038`) and both chosen (`7908:233873`), 2026-12-15. KinSense does not use a checkbox.

## What it is

A small square box that is ticked when chosen, for picking any number of items from a list. Use Radio when only one can be picked, and Switch for a setting that takes effect at once.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| checked | boolean | true, false | false | not read |

Emits: none measured. In SelectCard the tap is on the whole card.

Products may change:
- The checked fill. Pyffe uses `sem.icon.info` (owner's decision: Pyffe's choice, not the library's). There is no manifest yet, so no `overridable` keys.

Placement: at the end of a choice card, 16 after the card's text, centred on it.

## Anatomy and values

- **Box**: 24 × 24, corners `radius.6`.
- **Not checked**: filled white (a literal, no token), with a 1.5 edge inside the box, `sem.border.bolder`.
- **Checked**:
  - Fill: not measured for the library (see Not measured yet).
  - No edge.
  - A check: the icon `ic-line-check`, 16, white (a literal, no token), centred.

## States

- **Not checked**: white box with a grey edge.
- **Checked**: filled box with a white check. The fill is the product's; draw it as missing for the library.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- **The checked fill.** Read `ds-checkbox` in Headless Figma. Pyffe fills it `sem.icon.info`; that is Pyffe's choice, not the library's.
- Figma's property names and values (Size, the checked property, any others) and the component key.
- Sizes other than M.
- Indeterminate (a dash), disabled, pressed, hover and focus.
- Whether `ic-line-check` is the same shape as the check in Figma.
- A label beside the box (SelectCard has its own text).
- Dark mode. The white fill and the white check are literals with no dark value.

## Examples

Choosing protections, both chosen. KinShield `onboarding/device@plan-selected`, Figma `7908:233873`:

```
SelectCard (Pyffe pattern) selected=true
  picture illustration/call-protection 80
  text body-m medium "Call Protection", 2, text caption-m sem.text.tertiary "Detects scam signals from calls"
  Checkbox checked=true, at the end, 16 after the text; Pyffe fills it sem.icon.info
```

Nothing chosen yet: KinShield `onboarding/device@plan`, Figma `7908:234038`, with `Checkbox checked=false` on both cards.

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSSelectCard`, which draws the checkbox inline; its comment reads "ds-checkbox M: chosen sem.icon.info, radius 6, a white check; not chosen white with a 1.5 sem.border.bolder edge". There is no `DSCheckbox` in `Components.swift` and no `"Checkbox"` case for Headless in `ScreenRenderer.swift`.
- **Manifest:** none. KinShield's `SelectCard` manifest (`design-system/products/kinshield/components/SelectCard.json`) holds the card.
- **Screens:** 4 SelectCards on 2 KinShield screens. No Headless checkbox on KinSense.
- **Decision:** `docs/notes/headless-ds-migration-plan.md`, section 0, decision 7, and conflict C10: the checked colour `sem.icon.info` belongs to the Pyffe product layer.

Where these disagree with this spec:
- The code draws the checked fill `sem.icon.info`. By the owner's decision that is Pyffe's value, so the spec leaves the library's checked fill as not measured.
- `checked` is this spec's name for the state. SelectCard calls it `selected`; Figma's property name was not read.
- KChat's Checkbox (`design-system/systems/kchat-mobile`) is a different system and was not used as a source.
- headless-design-system's old `Checkbox.jsx` fills the checked box with the brand colour. It is not a source of values (plan, C10).
