# MiniStat

Figma: `vetor_details.card` in Pyffe `PBk4F1PFus8LNKwIQgOMdf`. The manifest has no component key.
Status: draft
Measured on: Pyffe only, iOS only. Family, Statistic, all devices (`1989:195517`, 2026-12-15) and Home, Member with only this device (`1989:213829`, 2026-12-15). All 12 uses are on iOS screens; no Android screen uses it.

## What it is

A small count under the protection chart: a coloured circle with an icon, the number, and what it counts. Two sit side by side under BarChart, one for calls and one for the web. Pyffe is the product that vibeDesignTool calls KinShield.

For the main count over the chart, use Stat. For a count with a chevron in a card, use Stat with layout row.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| icon | icon | an icon name | ic-solid-call | |
| tone | enum | yellow, indigo | yellow | |
| value | text | | "" | |
| label | text | | "" | |

Emits: None.

Products may change: None. The manifest has no `overridable` keys.

Placement:
- A mini stat takes the full width it is given. On Pyffe's screens two share a row, 8 apart, each half the width, under BarChart: 8 under it on the statistic page, 24 on home.

## Anatomy and values

From back to front, then from the start to the end:

- **Box**: full width, as tall as its content.
  - Fill `sem.surface.primary`.
  - Corners `radius.16`.
  - A 0.5 line inside the edge, `sem.border.base`.
  - Padding 16 on every side.
- **Circle**: 24 across.
  - Fill `color.yellow.500` for tone yellow, `color.indigo.500` for tone indigo. These are palette colours, the same in both modes.
  - The icon in its middle, 12, white. White is a literal here, with no token.
- **Texts**: 16 after the circle, a column, left-aligned, no space between, taking the rest of the row.
  - The value in `body-m` regular, `sem.text.primary`, on one line.
  - The label in `hint-m` regular, `sem.text.tertiary`, on one line, cut with "…".

The circle and the texts are centred in the box's height, so the box is 16 + 38 + 16 = 70 high.

## States

- **Yellow** (calls): `ic-solid-call`, "Call protected" (6 uses).
- **Indigo** (web): `ic-solid-globe`, "Url protected" (6 uses).

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Other tones. BarChart's SMS colour is indigo too, so a third count (SMS) would need a colour that is not drawn.
- A label too long for half the row (the Player cuts it).
- A pressed mini stat.
- Dark mode. Pyffe has no dark design; the white icon has no dark value, and the tokens above were never compared with a dark design.

## Examples

The counts under the chart. Pyffe `family/statistic@all`, Figma `1989:195517`:

```
two side by side, 8 apart
  MiniStat icon=ic-solid-call tone=yellow value="999" label="Call protected"
  MiniStat icon=ic-solid-globe tone=indigo value="999" label="Url protected"
```

A member's home, the same pair 24 under the chart. Pyffe `home/home@member-device`, Figma `1989:213829`:

```
column, 24 apart
  Stat layout=total label="Protected last 7 days" value="890"
  BarChart values="48/87, 154/146, 173/77, 173/48, 10/125, 67/106, 154/48" max=300 tooltipAt=7
  two side by side, 8 apart
    MiniStat icon=ic-solid-call tone=yellow value="999" label="Call protected"
    MiniStat icon=ic-solid-globe tone=indigo value="999" label="Url protected"
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSMiniStat`. How the props reach it: `KinShieldNode`, case `"MiniStat"`.
- **Manifest:** `design-system/products/kinshield/components/MiniStat.json`.
- **Screens:** 12 MiniStats on 6 Pyffe screens (6 yellow, 6 indigo), all iOS: `family/statistic@all`, `@device`, `@family-picker`, `home/home@member-device`, `@web-on`, `@web-pause`.

Where these disagree with this spec:
- The code's comment says the indigo tone is the web count, and the screens label it "Url protected". BarChart's manifest and code say the indigo bars are SMS. The same colour stands for two things on one screen, which looks like a slip in the design or in the build; Figma was not re-read to settle it.
- The manifest gives `icon` no default. The Player draws `ic-solid-call` when it is not set.
- The manifest lists `platforms` as iOS only, while the product is iOS and Android. No Android screen uses it.
- `docs/kinshield-plan.md` records a fix: the label was cut by a spacer taking half the row. The texts now take the rest of the row.
