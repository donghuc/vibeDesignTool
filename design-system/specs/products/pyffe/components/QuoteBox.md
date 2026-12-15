# QuoteBox

Figma: `content_inside_bubble` in file "Pyffe" `PBk4F1PFus8LNKwIQgOMdf`. No component key in the manifest.
Status: draft
Measured on: Pyffe only, onboarding, 2026-12-15: the demo's sample message with a sender (demo question `1187:90899`), the email signed up with (signed in `1189:24833`), the family's country and name (family ready `1202:30335`), the device and its protections (device added `2294:330002`, protected `1673:137050`). iOS only.

## What it is

A white box inside a chat bubble that quotes something: a message the person received (with its sender), or what they entered during setup (their email, the family's name, a device and its protections). Text between `**` and `**` is semibold. (vibeDesignTool calls the product KinShield.)

For a card that stands on the screen by itself, use SingleCard or [Card](../../../specs/components/Card.md). For a list inside a bubble, use BulletList.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| title | text | | none | |
| text | text | | empty | |

Emits: none.

Products may change: none. The manifest has no `overridable` keys.

Placement:
- Inside a ChatBubble, 8 under the bubble's text: in a user bubble (what the person entered, 11 uses), or in an app bubble with no text, above a line of text, 16 apart (the demo's sample message, 4 uses).
- It fills the bubble's width less the bubble's sides. A user bubble with a QuoteBox therefore fills the row.

## Anatomy and values

- **Box**
  - Fill `sem.surface.primary`.
  - Edge: 0.5 `sem.border.base`, inside.
  - Corners `radius.8`.
  - 20 inside on every side.
- **Title** (when set): `caption-l` bold, `sem.text.primary`, one line, cut with "…".
- **Text**: 8 under the title. `body-s` regular, `sem.text.primary`, wrapping; semibold parts in the same colour. A line break in `text` starts a new line.

## States

- **With a title**: a quoted message and its sender ("Bank name").
- **Text only, one line**: the email signed up with.
- **Text only, several lines**: "Country: Vietnam" / "Name: Tran family"; "Device name: Mom's phone" / "Protection:" / "**Call Protection**" / "**Web Protection**".

## Not measured yet

Do not draw these from a guess. Say they are missing.

- A link, an image or a time stamp in the quote.
- A title on two lines (the Player cuts it to one).
- Whether the box keeps its 20 sides when the quote is very short (the Player always fills the bubble).
- Dark mode. Pyffe's dark design was skipped (decided 2026-12-15). `sem.surface.primary` turns dark in Pyffe's dark tokens while the app bubble around it stays white (see ChatBubble); this was never compared with a design.

## Examples

The demo's sample message. Pyffe `onboarding/chat@demo-question`, Figma `1187:90899`:

```
ChatBubble role=app textColor=primary full
  column 16 apart, full width
    QuoteBox title="Bank name" text="Your account is locked due to unusual activity. Verify within 24h to avoid suspension: bank-secure-verify.co/login"
    text body-m regular sem.text.primary "A message just arrived. Take a look."
```

The family and the device, as the person entered them. Pyffe `onboarding/setup@device-added`, Figma `2294:330002`:

```
ChatBubble role=user "..."
  QuoteBox text="Country: Vietnam\nName: Tran family"
ChatBubble role=user "..."
  QuoteBox text="Device name: Mom's phone\nProtection:\n**Call Protection**\n**Web Protection**"
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSQuoteBox` and its comment. How the props reach it: `KinShieldNode`, case `"QuoteBox"`. The `**…**` parts: `richText` in `ScreenRenderer.swift`.
- **Manifest:** `design-system/products/kinshield/components/QuoteBox.json`.
- **Screens:** 15 QuoteBoxes on 12 Pyffe screens: 11 in user bubbles, 4 in an app bubble's column (the demo's sample message, with the title "Bank name").

Where these disagree with this spec:
- The manifest calls the title "the sender, in bold", and the Swift draws it bold (700). Every other emphasis in Pyffe's chat is semibold (600); bold here was not checked against Figma.
- The email in the screens' data is "abc***@email.com". The `**` markup reads the first two of its three asterisks as the start of a semibold part, so the Player draws "abc*@email.com" with "*@email.com" in semibold. The email should be drawn as written, in regular. The markup has no way to write a literal `**`.
- headless-design-system's old Py* JSX was not used.
