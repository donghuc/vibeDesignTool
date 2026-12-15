# SingleCard

Figma: `KS_single_card` in Pyffe `PBk4F1PFus8LNKwIQgOMdf`
Status: draft
Measured on: Pyffe only. The owner's home, Family tab (`8367:150866`): the statistic card (raised, 20 / 24 inside) and the alerts card (soft, with See all), 2026-12-14. The top alone: Settings, owner (`4562:123924`), 2026-12-14. White at 70%: the owner's home, Device tab, Call Protection card (`10519:202534`), 2026-12-14. Android: the Android permission guides and Web Protection (`10404:196128`), 2026-12-15.

## What it is

Pyffe's card: a white, slightly see-through box with a faint edge and soft shadows that holds rows, text, a statistic or a list of alerts, with an optional full-width button under them. It is the most used Pyffe pattern (214 cards on 114 screens). vibeDesignTool calls this product KinShield; the pattern is the same.

It takes the place of the library's [Card](../../../specs/components/Card.md) in Pyffe. For the big card at the top of home, use Pyffe's HeaderCard. For a card the person picks from a list, use Pyffe's ChoiceCard or SelectCard.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| shadow | enum | raised, soft, none | raised | (the card's effect style) |
| gap | length | a spacing token | 16 | (Auto layout gap) |
| padding | length | points | 24 | (Auto layout padding) |
| paddingVertical | length | points | as `padding` | (Auto layout padding, top and bottom) |
| paddingTop | length | points | as `paddingVertical` | (Auto layout padding, top) |
| opacity | number | 0 to 1 | 0.8 | (the fill's opacity) |
| children | slot | any | | (the card's content) |
| action | slot | Button, or a column of Buttons | none | |

- `paddingVertical`: top and bottom when they differ from the sides. 20 on the compact cards.
- `paddingTop`: the top alone. 16 on the settings cards, under their section title. The bottom stays `paddingVertical`, or `padding`.

Emits: nothing of its own. The parts inside emit their own events.

Products may change: None. The manifest has no `overridable` keys.

Placement: nothing special. The card fills the width its column gives it (353 on a screen with 20 at the sides).

## Anatomy and values

From the outside in, then top to bottom:

- **Card**: as wide as its column, as tall as its parts.
  - Fill: white at 80% (`opacity`). Figma binds it to `color.white.a80`; the code writes white with an opacity, a literal. It has no dark value.
  - Edge: 1, `sem.border.base`.
  - Corners `radius.20`.
  - Shadow by `shadow`:
    - raised: `effect.shadow.center.400` (blur 16 and 8, all round);
    - soft: `effect.shadow.down.300` (blur 8, 6 down, and blur 2);
    - none: no shadow.
- **Inside**: `padding` at the sides (24). `paddingTop`, else `paddingVertical`, else `padding` above. `paddingVertical`, else `padding` below.
- **Content**: the children in a column, left-aligned, each as wide as the card less the sides, `gap` apart (16).
- **Action** (the `action` slot), 32 under the content, full width:
  - a [Button](../../../specs/components/Button.md) type Secondary, size L, full width ("See all", "Reactivate", "Set up"), or
  - a column of two Buttons, Primary and Secondary, size L, full width, 16 apart (the paywalls).

## States

- **Raised** (the default): a card that stands alone, such as the statistic card on home or the paywall's plan.
- **Soft** (44 cards): the home alerts card and other list cards.
- **Compact** (`paddingVertical` 20, 53 cards; 16, 9 cards): a card with one row or one statistic.
- **Settings card** (`paddingTop` 16, 18 cards; 20, 26 cards): a section title at the top, then rows.
- **With an action** (47 cards): a button under the content.
- **White at 70%** (`opacity` 0.7, 2 cards): the Call Protection card on the Device tab (`home@device`, `home@signed-out`).

No pressed or chosen state is drawn on the card itself. A chosen card is Pyffe's ChoiceCard.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- `shadow` none on a screen. No screen uses it.
- `padding` other than 24. No screen sets it.
- A card as a whole button (a tap on the card). Taps belong to the rows and buttons inside.
- The blur behind the card, if Figma has one. Not read.
- Dark mode. Pyffe has no dark design (decided by Hien, 2026-12-15), and the white fill is a literal with no dark value. The edge token has a dark value.

## Examples

The statistic card and the alerts card on the owner's home. Pyffe `home/home@family`, Figma `8367:150866`:

```
SingleCard paddingVertical=spacing.20
  Stat label="Protected last 7 days" value="220" unit="times"

SingleCard shadow=soft
  AlertItem title="A really long device name will show like this" time="2m ago" device="This device" message="Blocked a scam call"
  Divider
  AlertItem …
  Divider
  AlertItem …
  action: Button type=Secondary size=L "See all" fullWidth
```

A settings card. Pyffe `settings/settings@owner`, Figma `4562:123924`:

```
SingleCard paddingTop=spacing.16
  SectionTitle size=S "This account"
  Divider
  column, 24 apart
    ListItem title="abc***@email.com" subtitle="Manage your login account" lead=Icon ic-solid-user-circle 24 trail=Icon ic-line-chevron-right 24
    ListItem title="Free plan" subtitle="Explore your exclusive benefits" lead=Icon ic-solid-stars 24 trail=Icon ic-line-chevron-right 24
    PromoCard eyebrow="More device, stronger detection" title="Protect your whole family"
      action: Button type=Primary size=XS "Upgrade"
```

The parts inside are core [ListItem](../../../specs/components/ListItem.md), [Divider](../../../specs/components/Divider.md) and [SectionTitle](../../../specs/components/SectionTitle.md), and Pyffe's Stat, AlertItem and PromoCard.

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `KSSingleCard` and `KSShadow`. How the props reach it: `KinShieldNode`, case `"SingleCard"`.
- **Manifest:** `design-system/products/kinshield/components/SingleCard.json`.
- **Measurements:** `docs/notes/kinshield-screens.md` (Home OWNER: the statistic `KS_single_card` 313 × 86, padding 20 / 24, shadows 16 and 8; the alerts card, padding 24, shadows 8 (0, 6) and 2); `docs/kinshield-plan.md` (Settings, `paddingTop`).
- **Screens:** 214 SingleCards on 114 Pyffe screens (208 on iOS, 6 on Android). `shadow` soft on 44 (the rest raised). `gap`: 16 (default or set) on most, 12 on 26, 8 on 4, 20 on 3, 24 on 1. `paddingVertical` on 62, `paddingTop` on 44, `opacity` 0.7 on 2, `action` on 47 (29 Buttons, 18 columns). `padding` is never set.

Where these disagree with this spec:
- The manifest's `paddingTop` says "the top alone (16 on the settings cards)". 26 cards set it to 20.
- The manifest's description says "radius 20, two soft shadows". There are two shadow styles, each a pair; raised is the default, not soft.
- The Player draws the shadows as SwiftUI radii, black at 5% (a literal equal to `sem.effect.shadow`): raised 8 and 4, soft 4 (6 down) and 1. They match `effect.shadow.center.400` and `effect.shadow.down.300`.
- The code draws the edge centred on the card's outline (half in, half out); Figma's stroke position was not read.
