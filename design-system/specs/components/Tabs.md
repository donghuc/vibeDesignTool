# Tabs

Figma: `ds-tabs` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (no component key in the manifest). Its items are `ds-pill-item`s.
Status: draft
Measured on: KinShield only (Figma file "Pyffe", `PBk4F1PFus8LNKwIQgOMdf`), 2026-12-14 and 2026-12-15. Pills M: the home's top bar (`8367:150866`). Pills S: the paywall's Monthly / Annual (`7863:159287`) and the Android DNS guide's steps (`1465:106441`). Underline: the family's Statistic / Devices / Settings (`2355:349306`). KinSense does not use this component.

## What it is

A row of two to four labels, one of them chosen, that switches the view below or the value of a setting. It comes in two builds:
- **Pills**: the labels sit in a light track, and the chosen one is a raised white pill. Size M for a top bar, size S for a small choice such as a billing period.
- **Underline** (Figma calls it Type=Tabs): the labels share the width, with a bar under the chosen one and a line under all of them. For the sections of a page.

For a choice among many, or several at once, use Chip. For an action, use Button.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| type | enum | pills, underline | pills | Type (Pills, Tabs) |
| items | text | the labels, separated by commas | (required) | the items' labels |
| selected | number | 1 for the first item | 1 | |
| size | enum | M, S | M | |
| width | length | a total width | none (each item hugs its label) | |
| dots | text | the labels that carry a dot, separated by commas | none | |

`size`, `width` and `dots` apply to pills only.

Emits:
- `tap1`, `tap2`, `tap3`, …: a tap on the first, second, third item. One event per item, numbered from 1. A tap does not change `selected` by itself; the screen goes to the state where that item is chosen.

Products may change: nothing. The manifest has no `overridable` keys.

Placement: nothing special. Underline tabs run the full width they are given.

## Anatomy and values

### Pills, size M

- **Track**: `sem.surface.alpha`, 4 inside on every side, a full pill (radius 20 on a 40-high track). 40 high.
- **Items**, side by side with no gap.
  - Each 32 high, 12 at each side.
  - Width: each item hugs its label. With `width`, the items share the width less the track's 8 equally (two items in 248: 120 each).
  - The label: `caption-l`. Chosen: semibold, `sem.text.primary`. Not chosen: regular, `sem.text.secondary`. One line.
- **Chosen item**: a pill behind the label, `sem.surface.cont`, radius 16 (full), shadow `effect.shadow.down.100`.
- **Dot**: on an item named in `dots`, an 8 × 8 circle in `sem.surface.critical-alt`, 6 after the label.

### Pills, size S

As size M, except:
- The track's corners are radius 12, so it is no longer a pill. 38 high.
- Items are 30 high. The chosen item's corners are radius 8.
- Labels are `body-s` semibold whether chosen or not: `sem.text.primary` when chosen, `sem.text.secondary` otherwise.

### Underline

- **Row**: the full width given, 8 above the labels. 42 high in all.
- **Items** share the width equally. Each label sits at the top of a 34-high item, centred across it.
  - The label: `body-s` semibold. Chosen: `sem.text.primary`. Not chosen: `sem.text.tertiary`. One line.
- **Bar** under the chosen item: 2 high, `sem.surface.brand`, rounded ends, as wide as the item, at the bottom of the row.
- **Line** under all items: 1 high, `sem.border.subtle`, the full width, at the bottom of the row, drawn over the bar.

## States

- **Pills, one chosen**: as above. The chosen item can be any of them.
- **Pills, with a dot**: on 7 of KinShield's home screens (the device view, signed out, and the on-device model states) "This device" is chosen and carries a dot. Figma does not say what the dot means.
- **Underline, one chosen**: as above.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Pressed and disabled items.
- A label too long for its item (the Player keeps the whole label on one line).
- An icon in an item.
- A count in an item other than as text (KinShield writes "Devices (10)" into the label).
- Underline tabs that scroll, or more labels than fit.
- A dot on underline tabs, and widths or sizes for underline tabs.
- Figma's property names for the size (S and M) and for the dot.
- Whether `sem.surface.brand` for the underline bar and `sem.surface.alpha` for the track are the library's or KinShield's. Only KinShield uses Tabs.
- The shadow's colour: the Player uses black at 5% (a literal), which is KinShield's `sem.effect.shadow`. Whether the library's shadow is `sem.effect.shadow` was not read.
- Dark mode against Figma.

## Examples

The home's top bar. KinShield `home/home@family`, Figma `8367:150866`:

```
Tabs items="Your family, This device" selected=1 width=248
```

On the device view (`home/home@device`, Figma `10519:202534`) it is `selected=2 dots="This device"`.

The paywall's billing period, and the family's sections. KinShield `subscription/paywall@annual`, Figma `7863:159287`, and `family/devices@list`, Figma `2355:349306`:

```
Tabs size=S items="Monthly, Annual" selected=2
Tabs type=underline items="Statistic, Devices (10), Settings" selected=2
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `DSTabs` (in the section "Headless components first needed by KinShield"). How the props reach it: `ScreenRenderer.swift`, case `"Tabs"`. Measurements of the home's tabs: `docs/notes/kinshield-screens.md`, "Family tab, 8367:150866".
- **Manifest:** `design-system/systems/headless/components/Tabs.json`.
- **Screens:** 58 Tabs on 58 KinShield screens: 17 pills M (home), 24 pills S (paywall, permission guides), 17 underline (family devices). None on KinSense.

Where these disagree with this spec:
- The manifest's description says "only Pills so far". Underline is built, in the manifest's own `type` prop, and on 17 screens. The description is stale. Its Figma name, "ds-tabs (Type=Pills)", is stale for the same reason.
- The manifest lists events `tap1` to `tap4`. The Player makes one per item, with no limit at four. No screen has more than three items.
- The Player draws the chosen pill's shadow as SwiftUI radii 2 (2 down) and 1, black at 5%. That matches `effect.shadow.down.100` in the token repo's `effect.json` (blur 4 at 2 down, and 2). Figma's own note reads 4 (0, 2) and 2 (0, 0).
- The code's comment and the manifest say "radius full" for size M. The code writes 20 and 16, which are full at 40 and 32 high. Figma has 9999 on the track.
- The underline type ignores `size`, `width` and `dots`.
- headless-design-system has underline tabs only. This repo adds pills (plan, section 4, C8).
