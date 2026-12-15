# Card

Figma: `ds-card` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `24fcb408dc0f976cbf848589dd906ca32525e5a4`)
Status: draft
Measured on: KinSense only. Style=Shadow: the home map sheet (`27673:113438`, 2026-12-02) and Family details / 4 members (`25835:25909`, 2026-12-04), whose first card has the library radius 12. Style=Border: Feedback (`24562:84844`, 2026-12-04). Style=Alpha: the code does not say where it was read. KinShield does not use this component; its cards are its own `SingleCard` and the other KinShield patterns.

## What it is

A box that holds other parts: rows, text, pictures, buttons. It has three styles: **shadow** (a white card lifted off the screen), **alpha** (a faint grey fill, flat) and **border** (no fill, a thin line round it). Use it to group the parts that belong together on a screen.

For a single row, use ListItem on its own. For a short note with an icon, use Callout. For content over the screen, use Sheet or Modal.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| style | enum | shadow, alpha, border | shadow | Style (Shadow, Alpha, Border) |
| gap | length | a spacing token | spacing.16 | (the gap of Slot Content) |
| children | slot | any | | Slot Content |

Emits:
- `tap`: a tap anywhere on the card. The card has no action of its own when the screen names none.

Products may change:
- `radius`: the corners.
- `padding`: the space inside the edge.
- `fill`: the fill colour.
- `stroke`: the colour of a line round the card.
- `strokeWidth`: the line's width, 1 when not set.
- `strokeAlign`: where the line sits: inside the edge (when not set), centred on it, or outside it.
- `strokeStyle`: solid, or dashed (4 on, 4 off).
- `shadow`: none, `effect.shadow.center.200` or `effect.shadow.center.400`.
- `image`: a picture over the fill.

None is set as a product-wide override. All are set per card on KinSense's screens, and on most of them: of 525 cards, 489 set a stroke and 410 a radius. The most common sets are a shadow card with `radius.16` and a `sem.border.base` stroke (118 cards), and an alpha card turned white with `radius.16`, `effect.shadow.center.400` and a centred `color.neutral.200` stroke (122 cards). See "Not measured yet".

Placement:
- A card takes the full width of its parent and is as tall as its content.

## Anatomy and values

From back to front:

- **Shadow**: style shadow, `effect.shadow.center.200`. Alpha and border have none.
- **Fill**:
  - shadow: `sem.surface.base-alt`
  - alpha: `sem.surface.alpha`
  - border: none
- **Picture** (only with the `image` override): stretched to the card's size over the fill, under the content, cut to the corners.
- **Corners**: `radius.12` on all four.
- **Line**: style border, 1 high, `sem.border.base`, inside the edge. Shadow and alpha have none.
  - With the overrides: the line is `strokeWidth` wide. Centred on the edge, half of it sits outside. Outside the edge, all of it does, and its outer corners grow by the width so they stay round.
- **Content**: the children in a column, left-aligned, `gap` apart (default `spacing.16`), `spacing.16` from every edge.

## States

- **Shadow**: white, lifted, no line.
- **Alpha**: faint grey fill, flat, no line.
- **Border**: no fill, flat, a 1 high line inside the edge.
- **Selected**: not a prop. On KinSense's paywall (`pricing/paywall@care-monthly`, Figma `27641:92904`) a chosen plan card is drawn with overrides that come from the data: a 2 high stroke in literal `#b4e544`, a fill in literal `#effbcd`, `effect.shadow.center.200` and a pattern picture. The plan not chosen has no fill, a 1 high stroke in literal `#0708061a` and no shadow. These literals have no token and are KinSense's, not the library's selected look.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Selected as Figma draws it (the Selected property on `ds-card`).
- A pressed card.
- Where Style=Alpha was measured.
- Whether radius 12 and no line are the library's shadow card, or whether KinSense's common radius 16 with a line is a product choice that should be a product override. On Family details the first card has radius 12 and the second 16 in Figma, so the screens do not agree with each other.
- Component tokens. The manifest names `component.card`, and the comment on the radius names `unit/card/border-radius/m`. Neither is in the generated tokens (`comp` has no card group), so this spec writes the `sem`, `radius` and `spacing` tokens the Player uses.
- Dark mode against Figma. The tokens above have dark values, but no dark design was compared.

## Examples

The members card. KinSense `family/family-details@4-members`, Figma `25835:25909`:

```
Card style=shadow gap=spacing.12 shadow=effect.shadow.center.400 stroke=color.neutral.200 strokeAlign=outside
  SectionTitle "4 members"
  3 × ListItem "Leisure hen" divider paddingTop=spacing.12 titleStyle=body-l titleWeight=semibold titleColor=color.brand.950
    lead: Avatar 40 with a photo
    trail: Icon ic-line-edit-alt 16 (on some rows)
  ListItem "Nonchalant bear" subtitle="Owner" paddingTop=spacing.12 paddingBottom=spacing.12, the same title overrides
    lead: Avatar 40 with a photo
    trail: Icon ic-line-edit-alt 16
```

The radius is the library's 12 here. The card under it on the same screen has `radius=radius.16`.

The rating card. KinSense `settings/feedback@not-rated`, Figma `24562:84844`:

```
Card style=border
  column, 20 apart, centred
    5 × (Icon feedback/star-off 48), 12 apart
    text body-m regular sem.text.tertiary "How’s your experience so far?"
```

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSCard`, and `CardShadow`, `CenterShadow200` and `CenterShadow300` for the shadows. How the props reach it: `ScreenRenderer.swift`, case `"Card"`.
- **Manifest:** `design-system/systems/headless/components/Card.json`.
- **Screens:** 525 Cards on 163 KinSense screens (265 shadow, 199 alpha, 61 border). 18 shadow cards and 9 border cards have no overrides; every alpha card has some. No KinShield screen uses Card.

Where these disagree with this spec:
- The manifest's `selected` prop changes nothing in the drawing: the Player does not read it. Its own note says so. It is left out of Props.
- The manifest gives `style` no default and `gap` no default. The Player draws shadow and `spacing.16` when they are not set.
- `DSCard`'s comment names Style=Shadow only. The same view draws Alpha and Border.
- The shadows are drawn with SwiftUI radii. `center-200` is radii 4 and 2, which matches `effect.shadow.center.200` in the token repo's `effect.json` (blur 8 and 4). `center-400` is radii 8 and 4, which matches `effect.shadow.center.400` (blur 16 and 8). The Swift struct that draws it is named `CenterShadow300`, but its values are 400's.
- Screens set some overrides as literals (`#0708064d`, `#0708061a`, `#fff3e3`, `#f3f5f0`, `#ffffff`). They are those screens' values and have no token; none is part of this spec.
