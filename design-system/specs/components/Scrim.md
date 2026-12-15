# Scrim

Figma: `ds-scrim` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `66138b0f6bc9ea9c744c35f17406d70d6819dfd5`)
Status: draft
Measured on: KinSense only. The home map's preview tip (`25409:62742`, 2026-12-04), the four steps of the home tour (`27799:155078`, `27827:98650`, `27799:155476`, `27799:155277`, 2026-12-07), and the motion permission prompt (`24091:33139`). The Swift view carries no measurement date of its own. KinShield does not use this component.

## What it is

A dark layer over the whole screen. It dims what is underneath so that one thing in front of it stands out: a tour's tooltip and the part it points at, or a system prompt.

Modal and a modal Sheet bring their own scrim; do not add one under them. For a dimmed screen with a decision on it, use Modal. For a panel from the bottom, use Sheet type=modal.

## Props

None. The scrim has no props and holds nothing.

Emits:
- `tap`: a tap anywhere on the scrim. A screen that names nothing gets nothing: the tap does not close anything by itself. The home tour names "endTour", the preview tip "dismiss".

Products may change: None. The manifest has no `overridable` keys, and no product sets any.

Placement:
- At the top level of a screen only. It fills the whole screen, over everything in the screen's own layers (content, sheets, the top bar).
- What should stand out is drawn after it, so it sits in front: a tooltip, and a copy of the part the tooltip points at, drawn at the same place so it looks lit (see the Tooltip spec's examples).

## Anatomy and values

- **Scrim**: the whole screen, edge to edge, fill `sem.surface.scrim`. No corners, no shadow, no content.

## States

- **Resting**: drawn as above. This is the only state drawn.
- **Appearing and leaving**: in a played prototype a scrim that comes with a new state appears at once and fades out when it goes. This is the Player's choice, not read from Figma. (Modal fades its own scrim in; see the Modal spec.)

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Any variant of `ds-scrim` other than the plain dark layer (for example a lighter or blurred scrim). Nobody has read the Figma component's properties.
- Dark mode against Figma. `sem.surface.scrim` has a dark value in Pyffe's tokens; KinSense has no dark token file, and no dark design was compared.
- Whether `sem.surface.scrim` is the scrim the library means or KinSense's. On KinSense it is `#070806` at 55%; on Pyffe `#000000` at 55%.

## Examples

Step 4 of the home tour. KinSense `home/map-view@tour.profile`, Figma `27799:155277`:

```
(the map view underneath)
Scrim tap=endTour
Button type=White-Primary size=L icon only icon/24/profile, at 12, 44 (the lit copy of the profile button)
Tooltip arrow=left arrowOffset=24 steps=4 step=4 "Your profile and settings are here.", in a 310-wide box at 60, 32
  buttons: Button type=Primary-Alt size=M "Done"
```

The motion permission prompt. KinSense `onboarding/permission@motion-prompt`, Figma `24091:33139`:

```
(the permission screen underneath)
Scrim
```

Figma's frame only dims the screen; the system's own alert is not drawn there.

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSScrim`. How it reaches the screen: `ScreenRenderer.swift`, case `"Scrim"`, and the overlay layer (`ScreenLayer.overlays`), which draws Scrim, Modal, Snackbar and Overlay over everything, in file order. The tap is not in `DSScrim`; the renderer puts a node's `tap` on the whole node.
- **Manifest:** `design-system/systems/headless/components/Scrim.json`.
- **Screens:** 6 Scrims on KinSense screens: 4 home tour steps and the preview tip (each under a Tooltip), and the motion permission prompt. None on KinShield.

Where these disagree with this spec:
- The manifest's description says the scrim goes "behind a sheet or a message". No screen uses it that way: modal sheets and Modals draw their own scrim, and the 6 screens use it behind tooltips and a system prompt.
- The Swift view has no comment with a measurement or a date. The fill is the `sem.surface.scrim` token as Modal and Sheet also use it.
