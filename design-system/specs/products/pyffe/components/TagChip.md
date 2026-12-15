# TagChip

Figma: `ds-chip (Size=S, Square=True)` in Pyffe `PBk4F1PFus8LNKwIQgOMdf` (component key not in the manifest)
Status: draft
Measured on: Pyffe only, 2026-12-15. Size S: App feedback topics (`settings/feedback@start`, `7567:96867`; one chosen, `settings/feedback@typing`, `7567:96907`) and Rate our app (`settings/rate@feedback`, `7567:99114`). Size XS: the recent numbers on Block number (`family/block-number@recent`, `7102:148378`, and three more). All on iOS screens.

## What it is

A small square-cornered chip with a label: a topic to pick in app feedback (size S), or a recent phone number to fill in (size XS). A chosen chip is pale cyan. vibeDesignTool calls the product KinShield; it is Pyffe here.

It is the core Chip ([Chip](../../../specs/components/Chip.md)) at size S, square, as Pyffe draws it; size XS is Pyffe's addition. All values below are Pyffe's. For a filter over a list of devices, use FilterChip. For a label that is not a choice, use Badge.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| label | text | | empty | not read |
| selected | boolean | true, false | false | not read |
| size | enum | S, XS | S | Size |

Emits:
- `tap`: a tap on the chip. The screen decides whether that chooses it (feedback) or fills the number in (block a number; no screen names it).

Products may change: None (the manifest lists no overridable keys).

Placement: chips sit in a row that wraps onto the next line when full, `spacing.8` apart both ways, starting at the leading edge. On App feedback the row has `spacing.20` at its sides.

## Anatomy and values

| | S | XS |
|---|---|---|
| Height | 32 | 28 |
| Sides | 16 | 8 |
| Label | `caption-m` medium, `sem.text.primary` | `caption-s` medium, `sem.text.primary` |
| Corners | `radius.6` | `radius.6` |
| Edge width | 0.5 | 1 |

- **Container**: as wide as the label plus the sides, the label centred on the height (S: 7 above and below; XS: 6). The edge is inside the container.
- **Label**: one line, never cut: the chip grows with it.
- **Colours by state**

  | State | Fill | Edge |
  |---|---|---|
  | S, not chosen | white, a literal with no token | black, a literal with no token |
  | XS, not chosen | white, a literal with no token | `sem.border.base` |
  | chosen (both sizes) | `sem.surface.active` | `sem.border.brand` |

  The label does not change colour.

## States

- **S, not chosen**: white with a black hairline.
- **S, chosen**: pale cyan with a cyan hairline. App feedback, "Scam Check Result".
- **XS, not chosen**: white with a 1 grey edge. Block number's recent numbers.
- **XS, chosen**: drawn by the code; no screen uses it.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Figma's property names other than `Size`, and the component key.
- XS chosen against Figma. The code draws it; no frame was compared.
- Pressed and disabled.
- Icons in the chip.
- The S chip's height. The code's comment says "6 / 16 inside", which around an 18-high label makes 30; the code draws 32. Check the Figma frame.
- Whether Pyffe's `comp.chip.*` tokens apply. In Pyffe light `comp.chip.active.fill` is the same cyan as `sem.surface.active`, but `comp.chip.default.border` and `comp.chip.active.border` are transparent, while the code draws edges. The code wins until Figma is read.
- Android. Every TagChip is on an iOS screen.
- Dark mode. Pyffe has no dark design, and the white fill and black edge are literals with no dark value.

## Examples

App feedback, one topic chosen. Pyffe `settings/feedback@typing`, Figma `7567:96907`:

```
Stack horizontal wrap gap=spacing.8, spacing.20 at the sides, full width
  TagChip "Suggestion"
  TagChip "Bug Report"
  TagChip "UI/UX"
  TagChip "Scam Check Result" selected
  TagChip "General feedback"
```

Recent numbers to block. Pyffe `family/block-number@recent`, Figma `7102:148378`:

```
Stack horizontal wrap gap=spacing.8, full width
  5 × TagChip size=XS "+8412345678"
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSTagChip`. How the props reach it: `KinShieldNode`, case `"TagChip"` (`size` XS sets `small`; anything else draws S). The tap is put on the whole chip by `ScreenRenderer.swift` (`TapEmit`).
- **Manifest:** `design-system/products/kinshield/components/TagChip.json`.
- **Screens:** 35 TagChips on 7 screens: 15 at size S on App feedback (start, typing) and Rate our app (feedback), 20 at size XS on Block number (invalid, other, recent, typing). Only S chips are chosen on any screen, and only S chips have a tap.
- **Platforms:** the manifest lists iOS only. All 7 screens are iOS; none of Pyffe's 14 Android screens uses it.
- **Core spec:** `design-system/specs/components/Chip.md`, measured on KinSense at size M (40 high, radius 8, green when chosen). None of its values apply here.

Where these disagree with this spec:
- The code's comment says "6 / 16 inside" for size S. The code draws a 32-high chip around an 18-high label, which leaves 7 above and below. The code wins.
- The manifest's `figma.name` says Size=S. Size XS is also drawn by this component (added for block a number, `docs/kinshield-plan.md`); its Figma name was not recorded.
- The manifest's description calls chosen chips "cyan". The fill is `sem.surface.active`, Pyffe's pale cyan `#cefafe` in light, with a `sem.border.brand` edge.
