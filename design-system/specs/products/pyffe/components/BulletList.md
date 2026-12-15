# BulletList

Figma: `bullets in bubble_chat` in file "Pyffe" `PBk4F1PFus8LNKwIQgOMdf`: the bullets inside a `bubble_chat`, not a component of its own. No component key in the manifest.
Status: draft
Measured on: Pyffe only, 2026-12-15. Bullets: onboarding's intro (`1187:90611`) and Scam Check's language not supported (`8131:28110`). Checks: protection on, "KinShield is ready to protect you" (`1673:137050`). iOS only.

## What it is

A short list inside a chat bubble, one item per line, with a bullet or a blue check before each item. Text between `**` and `**` is semibold. (vibeDesignTool calls the product KinShield.)

For the findings of a check, ScanResult has its own bulleted list. For a list of rows on a screen, use [ListItem](../../../specs/components/ListItem.md).

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| items | text | one item per line | empty | |
| marker | enum | bullet, check | bullet | |

Empty lines in `items` are skipped, and the spaces around each item are trimmed.

Emits: none.

Products may change: none. The manifest has no `overridable` keys.

Placement: inside an app ChatBubble, 8 under the bubble's text. It is as wide as the bubble less its sides.

## Anatomy and values

### Bullet

- **Items**: one under another, with no space between them beyond the lines' own height.
- **Each item**: a 16-wide column with "•" in `body-m` regular `sem.text.primary`, then the item in `body-m` regular, `sem.text.primary`, wrapping under itself (not under the bullet). Semibold parts in the same colour. Bullet and item are aligned at the top.

### Check

- **Items**: 8 apart.
- **Each item**: `ic-solid-check-circle` 24 in `sem.icon.info`, then, 8 after it, the item in `body-m` regular, `sem.text.primary`, wrapping. Icon and item aligned at the top; the icon is as tall as one line (24).

## States

- **Bullet**: what Pyffe can do (each item starts with a semibold verb, "**Check** messages, links and phone numbers before you trust them"), or the languages Scam Check reads.
- **Check**: what the protection now does, at the end of setup.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Numbered lists, or a list nested in a list.
- The check marker's colour as a library value: `sem.icon.info` is Pyffe's blue (as the checked SelectCard is, decided 2026-12-15). It is Pyffe's choice.
- Whether Figma puts space between bulleted items. The Player puts none; the frames were compared by eye only.
- Dark mode. Pyffe's dark design was skipped (decided 2026-12-15). The tokens have dark values that were never compared with a design; the app bubble around the list stays white (see ChatBubble).

## Examples

What Pyffe can do. Pyffe `onboarding/chat@intro`, Figma `1187:90611`:

```
ChatBubble role=app textColor=primary "I can help you:"
  BulletList items="**Check** messages, links and phone numbers before you trust them\n**Know what to do** when something looks risky\n**Get help** from your family when something feels wrong"
```

Ready to protect. Pyffe `onboarding/setup@protected`, Figma `1673:137050`:

```
ChatBubble role=app textColor=primary "KinShield is ready to protect you:"
  BulletList marker=check items="Checks suspicious links\nHelps block scam calls\nAlerts you when a family device may be at risk"
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSBulletList` and its comment. How the props reach it: `KinShieldNode`, case `"BulletList"`, which splits `items` with `lines`. The `**…**` parts: `richText` in `ScreenRenderer.swift`.
- **Manifest:** `design-system/products/kinshield/components/BulletList.json`.
- **Screens:** 3 BulletLists on 3 Pyffe screens, all in app ChatBubbles: 2 bullet, 1 check.

Where these disagree with this spec:
- The manifest's description says "**…** is bold". The Player draws it semibold (600), as in the rest of the chat.
- The manifest's description says nothing of the check marker; the `marker` prop and the Swift's comment do.
- headless-design-system's old Py* JSX was not used.
