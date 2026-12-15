# SelectCard

Figma: `KS_single_card with ds-list-item and ds-checkbox (Select protection plan)` in Pyffe `PBk4F1PFus8LNKwIQgOMdf` (component key not in the manifest)
Status: draft
Measured on: Pyffe only, the device setup's protection step: none chosen (`onboarding/device@plan`, `7908:234038`) and both chosen (`onboarding/device@plan-selected`, `7908:233873`), 2026-12-15. Both on iOS screens.

## What it is

A card for a protection the user can turn on while setting up a device: a picture, a title and a line under it, and a checkbox at the end. Any number of cards can be chosen. vibeDesignTool calls the product KinShield; it is Pyffe here.

It is Pyffe's card with the core Checkbox in it ([Checkbox](../../../specs/components/Checkbox.md)), drawn with Pyffe's values below. When only one choice can be made, use ChoiceCard (a radio). For a permission the protection needs, use PermissionRow.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| picture | image | a picture name | (required) | not read |
| title | text | | empty | not read |
| subtitle | text | | empty | not read |
| selected | boolean | true, false | false | not read |

Emits:
- `tap`: a tap anywhere on the card. The screen decides whether that chooses it (the device setup toggles it).

Products may change: None (the manifest lists no overridable keys).

Placement: cards stacked in a column, full width, `spacing.12` apart on the device setup.

## Anatomy and values

From the outside in:

- **Card**: full width, as tall as its content.
  - Fill white at 80% (a literal, no token).
  - Corners `radius.20`.
  - Edge inside the card: 1, `sem.border.base`; chosen: 1.5, `sem.border.info`.
  - Shadow `effect.shadow.center.400`.
  - 24 inside on every side.
- **Picture**: 80 × 80, the image scaled to fit. The device setup uses `assets/illustration/call-protection.png` and `assets/illustration/web-protection.png`.
- **Text**: 8 after the picture, centred on it.
  - Title: `body-m` medium, `sem.text.primary`, one line, cut with "…".
  - Subtitle: 2 under it, `caption-m` regular, `sem.text.tertiary`, wrapping onto as many lines as it needs.
- **Checkbox**: at the end of the card, at least 16 after the text, centred on the card's height. Pyffe's `ds-checkbox` M:
  - 24 × 24, corners `radius.6`.
  - Not chosen: filled white (a literal, no token), with a 1.5 edge inside, `sem.border.bolder`.
  - Chosen: filled `sem.icon.info`, no edge, with `ic-line-check` at 16 in white (a literal, no token), centred.

The checked fill `sem.icon.info` is Pyffe's choice, not the library's (owner's decision, plan section 0, decision 7). The core Checkbox spec leaves the library's checked fill as not measured.

## States

- **Not chosen**: grey hairline edge, white checkbox with a grey edge.
- **Chosen**: blue 1.5 edge, blue checkbox with a white check. The card's fill, shadow and text do not change.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Figma's property names and the component key.
- Pressed and disabled.
- A title too long for one line (the Player cuts it).
- A card without a picture.
- The fill's token. The Player uses white at 80% as a literal.
- Android. Both screens are iOS.
- Dark mode. Pyffe has no dark design, and the white fills and the white check are literals with no dark value.

## Examples

Both protections chosen. Pyffe `onboarding/device@plan-selected`, Figma `7908:233873`:

```
column gap=spacing.12, full width
  SelectCard picture=illustration/call-protection title="Call Protection" subtitle="Detects scam signals from calls" selected=true
  SelectCard picture=illustration/web-protection title="Web Protection" subtitle="Warns you about suspicious websites and links" selected=true
```

None chosen yet: Pyffe `onboarding/device@plan`, Figma `7908:234038`, the same two cards with `selected=false`.

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSSelectCard`, which draws the checkbox itself; the shadow is `KSShadow` "raised". How the props reach it: `KinShieldNode`, case `"SelectCard"`. The tap is put on the whole card by `ScreenRenderer.swift` (`TapEmit`).
- **Manifest:** `design-system/products/kinshield/components/SelectCard.json`.
- **Screens:** 4 SelectCards on 2 screens in `onboarding/`.
- **Platforms:** the manifest lists iOS only. Both screens are iOS; none of Pyffe's 14 Android screens uses it.
- **Core spec:** `design-system/specs/components/Checkbox.md`, measured inside this card.
- **Decision:** `docs/notes/headless-ds-migration-plan.md`, section 0, decision 7: the checked colour `sem.icon.info` belongs to Pyffe.

Where these disagree with this spec:
- The code's comment does not mention the shadow. The code draws two shadows of black at 5%, SwiftUI radii 8 and 4 with no offset. Those match `effect.shadow.center.400` (blur 16 and 8) in the token repo's `effect.json`.
- The manifest's `picture` has no default; the code draws a red dashed box when the picture is missing. That is a Player marker, not a design.
