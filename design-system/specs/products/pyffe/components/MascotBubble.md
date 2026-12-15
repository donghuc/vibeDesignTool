# MascotBubble

Figma: `bubble_chat + Pyffe-illus (in Mascot-header-card)` in file "Pyffe" `PBk4F1PFus8LNKwIQgOMdf`: the bubble and the mascot picture in the first row of the home header. No component key in the manifest.
Status: draft
Measured on: Pyffe only. Tone glow: Home OWNER, Family tab (`8367:150866`), 2026-12-14. Tone plain with an action: Home OWNER, This device (`10519:202534`), 2026-12-14. The eyebrow and the chevron: plan ending (`7493:134928`) and expired (`7493:134373`), 2026-12-15. The icon and a two-button action: the model update on home, done (`10092:170016`) and failed (`10092:173928`), 2026-12-15. iOS only.

## What it is

Pyffe's mascot speaking at the top of home: a white speech bubble whose tail points at the mascot picture beside it, at the bubble's lower end. It greets the person ("Hi there! Everything is **running well.**") or tells them the one thing to act on, sometimes with a small button under the text. Text between `**` and `**` is semibold. (vibeDesignTool calls the product KinShield.)

For a message in a conversation, use ChatBubble. For a header with the mascot and a tool's name, use MascotTitle.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| text | text | | empty | |
| mascot | image | a mascot pose, `mascot/<pose>` | `mascot/protected` | the `Pyffe-illus` variant |
| tone | enum | glow, plain | glow | |
| eyebrow | text | | none | |
| chevron | boolean | | false | |
| icon | icon | an icon name | none | |
| iconColor | token | a colour token | `sem.icon.success` | |
| action | slot | a Button, or a row of Buttons | none | |

Emits:
- `tap`: a tap anywhere on the component, the mascot included. Used with `chevron` (plan ending: "resume"; expired: "resubscribe"). A Button in `action` emits its own tap.

Products may change: none. The manifest has no `overridable` keys.

Placement:
- The first item of home's content, under the top bar, 20 from the screen's sides.
- The big card under it (HeaderCard) overlaps the bottom of the bubble's row: the two sit in a column with a gap of −20, or −16 when the bubble has an action. The overlap falls in the 32 under the bubble and the mascot's lower part, never on the bubble. The Player draws the card over the row.

## Anatomy and values

A row, the bubble then the mascot, 8 apart, aligned at the bottom. Full width (353 on a 393-wide screen).

- **Bubble**: fills the row less the mascot and the gap (245 wide on a 393-wide screen), with 32 empty under it, so its tail sits above the mascot's lower part.
  - Fill `sem.surface.primary`.
  - Corners `radius.24`, except the bottom-end corner, `radius.4` (the tail, towards the mascot).
  - No edge.
  - Inside: 16 above and below; 20 at the sides with tone glow, 16 with tone plain.
  - Shadow:
    - Glow: a mint glow, literal `#b6f7ee` at 10% (blur 16) and at 20% (blur 8), which has no token, over `effect.shadow.down.300`.
    - Plain: `effect.shadow.center.300`, plus a third layer, black at 5%, blur 8, 6 down (the same as the lower layer of `effect.shadow.down.300`). No single token holds all three.
- **Content**, in a column, then the chevron at the end of the row:
  - **Eyebrow** (when set): `caption-s` regular, `sem.text.secondary`, one line, cut with "…". 2 above the text.
  - **Text**: `caption-l` regular, `sem.text.primary`, wrapping; semibold parts in the same colour. A line break in `text` starts a new line. With an `icon`: the 16 icon in `iconColor`, 4 before the text, centred on it.
  - **Action** (when the slot has content): 8 under the text. On the screens: Button type=Primary size=XS ("Enable now", "Update now"), or a row of Button type=Primary size=XS "Try again" and Button type=Ghost-Secondary size=XS "Later", 8 apart. See [Button](../../../specs/components/Button.md).
  - **Chevron** (when `chevron`): `ic-line-chevron-right` 16 in `sem.icon.primary`, 8 after the content, centred top to bottom.
- **Mascot**: a 100 × 100 box at the bottom of the row; the picture 90 × 90 at 5 from the start and 8 from the top of the box. The pictures are in `assets/mascot/`.
- **Height**: the bubble is as tall as its content (72 with two lines of text and nothing else, as on the Family tab's frame). The row is the bubble plus the 32 under it (104 there), and never less than the 100 mascot.

## States

- **Glow, greeting**: "Hi there!\nEverything is **running well.**", mascot Protected. The Family tab and a member's home (11 screens).
- **Glow, a problem**: mascot Not protected, "This device **needs to join a\nfamily** to be protected!", "This device is no **longer protected**".
- **Glow, eyebrow and chevron, tappable**: plan ending ("Your plan ends on 20/12/2026", "**Keep family protected**"), plan expired ("Subscription expired", "**Protect family again**", mascot Not protected).
- **Plain, with an action**: the This device tab when something needs doing: "Always-on Web Protection is off" with "Enable now", "Always-on protection is\npaused until **12:52PM**", mascot Medium risk.
- **Plain, model update**: eyebrow "New model is available" or "Updating your scam check model", and "**Update model now**" (with "Update now"), "**Downloading... 25%**", "**Verifying...**", "**Update done**" (with `ic-solid-check-circle` in `sem.icon.success`), "**Update fail**" (with `ic-solid-x-mark-circle` in `sem.icon.critical`, mascot Fail, "Try again" and "Later").
- **Pressed**: not drawn.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The bubble's corner radius was not read from Figma (`docs/notes/kinshield-screens.md` says "radius not read"). The 24 and 4 come from the Swift and were compared by eye with the frames.
- The blue edge: Figma's `bubble_chat` here has a 1 stroke in `color.blue.300`, but it is hidden in the file; the Player draws no edge. Whether Pyffe wants it is not known.
- The mascot's place in its box for every pose. Figma places Protected at 90 × 90 (5, 8) and Medium risk at 93 × 93 (4, 6); the Player uses 90 at (5, 8) for every pose.
- A pressed state, and the tap target's exact area in Figma.
- Whether Figma draws the card over the mascot's lower part or under it (the Player draws it over).
- Text that runs to three lines or more, and an action wider than the bubble.
- Dark mode. Pyffe's dark design was skipped (decided 2026-12-15). The mint glow is a literal with no dark value; the tokens' dark values were never compared with a design.

## Examples

Family tab. Pyffe `home/home@family`, Figma `8367:150866`:

```
column gap=-20
  MascotBubble tone=glow mascot=mascot/protected text="Hi there!\nEverything is **running well.**"
  HeaderCard tone=info ...
```

The mascot picture is `assets/mascot/protected.png`.

The model update failed. Pyffe `home/home@model-failed`, Figma `10092:173928`:

```
column gap=-16
  MascotBubble tone=plain mascot=mascot/fail eyebrow="Updating your scam check model" text="**Update fail**" icon=ic-solid-x-mark-circle iconColor=sem.icon.critical
    action: Button type=Primary size=XS "Try again", Button type=Ghost-Secondary size=XS "Later", side by side 8 apart
  HeaderCard tone=info ...
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSMascotBubble` and its comment, `KSBubbleShadow` for the two shadows, `KSPicture` for the mascot box. How the props reach it: `KinShieldNode`, case `"MascotBubble"`. The tap on the whole node: `TapEmit` in `ScreenRenderer.swift`.
- **Manifest:** `design-system/products/kinshield/components/MascotBubble.json`.
- **Screens:** 24 MascotBubbles on 24 Pyffe home screens: 15 glow, 9 plain; 6 with an action, 7 with an eyebrow, 2 with a chevron and a tap, 2 with an icon. Mascots: Protected 16, Medium risk 4, Not protected 3, Fail 1.
- **Notes:** `docs/notes/kinshield-screens.md` (Home OWNER, "Mascot-header-card"); `docs/kinshield-plan.md` ("Open", the mascot's picture box).

Where these disagree with this spec:
- The manifest's description of `tone` says "glow: blue edge and mint glow". The code draws no blue edge (its comment says the edge is hidden in Figma). The manifest is stale there.
- The manifest says glow is the Family tab and plain the This device tab. On the screens, glow is also a member's home and the no-family home, which have no Family tab: glow is the greeting and plan look, plain is the This device status look.
- The manifest's `action` slot accepts Button and Stack; the screens hold one Button or a horizontal Stack of two.
- The notes put the black shadows (8 at 0, 6 and 2) on Figma's bubble row; the Player draws them on the bubble. The shadows' SwiftUI radii (mint 8 and 4; black 4 at 6 down and 1; plain 6, 3, and 4 at 6 down) match the blurs above.
- The Swift's comment says "Tone glow: ... 16 / 20 inside" and "Tone plain: ... 16 inside", which agrees with the code.
- headless-design-system's old Py* JSX was not used.
