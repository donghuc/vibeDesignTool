# StatusGlow

Figma: `status-bg` in Pyffe `PBk4F1PFus8LNKwIQgOMdf`. The manifest has no component key.
Status: draft
Measured on: Pyffe only, iOS only. Check result, High risk (`4545:113293`), Medium risk (`1989:227332`) and Likely safe (`1989:227315`), all 2026-12-14. All 4 uses are on iOS screens; no Android screen uses it.

## What it is

The tinted glow and the big faint icon at the top of a result screen, coloured by the verdict: red for risk, yellow for medium, cyan for safe. It lies behind the top bar and RiskGauge. Pyffe is the product that vibeDesignTool calls KinShield.

For the score itself, use RiskGauge.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| verdict | enum | risk, medium, safe, unknown | risk | |

Emits: None.

Products may change: None. The manifest has no `overridable` keys.

Placement:
- The glow sits at the very top-left of the screen, behind everything else on it, including the top bar. It is 393 × 300 and does not move with the content.

## Anatomy and values

From back to front, every place measured from the screen's top-left corner:

- **Glow**: an ellipse 509 × 367, its top-left at (−58, −150), so most of it is above and beside the screen.
  - Fill: a linear gradient from top to bottom, from the verdict's tint at 90% to the same tint at 50%.
  - The tint:
    - risk `sem.surface.critical`
    - medium literal `#fef5db`, which has no token (`sem.surface.warning` is the near `#fef1d2`)
    - safe literal `#b8f7fe`, which has the value of `color.brand.150` (the code does not name it)
    - unknown `sem.surface.tertiary`
  - A layer blur of 48 (the code comment's Figma value; the Player blurs with radius 24). This is a blur of the ellipse itself, not the background blur `effect.blur.background.48`.
- **Icon**: 252, its top-left at (220, 24), so it runs past the screen's right edge and is cut there. Colour `sem.icon.primary-ist` at 40%.
  - risk `ic-solid-alert-circle`
  - medium `ic-solid-alert-triangle`
  - safe `ic-solid-shield-check`
  - unknown `ic-solid-shield-slash`

## States

- **Risk**: a soft red glow, the alert circle.
- **Medium**: a soft yellow glow, the alert triangle.
- **Safe**: a soft cyan glow, the shield with a check.
- **Unknown**: a grey glow, the shield with a slash. The Player draws it; no screen uses it.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The unknown state against Figma: no screen draws it, and the code comment does not say it was read.
- How the glow behaves on a screen that scrolls (the Player keeps it at the top of the screen).
- Dark mode. Pyffe has no dark design. The medium and safe tints are literals with no dark value; the white icon is a token, but whether a white icon at 40% suits a dark glow was never drawn.

## Examples

High risk. Pyffe `check/result@high-risk`, Figma `4545:113293`:

```
StatusGlow verdict=risk, at the top-left of the screen, behind everything
TopBar with a back button
column, 32 apart, 20 at the sides
  RiskGauge verdict=risk score=95 title="High-Risk" model="Model: D20260608"
```

Medium risk, the same layout. Pyffe `check/result@medium`, Figma `1989:227332`:

```
StatusGlow verdict=medium, at the top-left of the screen, behind everything
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSStatusGlow`. How the props reach it: `KinShieldNode`, case `"StatusGlow"`. Screens place it in a free layer at x 0, y 0, as the manifest's description asks.
- **Manifest:** `design-system/products/kinshield/components/StatusGlow.json`.
- **Screens:** 4 StatusGlows on 4 Pyffe screens, all iOS: `check/result@high-risk`, `@medium`, `@safe` and `web/browser@proceed` (risk).

Where these disagree with this spec:
- The medium tint `#fef5db` is also the warning fill hard-coded in `KSHeaderCard`. Neither has a token. `sem.surface.warning` (`#fef1d2`) is close but not the same colour.
- The safe tint `#b8f7fe` is written as a literal, though `color.brand.150` has the same value.
- The manifest lists `platforms` as iOS only, while the product is iOS and Android. No Android screen uses it.
