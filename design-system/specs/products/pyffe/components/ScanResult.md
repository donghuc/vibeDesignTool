# ScanResult

Figma: `scan_result` in file "Pyffe" `PBk4F1PFus8LNKwIQgOMdf`. No component key in the manifest.
Status: draft
Measured on: Pyffe only. Risk: Scam Check, high risk (`1989:239741`), 2026-12-14. Loading: Scam Check, scanning (`1989:240498`), 2026-12-14. Medium, safe and unknown: the colours only, from the `scan_result` variants Property 1=Medium (`3769:130436`), Safe (`3769:130528`) and Unknow (`3769:130595`), 2026-12-14; their layout is the risk one. iOS only.

## What it is

The result card of a Scam Check, inside the assistant's chat bubble: a coloured header with the verdict and the risk score, then what the check found, then what to do next. While the check runs, the same card shows the checks under way with spinners, and grey bars where the advice will be. (vibeDesignTool calls the product KinShield.)

For the full result page with the score ring, use RiskGauge and StatusGlow on their own screen (`check/result`). For a past alert on home or in the alert list, use AlertItem.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| state | enum | risk, medium, safe, unknown, loading | risk | Property 1 (Medium, Safe, Unknow; the names of the risk and loading variants were not read) |
| title | text | | empty | |
| score | text | | empty | |
| listTitle | text | | none | |
| findings | text | one finding per line | none | |
| steps | text | one check per line | none | |
| nextTitle | text | | "What can you do next" | |
| next | text | | none | |
| action | slot | Button | none | |

`findings` and `steps` are each drawn when they have a line, whatever the `state`; the screens give `steps` only to loading and `findings` only to the other states. Empty lines are skipped.

Emits: none. The Button in `action` emits its own tap ("Details" opens the result page).

Products may change: none. The manifest has no `overridable` keys.

Placement: the child of an app ChatBubble with a mascot, under the bubble's text row (see ChatBubble). It fills the bubble's width less the bubble's sides: 305 on a 393-wide screen.

## Anatomy and values

Top to bottom. The whole card is cut to `radius.12` and has a 0.5 `sem.border.base` edge inside.

- **Header**: 60 high, 12 above and below, 16 at the sides, its parts 8 apart in a row, centred top to bottom.
  - **Status circle** (not in loading): 32 across, a 2 `sem.border.outer-primary` ring inside, and a 16 icon in `sem.icon.primary-inv`, centred.
  - **Title** over **score**, 0 apart: the title in `caption-l` semibold, the score in `caption-s` regular `sem.text.secondary`. Each one line, cut with "…".
  - **Action** at the end of the row: Button type=White-Secondary size=XS "Details" on the screens. See [Button](../../../specs/components/Button.md).
  - Colours by state:

    | State | Header fill | Circle fill | Icon | Title |
    |---|---|---|---|---|
    | risk | `sem.surface.critical` | `sem.surface.critical-alt` | `ic-solid-alert-circle` | `sem.text.critical` |
    | medium | `sem.surface.warning` | `sem.surface.warning-alt` | `ic-solid-alert-triangle` | `sem.text.warning` |
    | safe | `sem.surface.active` | `sem.surface.brand` | `ic-solid-shield-check` | `sem.text.brand-active` |
    | unknown | `sem.surface.tertiary` | `sem.surface.neutral-alt` | `ic-solid-help-circle` | `sem.text.secondary` |
    | loading | `sem.surface.tertiary` | no circle | none | `sem.text.tertiary` |

- **Body**: fill `sem.surface.primary`, 16 inside on every side, its parts 16 apart.
  - **Findings** (when `findings` has lines):
    - `listTitle` (when set) in `caption-s` regular `sem.text.secondary`, one line. 16 under it, the list.
    - Each finding: a 22-wide column with "•" in `body-s` regular `sem.text.primary`, then the finding in `body-s` regular, `sem.text.primary`, wrapping under itself. Findings 6 apart, so one-line findings are 28 apart top to top.
  - **Steps** (when `steps` has lines): one row per step, 8 apart. Each row: a 16 spinner, then, 8 after it, the step in `body-s` regular `sem.text.tertiary`, one line, cut with "…" (22 high).
    - The spinner: an open ring 16 across, its line 2 wide with round ends, missing the first 15% of the circle from the top. Its colour runs round the ring from clear to `comp.progressing.fill-start`. It is Headless's `ds-spinner` (Indeterminate, Neutral, 16), which has no core spec yet.
  - **What to do next**: a box filling the body's width.
    - Fill `sem.surface.base`, corners `radius.8`, 20 above and below, 16 at the sides, its parts 12 apart.
    - A row: `ic-solid-stars` 16 in `sem.icon.secondary`, then, 8 after it, `nextTitle` in `caption-s` regular `sem.text.secondary`.
    - Then `next` in `body-s` medium, `sem.text.primary`, wrapping. When `next` is empty: two bars, 241 × 12 and 171 × 12, 8 apart, fully round (`radius.circle`), `sem.surface.tertiary`.

## States

- **risk**: "High-Risk", "Risk score 90/100", three findings, advice, Details.
- **medium**: "Medium-Risk", "Risk score 55/100".
- **safe**: "Likely Safe", "Risk score 05/100".
- **unknown**: "Unverified", "Risk score --", one finding.
- **loading**: "Checking message…", "Risk score --/100", three steps with spinners, and the two grey bars instead of the advice. No Details button.

The copy of medium, safe and unknown is written in vibeDesignTool: Figma repeats the High-Risk copy in every variant.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The medium, safe and unknown variants' layout and copy. Only their colours were read; they are drawn with the risk layout.
- The spinner's turning, and whether a step turns into a tick when it is done.
- A loading card that also has findings, or a result card with no findings.
- The header with a title or score too long for one line, or without the action.
- The spinner's line width: Figma's is 2.5; the Player draws 2 to look as thin as Figma's picture.
- Dark mode. Pyffe's dark design was skipped (decided 2026-12-15). The tokens have dark values that were never compared with a design.

## Examples

High risk, in the chat. Pyffe `check/scam-check@high-risk`, Figma `1989:239741`:

```
ChatBubble role=app "Done!\nThis is what I found:" mascot=mascot/high-risk
  ScanResult state=risk title="High-Risk" score="Risk score 90/100" listTitle="What KinShield found"
    findings="Domain can be a phishing attempt\nURL is no longer accessible\nSuspicious message"
    next="Don't click links, call numbers, or share information until verified"
    action: Button type=White-Secondary size=XS "Details"
```

Scanning. Pyffe `check/scam-check@scanning`, Figma `1989:240498`:

```
ChatBubble role=app "Give me a minute, I'm **scanning...**" mascot=mascot/investigating
  ScanResult state=loading title="Checking message…" score="Risk score --/100"
    steps="Reading the message\nLooking for scam language\nChecking links, phone numbers"
```

No `next`, so the advice box shows the two grey bars. The mascot pictures are `assets/mascot/high-risk.png` and `assets/mascot/investigating.png`.

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSScanResult`, its comment and `look(_:)` for the colours by state; `KSSpinner` for the spinner. How the props reach it: `KinShieldNode`, case `"ScanResult"`, which splits `findings` and `steps` with `lines`.
- **Manifest:** `design-system/products/kinshield/components/ScanResult.json`.
- **Screens:** 8 ScanResults on 8 Pyffe screens, all in an app ChatBubble with a mascot. Scam Check: risk, medium, safe, unknown (each with Details), loading. Onboarding's demo: risk (2) and loading (1), without Details.
- **Notes:** `docs/notes/kinshield-screens.md` (Scam Check, "Result in an App bubble"); `docs/kinshield-plan.md` ("Verdicts in the chat").

Where these disagree with this spec:
- The Swift's comment says the findings are "28 apart"; the code puts 6 between them. Both hold for one-line findings (22 high + 6), as this spec says.
- The manifest's description says "the findings as bullets (or the steps being checked, with spinners)". The code draws `findings` and `steps` independently of `state`, both if both are set.
- The list title on the screens is "What KinShield found": the product's name in vibeDesignTool, in the copy. Pyffe's own copy may differ.
- The loading header uses the same `sem.surface.tertiary` as unknown; the two differ only by the circle and the title colour.
- headless-design-system's old Py* JSX was not used.
