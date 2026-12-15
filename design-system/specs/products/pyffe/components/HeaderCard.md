# HeaderCard

Figma: `Pyffe_family_card` and `home_this_device` in Pyffe `PBk4F1PFus8LNKwIQgOMdf`. The manifest has no component key.
Status: draft
Measured on: Pyffe only, iOS screens, 2026-12-14. Tone info, the family card: Home, Your family (`8367:150866`). Tone warning, the device card: Home, This device (`10519:202534`). Tone critical: Home, Member, plan expired (`4147:198734`). Each was checked against its Figma frame when it was built.

## What it is

The big card at the top of home, under the mascot's bubble. It holds the family's summary (the owner, the devices, how many are protected) or this device's summary (its family, what needs doing, the numbers). A soft coloured glow and a large faded icon in its top-right corner say at a glance whether all is well. The product is called Pyffe here; vibeDesignTool calls it KinShield.

For any other card, use Pyffe's SingleCard, which has the same fill and edge but no glow and corners of 20.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| tone | enum | info, warning, critical | info | |
| icon | icon | `ic-solid-shield-check`, `ic-solid-alert-triangle`, `ic-solid-alert-circle` | `ic-solid-shield-check` | |
| gap | length | a spacing token | 32 | |
| paddingSide | length | a spacing token | 24 | |
| children | slot | any | | |

`tone` does not choose the icon. Every screen pairs them: info with the shield, warning with the triangle, critical with the circle.

Emits: nothing. The card's children carry the taps (Manage, the statistic card).

Products may change: nothing. The manifest has no `overridable` keys.

Placement: full width in home's content (20 from the screen's sides). It sits under the mascot's bubble and overlaps it: the column holding both has a gap of −20 on 18 screens and −16 on 6 (the four warning cards and two model-update screens).

## Anatomy and values

From back to front:

- **Card**: full width.
  - Fill: white at 80%. The Swift uses a literal; Figma binds it to `color.white.a80`. It has no dark value.
  - Edge: 1, `sem.border.base`, centred on the card's edge.
  - Corners `radius.24`.
  - Shadow `effect.shadow.center.400`.
- **Glow**, cut to the card: an ellipse 509 × 367 whose top-left corner is at (−82, −184) from the card's top-left, blurred 48. It fades from top to bottom, from the tone's colour at 90% to the same colour at 50%.

  | Tone | Glow colour |
  |---|---|
  | info | `color.info.100` |
  | warning | literal `#fef5db`, no token, no dark value |
  | critical | `sem.surface.critical` |

- **Icon**, cut to the card: `icon` at 168, `sem.icon.primary-ist` (white) at 40% opacity. Its top-left corner is at (192, −10) from the card's top-left for tone info, and at (200, −10) for warning and critical. On a 353-wide card its right part is cut off.
- **Content**: the children in a column, aligned to the leading edge, `gap` apart (default 32). 24 above and below, `paddingSide` at the sides (24; the family card uses `spacing.20`).

Dark mode: Pyffe has no dark design, and the white fill and the warning glow are hard-coded, so the card has no dark value.

## States

- **Info**: all protected. Pale blue glow, the shield.
- **Warning**: this device needs setup. Pale yellow glow, the triangle.
- **Critical**: the family's plan has expired, this device is no longer protected, or it is not in a family. Pale red glow, the circle.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- A token for the warning glow `#fef5db`. None in Pyffe's tokens has that value (`sem.surface.warning` is `#fef1d2`).
- Whether Figma's icon has the 40% opacity on the layer or in the colour. The notes give `sem.icon.primary-ist` (white); the code draws it at 40%.
- Pressed state (the card itself is not tapped on any screen).
- Dark mode.

## Examples

The family card. Pyffe `home/home@family`, Figma `8367:150866`:

```
HeaderCard tone=info icon=ic-solid-shield-check paddingSide=spacing.20
  Stack horizontal centred gap=spacing.10, full width
    text body-l semibold sem.text.primary "Tien Tran", then Image badge/subscription-paid 18 × 18, 8 apart
    Spacer
    Button type=White-Secondary size=S "Manage"
  Stack vertical centred gap=spacing.32, 16 above, full width
    DeviceAvatars initials="TT, TT, E, TT" more="+2" size=72
    text heading-s semibold sem.text.link-active "6 devices protected", centred
    SingleCard paddingVertical=spacing.20
      Stat label="Protected last 7 days" value="220" unit="times"
```

This device, after the family plan expired. Pyffe `home/home@member-expired`, Figma `4147:198734`:

```
HeaderCard tone=critical icon=ic-solid-alert-circle
  Stack vertical gap=spacing.24, full width
    Stack vertical gap=spacing.4
      text subheading-m semibold sem.text.primary "This device"
      text caption-m regular sem.text.secondary "Family: Tran family", then Image badge/subscription-unpaid 18 × 18, 8 apart
    Callout "This device is no longer protected because the family plan has expired."
```

The subscription badge is published as `assets/badge/subscription-paid.png` and `assets/badge/subscription-unpaid.png`. The name and numbers are sample data: Figma shows placeholders.

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `KSHeaderCard`, with the shadow from `KSShadow` (kind "raised"). How the props reach it: `KinShieldNode`, case `"HeaderCard"`.
- **Manifest:** `design-system/products/kinshield/components/HeaderCard.json`.
- **Screens:** 24 HeaderCards on 24 Pyffe screens (all home): 9 family cards (all with `paddingSide` `spacing.20`), 15 device cards (default 24). Tones: 17 info, 4 warning, 3 critical. No screen sets `gap`.
- **Notes:** `docs/notes/kinshield-screens.md`, Home OWNER, "Pyffe_family_card": `color/white/a80`, a 1 `sem/border/base` edge, radius 24, padding 24, gap 32, shadows 16 and 8 black at 5%; the ellipse in `#dbe9fe` 90% to 50%, blur 48; the shield 168 at (192, −10).

Where these disagree with this spec:
- The notes give the family card a padding of 24. The family screens set `paddingSide` to 20, and the code comment says the family card's content "sits 20 in". The spec follows the code and the screens.
- The Player draws the shadow with SwiftUI radii 8 and 4 at (0, 0), black at 5%. That is blur 16 and 8, which is `effect.shadow.center.400`.
- The Player draws the blur with a SwiftUI radius of 24, which is Figma's blur 48.
- The info glow is `color.info.100` in the code. `sem.surface.info` has the same value (`#dbe9fe`) in Pyffe light.
