# AvatarLocation

Figma: `ds-avatar-location` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (component key not read)
Status: draft
Measured on: KinSense only, Count=1, the instance on the home map screen (`home/map-view`), 2026-12-03. KinShield does not use this component.

## What it is

The user's own place on a map: an avatar in a white ring with a small pointer below it. Use it for "you are here". For other members on the map, KinSense uses its own MapPin (a drop-shaped pin with a status picture). For an avatar in a list, use Avatar.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| initials | text | one or two letters | none | |
| image | image | a picture name | none | |

Emits:
- `tap`: a tap anywhere on it. No screen uses it yet.

Products may change: None. The Avatar inside takes the product's Avatar colours (in KinSense, blue initials on blue when there is no picture; see Avatar).

Placement: on a map, over the map picture. KinSense places it with the ring's top-left corner at 151, 452 on a 393-wide screen, the same on all 13 screens.

## Anatomy and values

From back to front:

- **Pointer**: the icon `asset-avatar-location-pointer`, 10 high and 10.93 wide, in `sem.surface.cont`. It is centred under the ring, its top 52 below the ring's top, so its top 4 sit behind the ring and its tip is 62 below the ring's top (6 below the ring).
- **Ring**: a 56 circle, `sem.surface.cont`.
- **Avatar**: an Avatar of size 48 (see its spec), 4 in from the ring on every side.
- **Shadow**: one shadow round the whole of it (ring, pointer and avatar together), `effect.shadow.center.400`.

The component's box is 56 × 56: the ring. The pointer's lower 6 hang outside it.

## States

- **Picture**: the avatar shows the person's picture.
- **Initials**: no picture; the avatar shows the initials in its fill.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Count above 1 (Figma `Count`): several people at one place.
- Which point marks the place on the map (presumably the pointer's tip). The screens place the ring's corner.
- A selected, pressed or moving state.
- The ring's and pointer's token in Figma. The Player uses `sem.surface.cont`, which is white in KinSense and Pyffe light; the comment calls the ring "white".
- Dark mode against Figma.

## Examples

The user's place on the home map. KinSense `home/map-view@caregiver.default`, Figma `27673:113341`:

```
Free (the map)
  Image sample/map 1025 × 865
  MapPin × 2, members of the family
  AvatarLocation initials="N" image=sample/member-3, the ring's top-left at 151, 452
```

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSAvatarLocation`, and `CenterShadow300` for its shadow. How the props reach it: `ScreenRenderer.swift`, case `"AvatarLocation"`.
- **Manifest:** `design-system/systems/headless/components/AvatarLocation.json`.
- **Screens:** 13 AvatarLocations, one on each of 13 KinSense `home/map-view` states (caregiver, activity, tour). None on KinShield.

Where these disagree with this spec:
- The manifest's `count` changes nothing in the drawing (only 1 exists). It is left out of Props; other counts are listed under Not measured yet.
- The shadow's name in the Player is `CenterShadow300`, but its values are SwiftUI radii 8 and 4 with no offset, and its comment gives Figma's blurs as 16 and 8 at 5%. That matches `effect.shadow.center.400` in the token repo's `effect.json` (blur 8 and 16), not `.center.300` (blur 6 and 12). The spec gives `.center.400`.
- The manifest's `tokens` names `component.avatar-location`. No such tokens exist in the generated tokens, and the code uses none.
