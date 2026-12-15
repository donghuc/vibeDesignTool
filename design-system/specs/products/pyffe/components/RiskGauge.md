# RiskGauge

Figma: `scam_check_scale_result` in Pyffe `PBk4F1PFus8LNKwIQgOMdf`. The manifest has no component key.
Status: draft
Measured on: Pyffe only, iOS only. Check result, High risk (`4545:113293`), Medium risk (`1989:227332`) and Likely safe (`1989:227315`), all 2026-12-14. All 4 uses are on iOS screens; no Android screen uses it.

## What it is

The score of a scam check on a coloured ring, cyan at the low end to red at the high end, with a pointer at the score and the verdict under the ring. It heads the result screen of a scam check, under StatusGlow. Pyffe is the product that vibeDesignTool calls KinShield.

For the verdict inside the chat, use ScanResult. For the tinted glow behind it, use StatusGlow.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| verdict | enum | risk, medium, safe, unknown | risk | |
| score | number | 0 to 100 | none (an unverified result) | |
| title | text | the verdict in words | "" | |
| label | text | | "Risk Score" | |
| model | text | the model line, such as "Model: D20260608" | none | |

`verdict` changes only the title's colour. The ring is the same for every verdict.

Emits: None.

Products may change: None. The manifest has no `overridable` keys.

Placement:
- The gauge takes the full width of its parent and centres its parts. On the result screen it is the first part of the content, under the top bar, over StatusGlow.

## Anatomy and values

From the outside in, then top to bottom:

- **Padding**: 24 above, 16 below, 20 at the sides.
- **Ring box**: 190 × 190, centred.
  - **Ring**: an arc 19 thick with round ends, its centre line a circle of radius 85.5 about the box's centre. It runs clockwise from 153° to 27° (0° pointing right, angles growing clockwise), through the top: 234° of arc with the gap at the bottom.
  - **Colour**: an angular gradient round the box's centre. Positions are fractions of a full turn, clockwise from straight down. The arc covers 0.175 to 0.825.
    - 0.2 `sem.surface.brand` (before it, the same colour)
    - 0.3 literal `#18d6f2`
    - 0.38 literal `#eec33a`
    - 0.63 literal `#f59e0b`
    - 0.7 and 0.8 literal `#ef4444` (after it, the same colour)
    The four literals have no token in the code. Each has the value of a Pyffe token: `color.brand.400`, `color.yellow.400`, `color.amber.500` and `color.red.500`. They have no dark value.
  - **Shadow** on the ring: `effect.shadow.down.300`.
  - **Pointer** (only with a score): a triangle in a 24 box, its tip pointing out from the centre. Its back corners are 3 in from the back edge and 2 in from the sides, so it is 21 long and 20 wide. Fill white (a literal, no token, no dark value) and a 2 line centred on its edge, `sem.border.bold`. Its centre is on the ring's centre line at 153° + 234° × score ÷ 100: 0 at the arc's start, 100 at its end. Its shadow is black at 8%, blur 8, 3 down: a literal with no effect token.
  - **In the ring**, centred, starting 65 below the box's top:
    - The label in `caption-m` regular, `sem.text.secondary`, then 4 after it `ic-line-info-circle` 12, `sem.icon.secondary`.
    - Directly under it, on a shared baseline, 2 apart: the score as a whole number in `heading-xl` semibold, `sem.text.primary`, then "/100" in `hint-m` regular, `sem.text.secondary`. With no score: "--" and no "/100".
- **Verdict**: centred, overlapping the ring box's bottom by 32, so it sits in the ring's gap.
  - The title in `heading-m` semibold, 32 high. Its colour by verdict: risk `sem.text.critical`, medium `sem.text.warning`, safe `sem.text.brand-active`, unknown `sem.text.secondary`.
  - 4 under it, `model` in `hint-m` regular, `sem.text.tertiary`, on one line. No model, no line.

With a model line the gauge is 24 + 190 + 32 − 32 + 4 + 14 + 16 = 248 high.

## States

- **Risk**: score 95, "High-Risk" in `sem.text.critical`. The pointer is near the red end.
- **Medium**: score 55, "Medium Risk" in `sem.text.warning`.
- **Safe**: score 8, "Likely Safe" in `sem.text.brand-active`. The pointer is near the cyan start.
- **Unverified** (no score): no pointer, "--" in the ring. The Player draws it; no screen uses it.
- **Unknown verdict**: the title in `sem.text.secondary`. The Player draws it; no screen uses it.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The unverified and unknown states against Figma: no screen draws them, and the code comment does not say they were read.
- The pointer's exact place in Figma. Figma's three variants place it by hand and do not follow one mapping; the Player uses the straight mapping above (`docs/kinshield-plan.md`).
- A title too long for one line.
- Dark mode. Pyffe has no dark design. The gradient's literals, the white pointer and its shadow have no dark value.

## Examples

High risk. Pyffe `check/result@high-risk`, Figma `4545:113293`:

```
column, 32 apart, 20 at the sides
  RiskGauge verdict=risk score=95 title="High-Risk" model="Model: D20260608"
  (then the advice, the findings and the scanned message)
```

Likely safe, the same layout. Pyffe `check/result@safe`, Figma `1989:227315`:

```
RiskGauge verdict=safe score=8 title="Likely Safe" model="Model: D20260608"
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSRiskGauge` and `KSPointer`. How the props reach it: `KinShieldNode`, case `"RiskGauge"`.
- **Manifest:** `design-system/products/kinshield/components/RiskGauge.json`.
- **Screens:** 4 RiskGauges on 4 Pyffe screens, all iOS: `check/result@high-risk`, `@medium`, `@safe` (one layout, shared through `layoutFrom`) and `web/browser@proceed` (risk, 95).

Where these disagree with this spec:
- The manifest's description says the verdict sits under the ring; the code draws it overlapping the ring's bottom by 32, in the gap.
- The code draws the title at size 24 in the `heading-m` font, without the style's tracking (−0.48). This spec writes `heading-m` semibold, whose size and line height (24, 32) match.
- The code comment calls the pointer "a triangle with soft corners"; the path has sharp corners, inset 3 and 2. The code wins.
- The ring's shadow is drawn with SwiftUI radii 4 (down 6) and 1, which match `effect.shadow.down.300` (blur 8, down 6, and 2).
- The gradient's stops are written in the code as literals, though each has the value of a Pyffe palette or ramp colour. They are listed here as literals with the matching token, not as tokens.
- The manifest lists `platforms` as iOS only, while the product is iOS and Android. No Android screen uses it.
