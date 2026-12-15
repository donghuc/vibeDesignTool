# Switch

Figma: `ds-switch` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `ff1c9a15572d3748bda83a5e353e6df409555598`)
Status: draft
Measured on: KinSense only, Size=L, on and off, on the Permissions screen (`settings/permissions`, e.g. `24625:100048`), 2026-12-04. KinShield uses the same component on 4 screens, but its switches were not compared with Pyffe's Figma: the Player draws them with KinSense's measurements and Pyffe's tokens.

## What it is

An on/off control for a setting that takes effect at once, such as a permission or place alerts. Use Radio to pick one of a set, and Checkbox to pick any number of items before confirming.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| value | boolean | true (on), false (off) | false | On |

Emits:
- `change`: a tap on the switch. While a flow is played the tap also flips the switch.

Products may change:
- `fill`: the track's colour when on. KinSense's four phone-activity onboarding screens set literal `#191a16` per screen (the same value as KinSense's `sem.surface.primary-inv`, but written as a literal). No product sets it product-wide.

Placement: at the end of a row, centred on the row's text. See Examples.

## Anatomy and values

- **Track**: a 52 × 32 pill.
  - Off: `#070806` at 10%, a literal with no token. See Source: this is KinSense's value of `sem.surface.alpha-bolder`.
  - On: `sem.surface.brand` (products may change it with `fill`). This is KinSense's lime `#b4e544`; see Not measured yet.
- **Thumb**: a 24 circle, white (a literal, no token), 4 from the track's edges.
  - Off: at the left. On: at the right.
  - Shadow `effect.shadow.down.100`.

## States

- **Off**: grey track, thumb at the left.
- **On**: brand track, thumb at the right.
- **Flipping**: in a played prototype a tap slides the thumb across with an ease-out of 0.15 s. This is not read from Figma.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Sizes other than L (Figma `Size`).
- Disabled, pressed, hover and focus.
- Whether the on colour `sem.surface.brand` is the library's or KinSense's. On KinShield the Player draws it in Pyffe's `sem.surface.brand` (`#00b8db`); no Pyffe Figma switch was compared.
- Whether the off track is `sem.surface.alpha-bolder` in Figma. The Player uses the KinSense value as a literal, so on Pyffe it draws KinSense's near-black at 10% rather than Pyffe's black at 10%.
- The thumb's token. The Player uses white.
- Dark mode. The off track and the thumb are literals with no dark value.

## Examples

A permission card's top row. KinSense `settings/permissions@all-on`, Figma `24625:100048`:

```
Stack horizontal, centred, full width
  48 round badge, fill literal #f8fde7, Icon permission/notifications-on 24
  (space)
  Switch value=true
```

A row in a form, on KinShield. KinShield `call/report@form`, Figma `7567:128008`:

```
Stack horizontal, centred, full width
  text caption-l sem.text.primary "Also block for all family devices"
  (space)
  Switch value=false
```

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSSwitch`. How the props reach it: `ScreenRenderer.swift`, case `"Switch"`.
- **Manifest:** `design-system/systems/headless/components/Switch.json`.
- **Screens:** 22 Switches on 22 KinSense screens (Permissions 7, Place details 11, onboarding phone activity 4), and 6 on 4 KinShield screens (blocklist settings, SMS settings, the report form).

Where these disagree with this spec:
- The manifest's `size` has one value (L) and changes nothing in the drawing. It is left out of Props; other sizes are listed under Not measured yet.
- The code's comment calls the off track "#070806 at 10% (sem/surface/alpha-bolder)", but the code draws the literal, not the token. In KinSense the two are the same; in Pyffe they differ (`#0000001a`).
- The comment names the thumb's shadow `shadow/down/100`. The code draws SwiftUI radius 2 at y 2 and radius 1 with no offset, which matches `effect.shadow.down.100` in the token repo's `effect.json` (blur 4 at 2 and blur 2).
- The prop is called `value`, not `on`, because `on` holds a node's events in the Player's screen files. Figma calls it `On`.
