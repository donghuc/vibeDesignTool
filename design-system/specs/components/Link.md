# Link

Figma: `ds-link` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (no component key in the manifest)
Status: draft
Measured on: KinShield only (Figma file "Pyffe", `PBk4F1PFus8LNKwIQgOMdf`). Size XS: the paywall's "Restore your plan" (`7863:155851`), 2026-12-14. The same build is used for "See all" on the block-number screens (`7102:148378`), 2026-12-15. KinSense does not use this component.

## What it is

A short piece of tappable text on its own, such as "Restore your plan" under a price or "See all" at the end of a list. It has no container.

For a main or secondary action, use Button (Ghost types for a quiet one). For a choice, use Chip or Tabs.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| label | text | | (required) | |

Only Figma's Size=XS is built, so there is no size prop yet.

Emits:
- `tap`: a tap on the link.

Products may change: nothing. The manifest has no `overridable` keys.

Placement: nothing special. It takes the size of its label, so a parent centres or aligns it.

## Anatomy and values

Size XS.

- **Label**: `caption-l` semibold, `sem.text.secondary`, one line, as wide as the text, 20 high (the style's line height).
- **Tap area**: 4 beyond the label on every side. It takes no space in the layout.
- No underline, no icon.

## States

- **Default**: as above. It is the only state drawn.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The underline. The paywall's screen note says Figma's links are underlined and the Player does not draw it. Its thickness, offset and colour were not read.
- The colour against Figma's Type. The instance on the paywall is Figma's Type=Brand, yet the colour read there is `sem.text.secondary`. Whether Type=Brand is `sem.text.brand` in the library and the paywall overrides it, or the type is misnamed, was not checked.
- Other types (Figma's Type values other than Brand) and other sizes.
- Pressed, visited and disabled.
- A lead or trail icon.
- A link inside a sentence of body text.
- Dark mode against Figma.

## Examples

Under the paywall's plan card. KinShield `subscription/paywall@monthly`, Figma `7863:155851`:

```
Stack vertical gap=spacing.24, centred
  Tabs size=S items="Monthly, Annual" selected=1
  SingleCard … (plan, price, buttons "Get Standard" and "Compare features")
  Link "Restore your plan"
  … terms text
```

After the recent numbers. KinShield `family/block-number@recent`, Figma `7102:148378`:

```
Stack horizontal wrap gap=spacing.8, full width
  5 × (TagChip size=XS "+8412345678")
  Link "See all"
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `DSLink` (in the section "Headless components first needed by KinShield"). How the props reach it: `ScreenRenderer.swift`, case `"Link"`.
- **Manifest:** `design-system/systems/headless/components/Link.json`.
- **Screens:** 22 Links on 22 KinShield screens: 18 "Restore your plan" (paywall), 4 "See all" (block number). None on KinSense.

Where these disagree with this spec:
- Nothing in the manifest disagrees with the code. Its Figma name, "ds-link (Size=XS)", names the one size built.
- `DSLink`'s comment says the colour is `sem.text.secondary` "as measured on the paywall (Type Brand in Figma)". That pairing is listed under Not measured yet.
- The paywall screen's note says the links' underline is not drawn. The code agrees: it draws none.
