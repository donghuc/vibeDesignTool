# Snackbar

Figma: `ds-snackbar` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `862cbaef10b2e68b1ac667786ea1b89b4876eb9b`)
Status: draft
Measured on: KinSense only. Text only: Family details / Nickname updated (`25938:134850`), 2026-12-04. With a button: Member location / Place added (`26391:109293`), 2026-12-07. Its place on the screen: the 13 finished KinSense frames that had a snackbar on that date. KinShield does not use this component; its messages are its own `Toast`.

## What it is

A short dark message near the bottom of the screen that says something has happened ("Nickname updated", "Place added"). It needs no answer and goes away by itself. It can carry one text button, such as View.

For a message that needs a decision, use Modal. For a message that stays on the screen, use Callout.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| text | text | | (required) | Text Desc |
| button | text | the button's label | none | |

Emits:
- `tapButton`: a tap on the text button. A screen that names nothing gets nothing.

Products may change: None. The manifest has no `overridable` keys, and no product sets any.

Placement:
- At the top level of a screen only, over everything else.
- The component's frame (the bar with 12 above and below it and 20 at the sides) ends 80 above the bottom of the screen. On an 852-high screen the frame runs from 700 to 772 and the bar itself from 712 to 760.
- The screen decides this place, not the component.

## Anatomy and values

From the outside in:

- **Clear space**: 12 above and below the bar, 20 at the sides. The bar is the screen's width less 40.
- **Bar**: 48 high.
  - Fill literal `#070806`, which has no token. It is the same colour as KinSense's `color.neutral.950`, but the code does not use the token.
  - Corners `radius.8`.
  - A 0.5 line inside the edge, `sem.border.base`.
  - Shadow `effect.shadow.down.400`.
- **Text**: `caption-l` regular, `sem.text.primary-inv`, left-aligned, on one line. 16 from the left edge.
  - Without a button: 14 above and below the text, and 16 from the right edge.
  - With a button: 4 between the text and the button.
- **Button** (with `button`): the label in 13 semibold, `sem.text.brand`, in `caption-l`'s font, not in a text style. A box 32 high with 16 on each side of the label, 8 above and below it in the bar, and 8 from the bar's right edge.

## States

- **Text only**: "Nickname updated", "Place added", "No internet connection".
- **Text and a button**: "Place added" with View.
- **Appearing and leaving**: in a played prototype the bar slides up from the bottom and fades in, then leaves by itself after 2 s, or after 4 s when it has a button. It slides down and fades out over 0.25 s. The times are Hien's (2026-12-07), not read from Figma. A drawn frame keeps the bar.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The lead icon.
- The loading, processing and countdown types.
- A close button. The Player draws none, and the code says `ds-snackbar` has none; this was not checked on every type.
- A text too long for one line (whether it wraps or is cut).
- A text style for the button. 13 semibold matches the size of `caption-m` and `action.s`, but neither is used.
- The bar's token. It is drawn with a literal and has no dark value.
- Whether the bar's colour and the button's `sem.text.brand` (KinSense green) are the library's or KinSense's.
- Dark mode against Figma.

## Examples

Nickname updated. KinSense `family/family-details@nickname-updated`, Figma `25938:134850`:

```
(Family details underneath)
Snackbar text="Nickname updated"
```

Place added, with a button. KinSense `home/member-location@place-added`, Figma `26391:109293`:

```
(the member's location on the map underneath)
Snackbar text="Place added" button="View" tapButton=viewPlace
```

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSSnackbar`. How the props reach it: `ScreenRenderer.swift`, case `"Snackbar"`. Its place on the screen and its auto-hide: `ScreenBody`, overlay layer, and `PlayAutoHide` in `ScreenRenderer.swift`.
- **Manifest:** `design-system/systems/headless/components/Snackbar.json`.
- **Screens:** 24 Snackbars on KinSense screens, 1 with a button. None on KinShield.

Where these disagree with this spec:
- The manifest's `type` prop has one value, Default, and the code does not read it. It changes nothing and is left out of Props.
- The comment on `DSSnackbar` lists the button as not built. The code draws it, from its own later comment, and one KinSense screen uses it. The first comment is stale. The manifest's note is current.
- The comment on `DSSnackbar` says "Text in caption/l"; that is the message. The button is 13 pt, not `caption-l` (14).
- The Player draws the shadow with SwiftUI radii (6 at 8, and 1). That matches `effect.shadow.down.400` in the token repo's `effect.json` (blur 12 at 8, and blur 2).
- headless-design-system's old JSX was not compared for this spec.
