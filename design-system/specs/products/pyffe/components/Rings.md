# Rings

Figma: `Circles` (onboarding Hello) in Pyffe `PBk4F1PFus8LNKwIQgOMdf`. The manifest has no component key.
Status: draft
Measured on: Pyffe only, iOS only. Onboarding, Hello (`1331:28701`, 2026-12-15), its only use.

## What it is

The soft rings behind the big Hello! mascot at the start of onboarding: three circles that fade from clear in the middle to white at the edge. It has no props and no states. Pyffe is the product that vibeDesignTool calls KinShield.

## Props

None.

Emits: None.

Products may change: None.

Placement:
- The rings fill the screen (393 × 852) from its top-left corner, behind everything else on it. They take no taps.

## Anatomy and values

Three circles, all centred 197 across and 478 down the screen, drawn in this order (the first at the back). Each is a radial gradient from its centre to its edge:

- 650 across: from white at 0% to white.
- 361 across: from white at 0% to white at 70%.
- 505 across: from literal `#eae9e1` at 0% to white at 60%.

The whites are literals in the code; their values are `color.white.a0`, `color.white.a100`, `color.white.a70` and `color.white.a60`. `#eae9e1` has no token. None has a dark value.

## States

None.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Dark mode. Pyffe has no dark design, and every colour here is a literal.

## Examples

Hello. Pyffe `onboarding/hello@default`, Figma `1331:28701`:

```
Rings, filling the screen from its top-left, behind everything
MascotTitle size=XL title="Hello!" mascot=mascot/protected, full width, 324 from the top
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSRings`. How it is reached: `KinShieldNode`, case `"Rings"`.
- **Manifest:** `design-system/products/kinshield/components/Rings.json`.
- **Screens:** 1 Rings on 1 Pyffe screen (iOS). The manifest lists `platforms` as iOS only, while the product is iOS and Android.
