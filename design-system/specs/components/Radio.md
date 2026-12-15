# Radio

Figma: `ds-radio` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (component key not read)
Status: draft
Measured on: KinSense only, Size=M, selected and not, on the paywall's price cards (`pricing/paywall`, e.g. `27573:120826`), 2026-12-07. KinShield uses the same component on 6 screens, drawn with KinSense's measurements and Pyffe's tokens; Pyffe's Figma draws those radios blue (see Not measured yet).

## What it is

A round control for picking one option from a set: selecting one clears the others. Use it in a list of choices or on choice cards. Use Checkbox when any number can be picked, and Switch for a setting that takes effect at once.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| selected | boolean | true, false | false | Selected |

Emits:
- `tap`: a tap on the radio. On KinSense's paywall the card around the radio takes the tap instead; on KinShield's forms the radio itself does.

Products may change: None (the manifest lists no overridable keys).

Placement: before its label, 8 apart, or at the start of a choice card. See Examples.

## Anatomy and values

- **Circle**: 24, filled white (a literal, no token).
- **Ring**: 1.5 wide, inside the circle's edge.
  - Not selected: `#070806` at 30%, a literal with no token. It is the same value as KinSense's `sem.border.bolder`.
  - Selected: `sem.accent.brand.base` (KinSense's green `#91bf35`).
- **Dot** (selected only): a 14 circle, centred, `sem.accent.brand.base`.

## States

- **Not selected**: white with a grey ring.
- **Selected**: brand ring and a 14 brand dot.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Sizes other than M (Figma `Size`).
- Disabled, pressed, hover and focus. (KinShield's own ChoiceCard draws its radio at 40% when disabled. That is a Pyffe product pattern, not a reading of `ds-radio`.)
- The library's selected colour. `sem.accent.brand.base` was measured on KinSense and may be KinSense's choice. Pyffe's Figma draws the radio blue: the KinShield report form's note says so, and KinShield's ChoiceCard draws its radio with a `sem.border.info` ring and a `sem.icon.info` dot. The Player still draws Pyffe's Headless radios in Pyffe's `sem.accent.brand.base` (`#00b8db`).
- The dot's size in the library. KinSense's measurement is 14; KinShield's ChoiceCard draws 12.
- The ring's token when not selected. The Player uses KinSense's near-black at 30% as a literal; KinShield's ChoiceCard uses `sem.border.bolder` for the same ring.
- Whether the circle is filled white in the library. KinShield's ChoiceCard draws no fill.
- Dark mode. The white fill and the grey ring are literals with no dark value.

## Examples

A price card on the paywall, not chosen. KinSense `pricing/paywall@protect-yearly`, Figma `27573:120826`:

```
Card style=Border gap=spacing.8, white, padding spacing.12, the tap on the card
  Radio selected=false
  column:
    "₫" caption-s regular, 2, "139,000" body-m regular
    "Monthly" caption-l regular
```

The yearly card beside it has `selected=true`, a lime edge and the amount in semibold.

A set of three on a form. KinShield `call/report@form`, Figma `7567:128008`:

```
text body-m semibold sem.text.primary "What type of scam is this?"
Stack horizontal gap=spacing.24
  3 × (Radio, then text caption-l sem.text.primary, 8 apart): "Scam" selected, "Spam", "Other"
```

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSRadio`. How the props reach it: `ScreenRenderer.swift`, case `"Radio"`. For comparison only: `KSChoiceCard` in `player/Player/Player/Spike/KinShield.swift`, Pyffe's own radio drawn inside its ChoiceCard.
- **Manifest:** `design-system/systems/headless/components/Radio.json`.
- **Screens:** 20 Radios on 10 KinSense paywall screens (two per screen), and 18 on 6 KinShield screens (block a number, the report form; three per screen).

Where these disagree with this spec:
- The manifest's `size` has one value (M) and changes nothing in the drawing. It is left out of Props; other sizes are listed under Not measured yet.
- The code's comment calls the selected colour "#91bf35 (sem/accent/brand/base)". That is KinSense's value; the code reads the token, so other products get their own brand colour, which for Pyffe disagrees with its Figma (blue).
- The manifest says `selected` may name a true/false value in the screen's data. KinSense's paywall does that (`{yearly.selected}`); it is a Player feature, not a design fact.
