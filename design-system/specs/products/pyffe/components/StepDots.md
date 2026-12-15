# StepDots

Figma: `Pyffe-process` in file "Pyffe" `PBk4F1PFus8LNKwIQgOMdf`. No component key in the manifest.
Status: draft
Measured on: Pyffe only, 2026-12-15. Device setup: Name (`onboarding/device@name-empty`, `7908:234251`) and Choose protection (`onboarding/device@plan`, `7908:234038`); Enable Call Protection (`onboarding/protection@call`, `7908:233696`). The Swift's comment says it was drawn from the frames; the parts of `Pyffe-process` were not read one by one.

## What it is

The progress of a short setup sheet: numbered circles joined by a line. Finished steps are blue with a check, the current step has a blue edge and number, later steps are grey. (vibeDesignTool calls the product KinShield.)

For a step-by-step instruction with text, use Step. For switching between parts of one guide (Step 1, Step 2, Step 3 on the Android DNS guide), use [Tabs](../../../specs/components/Tabs.md).

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| count | number | 1 or more | 2 | |
| current | number | 1 to `count` | 1 | |

Emits: none. The circles are not tappable.

Products may change: none.

Placement: centred in the top row of a PageSheet. On the left of that row is a Button type=White-Secondary size=M icon only with `ic-line-arrow-left` (when the person can go back) or an empty 40-wide space; on the right an empty 40-wide space, so the dots stay centred on the sheet.

## Anatomy and values

Left to right, `count` circles with a line between each pair. Nothing else: no labels.

- **Circle**: 24 × 24.
  - *Done* (a step before `current`): filled `sem.surface.info-alt`, with `ic-line-check` 14 in white (a literal in the Swift, no token) in the middle.
  - *Current*: filled white (a literal, no token), with a 1 edge in `sem.border.info` drawn inside the circle. The step number in the middle, `caption-s` semibold, `sem.text.info`.
  - *Later* (after `current`): filled white, a 1 edge in `sem.border.base` inside the circle. The number `caption-s` semibold, `sem.text.tertiary`.
- **Line**: 16 wide, 1 high, centred on the circles, touching them on both sides (the circles are 16 apart). The line before a step is `sem.border.info` when that step is done or current, and `sem.border.base` when it is later.
- **Size**: 24 high. Width 24 × `count` + 16 × (`count` − 1): 64 for two steps.

## States

- **First step current** (`current` 1 of 2): circle 1 has a blue edge and number, the line and circle 2 are grey.
- **Second step current** (`current` 2 of 2): circle 1 done (blue, check), the line blue, circle 2 has a blue edge and number.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The parts of `Pyffe-process` read one by one (sizes, the check's size and colour, the edge width). The values above come from the frames.
- More than two steps. Every screen uses `count` 2; the Player draws any count the same way.
- Every step done (`current` greater than `count`).
- Whether the white fill and the white check have tokens in Figma.
- Dark mode. Pyffe has no dark design (Hien, 2026-12-15: skip). The white fill and check are literals with no dark value.

## Examples

Device setup, choosing protection. Pyffe `onboarding/device@plan`, Figma `7908:234038`:

```
row, full width, centred
  Button type=White-Secondary size=M leadIcon=ic-line-arrow-left iconOnly
  StepDots count=2 current=2, centred
  40 empty
```

Enable Call Protection, the first step, with nothing to go back to. Pyffe `onboarding/protection@call`, Figma `7908:233696`:

```
row, full width, centred
  40 empty
  StepDots count=2 current=1, centred
  40 empty
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSStepDots`. How the props reach it: `KinShieldNode`, case `"StepDots"` (`count` and `current` are read as numbers and made whole).
- **Manifest:** `design-system/products/kinshield/components/StepDots.json` (platforms iOS and Android).
- **Screens:** 8 StepDots on 8 screens, all in `onboarding/` (one Android), all `count` 2: 5 with `current` 1, 3 with `current` 2.

Where these disagree with this spec, or something looks off:
- The protection sheets restart the count: Enable Call Protection is step 1 of 2 and Web Protection enabled is step 2 of 2, while device setup has its own two steps. Whether setup is one flow of four steps or two flows of two was not checked against Figma.
- The circles' white fill and the check are literals in the Swift. In Pyffe light, `sem.surface.cont` and `sem.icon.primary-ist` are both `#ffffff`, but the Swift does not use them, so this spec does not claim them.
- headless-design-system's old Py* JSX was not used.
