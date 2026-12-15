# SectionTitle

Figma: `ds-section-title` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `9da2eed579acf8a3d479e7eadc66abaecf7150fc`)
Status: draft
Measured on: two products, with two different results. Without `size`: KinSense Family details (`25835:25909`, 2026-12-04), read there as Size=S with a title only. `size` S: KinShield's Settings cards (`4562:123924`, 2026-12-14). Both are said to be Figma's Size=S, yet they look different, so at least one of them is a product's restyle (see "Not measured yet").

## What it is

The title above a group of rows or a block of content, usually the first line inside a card. It is one line of text with no icon or action.

For the title of a whole screen, use NavTop or the screen's own heading. For a row that can be tapped, use ListItem.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| title | text | | (required) | Text Title |
| size | enum | S | none | Size |

Without `size` the Player draws the larger title that KinSense's screens use. With `size` S it draws the small one that KinShield's screens use.

Emits: none.

Products may change: none.

Placement:
- The title takes the full width of its parent and sits at its left edge.

## Anatomy and values

### Without size (KinSense)

- **Title**: `subheading-m` semibold, `sem.text.primary`, on one line. No space above or below: the parent's gap sets it.

### Size S (KinShield)

- **Title**: `caption-m` semibold, `sem.text.tertiary`, on one line.
- 8 above and 8 below the title. With `caption-m`'s line of 18, the title is 34 high.

## States

- **Without size**: the larger title.
- **Size S**: the small grey title.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Which of the two looks is the library's Size=S. The comment on the Swift view says Family details' title was Size=S, read as `subheading-m`. KinShield's Size=S was read as `caption-m` in the tertiary colour with 8 above and below. Read `ds-section-title` in Headless Figma; the other look then moves to its product's overrides.
- Size M.
- The subtitle.
- The title's trail (for example a link or a button at the right).
- A title too long for one line. The Player neither wraps nor cuts it.
- Dark mode against Figma. The tokens above have dark values, but no dark design was compared.

## Examples

A members card. KinSense `family/family-details@4-members`, Figma `25835:25909`:

```
Card style=shadow gap=spacing.12 shadow=effect.shadow.center.400 stroke=color.neutral.200 strokeAlign=outside
  SectionTitle "4 members"
  4 × ListItem (the members), 12 apart
```

A settings card. KinShield `settings/settings@owner`, Figma `4562:123924`:

```
SingleCard paddingTop=spacing.16
  SectionTitle size=S "KinShield preferences"
  Divider
  column, 24 apart
    ListItem "Notification settings" subtitle="Manage alerts from KinShield"
    …
```

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSSectionTitle`. How the props reach it: `ScreenRenderer.swift`, case `"SectionTitle"`.
- **Manifest:** `design-system/systems/headless/components/SectionTitle.json`.
- **Screens:** 58 SectionTitles on 29 KinSense screens, all without `size`. 17 on 10 KinShield screens, all `size` S.

Where these disagree with this spec:
- The manifest's note says only Size=S is built, as measured on Family details. That is the look drawn without `size`. The `size` S added for KinShield on 2026-12-14 draws a different look, and the note was not updated. It is stale.
- The manifest gives `size` the default S. The Player draws the larger title when `size` is not set, and every KinSense screen leaves it out. The manifest's default does not match what is drawn.
- The first line of `DSSectionTitle`'s comment describes the larger title as Size=S. The comment on its `size` property describes the small one as Size=S. They contradict each other.
