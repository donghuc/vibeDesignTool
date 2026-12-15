# Divider

Figma: `ds-divider` (Type=Line, Orientation=Horizontal) in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (the manifest has no component key)
Status: draft
Measured on: KinShield only, built 2026-12-14. The code does not name the frame it was read on; the Settings screen (`4562:123924`), built the same day, is one of the first to use it. KinSense does not use this component; its lists draw their lines with ListItem's `divider`.

## What it is

A thin horizontal line across its parent, to separate a heading from what follows or one group from the next. It takes no height of its own.

For the line under a row in a list, use ListItem's `divider` instead (see "Not measured yet" for how the two differ).

## Props

None.

Emits: none.

Products may change: none.

Placement:
- The line takes no height in the layout, as in Figma, where it is a stroke on a frame 0 high. The space above and below it is the parent's gap. In KinShield's `SingleCard` that gap is 16, so the line sits 16 under the heading and 16 above the rows.

## Anatomy and values

- **Line**: 0.5 high, `sem.border.base`, across the parent's full width. It is centred on its place in the layout, so a quarter of a point of it lies on each side.

## States

- **Default**: the one state drawn.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Orientation=Vertical.
- Any other Type of `ds-divider` than Line.
- A line inset from the sides.
- Why ListItem's line is 1 high and this one 0.5. Both use `sem.border.base`. Which width the library means for a list is not read.
- Dark mode against Figma. The token has a dark value, but no dark design was compared.

## Examples

The account card on Settings. KinShield `settings/settings@owner`, Figma `4562:123924`:

```
SingleCard paddingTop=spacing.16
  SectionTitle size=S "This account"
  Divider
  column, 24 apart
    ListItem "abc***@email.com" subtitle="Manage your login account"
      lead: Icon ic-solid-user-circle 24
      trail: Icon ic-line-chevron-right 24
    …
```

`SingleCard` is a KinShield pattern. Its gap of 16 is the space on each side of the line.

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `DSDivider`. It is a Headless component, but its view lives in the KinShield file because it was built for KinShield. How it is drawn: `ScreenRenderer.swift`, case `"Divider"`.
- **Manifest:** `design-system/systems/headless/components/Divider.json`.
- **Screens:** 104 Dividers on 47 KinShield screens. None on KinSense.

Where these disagree with this spec:
- Nothing in the manifest disagrees with the code.
- headless-design-system's old Divider is 1 px in `black-a8` (plan, section 4, C7). This spec follows this repo.
