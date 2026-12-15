# Stars

Figma: `ds-rating-star` in Pyffe `PBk4F1PFus8LNKwIQgOMdf` (component key not in the manifest)
Status: draft
Measured on: Pyffe only, Rate our app, 2026-12-15: asking for a rating (`settings/rate@stars`, `7567:99087`, no star filled) and the rating given, in the user's chat bubble (`settings/rate@feedback`, `7567:99114`, three stars; `settings/rate@thanks`, `9440:188981`, four). All on iOS screens.

## What it is

A row of five stars for rating the app: the first `value` stars are filled amber, the rest grey. It asks for a rating, or shows the rating the user gave. vibeDesignTool calls the product KinShield; it is Pyffe here.

There is no core component for it. For a choice between labelled options, use ChoiceCard or TagChip.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| value | number | 0 to 5 | 0 | not read |

Emits:
- `tap`: a tap anywhere on the row. Only the asking screen names one ("rate"). Which star was tapped is not passed on.

Products may change: None (the manifest lists no overridable keys).

Placement: centred in its column on the asking screen; inside the user's chat bubble, under its text, when showing the rating given.

## Anatomy and values

- **Row**: five stars, 22 apart, 288 wide and 40 high.
- **Star**: `ic-solid-star` at 40.
  - Stars 1 to `value`: `color.amber.400`.
  - The rest: `sem.surface.tertiary`.

`color.amber.400` is a palette colour, not a semantic token.

## States

- **No rating**: five grey stars. Rate our app, asking.
- **Rated**: the first `value` stars amber. Three and four are drawn.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Figma's property names and the component key.
- Half stars. The value is a whole number; the Player drops any fraction.
- Pressed, and whether a tap on one star fills the stars up to it in Figma.
- Other sizes. Every use is 40, also inside the chat bubble.
- A semantic token for the filled star. The code uses `color.amber.400` directly.
- Android. Every Stars is on an iOS screen.
- Dark mode. Pyffe has no dark design; the palette colour has no dark design value to compare.

## Examples

Asking for a rating. Pyffe `settings/rate@stars`, Figma `7567:99087`:

```
PageSheet
  MascotTitle
  2 × ChatBubble
  column, centred
    Stars value=0
```

The rating given, in the user's bubble. Pyffe `settings/rate@feedback`, Figma `7567:99114`:

```
ChatBubble role=user "I give you **3 stars**"
  Stars value=3
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSStars`. How the props reach it: `KinShieldNode`, case `"Stars"`. The tap is put on the whole row by `ScreenRenderer.swift` (`TapEmit`).
- **Manifest:** `design-system/products/kinshield/components/Stars.json`.
- **Screens:** 4 Stars on 4 screens in `settings/` (rate: stars, feedback, failed, thanks). One asks (value 0, with a tap); three show the rating given (3, 3, 4).
- **Platforms:** the manifest lists iOS only. All 4 screens are iOS; none of Pyffe's 14 Android screens uses it.

Where these disagree with this spec:
- The manifest lists `tap` as the event, but a tap on the row cannot say which star was tapped. A prototype that rates by star needs a tap per star, which neither the code nor the manifest has.
- The Figma name `ds-rating-star` reads like a Headless library component, but this repo has no Headless manifest or spec for it; the values here are Pyffe's.
