# Dialog

Figma: `Pyffe-modal` in Pyffe `PBk4F1PFus8LNKwIQgOMdf`
Status: draft
Measured on: Pyffe only, 2026-12-15. With a picture: family management, device limit reached (`7567:94857`). Centred: the unsafe site's "proceed anyway?" (`10519:201644`). The red tile: removing a device (`4894:158278`). The check lines: leaving the family (`4894:155843`).

## What it is

A white card at the bottom of the screen, over a scrim, that asks for a decision or tells the person something they must acknowledge: confirm a removal, agree to new terms, upgrade to add more devices. It has a title, a text, and buttons one under another; it can have a red alert tile above the title, check lines under the text, or a picture. vibeDesignTool calls this product KinShield; the pattern is the same.

It takes the place of the library's [Modal](../../../specs/components/Modal.md) in Pyffe: Pyffe's dialog sits at the bottom, not in the middle. For a message that needs no answer, use Pyffe's [Toast](Toast.md). For a longer flow or a form, use [PageSheet](PageSheet.md).

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| title | text | | none | |
| text | text | | none | |
| center | boolean | | false | (text alignment, centre) |
| icon | icon | an icon name | none | (the alert tile above the title) |
| bullets | text | lines, one per line | none | |
| picture | image | a picture name | none | |
| buttons | slot | Button | none | |

- `icon`: the tile is always red; the icon in it is the one named (`ic-solid-alert-circle` or `ic-solid-alert-triangle` on the screens).
- `bullets`: each line of the text becomes one check line.

Emits: nothing of its own. A tap on the scrim does nothing. The buttons emit their own taps.

Products may change: None. The manifest has no `overridable` keys.

Placement: at the top level of a screen, over everything else, covering the whole screen (393 × 852). The card sits at the bottom: 16 from the sides, 24 from the bottom edge.

## Anatomy and values

From back to front, then top to bottom:

- **Scrim**: the whole screen, `sem.surface.scrim`. The screen under it shows through, dimmed.
- **Card**: 361 wide (16 from each side of the screen), its bottom 24 above the bottom of the screen, as tall as its parts.
  - Fill `sem.surface.cont`.
  - Corners `radius.32`, all four.
  - No edge and no shadow.
- **Text part**: 24 above and 24 at the sides. Left-aligned, or centred with `center`.
  - **Alert tile** (`icon`): 48 × 48, fill `sem.surface.critical`, edge 0.5 `sem.border.critical`, corners `radius.12`. In it, the icon 24 in `sem.icon.critical`, centred. 16 above the title.
  - **Title**: `subheading-m` semibold, `sem.text.primary`, wrapping.
  - **Text**, 8 under the title: `body-m` regular, `sem.text.tertiary`, wrapping.
  - **Check lines** (`bullets`), 16 under the text, 8 apart. Each: the icon `ic-line-check` 16 in `sem.icon.secondary`, then 8, then the line in `caption-l` regular, `sem.text.secondary`, wrapping. The icon sits on the line's first baseline. The lines stay left-aligned in a centred dialog.
- **Picture** (`picture`): 160 × 160, centred, 24 under the text part. On the screen that uses it, `assets/mascot/upgrade.png`.
- **Buttons** (the `buttons` slot): one under another, 12 apart, 24 above, 24 at the sides and 24 below. Each is a [Button](../../../specs/components/Button.md) of size XL, full width, with Pyffe's Button overrides. The first is usually the main action (Primary, or Critical for a removal or a sign-out); the last is usually Secondary ("Cancel", "Later").

## States

- **Centred, title and text, one button**: a notice ("Already have an active plan", "Done").
- **Centred, title and text, two buttons**: a confirmation (sign out, delete numbers, new terms).
- **Centred, with the red tile**: a destructive or failed action (remove a device, remove all devices, pause Web Protection, this device was removed, the terms could not be saved).
- **Centred, with the red tile and check lines**: leaving the family, with what will happen.
- **Left-aligned, with a picture**: device limit reached, with Upgrade and Later.
- **Three buttons**: "proceed anyway?" (open in KinShield, open in an external browser, cancel) and pausing Web Protection (15 minutes, 1 hour, turn off).
- **A countdown on the main button** ("Remove (5s)", "Leave (5s)"): the label carries it; the dialog does not change.

No appearing motion is drawn.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- A dialog with no text, or no title. Every screen has both.
- The red tile in a left-aligned dialog, or a picture in a centred one.
- A card taller than the screen (how it scrolls).
- Buttons side by side. Every screen stacks them.
- A close button on the card.
- The countdown as it runs, and the main button while it counts (disabled or not).
- The dialog on Android. No Android screen uses it.
- Dark mode. The tokens above have dark values in Pyffe's dark file, but Pyffe has no dark design (decided by Hien, 2026-12-15).

## Examples

Removing a device. Pyffe `family/devices@remove-confirm`, Figma `4894:158278`:

```
Dialog center icon=ic-solid-alert-circle title="Are you sure you want to remove Mito phone?" text="All data on this device will be deleted. This cannot be undone after removal."
  buttons: Button type=Critical size=XL "Remove (5s)" fullWidth, Button type=Secondary size=XL "Cancel" fullWidth, one under another
```

Device limit reached. Pyffe `family/devices@limit`, Figma `7567:94857`:

```
Dialog title="Limit reached" text="You need to upgrade your plan to add more devices" picture=mascot/upgrade
  buttons: Button type=Primary size=XL "Upgrade" fullWidth, Button type=Secondary size=XL "Later" fullWidth, one under another
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `KSDialog` (and `KSPicture` for the picture). How the props reach it: `KinShieldNode`, case `"Dialog"`.
- **Manifest:** `design-system/products/kinshield/components/Dialog.json`.
- **Measurements:** the comment on `KSDialog`; `docs/kinshield-plan.md` (Family management, Web and Call Protection for `center`, Device page for `icon` and `bullets`, all 2026-12-15). `docs/notes/kinshield-screens.md` has no entry for this component.
- **Screens:** 13 Dialogs on 13 Pyffe screens, all iOS. `center` on 12, `icon` on 6 (5 alert circle, 1 alert triangle), `bullets` on 1, `picture` on 1. Buttons: 24 in all, every one XL and full width (12 Secondary, 7 Primary, 5 Critical); 4 dialogs have one button, 7 two, 2 three.

Where these disagree with this spec:
- The manifest's `icon` says "a red alert badge". It is a 48 square tile with corners 12, not the library's Badge.
- The comment on `KSDialog` says the title and text are "24 inside" and the buttons have "24 around"; the code agrees. The manifest gives no values.
- With `center`, the code centres the title, the text and the tile; the check lines stay left-aligned. The manifest does not say.
- An empty `title` or `text` is still placed by the code, with its 8 gap. No screen has one.
