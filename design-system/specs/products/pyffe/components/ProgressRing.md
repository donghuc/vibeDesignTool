# ProgressRing

Figma: `update model progress` (its Ellipse arcs) in Pyffe `PBk4F1PFus8LNKwIQgOMdf`. The manifest has no component key.
Status: draft
Measured on: Pyffe only, iOS only. Update the model, Downloading (`10092:169916`) and Verifying (`10092:169927`), both 2026-12-15. Both uses are on iOS screens; no Android screen uses it.

## What it is

The ring that fills while Pyffe downloads and checks a new scam check model, with the percentage in its middle. Pyffe is the product that vibeDesignTool calls KinShield.

For progress through onboarding steps, use StepDots.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| value | number | 0 to 100 | 0 | |

Emits: None.

Products may change: None. The manifest has no `overridable` keys.

Placement:
- A fixed 180 × 180 box. On the update screens it is centred, 120 from the top of the content, with the heading 24 under it.

## Anatomy and values

From back to front, all centred in the 180 box:

- **Track**: a ring 160 across and 16 thick, drawn inside that circle (its inner edge is 128 across). `sem.surface.primary`.
- **Done**: an arc 11.7 thick, its outer edge 156 across, 2 inside the track's outer edge. `sem.surface.brand`, square ends. It starts at the top and runs clockwise for `value` ÷ 100 of a turn.
- **Percentage**: the value rounded to a whole number and "%", in `body-l` medium, `sem.text.secondary`, in the middle.

## States

- **Downloading**: value 23, the arc a little under a quarter round.
- **Verifying**: value 100, a full ring.
- **0**: no arc, "0%". The Player draws it; no screen uses it.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Whether the arc's ends are round in Figma. The code comment reads them as arcs of an ellipse (inner radius 0.8 and 0.85), which gives square ends; nothing else was read.
- How the ring moves between values (the screens are still states).
- A failed download on the ring itself (the failed screen shows no ring).
- Dark mode. Pyffe has no dark design. `sem.surface.primary` is white in light and dark navy in dark, and no dark design was compared.

## Examples

Downloading. Pyffe `update/model@downloading`, Figma `10092:169916`:

```
column, centred, 24 apart, 120 from the top, 40 at the sides
  ProgressRing value=23
  column, centred, 4 apart
    text heading-s semibold sem.text.primary "Downloading..."
    text body-m regular sem.text.tertiary "Keep KinShield open until it’s done. Your phone stays protected in the meantime."
```

Verifying. Pyffe `update/model@verifying`, Figma `10092:169927`:

```
ProgressRing value=100
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSProgressRing`. How the props reach it: `KinShieldNode`, case `"ProgressRing"`.
- **Manifest:** `design-system/products/kinshield/components/ProgressRing.json`.
- **Screens:** 2 ProgressRings on 2 Pyffe screens, both iOS.

Where these disagree with this spec:
- The manifest's description gives the box (180 square) but not the ring (160). The code draws the ring 160 across in the 180 box.
- The arc's 11.7 thickness and 2 inset come from Figma's inner-radius ratios (0.8 for the track, 0.85 for the arc) by the code's comment; they are not on the spacing scale.
- The percentage uses `value` as given, rounded; the arc clamps it to 0 to 100. A value over 100 would read "120%" over a full ring.
- The screen's copy says "KinShield"; the product is Pyffe in headless-design-system. The copy is quoted as it is on the screen.
- The manifest lists `platforms` as iOS only, while the product is iOS and Android. No Android screen uses it.
