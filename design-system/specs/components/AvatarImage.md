# AvatarImage

Figma: `ds-avatar-image` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (component key not read)
Status: draft
Measured on: KinSense only, Image=Custom. Settings / Registered / Default (`24974:77160`), 2026-12-04; the fade read again from two instances, guest and registered Settings, 2026-12-08. KinShield does not use this component.

## What it is

A large picture of a person or a place, with a dark fade over its lower part so that text placed over it stays readable. Use it as the hero picture at the top of a profile page. For a small round picture, use Avatar.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| image | image | a picture name | (required) | Image (Custom) |
| width | length | points | (required) | |
| height | length | points | (required) | |

Emits: none.

Products may change: None.

Placement: on KinSense's Settings it fills the screen's width from the top edge, 393 × 393, behind everything else. The person's name sits over its lower part (see Examples). The page's white panel starts 377 from the top, so it covers the picture's lowest 16 (from the screen file's note).

## Anatomy and values

From back to front:

- **Box**: `width` × `height`, square corners.
- **Picture**: scaled to fill the box and cut to it.
- **Fade**: over the whole box, from top to bottom, in `#070806` (a literal, no token):
  - 0% at the top
  - 2% at 32.7% of the height
  - 25% at 67.8%
  - 80% at the bottom

The four stops are the same values as KinSense's `color.black.a0`, `.a2`, `.a25` and `.a80`, but the Player writes them as literals, so the fade has no dark value and does not follow Pyffe's black (`#000000`).

## States

- **Picture**: the picture under the fade.
- **No picture found**: the box is `sem.surface.tertiary` under the fade. This is the Player's fallback for a missing file, not read from Figma.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The other values of Figma's `Image` property (only Custom was read; the others' names are not known here).
- Rounded corners, if any variant has them.
- A token for the fade.
- Dark mode against Figma.

## Examples

The profile picture at the top of Settings. KinSense `settings/settings@registered`, Figma `24974:77160`:

```
Free, at the top of the screen
  AvatarImage image=sample/profile-hero width=393 height=393, at 0, 0
  text heading-l semibold sem.text.primary-ist "Banehallow the Lycanthrope XIII", 353 wide, 20 from the left, its top 289 from the top, wraps
```

A guest's Settings uses the same layout with the drawn guest avatar: KinSense `settings/settings@guest`, Figma `24993:82208`, `image=sample/guest-avatar`.

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSAvatarImage`. How the props reach it: `ScreenRenderer.swift`, case `"AvatarImage"`.
- **Manifest:** `design-system/systems/headless/components/AvatarImage.json`.
- **Screens:** 18 AvatarImages, one on each of 18 KinSense `settings/settings` states, all 393 × 393 at the top. None on KinShield.

Where these disagree with this spec:
- Nothing disagrees. The manifest's note ("Built for Image=Custom") matches the code.
- The code's comment records that the fade was first measured off one photo as 15% to 90%, which drew too dark, and was replaced on 2026-12-08 by the component's own fill. The values above are the later ones.
- The Player places it with `x` and `y` inside a free layout; those are not props here.
