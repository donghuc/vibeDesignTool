# ChatColumn

Figma: `onboarding chat content` in file "Pyffe" `PBk4F1PFus8LNKwIQgOMdf`. No component key in the manifest.
Status: draft
Measured on: Pyffe only, onboarding, 2026-12-15: the demo scanning (`1331:69120`) and result (`1836:117521`), the demo done (`7582:44101`), signed in (`1189:24833`), family ready (`1202:30335`), device added (`2294:330002`), protected (`1673:137050`), and the Create family sheet over the chat (`7006:118442`, `7006:120293`, `7006:121133`). The sides and gaps are read from these frames; the frame name is the content layer's, not a component. iOS only.

## What it is

The column of chat bubbles on an onboarding screen whose conversation is longer than the room it has. It shows the newest messages, at the bottom, as a chat scrolled to its end does; when the messages fit, they start at the top. (vibeDesignTool calls the product KinShield.)

When the chat sits in a sheet (Scam Check, rating, feedback), use [PageSheet](PageSheet.md), which also shows the end of a chat that does not fit. When the chat is short and never runs past the screen, a plain column 24 apart, 20 from the sides, is enough.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| height | length | points | 628 | |
| children | slot | ChatBubble | none | |

Emits: none.

Products may change: none. The manifest has no `overridable` keys.

Placement:
- Full width, with its top edge 116 below the top of the screen: under the status bar (40) and the top bar (76).
- `height` is the room down to what sits under the chat:
  - 628 above a dock with one XL button (reaching y 744). 6 screens.
  - 560 above a dock with two XL buttons (reaching y 676). 2 screens.
  - 716 when nothing is under the chat (reaching y 832, 20 above the bottom of the screen). 2 screens.
- The dock of buttons, when there is one, is drawn over the screen separately, not inside the column.

## Anatomy and values

- **Box**: 393 wide (the screen's width) and `height` high. No fill, no edge: the screen's background shows through. Whatever runs past the box's top is cut off.
- **Column**: the children one under another, 24 apart, at the start of the row (each bubble places itself at the start or end, see ChatBubble). 20 at the top, the sides and the bottom.
- **When the column fits** in `height`: it starts at the top of the box.
- **When it does not fit**: its bottom edge, with the 20 under the last bubble, sits on the box's bottom edge, and the top is cut off by the box. Earlier messages are hidden above, partly or wholly.

## States

- **Fits**: a short conversation, starting at the top.
- **Runs past**: the newest messages show and the first ones are cut at the top. This is the usual state on onboarding's setup screens.
- **Scrolling**: not drawn. A screen shows the chat at its end; scrolling back up is not part of any frame.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Whether Figma's frames fade the cut top edge. The Player cuts it hard.
- Scrolling, and a "jump to the latest" control.
- A width other than the 393-wide screen. The Player fixes the width at 393.
- Dark mode: the column has no colours of its own.

## Examples

The demo result, nothing under the chat. Pyffe `onboarding/chat@demo-result`, Figma `1836:117521`:

```
TopBar title="Pyffe", lead: the mascot mascot/protected 40, trail: Button type=White-Secondary size=M "Skip"
ChatColumn height=716, 116 from the top
  ChatBubble role=app textColor=primary "Hi, I'm here to help **keep your family safe from scams**."
  ChatBubble role=app textColor=primary full
    a column 16 apart: QuoteBox title="Bank name" text="Your account is locked due to unusual activity. Verify within 24h to avoid suspension: bank-secure-verify.co/login", text body-m regular sem.text.primary "A message just arrived. Take a look."
  ChatBubble role=app textColor=primary "Do you think this is a scam?"
  ChatBubble role=user "It's a scam"
  ChatBubble role=app textColor=primary "Done!\nThis is what I found:" mascot=mascot/high-risk
    ScanResult state=risk title="High-Risk" score="Risk score 90/100" listTitle="What KinShield found" ...
  ChatBubble role=typing
```

The column is taller than 716, so the first bubbles are cut at the top.

Protection on, over a one-button dock. Pyffe `onboarding/setup@protected`, Figma `1673:137050`:

```
ChatColumn height=628, 116 from the top
  ChatBubble role=user "I added a device"
    QuoteBox text="Device name: Mom's phone\nProtection:\n**Call Protection**\n**Web Protection**"
  ChatBubble role=app textColor=primary "You need to **enable protection** so KinShield can protect this device"
  ChatBubble role=user "I have enabled protection"
    QuoteBox text="**Web Protection**"
  ChatBubble role=app textColor=primary "Good job! You can **start using KinShield**"
  ChatBubble role=app textColor=primary "KinShield is ready to protect you:"
    BulletList marker=check items="Checks suspicious links\nHelps block scam calls\nAlerts you when a family device may be at risk"
dock, over the screen: Button type=Primary size=XL "Get started" fullWidth, 12 above, 20 at the sides, 40 below
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSChatColumn` and its comment. How the props reach it: `KinShieldNode`, case `"ChatColumn"`.
- **Manifest:** `design-system/products/kinshield/components/ChatColumn.json`.
- **Screens:** 10 ChatColumns on 10 Pyffe onboarding screens, each in a free-placed layer at x 0, y 116, holding 4 to 8 ChatBubbles. Heights: 628 (6), 560 (2), 716 (2).

Where these disagree with this spec:
- The manifest's description says "Place it in a Free node at x 0, y 116". That is how the Player places it; this spec says it in Placement as 116 from the top, under the top bar.
- The manifest says nothing of the 20 at the top, sides and bottom; the code has them.
- headless-design-system's old Py* JSX was not used.
