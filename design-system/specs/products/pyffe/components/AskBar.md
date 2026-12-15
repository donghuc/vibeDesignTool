# AskBar

Figma: `bottom-AI` (Property 1=Input field), with the field `Pyffe-input-inline`, in Pyffe `PBk4F1PFus8LNKwIQgOMdf`
Status: draft
Measured on: Pyffe only. Home state: the owner's home, Family tab (`8367:150866`), 2026-12-14. Idle and focus, the keyboard, the count and Upgrade: Scam Check, ask (`8131:28738`), sent (`1989:237344`) and typing (`8131:28775`), 2026-12-14. A long message, the send button on, and the error: Scam Check, typing-long (`3655:69395`), typing-standard (`3655:70033`) and too-long (`7567:27902`), 2026-12-15.

## What it is

The field for asking Pyffe's AI, docked at the bottom of the screen on a fade to white. On home it is a way in: a tap opens Scam Check. In the chat it is where the person types or pastes a message and sends it. vibeDesignTool calls this product KinShield; the pattern is the same.

For a form field, use Pyffe's TextField or the library's [InputInline](../../../specs/components/InputInline.md). For a longer free text on a page, use [InputTextarea](../../../specs/components/InputTextarea.md).

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| state | enum | home, idle, focus | home | (Pyffe-input-inline: Home, Disable, Focus) |
| placeholder | text | | "Paste a link or message to check" | |
| value | text | | none | |
| hint | text | | none | (the count, "200/200") |
| link | text | | none | ("Upgrade") |
| error | boolean | | false | |
| keyboard | boolean | | false | (the keyboard under bottom-AI) |

- `home`: a brand edge, no send button. The field is a button into the chat.
- `idle`: no edge, the send button off. The chat at rest.
- `focus`: the brand edge, the caret, the send button, and the `hint` and `link` under the text.
- `hint` and `link` show only in `focus`.
- `error`: over the character limit. It changes the edge and the count, and turns the send button off.

Emits:
- `tap`: a tap on the field (on home, "open Scam Check"; in the chat, "focus the field").
- `send`: a tap on the send button.
- `link`: a tap on the link ("Upgrade").

Products may change: None. The manifest has no `overridable` keys.

Placement:
- On home, pinned to the bottom of the screen, full width, over the content that scrolls under it.
- In a sheet, in PageSheet's `bottom` slot (see [PageSheet](PageSheet.md)).

## Anatomy and values

From back to front, then top to bottom:

- **Bar**: full width (393), as high as its parts: 108 with a one-line field and no keyboard.
  - Fill: two fades from top to bottom, one over the other: `sem.surface.brand` from 0% to 100%, then white from 0% to 100% (a literal, no token) over it. The result is clear at the top, a faint brand tint in the middle, and white at the bottom.
  - Figma also has a background blur of 20 behind the bar. The Player does not draw it.
- **Field**: 12 above, 20 at the sides, 20 below. At least 56 high.
  - Fill `sem.surface.primary`, corners `radius.16`.
  - Edge 2 inside the field: `sem.border.brand` in `home` and `focus`; none in `idle`; `sem.border.critical` with `error`, in any state.
  - Shadow `effect.shadow.center.400`.
  - Inside: 12 above and below, 16 at the start, 16 at the end (56 at the end when there is a send button).
- **Text**, at the start of the field:
  - With no `value`: the placeholder in `body-s` regular, `sem.text.tertiary`, one line.
  - In `focus` with no `value`: a caret before the placeholder, a 2 × 22 bar in `sem.border.brand`.
  - With a `value`: the text in `body-s` regular, `sem.text.primary`, wrapping. In `focus` a "|" caret in `sem.border.brand` follows the last word. The field shows at most five lines; a longer message shows its last five lines and is cut at the top, as Figma crops it.
- **Hint and link** (`focus` only), 8 under the text, 8 apart:
  - The hint in `caption-s` regular, `sem.text.tertiary` (`sem.text.critical` with `error`).
  - The link in `caption-s` semibold, `sem.text.brand`, underlined.
- **Send button** (`idle` and `focus`): a circle 40 across, 8 from the field's end and bottom edges (so it sits in a 56 box at the bottom end of the field). It is a [Button](../../../specs/components/Button.md) of type Secondary, size M, icon only, with `ic-line-arrow-up` 24.
  - Off (`idle`; `focus` with no `value`; or `error`): fill `comp.button.secondary.fill`, the arrow `sem.icon.primary` at 30%.
  - On (`focus` with a `value` and no `error`): fill `sem.surface.brand`, the arrow `sem.icon.primary-ist` (white).
- **Under the field**: 20 of home indicator space, or with `keyboard` the keyboard (336 high, the letters). The keyboard is left to each tool (plan, section 0, decision 8); it is not part of this pattern.

## States

- **Home**: brand edge, the placeholder, no send button (24 home screens).
- **Idle**: no edge, the placeholder, the send button off (the chat at rest, 16 screens).
- **Focus, empty**: brand edge, the caret before the placeholder, the send button off, "200/200" and "Upgrade" under it, the keyboard under the bar.
- **Focus, with a message**: the message wrapping up to five lines with the caret after it, the send button on, the count under it ("180/1000"), with or without "Upgrade".
- **Error**: over the limit ("2000/200"): the red edge, the count in red, the send button off.

No pressed state, no sending state and no disabled field are drawn.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The background blur of 20 behind the bar.
- Where a long message breaks lines. The Player guesses about 44 characters a line to decide how many lines to show; Figma's breaks come from the text.
- The error in `idle` or `home`. Only `focus` has been drawn with an error.
- A tap on the send button while sending (a spinner or a stop button).
- The field on Android. No Android screen uses it.
- Dark mode. The tokens above have dark values in Pyffe's dark file, but Pyffe has no dark design (decided by Hien, 2026-12-15). The white fade is a literal with no dark value.

## Examples

The owner's home. Pyffe `home/home@family`, Figma `8367:150866`:

```
AskBar placeholder="Paste a link or message to check" tap=openScamCheck
```

Pinned to the bottom of the screen, full width.

Scam Check, typing, on the Basic plan. Pyffe `check/scam-check@typing`, Figma `8131:28775`:

```
AskBar state=focus keyboard placeholder="Paste a link or message to check" hint="200/200" link="Upgrade"
```

In PageSheet's `bottom` slot. The link emits `link` (the screen names it "upgrade") and the send button emits `send`. Over the limit (`check/scam-check@too-long`, Figma `7567:27902`) the same bar has a long `value`, `hint="2000/200"` and `error`.

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `KSAskBar` (and `KSShadow` for the shadow). How the props reach it: `KinShieldNode`, case `"AskBar"`.
- **Manifest:** `design-system/products/kinshield/components/AskBar.json`.
- **Measurements:** `docs/notes/kinshield-screens.md` (Home OWNER, "bottom-AI"; Scam Check, "The field (Pyffe-input-inline)"); `docs/kinshield-plan.md` (Scam Check character limits, 2026-12-15).
- **Screens:** 45 AskBars on 45 Pyffe screens, all iOS: 24 home (state home), 18 Scam Check (14 idle, 4 focus), 3 app feedback (2 idle, 1 focus). `keyboard` on 5, `hint` on 4, `link` on 3, `error` on 1. Placeholders: "Paste a link or message to check" (42), "Share your thought" (3).

Where these disagree with this spec:
- The manifest's description of `home` and `focus` says "blue edge". The edge is `sem.border.brand`, Pyffe's cyan.
- The manifest says the field is docked "on a fade to white". The fade also has a brand tint (Figma's two gradients).
- The send button is drawn by the code as a circle of its own, not with the Button view. It matches Button Secondary M icon-only with Pyffe's `fillSecondary` override (`comp.button.secondary.fill`); the "on" fill `sem.surface.brand` is the code's own.
- In the code the 30% applies to the arrow only, not to the circle.
- The Player draws the shadow as SwiftUI radii 8 and 4, black at 5% (a literal equal to `sem.effect.shadow`). That matches `effect.shadow.center.400` (blur 16 and 8), and Figma's "shadows 16 and 8".
- The keyboard is drawn by the Player as a picture (`system/keyboard-alphabetic`, 336 high) and left out while a flow is played. Its prop is kept because it changes the bar's height.
