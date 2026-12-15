# MascotTitle

Figma: `chatbot-header-mascot (M, Horizontal)` in file "Pyffe" `PBk4F1PFus8LNKwIQgOMdf`. No component key in the manifest.
Status: draft
Measured on: Pyffe only. Size M: the Scam Check `KS-sheet` Fill frame (`1989:237344`), 2026-12-14, where it is 148 × 119 at (122, 120) with the 96 Investigating mascot. Size XL: onboarding's Hello! (`1331:28701`), 2026-12-15. iOS only.

## What it is

The header of a chat with Pyffe's mascot: the mascot picture with the name of the tool in a blue pill over its bottom edge ("Scam Check", "Rate our app", "Add new device"). The XL size is the big "Hello!" that opens onboarding. (vibeDesignTool calls the product KinShield.)

For the mascot speaking a sentence on home, use MascotBubble. For a plain screen title, use TopBar or [NavTop](../../../specs/components/NavTop.md).

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| title | text | | empty | |
| mascot | image | a mascot pose, `mascot/<pose>` | `mascot/investigating` | |
| size | enum | M, XL | M | the variant M or XL (property name not read) |

Emits: none.

Products may change: none. The manifest has no `overridable` keys.

Placement:
- Size M: the first item in a [PageSheet](PageSheet.md)'s content (Scam Check, rating, feedback, add device), or the first item of a page's column (onboarding's chat, leave family, subscription benefits). Centred. In a PageSheet the chat starts 24 under it.
- Size XL: alone in the middle of the screen, over Rings (onboarding's Hello!, the row at y 324).

## Anatomy and values

### M

Top to bottom, centred side to side:

- **Mascot**: a 96 × 96 box, the picture 88 × 88 with 4 around it.
- **Pill**: its top 19 above the mascot's bottom edge, so it covers the bottom 19 of the mascot box (the pill's top is 77 down the box). Drawn over the mascot.
  - Fill `sem.surface.info`, a 1 `sem.border.info` edge inside, fully round (`radius.circle`).
  - 8 above and below, 20 at the sides: 42 high.
  - The title in `body-l` medium, `sem.text.info`, on one line, as wide as it needs (not cut).
- **Size**: as wide as the wider of the mascot and the pill, and 119 high (96 + 42 − 19). "Scam Check" makes it 148 wide.

### XL

- **Mascot**: a 200 × 200 box, the picture 184 × 184 with 8 around it.
- **Pill**: covers the bottom 42 of the mascot box. 12 above and below, 40 at the sides: 66 high. The title in `heading-xl` medium, `sem.text.info`, one line. Fill, edge and corners as in M.

## States

- **M, Investigating**: the header of a sheet with a chat: all 18 Scam Check screens, add device (2, "Add new device"), rating (4, "Rate our app"), feedback (2, "App feedback").
- **M, Protected**: at the top of a page, not in a sheet: onboarding's chat greeting and intro ("Hello!"), leaving a family ("Hello there"), the Standard plan's benefits ("Standard plan").
- **XL, Protected**: onboarding's Hello!, once.

The mascot does not change with the chat: a Scam Check that ends High-Risk keeps the Investigating mascot in its header; the verdict's mascot is in the ChatBubble.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The other Figma variants of `chatbot-header-mascot` (the "Horizontal" in its name implies at least one other layout). Only M Horizontal and XL were read.
- A title too long for one line. The Player never cuts or wraps it.
- Whether Figma's XL pill overlap (42) and padding (12 / 40) were read from the component's properties or measured on the frame. The Swift's comment gives them without saying.
- Dark mode. Pyffe's dark design was skipped (decided 2026-12-15). The tokens have dark values that were never compared with a design; the mascot pictures have no dark version.

## Examples

The Scam Check header. Pyffe `check/scam-check@ask`, Figma `8131:28738`:

```
PageSheet
  MascotTitle title="Scam Check" mascot=mascot/investigating
  ChatBubble role=app "What do you want to check?"
  bottom: AskBar
```

The mascot picture is `assets/mascot/investigating.png`.

Hello. Pyffe `onboarding/hello@default`, Figma `1331:28701`:

```
Rings, full screen
MascotTitle size=XL title="Hello!" mascot=mascot/protected, centred, its top at y 324
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSMascotTitle` and its comment; `KSPicture` for the picture box. How the props reach it: `KinShieldNode`, case `"MascotTitle"`.
- **Manifest:** `design-system/products/kinshield/components/MascotTitle.json`.
- **Screens:** 31 MascotTitles on 31 Pyffe screens: 30 size M (26 in a PageSheet, 4 in a plain column), 1 XL. Mascots: Investigating 26, Protected 5.
- **Notes:** `docs/notes/kinshield-screens.md` (Scam Check, "Header and bubbles"); `docs/kinshield-plan.md` ("Open").

Where these disagree with this spec:
- Figma's auto-layout gap says the pill overlaps the mascot by 24; the frames measure 19. The Player and this spec use 19 (`docs/kinshield-plan.md`).
- The manifest's Figma name gives only "(M, Horizontal)", but the component also draws XL.
- headless-design-system's old Py* JSX was not used.
