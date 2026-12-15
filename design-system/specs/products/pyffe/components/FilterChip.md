# FilterChip

Figma: `ds-chip` (Size=M, State=Selected-Strong / Valid) in Pyffe `PBk4F1PFus8LNKwIQgOMdf`, an instance of the Headless DS chip. The manifest has no component key.
Status: draft
Measured on: Pyffe only, iOS screens, 2026-12-14. Selected "All": Alerts, All devices (`4147:56305`). Selected device: Alerts, One device (`4147:56400`). Figma's other states were not read (see Not measured yet).

## What it is

A chip that filters the Alerts page by device: "All", or one device's name with its small avatar. One chip in the row is selected at a time. The product is called Pyffe here; vibeDesignTool calls it KinShield.

It is Figma's core chip, [Chip](../../../specs/components/Chip.md) (`ds-chip`), in a build the core spec has not measured: size M, fully round, Selected-Strong and Valid, with a [DeviceAvatar](DeviceAvatar.md) before the label. For a feedback topic, use Pyffe's TagChip. For a choice in a wrapping group, use Chip.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| label | text | "All", or the device's name | (required) | Text Label |
| initials | text | the device's initials | none | |
| selected | boolean | | false | State (Selected-Strong when true, Valid when false) |

Emits:
- `tap`: a tap on the chip. Every screen emits `filter`; the screen decides which chip is then selected.

Products may change: nothing. The manifest has no `overridable` keys.

Placement: the chips sit in one row that scrolls sideways, 8 apart (`spacing.8`), starting at the leading edge. On the Alerts page the row sits under the top bar, 20 from the screen's sides, 24 above the first section.

## Anatomy and values

- **Container**: 40 high, at least 60 wide, fully round (`radius.circle`). 12 inside at the sides; the content is centred, so it has 8 above and below with an avatar. No edge, no shadow.
  - Fill: `sem.surface.brand` when selected, `sem.surface.primary` when not.
- **Avatar** (when `initials` is set): a DeviceAvatar, size 24, state safe, no badge (`sem.surface.info`, a 1 `sem.border.white` ring, initials in `hint-m` semibold `sem.text.link-active`). The "All" chip has none.
- **Label**: 8 after the avatar. `caption-l` medium, one line, never cut (the chip grows with it).
  - Colour: `sem.text.primary-ist` (white) when selected, `sem.text.primary` when not.

Every colour is a token. Pyffe has no dark design.

## States

- **Selected** (Figma Selected-Strong): cyan fill, white label.
- **Not selected** (Figma Valid): white fill, dark label.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Pressed and disabled.
- A selected chip's avatar: the code keeps it the same pale blue on the cyan fill; Figma was not compared for that.
- A device name long enough to need cutting.
- Whether the fills are the `comp.chip.*` tokens. In Pyffe light, `comp.chip.active.fill-strong` and `sem.surface.brand` are both `#00b8db`, and `comp.chip.default.fill` and `sem.surface.primary` are both white; the code uses the `sem` tokens.
- Dark mode.

## Examples

All devices. Pyffe `alerts/alerts@all`, Figma `4147:56305`:

```
Stack horizontal gap=spacing.8 scroll, full width
  FilterChip "All" selected
  FilterChip "Mom phone" initials="MP"
  FilterChip "Mito phone" initials="MP"
  FilterChip "Dad's iPad" initials="DI"
```

One device chosen. Pyffe `alerts/alerts@device`, Figma `4147:56400`:

```
Stack horizontal gap=spacing.8 scroll, full width
  FilterChip "All"
  FilterChip "Mom phone" initials="MP" selected
  FilterChip "Mito phone" initials="MP"
  FilterChip "Dad's iPad" initials="DI"
```

The names are sample data.

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `KSFilterChip`, with `KSDeviceAvatar` for the avatar. How the props reach it: `KinShieldNode`, case `"FilterChip"`. The tap is attached to the whole node by `ScreenRenderer.swift`.
- **Manifest:** `design-system/products/kinshield/components/FilterChip.json`.
- **Screens:** 9 FilterChips on 9 Pyffe screens (the Alerts screens), each repeated over the screen's list of devices (four chips each in the examples).
- **Notes:** `docs/kinshield-plan.md`, Alerts: "The chips, titles and cards match Figma to the point" on `4147:56305` and `4147:56400`.

Where these disagree with this spec:
- The code comment gives "8 / 12 inside". With a 24 avatar the 8 above and below follow from the 40 height; with "All" (no avatar) the label is centred in the 40.
- The core Chip spec measured KinSense's chip: square, `radius.8`, with an edge. This Pyffe chip is round with no edge. The core spec lists the round shape and Selected-Strong as not measured; these values are Pyffe's and must not be read as the library's.
