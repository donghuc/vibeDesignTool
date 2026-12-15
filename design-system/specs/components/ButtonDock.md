# ButtonDock

Figma: `ds-buttom-dock` (sic) in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `f3110fa477215548c6404b30b9f4f6b352577cd1`)
Status: draft
Measured on: KinSense only. In a modal: Remove member (`25944:136168`) and Edit nickname (`25938:133119`), 2026-12-04, and the paywall's notices (`27607:166066`, `27607:166347`, `27607:166627`), 2026-12-07, as part of Modal. Surface: the paywall (screen file `paywall@care-monthly`, `27641:92904`), 2026-12-07. The default padding (12 above, 20 at the other sides), used in modal Sheets, is called "library padding" in the code's comment, with no frame or date. KinShield does not use this component.

## What it is

The buttons at the bottom of a sheet, a modal or a whole screen, side by side or one under another. Sheet and Modal draw one for their `buttons` slot; a screen uses it on its own, as the fixed dock at the bottom.

For one button in the flow of a screen's content, use Button on its own.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| vertical | boolean | | false | Button Vertical |
| gap | length | a spacing token | spacing.12 | |
| surface | boolean | | false | |
| buttons | slot | Button; with `surface`, also a row of Cards and a line of text | none | Slot Buttons |

Emits: None. The buttons emit their own taps.

Products may change: None. The manifest has no `overridable` keys, and no product sets any.

Placement:
- In a sheet or a modal, the dock is part of it, under the content (see their specs).
- On its own, with `surface`, it is fixed to the bottom of the screen, full width, over the screen's content. The content scrolls under it.

## Anatomy and values

### Plain

- **No fill, no shadow.**
- **Buttons**: in a row, `gap` apart (default `spacing.12`).
  - Buttons set to `fullWidth` share the row equally.
  - Buttons that are not full width keep their own width and sit at the right end of the row.
  - With `vertical`, one under another, `gap` apart.
- **Padding** depends on where the dock sits. The dock has no padding prop; the place sets it:

| Where | Above | Sides | Below |
|---|---|---|---|
| On its own, or in a modal Sheet | 12 | 20 | 20 |
| Modal, dialog-simple or title and text | 24 | 24 | 24 |
| Modal, dialog with content | 20 | 24 | 20 |

### Surface

The dock of a whole screen.

- **Dock**: full width.
  - Fill `sem.surface.base-alt`.
  - Shadow `effect.shadow.up.100`.
  - No corners.
- **Padding**: 20 above and at the sides; 40 below (20, and 20 more for the home indicator).
- **Contents**: as in Plain, `gap` apart. On the paywall the gap is `spacing.20` and the dock holds, from the top, a row of two Cards (the prices), a line of text (the terms), then a full-width button.

## States

- **Row, full-width buttons**: Cancel and Save, side by side, in a modal or a sheet.
- **Vertical, full-width buttons**: one under another, in a modal.
- **Surface, vertical**: the paywall and plan notices, one button or prices, terms and a button.
- **Plain, vertical, on its own**: the redeem-offer screen. The screen puts it in its own white box with 20 below, without the surface's shadow.

There are no pressed or disabled states of the dock itself. A disabled button is the Button's state.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The hint (a line of text in the dock, as Figma's component has it). The paywall's terms line is the screen's own text in the slot, not the hint.
- The bottom bar.
- A row of buttons that are not full width. The Player puts them at the right end; no screen has one to compare.
- Where the "library padding" (12 above, 20 at the sides and below) was read. The code calls it the library's, but the only frames named are KinSense's.
- Dark mode against Figma.
- Whether `sem.surface.base-alt` (the surface's fill) is the library's or KinSense's. It is white in KinSense and Pyffe light.

## Examples

The paywall, Care and monthly. KinSense `pricing/paywall@care-monthly`, Figma `27641:92904`:

```
ButtonDock surface vertical gap=spacing.20
  buttons:
    2 × Card style=border gap=spacing.8 padding 12, side by side 12 apart, each (Radio, text body-m "89,000" / "899,000" with "₫" in caption-s, text caption-l "Monthly" / "Yearly")
    text caption-l regular "14 days free, then ₫89,000/month. Cancel anytime."
    Button type=Primary size=XL "Purchase Care" fullWidth
```

The cards, text and button here carry the screen's own colours, many as literals.

A modal's buttons, side by side. KinSense `family/family-details@edit-nickname`, Figma `25938:133119`:

```
Modal type=dialog
  buttons: Button type=Secondary size=L "Cancel" fullWidth, Button type=Primary size=L "Save" fullWidth
```

The Modal draws these as a ButtonDock with 20 above and below and 24 at the sides.

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSButtonDock`. It is also called from `DSModal` (with its own padding) and `DSModalSheet` (with the default). How the props reach it on its own: `ScreenRenderer.swift`, case `"ButtonDock"`.
- **Manifest:** `design-system/systems/headless/components/ButtonDock.json`.
- **Screens:** 17 ButtonDocks on their own, all on KinSense's pricing screens, all vertical: 16 with `surface` (10 of them with gap `spacing.20`), 1 plain. Every Modal and modal Sheet with buttons draws one as well. None on KinShield.

Where these disagree with this spec:
- The manifest's description and the code's comment say "white" for the surface. The code uses `sem.surface.base-alt`, which is white in KinSense and Pyffe light.
- The padding of the dock is set by where it is used (the code's `insets`), not by a prop. It is described in Anatomy.
- The Player draws the surface's shadow with SwiftUI radii (2 at −2, and 1). That matches `effect.shadow.up.100` in the token repo's `effect.json` (blur 4 at −2, and blur 2), as the code's comment says.
- The manifest's note is current.
- headless-design-system's old JSX was not compared for this spec.
