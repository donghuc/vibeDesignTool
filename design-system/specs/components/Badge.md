# Badge

Figma: `ds-badge` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (no component key in the manifest)
Status: draft
Measured on: KinSense only. Size M: the home map screen (`27673:113438`, the member status "Safe"), 2026-12-02. Size L: the plan badges of Family details (`27228:152746`, top bar) and the family switcher, 2026-12-07. KinShield does not use this component.

## What it is

A small rectangular label for a status or a plan name, beside a name or in a top bar. It is not a pill: both sizes have corners of 4.

For a choice the user can tap on and off, use Chip. For a count on an icon, nothing is measured yet (see Not measured yet).

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| label | text | | (required) | |
| size | enum | M, L | M | Size |

Emits:
- `tap`: a tap on the badge. KinSense's plan badges open the plan details.

Products may change (size L only):
- `fill`, `stroke`, `text`: the fill, the 2 pt edge and the label colour. KinSense sets all three per badge from the screen's data, one set per plan (Examples). No product sets them product-wide.

Placement: nothing special.

## Anatomy and values

### Size M

- **Container**: 20 high (the label's line height), as wide as the label plus `spacing.8` at each side. No space above or below the label.
  - Fill `sem.accent.brand.subtle`.
  - Corners `radius.4`.
  - No edge.
- **Label**: `caption-l` medium, `color.brand.950`, one line.

Size M takes no product or per-badge colours: the Player ignores `fill`, `stroke` and `text` on it.

### Size L

- **Container**: 26 high: 4 above and below an 18-high label, 10 at each side.
  - Fill `sem.accent.brand.subtlest` (products may change it).
  - Corners `radius.4`.
  - Edge 2, inside the container's edge, `sem.accent.brand.subtle` (products may change it).
- **Label**: `action.s` semibold, `sem.text.primary` (products may change it), one line.

## States

- **M, brand**: a member's status on the map ("Safe").
- **L, plan Care**: pale fill, green edge, dark label.
- **L, plan Protect**: dark fill, light green edge, green label.
- **L, no plan**: KinSense hides the badge by making all three colours transparent (`#00000000`) from the data.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Figma's `Type`, `Style`, `Strong` and `Square` properties. KinSense's map badges set `type=Text`, `style=Brand`, `strong`, `square`, but the Player draws them the same as a plain M. What a badge looks like with `Strong` off, with `Square` off (a pill?), or in another `Style` (neutral, success, warning, critical) is not known.
- A count badge (a number on an icon or avatar).
- Size S or any size other than M and L.
- An icon in the badge.
- Whether the M fill and label colour (`sem.accent.brand.subtle`, `color.brand.950`) and the L defaults are the library's or KinSense's. Only KinSense uses Badge.
- The L default colours: every L badge on a screen sets its own, so the defaults above are drawn on no screen.
- A label too long for its row.
- Dark mode against Figma.

## Examples

A member's status on the map. KinSense `home/map-view@caregiver.default`, Figma `27673:113341`:

```
Stack horizontal gap=spacing.4, centred
  Badge size=M "Safe"
  Icon weather/fog-cloud 16 sem.text.tertiary, 8, text caption-l medium sem.text.tertiary "35° Partly cloudy"
```

The status row of the first member in the map's sheet, with a close button at the far end.

The plan badge in Family details' top bar. KinSense `family/family-details@care-active`, Figma `27228:152746`:

```
NavTop
  trail: Badge size=L "CARE" fill=literal #effbcd stroke=literal #b4e544 text=literal #191a16
```

The Protect plan's badge is `fill=literal #191a16 stroke=literal #c6eb6e text=literal #b4e544`. These literals come from the screen's data and have no token there. In KinSense light they equal `sem.surface.active`, `sem.accent.brand.subtle` and `sem.text.primary` (Care) and `sem.text.primary`, `sem.accent.brand.subtler` and `sem.accent.brand.subtle` (Protect).

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`, `DSBadge`. How the props reach it: `ScreenRenderer.swift`, case `"Badge"`.
- **Manifest:** `design-system/systems/headless/components/Badge.json`.
- **Screens:** 99 Badges on 58 KinSense screens: 41 size M (home map), 58 size L (39 on family screens, 19 on home screens). None on KinShield.

Where these disagree with this spec:
- The manifest's `type`, `style`, `strong` and `square` props change nothing in the drawing. Each has only one value in the manifest. They are left out of Props.
- The manifest's note says size L's colours "may come from the data". On every L badge on a screen they do; the Player's defaults are not seen on any screen.
- The manifest allows `fill`, `stroke` and `text` on any badge. The Player reads them on size L only.
- headless-design-system's `Badge.jsx` draws a pill (radius 9999). Both measured sizes have radius 4 (plan, section 4, C4).
