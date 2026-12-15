# InputTextarea

Figma: `ds-input-textarea` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `fc255516584ff51cf08cdcfe9f7b2bf0a0906783`)
Status: draft
Measured on: KinSense only, 2026-12-04. The Feedback screen (`24562:84479`, rated 3, empty) and with a note written (`24777:96500`). Size=L, State=Enabled only. KinShield does not use this component.

## What it is

A field with a faint fill for text over several lines, such as a feedback note. It grows with its text.

For a one-line value, use InputInline. For a search, use SearchBar.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| value | text | | empty | Text Value |
| placeholder | text | | none | |

Emits:
- `tap`: a tap anywhere on the field. KinSense's Feedback screen uses it to go to the writing state.

Products may change: nothing. The manifest has no `overridable` keys.

Placement: nothing special. On KinSense's Feedback it is full width, the last part of a column under the rating card, after the topic chips.

## Anatomy and values

- **Field**: full width, at least 72 high, growing with its text. Fill `sem.surface.alpha`, corners `radius.8`, no edge.
- **Text**: `spacing.16` from the sides, 13 from the top and 13 from the bottom (a plain number). `body-s` regular, left-aligned, wrapping.
  - With a value: `sem.text.primary`.
  - While the value is empty, the placeholder: `sem.text.tertiary`.
- The text starts at the top of the field; a short text leaves the rest of the 72 empty below it.

## States

- **Empty**: the placeholder. KinSense Feedback, rated.
- **Filled**: a note of several lines; the field grows to fit it. KinSense Feedback, filled. Figma shows that note scrolled inside a field of fixed height; the Player shows it from its start and grows the field instead.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- A label, a hint and a character counter.
- A lead or trail.
- Focus (the edge or line and the caret).
- The Invalid and Disabled states.
- The other sizes (only L is measured).
- Long text that scrolls inside a field of fixed height, as Figma's filled frame does.
- Dark mode against Figma.

## Examples

Feedback after a rating. KinSense `settings/feedback@rated-3`, Figma `24562:84479`:

```
text body-m regular sem.text.tertiary "Tell us how we can improve (optional)"
Stack horizontal wrap gap=spacing.12
  7 × Chip
InputTextarea placeholder="Tell us more…", spacing.12 below the chips
```

With a note. KinSense `settings/feedback@filled`, Figma `24777:96500`:

```
InputTextarea value="It would be great to have more customization options for notifications and a clearer tutorial for new users. Despite these minor issues, the app has significantly improved my daily workflow. Looking forward to future updates!" placeholder="Tell us more…"
```

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSInputTextarea`. How the props reach it: `ScreenRenderer.swift`, case `"InputTextarea"`. The `tap` event is the Player's tap on any node, not part of the view.
- **Manifest:** `design-system/systems/headless/components/InputTextarea.json`.
- **Screens:** 8 InputTextareas on KinSense screens, all on Feedback. None on KinShield screens.

Where these disagree with this spec:
- The manifest's `size` (L only) and `state` (Enabled only) change nothing in the drawing. They are left out of Props.
- The manifest's description says "12 and 16 padding". The code puts the text 13 from the top and bottom and `spacing.16` from the sides. The code wins.
- The code's comment gives the fill as `#070806` at 3%. The code uses `sem.surface.alpha`, which is that value in KinSense light (and `#000000` at 3% in KinShield).
- The placeholder is `sem.text.tertiary` here, while InputInline and SearchBar use `sem.text.quaternary`. Both were read from KinSense frames; whether the difference is the library's is not known.
- In a played prototype the field cannot be typed into (unlike InputInline, SearchBar and InputVerify): it only emits `tap`.
