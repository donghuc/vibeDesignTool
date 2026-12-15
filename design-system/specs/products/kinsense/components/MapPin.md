# MapPin

Figma: `location-pin--navigation-map` in KinSense 2.0 `9bZr7WmE3EjEGAye9R6ZdU`. Not a Figma component yet: each pin is a group of loose vectors ("Group 18", "Group 53") around a `ds-avatar`.
Status: draft
Measured on: KinSense, the home map ("Group 18" on Map view - caregiver, 2026-12-03). The status picture is from the activity frames, for example cycling `24724:159233`.

## What it is

A person's place on the map: a drop-shaped pin holding their avatar, with a soft oval shadow on the ground under it, and an optional activity picture (walking, cycling, driving) at its top right.

Use it on KinSense's map screens. The core AvatarLocation ([spec](../../../specs/components/AvatarLocation.md)) is the library's map pin and looks different. KinSense's map uses MapPin.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| initials | text | | (empty) | the avatar's initials |
| image | image | a picture of the person | none | the avatar's picture |
| status | icon | an activity picture: `map/walking`, `map/running`, `map/cycling`, `map/car`, `map/phone-scroll-01` | none | the detached `ds-badge` frame |

Emits:
- `tap`: a tap on the pin.

Products may change: this is KinSense's own pattern.
- `fill`, per pin: the colour behind the picture. White for a place's picture with a see-through background. No screen sets it today.

Placement: on the map layer, at the person's position. The drop's tip, at its bottom centre, marks the place. Where exactly the tip sits in the 56 × 75 box was not measured; screens place the pin by its top-left corner.

## Anatomy and values

The pin is 56 wide and 75 high, including its shadow.

- **Ground shadow:** an oval, 46 × 16, `sem.surface.alpha-bolder`. Its left edge is 5 from the pin's left and its top is 59 from the pin's top.
- **Pin:** the icon `map/pin-56` (a white drop), drawn 66 high in a 56-wide box, from the pin's top-left.
- **Avatar:** an Avatar ([spec](../../../specs/components/Avatar.md)), 48, inside the drop, 4 from its left and top. It shows the picture, or the initials when there is none. KinSense's Avatar colours apply (`overrides.md`).
- **Shadow** under the drop and avatar together: `effect.shadow.center.400`.
- **Status picture:** 32 × 32, 52 from the pin's left (overhanging its right edge by 28), level with its top. It is an animated badge in Figma, and its first frame is shown. The pictures keep their own colours.

## States

- **With a picture:** the person's photo in the drop.
- **Initials only:** no photo.
- **With an activity:** the status picture at the top right.
- **Last seen or off:** the same pin. The screen's card says how fresh the location is, not the pin.

## Not measured yet

- A tapped or chosen pin.
- Several pins close together (overlap and order).
- The animation of the status picture (only its first frame is drawn).
- Dark mode. KinSense has no dark design.
- Android. KinSense is iOS only here.

## Examples

Two family members on the home map, one cycling. KinSense `home/map-view@activity.cycling`, Figma `24724:159233`:

```
Image sample/map-river, the whole map layer
  MapPin initials="N" image=sample/member-1 status=map/cycling, at 86, 158
  MapPin initials="N" image=sample/member-2, at 184, 230
```

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`, `KSMapPin`. How the props reach it: `ScreenRenderer.swift`, case `"MapPin"`.
- **Manifest:** `design-system/products/kinsense/components/MapPin.json`.
- **Screens:** 76 MapPins on 40 KinSense screens. 33 have a photo. The status picture is set on 5 screens, through the screen's data.

Where these disagree with this spec:
- The code names its shadow `CenterShadow300`, but its two layers (SwiftUI radii 8 and 4) match `effect.shadow.center.400` (blur 16 and 8).
- The manifest says the colours are literals. In the code the ground shadow is `sem.surface.alpha-bolder`, and the drop is a picture.
- Pictures: `map/*` names are KinSense's icons, published in `assets/icons/map/`. `sample/*` photos are in `assets/sample/`.
