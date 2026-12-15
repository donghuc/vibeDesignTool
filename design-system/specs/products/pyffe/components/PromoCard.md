# PromoCard

Figma: `sub_banner_card` in Pyffe `PBk4F1PFus8LNKwIQgOMdf` (component key not in the manifest)
Status: draft
Measured on: Pyffe only. Settings, owner (`settings/settings@owner`, `4562:123924`, 2026-12-14). Also on Settings plan ending, plan expired (`7866:179823`) and others, and on Alerts, full access ending (`alerts/alerts@plan-ending`, `7493:149342`), 2026-12-15. All on iOS screens.

## What it is

A small upgrade banner: a short line with an icon, a bold title and one small button, on white with a thin cyan edge and a soft teal glow in its top right. vibeDesignTool calls the product KinShield; it is Pyffe here.

Use it to ask a user to upgrade or resubscribe, inside the account card in Settings or at the top of a list. For a warning that needs no button, use Callout. For a whole paywall, use the paywall screens.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| eyebrow | text | | none | not read |
| icon | icon | an icon name | ic-solid-discount | not read |
| title | text | | empty | not read |
| action | slot | Button (Primary, XS) | none | not read |

`icon` is drawn only with an `eyebrow`.

Emits: none of its own. The button in `action` emits its tap.

Products may change: None (the manifest lists no overridable keys).

Placement: full width of what it sits in. In Settings it is the last item of the plan group inside the account card, 16 under the plan row. On Alerts it sits in the page's column, 24 from the next item.

## Anatomy and values

From back to front, then top to bottom:

- **Card**: full width, as tall as its content.
  - Fill `sem.surface.primary`.
  - Corners `radius.16`.
  - Edge 0.5, inside the card, `sem.border.active`.
  - 16 above and below, 20 at the sides.
- **Glow**: an ellipse 425 × 307, its top-left corner 80 right of and 121 above the card's top-left corner, filled literal `#14b8a6` at 10% and blurred. It is cut to the card's shape. The literal has no token in the code (it is the value of `color.teal.500`) and so has no dark value.
- **Eyebrow row**: only with an `eyebrow`. The `icon` at 16 in `sem.icon.secondary`, then 4 after it the eyebrow in `caption-s` regular, `sem.text.secondary`, one line, cut with "…".
- **Title**: 4 under the eyebrow row. `body-m` semibold, `sem.text.primary`, one line, cut with "…".
- **Action**: 8 under the title, at the start. A Button, Primary, size XS, as wide as its label (see the Button spec).

## States

- **With eyebrow and button**: every use.

The card has no selected, pressed or disabled state of its own.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Figma's property names and the component key.
- The glow's blur. The code's comment gives Figma's blur as 204; the Player draws a blur radius of 60. The two were not matched to each other or to an effect token.
- A title or eyebrow on two lines (the Player cuts both to one).
- A card without an eyebrow, without a button, or with an icon other than `ic-solid-discount`. No screen draws them.
- Android. Every PromoCard is on an iOS screen.
- Dark mode. Pyffe has no dark design, and the glow is a literal with no dark value.

## Examples

Settings, owner on the free plan. Pyffe `settings/settings@owner`, Figma `4562:123924`:

```
SingleCard
  ...
  column 16 apart:
    ListItem title="Free plan" subtitle="Explore your exclusive benefits", lead Icon ic-solid-stars 24, trail Icon ic-line-chevron-right 24
    PromoCard eyebrow="More device, stronger detection" title="Protect your whole family"
      action: Button type=Primary size=XS "Upgrade"
```

Full alert access ending. Pyffe `alerts/alerts@plan-ending`, Figma `7493:149342`:

```
PromoCard eyebrow="Keep access to full alerts" title="Full alert access ends in 5 days"
  action: Button type=Primary size=XS "Upgrade"
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSPromoCard`. How the props reach it: `KinShieldNode`, case `"PromoCard"`.
- **Manifest:** `design-system/products/kinshield/components/PromoCard.json`.
- **Screens:** 7 PromoCards on 7 screens: 6 in `settings/` (owner, plan ending, expired, SMS, terms pending, the language sheet's backdrop) and `alerts/alerts@plan-ending`. Every one has an eyebrow, a title and a Primary XS button; none sets `icon`.
- **Platforms:** the manifest lists iOS only. All 7 uses are on iOS screens (`settings/settings@sms` is titled "With SMS (Android)" but its file says iOS). None of Pyffe's 14 Android screens uses it.

Where these disagree with this spec:
- The code's comment says the glow is "blurred 204". The code draws a blur radius of 60. The spec records both and lists the blur as not measured.
- The glow colour is a literal in the code, not `color.teal.500`, though the value is the same.
- The manifest describes "a thin cyan edge". The edge is `sem.border.active`, which is Pyffe's cyan `#00b8db` in light.
