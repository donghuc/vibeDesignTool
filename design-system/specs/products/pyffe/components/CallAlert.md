# CallAlert

Figma: `call identify` in Pyffe `PBk4F1PFus8LNKwIQgOMdf` (page Call identify, `7567:125822`). The manifest has no component key.
Status: draft
Measured on: Pyffe only, one screen: Call Protection, Possibly spam (`7567:125855`), 2026-12-15. Drawn from the whole frame: the card's parts were not read one by one, so every size below is the Player's reading of the frame, not a value read from a layer.

## What it is

The orange card Pyffe lays over an incoming call: who detected it, the verdict ("Possibly Spam"), and one line of advice next to the mascot. It appears on the phone's own call screen. The product is called Pyffe here; vibeDesignTool calls it KinShield.

For an in-app message at the top of the screen, use Pyffe's Toast. For a verdict inside the app, use ScanResult.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| eyebrow | text | | "Detected by KinShield" | |
| title | text | the verdict, such as "Possibly Spam" | (required) | |
| note | text | the advice | (required) | |
| mascot | image | a mascot picture | `mascot/high-risk` | |

Emits:
- `tap`: a tap anywhere on the card. No screen names one.

Products may change: nothing. The manifest has no `overridable` keys.

Placement: centred across the screen, with its top 246 from the top of the screen, over the caller's avatar area of the call screen. The call screen itself (caller, buttons) is the phone's, not Pyffe's.

## Anatomy and values

- **Card**: 353 × 208, a fixed size. Corners `radius.24`. Fill: a fade from top to bottom, `color.orange.500` to `color.orange.400`. No edge, no shadow.
- **Inside**: 28 above, 16 at the sides, 32 below. The parts are centred across the card, in a column 4 apart:
  - **Eyebrow**: `caption-l` medium, `sem.text.primary-ist` (white), one line.
  - **Title**: `heading-l` semibold, `sem.text.primary-ist`, one line.
  - The space left over (40 with one line each).
  - **Advice pill**: 40 high, across the card's inner width.
    - A white pill (literal white in the Swift, no token, no dark value) that starts 12 in from the row's leading edge.
    - The mascot, a 48 picture (`mascot`, default `assets/mascot/high-risk.png`), at the row's start, moved 6 to the left, so it hangs off the pill's left end and 4 above and below it.
    - The advice, 4 after the mascot's place: `caption-m` medium, `sem.text.primary`, one line, cut with "…".
- **Close cross**: `ic-line-x-mark` 20, `sem.icon.primary-ist` at 80% opacity, 16 from the top and right corner. It is drawn only; it emits nothing.

The orange and text colours are tokens; the pill's white is not. Pyffe has no dark design.

## States

- **Possibly spam**: the only one drawn. The verdict in the title, the high-risk mascot.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Every part's exact size, position and text style as read from layers: the code says it was drawn from the frame.
- Other verdicts (scam, safe, unknown) and their colours. The Call identify page has more frames; only one is built.
- What the close cross does.
- A title or advice on two lines.
- How the card appears and leaves (animation).
- Whether the eyebrow says "KinShield" or "Pyffe" in the real app's copy. The default comes from the code.
- The call screen around it on iOS. Figma's frame is a photo of an Android call screen.
- Dark mode.

## Examples

An incoming call flagged as possible spam. Pyffe `call/identify@spam`, Figma `7567:125855`:

```
CallAlert title="Possibly Spam" note="Do not pickup or give any information" mascot=mascot/high-risk
```

The eyebrow is the default, "Detected by KinShield". The mascot is published as `assets/mascot/high-risk.png`.

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `KSCallAlert`, with the mascot drawn by `KSPicture`. How the props reach it: `KinShieldNode`, case `"CallAlert"`. A tap, if a screen named one, would be attached to the whole node by `ScreenRenderer.swift`.
- **Manifest:** `design-system/products/kinshield/components/CallAlert.json`.
- **Screens:** 1 CallAlert on 1 Pyffe screen (`call/identify@spam`). It sets no `eyebrow` and no tap.
- **Notes:** `docs/kinshield-plan.md`, Web and Call Protection (2026-12-15).

Where these disagree with this spec:
- The screen file says `"platform": "ios"`, but its own note says Figma's frame is a photo of an Android call screen; the call screen in the file is drawn from basic shapes. The card is the only part that is Pyffe's.
- The manifest lists `tap`, but no screen uses it and the card has no part of its own that responds: the close cross is decoration in the code.
- The manifest's description says KinShield lays the card over the call. In headless-design-system the product is Pyffe; the default eyebrow text still says "KinShield".
