# Stat

Figma: `pyfee_family_card_statistic` (layout row) and `overall_numbers` (layouts total and start; start is its Select device=Yes variant) in Pyffe `PBk4F1PFus8LNKwIQgOMdf`. The manifest has no component key.
Status: draft
Measured on: Pyffe only, iOS only. Row: Home, Your family (`8367:150866`, 2026-12-14). Total: Home, This device (`10519:202534`, 2026-12-14). Start: Family, Statistic, all devices (`1989:195517`, 2026-12-15). All 27 uses are on iOS screens; no Android screen uses it.

## What it is

A protection count: how many times Pyffe protected the family or a device, with a small label and an info icon. Pyffe is the product that vibeDesignTool calls KinShield. It comes in three layouts:
- **Row**: a compact line, the label over the number and its unit, with a chevron at the end. It sits in a card on home and in the account page.
- **Total**: the big number centred, the label under it.
- **Start**: the big number at the start, the label under it, no icon (the statistic page).

For a count with a coloured icon under the chart, use MiniStat. For the chart itself, use BarChart.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| label | text | | "" | |
| value | text | | "" | |
| unit | text | | none | |
| layout | enum | row, total, start | row | (row is `pyfee_family_card_statistic`; total and start are `overall_numbers`, Select device=No and Yes) |
| chevron | boolean | | true | |

`unit` and `chevron` apply to row only.

Emits:
- `tap`: a tap anywhere on the stat. Pyffe's screens use it to open the statistic page (`openStatistic`, 21 uses) and, on the upgrade state, to explain the count (`info`, 1 use). The stat has no action of its own when the screen names none.

Products may change: None. The manifest has no `overridable` keys.

Placement:
- Row takes the width of its parent. On home it is the only content of a SingleCard; on the account page it shares a row with DeviceAvatars.
- Total and start take the full width of their parent. On home, total is the first part of the device's numbers, 24 above BarChart.

## Anatomy and values

### Row

From the start to the end:

- **Texts**, a column, left-aligned, 2 apart:
  - The label row: the label in `caption-s` regular, `sem.text.secondary`, on one line, cut with "…". 4 after it, the icon `ic-line-info-circle` 12, `sem.icon.secondary`.
  - The value row, on a shared baseline, 4 apart: the value in `subheading-m` medium, `sem.text.primary`, then the unit in `hint-m` regular, `sem.text.tertiary`. No unit, no unit text.
- **Chevron**: `ic-line-chevron-right` 16, `sem.icon.secondary`, at the end, at least 16 after the texts. Left out when `chevron` is false.

The texts and the chevron are centred in the row's height. The stat has no fill, line or padding of its own; the card around it gives them.

### Total

Centred, top to bottom, 2 apart:

- The value in `heading-xl` medium, `sem.text.primary`, on one line.
- The label row: the label in `caption-s` regular, `sem.text.secondary`, then 4 after it the icon `ic-line-info-circle` 16, `sem.icon.secondary`.

### Start

Left-aligned, top to bottom, 2 apart:

- The value in `heading-xl` medium, `sem.text.primary`.
- The label in `caption-s` regular, `sem.text.secondary`. No info icon.

## States

- **Row, with unit and chevron**: home's family card (10 uses with a unit, 8 of them with the chevron).
- **Row, no chevron**: the account page, beside the family's DeviceAvatars (2 uses).
- **Total**: the device's numbers on home and the upgrade state of the statistic page (14 uses).
- **Start**: the statistic page, 16 before the device picker, a [Button](../../../specs/components/Button.md) Outline-Secondary size S (3 uses).

## Not measured yet

Do not draw these from a guess. Say they are missing.

- A pressed stat.
- A label or value too long for one line in total and start (the Player cuts each text to one line).
- The unit in total or start: the Player draws it only in row.
- Whether start should have the info icon. The Player draws none; the code comment does not say Figma was read for it.
- Dark mode. Pyffe has no dark design; the tokens above have dark values that were never compared with one.

## Examples

The family card on home. Pyffe `home/home@family`, Figma `8367:150866`:

```
SingleCard paddingVertical=spacing.20
  Stat layout=row label="Protected last 7 days" value="220" unit="times", tap opens the statistic page
```

A device's numbers on home. Pyffe `home/home@device`, Figma `10519:202534`:

```
column, 24 apart
  Stat layout=total label="Protected last 7 days" value="890", tap opens the statistic page
  BarChart values="48/87, 154/146, 173/77, 173/48, 10/125, 67/106, 154/48" labels="1/10, 2/10, 3/10, 4/10, 5/10, 6/10, 7/10" max=300 tooltip="Today, 230 time(s)" tooltipAt=7
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSStat`. How the props reach it: `KinShieldNode`, case `"Stat"`. The tap is put on the whole stat by `ScreenRenderer.swift`.
- **Manifest:** `design-system/products/kinshield/components/Stat.json`.
- **Screens:** 27 Stats on 27 Pyffe screens (10 row, 14 total, 3 start), all iOS. Measurements of the row in `docs/notes/kinshield-screens.md` (Home OWNER, statistic card).

Where these disagree with this spec:
- The manifest's description names row and total only. The code and 3 screens also use start, which `docs/kinshield-plan.md` added later ("Stat layout start"). The description is stale.
- The manifest lists `platforms` as iOS only, while the product is iOS and Android. No Android screen uses the stat, so this spec cannot say more.
- The code's comment calls the label "12 secondary"; the code draws `caption-s` (12). They agree.
