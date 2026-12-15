# Chip

Figma: `ds-chip` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `199a25a34a03a0e67c7307f5929c78a51b9ac039`)
Status: draft
Measured on: KinSense only. Enabled: the Feedback screen (`24562:84479`), 2026-12-04. Selected: the Delete account screen (`24777:84282`), 2026-12-08. Only Figma's Icon Chip=False, Size=M, Square=True was read. KinShield does not use this component; its chips are its own (see Source).

## What it is

A small choice with a label, used in a group the user picks from: feedback topics, a reason for leaving. A chip stays chosen until it is tapped again.

For one choice among two to four views, use Tabs. For an action, use Button. For a label that is not a choice, use Badge.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| label | text | | (required) | Text Label |
| state | enum | enabled, selected | enabled | State (Enabled, Selected) |

Emits:
- `tap`: a tap on the chip. The screen decides whether that chooses it.

Products may change: nothing. The manifest has no `overridable` keys.

Placement: chips sit in a row that wraps onto the next line when full, 12 apart both ways (`spacing.12` on KinSense's screens), starting at the leading edge.

## Anatomy and values

Size M, square, label only (the only build).

- **Container**: 40 high, as wide as the label plus `spacing.12` at each side. The label is centred, so it has 10 above and below.
  - Corners `radius.8`.
  - Edge 0.5, centred on the container's edge.
- **Label**: `caption-l` medium, `sem.text.primary`, one line.
- **Colours by state**

  | State | Fill | Edge |
  |---|---|---|
  | enabled | `sem.surface.base-alt` | literal `#070806` at 30%, no token in the Swift |
  | selected | literal `#effbcd`, no token in the Swift | literal `#b4e544`, no token in the Swift |

  The three literals have no dark value. They are KinSense's values: in KinSense light they equal `comp.chip.default.border`, `comp.chip.active.fill` (also `sem.surface.active`) and `comp.chip.active.border` (also `sem.accent.brand.subtle`). KinShield's `comp.chip.*` values differ (a cyan fill and no edges), so these literals must not be read as the library's.

## States

- **Enabled**: white with a dark hairline.
- **Selected**: pale green with a green hairline. The label does not change.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The pill shape (Figma's `Square` = False).
- Other sizes (S, L). KinShield's TagChip is built on `ds-chip` Size=S, but its values are KinShield's.
- Lead and trail icons, and Figma's Icon Chip.
- The Selected-Strong, Valid, Invalid and Disabled states. The tokens have `comp.chip.active.fill-strong`, `comp.chip.success.*` and `comp.chip.critical.*`, which nothing here draws.
- Pressed.
- A label too long for the row (the Player keeps it on one line).
- Whether the library's colours are the `comp.chip.*` tokens. Read them from `ds-chip` before writing tokens in place of the literals.
- Dark mode against Figma.

## Examples

Feedback topics. KinSense `settings/feedback@rated-3`, Figma `24562:84479`:

```
Stack horizontal wrap gap=spacing.12, full width
  Chip "Map accuracy"
  Chip "Activity detection"
  Chip "Incorrect info"
  Chip "Notifications"
  Chip "Ease of use"
  Chip "Payment issues"
  Chip "App performance"
```

A reason picked. KinSense `settings/delete-account@reason-selected`, Figma `24777:84282`:

```
Stack horizontal wrap gap=spacing.12, full width
  Chip "Hard to use"
  Chip "Privacy concerns" state=selected
  Chip "Too expensive"
  Chip "Payment issues"
  Chip "No longer needed"
  Chip "Other"
```

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`, `DSChip`. How the props reach it: `ScreenRenderer.swift`, case `"Chip"`. The wrapping row is a horizontal Stack with `wrap` (`FlowLayout`).
- **Manifest:** `design-system/systems/headless/components/Chip.json`.
- **Screens:** 84 Chips on 12 KinSense screens (Feedback and Delete account). None on KinShield.
- **Related product patterns (KinShield, not part of this spec):** `design-system/products/kinshield/components/FilterChip.json` (`ds-chip` Size=M, Selected-Strong and Valid: a device filter with a small avatar) and `TagChip.json` (`ds-chip` Size=S, Square=True: feedback topics). They are drawn by KinShield's own views and get their own product specs (plan, section 5).

Where these disagree with this spec:
- The manifest's `size` (only M) and `square` (only true) props are not read by the Player. Every chip is drawn as size M, square. They are left out of Props.
- `DSChip`'s comment says "8 and 12 padding". The code draws a 40-high container around a 20-high label, which leaves 10 above and below. The code wins.
- The manifest's description calls the edge "a hairline border". It is 0.5 in the code.
- headless-design-system draws chips as pills only. The measured chip is square with radius 8 (plan, section 4, C5).
