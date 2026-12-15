# BarChart

Figma: `KinShield_statistic_chart` (Week) in Pyffe `PBk4F1PFus8LNKwIQgOMdf`. The manifest has no component key.
Status: draft
Measured on: Pyffe only, iOS only. Home, This device (`10519:202534`, 2026-12-14), where the chart is 305 wide inside the device's HeaderCard, and Family, Statistic, all devices (`1989:195517`, 2026-12-15), where it is 353 wide. All 16 uses are on iOS screens; no Android screen uses it.

## What it is

The week's protections as one stacked bar per day: calls in yellow on top of SMS in indigo, over a light grid, with the dates under the bars and the scale on the right. A tooltip can point at one bar (today). Pyffe is the product that vibeDesignTool calls KinShield.

For a single number, use Stat. For the call and web counts under the chart, use MiniStat.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| values | text | one "calls/sms" pair per column, comma-separated, such as `25/45, 80/76` | none | |
| labels | text | the dates, comma-separated | none | |
| max | number | the value at the top of the scale | 300 | |
| tooltip | text | | none | |
| tooltipAt | number | the column the tooltip points at, 1 for the first | none | |

Emits: None.

Products may change: None. The manifest has no `overridable` keys.

Placement:
- The chart takes the full width of its parent and is always 200 high.
- On home it follows Stat (layout total), 24 apart. On the statistic page it is 24 under a row of Stat (layout start) and the device picker, a [Button](../../../specs/components/Button.md), with MiniStats 8 under it.

## Anatomy and values

Every part is placed from the chart's top-left corner.

- **Plot**: the chart's width less 35 (12 of space and a 23 wide column for the scale). 156 high, starting 9 down, so its bottom is 165 down. On a 305 wide chart the plot is 270 wide.
- **Columns**: the plot's width divided by the number of columns (the longer of `values` and `labels`).
- **Grid**:
  - Four lines across the plot, 0.5 high, `sem.border.base`, at 9, 61, 113 and 165 down (52 apart). The last is the plot's bottom.
  - A dotted line down the middle of each column, 0.5 wide, 2 on and 2 off, `sem.border.base`, the plot's height.
- **Bars**: one per pair in `values`, 14 wide, centred on its column's middle, standing on the plot's bottom.
  - SMS (the second number) at the bottom, `color.indigo.500`. Calls (the first number) on top of it, `color.yellow.500`.
  - Each part is its value × 156 ÷ `max` high.
  - The top corners of the whole bar are `radius.2`, the bottom corners square.
- **Dates**: each label centred in its column, its top 177 down (12 under the plot), in `hint-m` regular, `sem.text.tertiary`, on one line.
- **Scale**: four numbers, 12 right of the plot: `max`, two thirds of it, one third, and 0, from the top. Their tops are 0, 52, 104 and 156 down, so each sits level with its grid line. `caption-s` regular, `sem.text.tertiary`, rounded to whole numbers.
- **Tooltip**: when `tooltip` has text and `tooltipAt` names a column with a value. It is Figma's `ds-tooltip` Type=Simple, arrow down; see "Source" for how it differs from the core [Tooltip](../../../specs/components/Tooltip.md).
  - A box, as wide as its text: fill `sem.surface.cont-secondary`, corners `radius.8`, 6 above and below the text, 12 at the sides. No line.
  - The text in `hint-m` regular, `sem.text.secondary`, on one line.
  - Under the box's middle an arrow 12 wide and 6 deep, the same fill.
  - Shadow `effect.shadow.down.400` on the box and the arrow together.
  - The arrow's tip is centred on the column, 4 above the top of its bar.

## States

- **With tooltip**: today's bar has the tooltip over it. All 16 uses point at the 7th column.
- **Without tooltip**: no screen draws it, but the chart is complete without one.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Other periods than Week (a month or a year). Figma's name says Week; nothing else was read.
- A bar taller than `max` (the Player draws it past the top of the plot).
- What a tap on a bar does, or a tooltip moving to another bar.
- A column with no value, or an empty week.
- Whether the dotted column lines are a dashed stroke in Figma. The code comment says "dotted in Figma's picture"; the Player draws 2 on, 2 off.
- Dark mode. Pyffe has no dark design. `color.yellow.500` and `color.indigo.500` are palette colours, the same in both modes; the other tokens have dark values that were never compared with a dark design.

## Examples

A device's week on home. Pyffe `home/home@device`, Figma `10519:202534`:

```
BarChart values="48/87, 154/146, 173/77, 173/48, 10/125, 67/106, 154/48" labels="1/10, 2/10, 3/10, 4/10, 5/10, 6/10, 7/10" max=300 tooltip="Today, 230 time(s)" tooltipAt=7
```

The scale reads 300, 200, 100, 0. The tooltip's copy (230) is the screen's sample text; the 7th bar adds up to 202.

The statistic page. Pyffe `family/statistic@all`, Figma `1989:195517`:

```
column, 8 apart
  column, 24 apart
    row, 16 apart
      Stat layout=start label="Protected last 7 days" value="890"
      Button type=Outline-Secondary size=S "All device" trailIcon=ic-line-chevron-down
    BarChart values="48/87, 154/146, 173/77, 173/48, 10/125, 67/106, 154/48" labels="1/10, 2/10, 3/10, 4/10, 5/10, 6/10, 7/10" max=300 tooltip="Today, 230 time(s)" tooltipAt=7
  two side by side, 8 apart: MiniStat tone=yellow "Call protected", MiniStat tone=indigo "Url protected"
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSBarChart`, and `KSTooltip` with `KSArrowDown` for the tooltip. How the props reach it: `KinShieldNode`, case `"BarChart"` (it splits `values` at commas and slashes, and `labels` at commas).
- **Manifest:** `design-system/products/kinshield/components/BarChart.json`.
- **Screens:** 16 BarCharts on 16 Pyffe screens, all iOS, all with `max` 300 and `tooltipAt` 7.

Where these disagree with this spec:
- `KSBarChart`'s comment says the tooltip has "12 / 12 inside". `KSTooltip`'s comment and the code have 6 above and below and 12 at the sides. The code wins.
- The core Tooltip spec covers Type=Complex only, measured on KinSense: radius 12, padding 16, a 0.5 line and a 20 × 12.5 arrow. This Simple tooltip has radius 8, padding 6 / 12, no line and a 12 × 6 arrow. Both use `effect.shadow.down.400`: the Player draws SwiftUI radii 6 (down 8) and 1, which match its blur 12 (down 8) and 2.
- The bars use palette colours (`color.yellow.500`, `color.indigo.500`), not the token set's chart colours. `sem.chart.1` is the same indigo; no colour in that group is `color.yellow.500`. Whether Pyffe's chart should move to the `sem.chart.*` colours is not decided here.
- The manifest says indigo is SMS. MiniStat's indigo count under the same chart is labelled "Url protected". See MiniStat.
- The manifest lists `platforms` as iOS only, while the product is iOS and Android. No Android screen uses it.
