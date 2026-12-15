# PermissionRow

Figma: `permissin_list` (Figma's spelling) in file "Pyffe" `PBk4F1PFus8LNKwIQgOMdf`. No component key in the manifest.
Status: draft
Measured on: Pyffe only, 2026-12-15. Enable Call Protection (`onboarding/protection@call`, `7908:233696`) and its enabled state (`onboarding/protection@call-enabled`, `7908:233561`); Enable Web Protection (`web/protection@enable`, `10334:181207`); the Android enable sheet (`onboarding/protection@call-android`, `1465:101462`). The Swift view was drawn from these frames; its parts were not compared one by one against the `permissin_list` component.

## What it is

One permission that a protection needs: a title, at its end either "Enabled" or an Enable button, and under it a line saying which system permission Pyffe will ask for. It sits in a SingleCard on the sheets that turn on Call Protection and Web Protection, one card per permission. (vibeDesignTool calls the product KinShield.)

For a setting the person turns on and off in place, use a [ListItem](../../../specs/components/ListItem.md) with a [Switch](../../../specs/components/Switch.md). For a protection to choose before setup, use SelectCard.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| title | text | | (required) | |
| subtitle | text | | (required) | |
| enabled | boolean | | false | |

The words "Enabled" and "Enable" are fixed in the component, not props.

Emits:
- `enable`: a tap on the Enable button. There is no event when `enabled` is true, and the rest of the row does not respond to taps.

Products may change: none. This is a Pyffe pattern; nothing in `overrides/components.json` touches it.

Placement:
- Always the first child of a SingleCard (24 inside, children 16 apart). The cards sit 12 apart in a column under the sheet's illustration and heading.
- On Web Protection a card also holds a [Divider](../../../specs/components/Divider.md) and a line of small print with a link under the row ("By enabling this protection, you agree to our Terms and Conditions"). Those belong to the card, not to the row.

## Anatomy and values

Top to bottom, as wide as its container:

- **First line**: the title and the end item, top-aligned, at least 8 apart (the Swift puts 4 on each side of a flexible space).
  - Title: `body-m` regular, `sem.text.primary`, wrapping onto more lines when it must. It takes the width left over.
  - End item, one of:
    - *Not enabled*: an Enable button, drawn as a [Button](../../../specs/components/Button.md) type=Primary size=XS with Pyffe's overrides: 24 high, a full pill, fill `comp.button.primary.fill`, the label "Enable" in `action.xs` semibold `comp.button.content`, 12 at each side of the label. It sits at the top of the row, level with the title's first 24-high line.
    - *Enabled*: the word "Enabled" in `caption-s` regular, `sem.text.info`, 4 below the top, so it is centred on the title's first line.
  - The end item never shrinks or wraps.
- **Subtitle**: 2 under the title. `caption-m` regular, `sem.text.tertiary`, wrapping. In every screen it reads "KinShield will ask for <permission name> permission".
- **Padding**: none of its own. The SingleCard gives 24 on every side.

## States

- **Not enabled**: the Enable button at the end. The usual state when the sheet opens.
- **Enabled**: "Enabled" in `sem.text.info` at the end, no button. On the enabled sheets every row of the sheet is in this state.
- **Android**: the same row. Only the permission names in the subtitle differ ("Manage Calls", "Default Caller ID", "Default browser").

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The `permissin_list` component's own properties and variants in Figma. The row was drawn from whole frames.
- A pressed Enable button, and a loading or failed state between "Enable" and "Enabled".
- A row with no subtitle.
- A title so long that it pushes the end item: the Player keeps the end item whole and wraps the title.
- Dark mode. Pyffe has no dark design (Hien, 2026-12-15: skip). The tokens above have dark values that nobody has compared.

## Examples

Enable Call Protection. Pyffe `onboarding/protection@call`, Figma `7908:233696`:

```
2 × SingleCard, 12 apart
  PermissionRow title="Block unwanted calls" subtitle="KinShield will ask for Manage Calls permission"
  PermissionRow title="Identify incoming calls" subtitle="KinShield will ask for Default Caller ID permission"
```

Both rows emit `enable` (the screen names them `enable1` and `enable2`). The same two cards with `enabled` true are `onboarding/protection@call-enabled`, Figma `7908:233561`.

Enable Web Protection. Pyffe `web/protection@enable`, Figma `10334:181207`:

```
SingleCard
  PermissionRow title="Block scam sites in every app, all the time" subtitle="KinShield will ask for Always-on Web Protection permission"
  Divider
  text caption-s regular sem.text.secondary "Before your turn this on, read our Document", "Document" a link in sem.text.info
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSPermissionRow`. How the props reach it: `KinShieldNode`, case `"PermissionRow"`.
- **Manifest:** `design-system/products/kinshield/components/PermissionRow.json` (platforms iOS and Android).
- **Screens:** 15 PermissionRows on 8 screens, every one inside a SingleCard: 9 on 5 onboarding protection screens, 6 on 3 Web Protection screens. 2 of the 8 screens are Android. 10 not enabled, 5 enabled.

Where these disagree with this spec, or something looks off:
- The Enable button is not a Button instance: the Swift draws its own pill with Pyffe's Button override tokens (`comp.button.primary.fill`, `comp.button.content`) and the library XS sides (12 at each side of the label). It matches what a Button type=Primary size=XS draws under Pyffe's overrides, so a tool can use a Button. If Pyffe's Button overrides change, this pill does not follow.
- The manifest gives no default for `subtitle`; every screen sets one.
- "Enabled" and "Enable" are fixed English in the Swift. A localised screen cannot change them.
- The Web Protection small print reads "Before your turn this on" in the screen file, a slip in the copy (Figma's or the build's; not checked).
- headless-design-system's old Py* JSX was not used.
