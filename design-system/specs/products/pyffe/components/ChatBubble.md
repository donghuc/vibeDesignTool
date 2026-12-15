# ChatBubble

Figma: `bubble_chat` in file "Pyffe" `PBk4F1PFus8LNKwIQgOMdf`. No component key in the manifest.
Status: draft
Measured on: Pyffe only. Scam Check, the `KS-sheet` Fill frames, 2026-12-14: sent and typing (`1989:237344`), scanning (`1989:240498`), high risk (`1989:239741`). Onboarding chat, 2026-12-15: intro (`1187:90611`), demo question (`1187:90899`), demo result (`1836:117521`), signed in (`1189:24833`). The failed user message, 2026-12-15: no connection (`8131:29565`), language not supported (`8131:28110`). iOS only: none of Pyffe's 14 Android screens has a chat.

## What it is

One message in Pyffe's chat: the assistant's (app), the person's (user), or three dots while the assistant answers (typing). An app bubble can also hold a part under its text: a quote of a message, a list, a button, or, with a mascot picture beside the text, the result card of a check. Text between `**` and `**` is semibold. (vibeDesignTool calls the product KinShield.)

For the mascot speaking on home, beside a big mascot, use MascotBubble. For a short notice that is not part of a conversation, use Toast or [Callout](../../../specs/components/Callout.md).

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| role | enum | app, user, typing | app | the variants App, User and typing (property name not read) |
| text | text | | empty | |
| mascot | image | a mascot pose, `mascot/<pose>` | none | |
| textColor | enum | secondary, primary | secondary | |
| full | boolean | | false | Full size (ON) |
| failed | text | | none | |
| failIcon | icon | an icon name | `ic-solid-alert-circle` | |
| retry | text | | none | |
| children | slot | QuoteBox, ScanResult, BulletList, Button, Stars, or a Stack of them | none | |

Which role reads which prop:
- `text`: app and user. Typing has no text.
- `mascot`, `textColor`, `full`: app only.
- `failed`, `failIcon`, `retry`: user only.
- `children`: app and user.

Emits: none. A Button inside it emits its own tap.

Products may change: none. The manifest has no `overridable` keys, and Pyffe's `overrides/components.json` sets none.

Placement:
- Bubbles sit in a column 24 apart: the content of a [PageSheet](PageSheet.md) (Scam Check, rating, feedback, add device), a [ChatColumn](ChatColumn.md) (onboarding chats that run past the screen), or a plain column 20 from the screen's sides (onboarding intro).
- App and typing bubbles sit at the start of the row, user bubbles at the end. On a 393-wide screen with 20 at the sides, a bubble is at most 353 wide.

## Anatomy and values

### App

- **Bubble**
  - Fill `color.white.a90` (white at 90%).
  - Edge: 1.5 inside, white, with black at 10% drawn over it, so it reads as a pale grey edge. Both are literals in the Swift, with no token, so the edge has no dark value.
  - Corners `radius.24`, except the bottom-start corner, `radius.2` (the tail, pointing at the start).
  - Shadow `effect.shadow.center.400`.
  - 16 above and below, 24 at the sides.
- **Width**: as wide as its text, up to the row. It fills the row when `full` is on, when it has children, or when it has a mascot.
- **Text only**: the text in `body-m` regular, wrapping, `sem.text.secondary` by default, `sem.text.primary` with `textColor` primary. Semibold parts keep the text colour. A line break in `text` starts a new line.
- **Text and children, no mascot**: the text as above, then the children 8 under it, each as wide as the bubble less its sides. With empty `text`, the children alone.
- **With a mascot** (the result of a check):
  - A row: the text in `body-m` regular `sem.text.primary` (whatever `textColor` says), 4 above it and 20 below it, filling the row; then, 8 after it, the mascot picture in a 72 × 72 box, the picture 66 × 66 with 3 around it, at the top of the row.
  - The children (a ScanResult) follow the row, 8 up into it: they start 12 under the text's last line.

### User

- **Bubble**
  - Fill `sem.surface.info`.
  - Corners `radius.24`, except the bottom-end corner, `radius.4` (the tail, pointing at the end).
  - Shadow `effect.shadow.center.300`.
  - 16 above and below, 24 at the sides.
- **Width**: as wide as its content, up to the row, at the end of the row.
- **Text**: `body-m` regular, `sem.text.primary`, wrapping. Semibold parts keep the colour.
- **Children** (a QuoteBox, or Stars): 8 under the text.
- **Failed** (`failed` is set):
  - The bubble's fill turns `sem.surface.critical`, with a 1 `sem.border.critical` edge inside.
  - Under the bubble, at the end of the row, 8 below it (the note is the column's next item, pulled 16 up into the 24 gap): a 12 icon (`failIcon`) in `sem.icon.critical`, 4 apart from the note in `caption-s` regular `sem.text.tertiary`, then, 8 after the note, `retry` in `caption-s` semibold `sem.text.primary`. One line, not cut.

### Typing

- **Bubble**: fill `color.black.a5`, the app bubble's corners (`radius.24`, bottom-start `radius.2`), no edge, no shadow. 20 above and below, 24 at the sides. At the start of the row, 99 × 49.
- **Dots**: three circles 9 across, 12 apart. The first `sem.surface.brand`, the other two `sem.surface.alpha-bold`.

## States

- **App, text only**: a question or a reply ("What do you want to check?"). Secondary text in Scam Check only; primary text everywhere else (onboarding, add device, rating, feedback).
- **App, full**: the same, filling the row (a long welcome line in onboarding).
- **App with children**: a reply with a list of languages, an Upgrade button (Button type=Primary size=XS with `ic-line-chevron-right` after the label), or a quoted sample message.
- **App with a mascot and a ScanResult**: the verdict of a check, or the check under way (ScanResult state=loading, the text "Give me a minute, I'm **scanning...**").
- **User**: the person's message, or their choice in onboarding ("I want to **protect my family**").
- **User with a QuoteBox**: what they entered (the email signed up with, a device's name and protections).
- **User, failed**: "Can not check" (the language is not supported, the limit is reached), or "No connection." with `ic-line-wifi-slash` and "Try again".
- **Typing**: the assistant is answering.
- **Appearing**: not drawn. The screens show the chat at rest.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- How bubbles appear or animate, and how typing's dots move.
- A user bubble with a mascot, or a user bubble's own tap (copy, retry by tapping the bubble).
- Time stamps, read marks or avatars beside bubbles: none are on Pyffe's frames, and none is built.
- The text width beside the mascot: Figma's frame measures 218, the Player gives the text the rest of the row (225 on a 393-wide screen).
- Dark mode. Pyffe's dark design was skipped (decided 2026-12-15). The app bubble's fill (`color.white.a90`) and its edge (literals) stay light in dark mode; `sem.surface.info` and the text tokens have dark values that were never compared with a design.

## Examples

Scam Check, high risk. Pyffe `check/scam-check@high-risk`, Figma `1989:239741`:

```
PageSheet
  MascotTitle title="Scam Check" mascot=mascot/investigating
  ChatBubble role=app "What do you want to check?"
  ChatBubble role=user "Nhờ con gởi cho mẹ 50.000 để số điện thoại 0903456789. Dì ba cần gấp để đăng ký tien_tran@email.com cho con."
  ChatBubble role=app "Done!\nThis is what I found:" mascot=mascot/high-risk
    ScanResult state=risk title="High-Risk" score="Risk score 90/100" listTitle="What KinShield found"
      findings: "Domain can be a phishing attempt", "URL is no longer accessible", "Suspicious message"
      next="Don't click links, call numbers, or share information until verified"
      action: Button type=White-Secondary size=XS "Details"
  bottom: AskBar
```

The mascot picture is `assets/mascot/high-risk.png`.

Sending failed, no internet. Pyffe `check/scam-check@no-connection`, Figma `8131:29565`:

```
PageSheet
  MascotTitle title="Scam Check" mascot=mascot/investigating
  ChatBubble role=app "What do you want to check?"
  ChatBubble role=user "(tin thứ 1) Nhờ con gởi cho mẹ 50.000 ..." failed="No connection." failIcon=ic-line-wifi-slash retry="Try again"
  bottom: AskBar
```

Signed in, onboarding. Pyffe `onboarding/setup@signed-in`, Figma `1189:24833`:

```
ChatColumn height=628
  ChatBubble role=app textColor=primary "Who are you setting up KinShield for?"
  ChatBubble role=app textColor=primary full "Depending on how you use KinShield, setup is a little different."
  ChatBubble role=user "I want to **protect my family**"
  ChatBubble role=app textColor=primary "Wonderful! I'll guide you step by step. First, **log in**. ..."
  ChatBubble role=user "Sign up with **email**"
    QuoteBox text="abc***@email.com"
  ChatBubble role=app textColor=primary "**You're signed in!** We only keep your email hidden, like above, to keep your personal information safe."
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSChatBubble` and its comment; `KSShadow` ("raised") for the app bubble's shadow. How the props reach it: `KinShieldNode`, case `"ChatBubble"`. The `**…**` parts: `richText` in `ScreenRenderer.swift`.
- **Manifest:** `design-system/products/kinshield/components/ChatBubble.json`.
- **Screens:** 139 ChatBubbles on 43 Pyffe screens: 98 app (80 text only, 10 with children, 8 with a mascot and a ScanResult), 36 user (14 with children, 8 failed), 5 typing. 64 sit in a PageSheet, 58 in a ChatColumn, 17 in a plain column.
- **Notes:** `docs/notes/kinshield-screens.md` (Scam Check, "Header and bubbles" and "Result in an App bubble"); `docs/kinshield-plan.md`.

Where these disagree with this spec:
- The Swift's comment says "Bubbles are at most 353 wide". The code sets no width limit; the 353 comes from the column's sides (393 less 20 and 20).
- `full` changes the drawing only on an app bubble with text alone. 8 of its 20 uses are on bubbles with children, which fill the row anyway.
- `textColor` does nothing on an app bubble with a mascot: its text is always primary. 3 screens set it there.
- `mascot`, `textColor` and `full` do nothing on a user bubble; `failed`, `failIcon` and `retry` do nothing on an app bubble; typing draws no `text`. The manifest says so only for `mascot`.
- The manifest's description says "with a mascot or children (a ScanResult) it fills the row". Children without a mascot are a QuoteBox, a list or a button, not a ScanResult; with a mascot, the child is the ScanResult.
- The Swift draws the shadows with SwiftUI radii: the app bubble 8 and 4, the user bubble 6 and 3, all black at 5% and centred. These match `effect.shadow.center.400` (blur 8 and 16) and `effect.shadow.center.300` (blur 6 and 12), and the notes' "shadows 16 and 8" and "12 and 6".
- headless-design-system's old Py* JSX was not used.
