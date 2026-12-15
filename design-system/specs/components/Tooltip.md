# Tooltip

Figma: `ds-tooltip` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `f68634e5c7ed6dcb8fe0bce639558918f019362a`)
Status: draft
Measured on: KinSense only. Type=Complex, arrow down: the home map's preview tip (`25409:64276`, in the frame `25409:62742`), 2026-12-04. The arrow up and left, and moving the arrow: the home tour (`27799:155078`, `27827:98650`, `27799:155476`, `27799:155277`), 2026-12-07. KinShield does not use this component.

## What it is

A white box that points at one part of the screen and says what it is, with an arrow on one edge. It can carry a title, a description, step dots for a tour, and buttons (Next, Done). It is used over a Scrim, with the part it points at drawn lit in front of the scrim.

For a message that is not about one part of the screen, use Snackbar or Callout. For a decision, use Modal.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| title | text | | none | Text Title |
| text | text | | none | Text Desc |
| arrow | enum | down, up, left, none | down | |
| arrowOffset | number | points | 0 | |
| steps | number | how many dots | 0 (no dots) | |
| step | number | the current dot, counted from 1 | 1 | |
| buttons | slot | Button | none | |

`arrowOffset` for down and up: how far the arrow sits from the middle of the edge, to the right when positive. For left: how far the arrow's middle sits below the box's top edge.

Emits: None. The buttons emit their own taps.

Products may change: None. The manifest has no `overridable` keys, and no product sets any.

Placement:
- The tooltip takes the width it is given and is as tall as its parts.
- It is placed by the screen so that the arrow's tip touches what it points at. The tip is 4 inside the tooltip's own frame on the arrow's side (see Anatomy), so the frame overlaps the target by 4.
- It sits over a Scrim, with the lit part drawn after the scrim, at the same place as in the screen underneath.

## Anatomy and values

From the outside in, then top to bottom:

- **Clear space**: 16 around the box on every side but the arrow's. On the arrow's side the arrow takes the space: it reaches 12 beyond the box, with 4 left beyond its tip.
- **Box**: the given width less 32.
  - Fill `sem.surface.cont-secondary`.
  - Corners `radius.12`.
  - A 0.5 line inside the edge, `sem.border.base`.
  - Padding 16 on every side.
- **Shadow**: `effect.shadow.down.400`, on the box and the arrow together.
- **Text**: left-aligned, wrapping.
  - The title, `body-l` semibold, `sem.text.primary`.
  - 4 below it, the description, `body-m` regular, `sem.text.secondary`.
  - Either can be left out.
- **Bottom row**: when there are dots or buttons, 12 below the text.
  - The dots at the left: 6 × 6 circles, 9 apart. The current one is literal `#070806`, which has no token. The others are `sem.border.handle`.
  - The buttons at the right, 12 apart. At least 12 between the dots and the buttons.
  - The row is as high as its buttons (48 with size L, 40 with size M). The dots are centred in its height. With dots alone it is 6 high.
- **Arrow**: a triangle 20 wide and 12.5 deep, filled `sem.surface.cont-secondary`, with no line. Its flat side overlaps the box by 0.5, so it covers the box's line there. Its tip is slightly rounded: the sides stop 2 from the centre line and 2.5 short of the tip, and a curve joins them through the tip.
  - *down*: on the bottom edge, at the middle, moved right by `arrowOffset`.
  - *up*: on the top edge, the same way.
  - *left*: on the left edge, its tip 12 outside the box, its middle `arrowOffset` below the box's top edge.
  - *none*: no arrow. 16 of clear space on all sides.

## States

- **Title, text, dots and a button, arrow down**: the preview tip. "Here's a preview", 3 dots, Next.
- **Text, dots and a button, arrow down, moved left**: home tour steps 1 and 2.
- **Arrow up**: home tour step 3, pointing at the family switcher.
- **Arrow left**: home tour step 4, pointing at the profile button.
- **Current dot**: one dot per step. The current dot is dark; the others are light.

There are no pressed, hover or disabled states of the tooltip itself. In a played prototype it appears at once and fades out when it goes, with the overlay it sits in. This is the Player's choice, not read from Figma.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Type=Simple.
- The arrow on the right edge.
- Custom content in the box.
- Whether Figma's 0.5 line follows the arrow's edges. The Player draws the arrow without one.
- The current dot's token. The Player uses literal `#070806`, KinSense's darkest neutral (the value of `color.neutral.950` in KinSense). It is most likely KinSense's choice, and it has no dark value.
- The buttons' look. The Button is not part of the tooltip, and the screens differ: the preview tip uses Primary L with its fill and label set to `sem.surface.primary-inv` and `sem.text.primary-inv`; the tour uses Primary-Alt M with a `radius.12` override. Which one `ds-tooltip` holds was not read.
- A tooltip with no dots and no buttons.
- Dark mode against Figma.
- Whether `sem.surface.cont-secondary` (the box) is the library's fill or KinSense's. It is white in KinSense and Pyffe light.

## Examples

The preview tip. KinSense `home/map-view@caregiver.preview-tip`, Figma `25409:62742`:

```
Scrim tap=dismiss
Card style=shadow, the first member's card, lit, 361 wide at 16, 556
Tooltip title="Here’s a preview" text="Your loved ones will appear here, like this." arrow=down steps=3 step=1, in a 350-wide box at 21, 354
  buttons: Button type=Primary size=L "Next", fill sem.surface.primary-inv, label sem.text.primary-inv, radius.16
```

Home tour, step 1. KinSense `home/map-view@tour.family`, Figma `27799:155078`:

```
Scrim tap=endTour
Tooltip text="Find members and family settings here." arrow=down arrowOffset=-79 steps=4 step=1, in a 310-wide box at 20, 280
  buttons: Button type=Primary-Alt size=M "Next", radius.12
```

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSTooltip` and `TooltipArrow`. How the props reach them: `ScreenRenderer.swift`, case `"Tooltip"`.
- **Manifest:** `design-system/systems/headless/components/Tooltip.json`.
- **Screens:** 5 Tooltips on KinSense screens: the preview tip and the 4 home tour steps (3 down, 1 up, 1 left). None on KinShield.

Where these disagree with this spec:
- The manifest's note and the comment on `DSTooltip` say the left and right arrows are not built. The left arrow is built, is in the manifest's own props and description, and the tour's step 4 uses it. Only the right arrow is missing. The note and the comment are stale on the left arrow.
- The manifest's `type` prop has one value, Complex, and the code does not read it. It changes nothing and is left out of Props.
- The manifest says the buttons in Figma are a dark Primary L with fill and content overrides. Only the preview tip uses that. The 4 tour steps use Primary-Alt M.
- The comment on `DSTooltip` says "16 of clear space all round". On the arrow's side the arrow takes that space, with 4 left beyond its tip.
- The Player draws the shadow with SwiftUI radii (6 at 8, and 1). That matches `effect.shadow.down.400` in the token repo's `effect.json` (blur 12 at 8, and blur 2), as the code's comment says.
- headless-design-system's old JSX was not compared for this spec.
