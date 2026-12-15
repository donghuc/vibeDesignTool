# PageSheet

Figma: `KS-sheet` (Property 1=Fill, Hug) in Pyffe `PBk4F1PFus8LNKwIQgOMdf`
Status: draft
Measured on: Pyffe only. Fill: Scam Check, sent and typing (`1989:237344`), 2026-12-14. Hug with the mascot: the general paywall (`7863:155851`, `7863:159287`), 2026-12-14. The mascot above shorter sheets, the room for a keyboard and the sheet over the screen: onboarding, verify (`7911:20860`) and family (`7006:118442`), 2026-12-15. Keeping the top in view: the permission guides (`7493:129223`), 2026-12-15. Android: the Android permission guides (`1465:102073` and others), 2026-12-15.

## What it is

A sheet that rises over the whole screen and holds a page of its own: the AI chat (Scam Check), the paywalls, the onboarding steps, the permission guides and other flows. Its content stacks from the top; when the content is taller than the sheet, one end of it stays in view, as a chat stays scrolled to its latest message. vibeDesignTool calls this product KinShield; the pattern is the same.

It is Pyffe's sheet and replaces the library's [Sheet](../../../specs/components/Sheet.md) in Pyffe. For a short decision at the bottom of the screen, use Pyffe's [Dialog](Dialog.md). For a page with a bar at the top, use a screen with [TopBar](TopBar.md).

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| top | length | points from the top of the screen | 80 | (Property 1: Fill is 80; the paywall's Hug sheet is 113) |
| mascot | image | a mascot picture | none | (Pyffe-illus "sheet" above the sheet) |
| align | enum | bottom, top | bottom | |
| backdrop | boolean | | true | |
| bottomInset | length | points | 0 | |
| children | slot | any | | Slot Content |
| bottom | slot | AskBar, or a column of Buttons (or of chips and an AskBar) | none | (bottom-AI, or the button dock) |

- `align`: which end of the content stays in view when it is taller than the sheet. `bottom` for a chat, `top` for a guide read from its start.
- `backdrop`: true hides the screen under the sheet (see Anatomy). false shows the screen under the scrim.
- `bottomInset`: empty room kept at the bottom of the sheet for a keyboard drawn over it (292 for the number pad, 336 for the letters).

Emits: nothing of its own. A tap on the scrim does nothing. The parts inside emit their own events.

Products may change: None. The manifest has no `overridable` keys.

Placement: at the top level of a screen, over everything else, covering the whole screen (393 × 852, from its top-left corner). With `backdrop` false, the screen it covers is drawn under it.

## Anatomy and values

From back to front, then top to bottom:

- **Backdrop** (`backdrop` true): the whole screen is black (a literal, no token), so nothing of the screen under it shows. This is how Figma's frames show it.
- **Scrim**: the whole screen, `sem.surface.scrim`. Over black it reads as black. With `backdrop` false it dims the screen under it.
- **Mascot** (`mascot`), behind the sheet: a 120 × 120 box, 40 from the left edge, its top 93 above the sheet's top edge, so its lower 27 is hidden behind the sheet. The picture is about 95 wide inside the box (22 from the box's top, 15 from its left, 10 from its right, 3 from its bottom). On every screen it is `assets/mascot/sheet.png`. When `top` is less than 93 the box stops at the top of the screen.
- **Sheet**: full width, from `top` down to the bottom of the screen, whatever the content's height.
  - Fill `sem.surface.base`.
  - Top corners `radius.32`, bottom corners square.
  - Shadow `effect.shadow.up.200`.
  - **Glow**, behind the content and cut to the sheet: an ellipse 509 × 367, literal `#b6f7ee` (mint) at 20%, blurred 100 (as Figma's blur). Its top-left corner is 58 left of the sheet and 234 above the sheet's top edge, so only its lower part shows, as a soft tint along the top of the sheet. The colour has no token.
- **Handle**: a 52 × 4 pill, `sem.surface.alpha-bolder`, centred, 8 above and 8 below, so the handle row is 20 high.
- **Content**: the children in a column, left-aligned, 24 apart. 20 above, 20 at the sides, 32 below.
  - When the content is taller than the room left for it, it is cut: with `align` bottom its end shows and its start is cut off at the handle row; with `align` top its start shows and its end is cut off above the bottom slot. The drawing does not scroll.
- **Bottom** (the `bottom` slot), under the content, at the bottom of the sheet. It always keeps its whole height; the content gives way.
  - The AI field, an [AskBar](AskBar.md) (the Scam Check chat and the app rating feedback). It carries its own 20 of home indicator space.
  - Or a column of [Buttons](../../../specs/components/Button.md), size XL, full width, 12 apart, `spacing.20` from the sides and `spacing.40` under the last one (38 of 40 columns; 2 have `spacing.12` under). The column sets these in each screen, not the sheet.
  - Or, on the feedback screens, a row of topic chips over an AskBar.
- **Room at the bottom** (`bottomInset`): empty space of that height under everything else, for a keyboard drawn over the sheet.

## States

- **Fill** (`top` 80): the chat, the permission guides, most sheets (78 screens).
- **Hug with the mascot** (`top` 113, `mascot`): the general paywall, restoring a plan.
- **Short, with the mascot** (`top` 262 to 470): verify, login methods, the connection code. The mascot sits on the sheet's top edge.
- **Over the screen** (`backdrop` false): the family setup over the chat, the language sheet, the family picker. The screen under it shows through the scrim.
- **With room for a keyboard** (`bottomInset` 292 or 336): typing a code, an email, a family name or a number to block.
- **Content taller than the sheet, end in view** (`align` bottom): a chat scrolled to its latest message.
- **Content taller than the sheet, start in view** (`align` top): a guide, a targeted paywall.

There is no appearing motion drawn and no dragging state.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- How the content scrolls when it is taller than the sheet. The Player only shows one end, cut.
- A header in the sheet (a title or a close button). Pyffe puts its header parts in the content (MascotTitle, a heading).
- Dismissing the sheet (by the handle, by a tap on the scrim). Nothing is drawn.
- Figma's Hug: Figma's Hug sheet is as tall as its content. The Player draws every sheet down to the bottom of the screen and gets the Hug look by its `top` (113 on the paywall).
- The glow's token. It is a literal, and it has no dark value.
- The black backdrop's meaning in the product: Figma's frames show the sheet over black; whether the app shows the screen under the scrim was not read.
- Dark mode. The tokens above have dark values in Pyffe's dark file, but Pyffe has no dark design (decided by Hien, 2026-12-15). The glow and the backdrop are literals with no dark value.

## Examples

Scam Check, the message sent and the assistant typing. Pyffe `check/scam-check@sent`, Figma `1989:237344`:

```
PageSheet
  MascotTitle title="Scam Check" mascot=mascot/investigating
  ChatBubble role=app "What do you want to check?"
  ChatBubble role=user "Nhờ con gởi cho mẹ 50.000 để số điện thoại 0903456789. Dì ba cần gấp để đăng ký tien_tran@email.com cho con."
  ChatBubble role=typing
  bottom: AskBar state=idle placeholder="Paste a link or message to check"
```

The general paywall, monthly. Pyffe `subscription/paywall@monthly`, Figma `7863:155851`:

```
PageSheet top=113 mascot=mascot/sheet
  column, 32 apart, full width
    column, centred, 4 apart, 24 at the sides
      text subheading-m semibold sem.text.primary "Protect more with\nKinShield Pro", centred
      text caption-m regular sem.text.tertiary "Protect more devices across your family with full KinShield protection.", centred
    column, centred, 24 apart
      Tabs type=Pills size=S items="Monthly, Annual" selected=1
      SingleCard
        text body-l medium "Standard plan", text caption-m sem.text.tertiary, 4 apart
        PlanPrice price="$7.99/month"
        action: Button type=Primary size=L "Get Standard" fullWidth, Button type=Secondary size=L "Compare features" fullWidth, 16 apart
      Link "Restore your plan"
      text caption-s sem.text.secondary "By continuing, you agree to our [[Terms and Conditions]] and [[Privacy Policy]]", links in sem.text.info, 226 wide, centred
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `KSPageSheet` (and `KSPicture` for the mascot). How the props reach it: `KinShieldNode`, case `"PageSheet"`.
- **Manifest:** `design-system/products/kinshield/components/PageSheet.json`.
- **Measurements:** `docs/notes/kinshield-screens.md` ("KS-sheet, Fill (1989:237344)"); `docs/kinshield-plan.md` (the rename from ChatSheet, `top`, `mascot`, `bottomInset`, `backdrop`, `align`).
- **Screens:** 107 PageSheets on 107 Pyffe screens: 93 iOS, 14 Android. `top`: 80 on 78 (18 by default), 113 on 9, 70 on 4, and 262 to 470 on 16. `mascot` on 24, `backdrop` false on 5, `bottomInset` on 13, `align` top on 27. Bottom slot: 40 button columns, 2 columns of chips over an AskBar, 19 AskBars, 3 empty.

Where these disagree with this spec:
- The manifest says the mascot sits "at (40, 20)". That is true only on the paywall (`top` 113). The code places it 93 above the sheet's top edge, whatever `top` is.
- The manifest says the `bottom` slot holds "the AI field". It holds a column of buttons on 40 screens and the AI field on 21 (19 alone, 2 under chips).
- The manifest's `bottom` slot accepts `Stack`, a Player primitive. Here it is "a column of Buttons".
- The code's comment gives the glow's position as (−58, −234) from the sheet; `kinshield-screens.md` gives (−58, −154) on the screen. They agree for a sheet at 80.
- The Player draws the glow's blur as SwiftUI radius 50 and the shadows as radii 3 (at −4) and 1. Those match Figma's blur 100 and `effect.shadow.up.200` (blur 6 at −4, and 2).
- The shadow colour is written in the code as black at 5%, a literal. It equals `sem.effect.shadow`, which the effect token uses.
- The handle here is a token (`sem.surface.alpha-bolder`, black at 10%); the library Sheet's handle is a literal of the same value.
