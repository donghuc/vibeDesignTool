# Avatar

Figma: `ds-avatar` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `5994846fa9781774de5c56ab5b4c612587e0cad9`)
Status: draft
Measured on: KinSense only. Sizes 48 and 56, with a picture and with initials, on the home map screen (`home/map-view`), 2026-12-02 to 2026-12-03. Sizes 40 (Family details, `25938:134850`) and 64 (member location) are drawn on KinSense screens with the same rules but were not measured on their own. KinShield does not use this component; its device avatars are its own `DeviceAvatar`.

## What it is

A person shown as a round picture, or as their initials when there is no picture. Use it in list rows, family rows and map pins. For a large picture with text over it, use AvatarImage. For a person's place on a map, use AvatarLocation, which holds an Avatar.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| size | enum | 16, 20, 24, 32, 40, 48, 56, 64, 72, 80, 96 | 48 | Size |
| initials | text | one or two letters | none | Text Name |
| image | image | a picture name | none | Image, Swap Image |

Emits:
- `tap`: a tap anywhere on the avatar. No KinSense screen uses it on the avatar itself; the row around it takes the tap.

Products may change:
- `fill`: the circle's colour behind the initials. KinSense sets literal `#c7dcfd` for the whole product. That value equals `comp.avatar.blue`, but the override is written as a literal.
- `text`: the initials' colour. KinSense sets literal `#3b82f6` for the whole product, which equals `comp.avatar.blue-alt`.
- KinSense's family switcher screens set both again per avatar: fill `#f3f5f0` and text `#40423c`, literals equal to KinSense's `sem.surface.tertiary` and `sem.text.secondary`.

Placement: nothing special. Avatars in a row may overlap: the family switcher sets them 8 into each other (a gap of −8).

## Anatomy and values

From back to front:

- **Circle**: `size` × `size`, round.
  - Fill `sem.surface.tertiary` (products may change it with `fill`; see Source on which colour is the library's).
- **Initials**: centred in the circle.
  - Text style `avatar.size-<size>` bold: the type size is half the avatar's (20 for a 40 avatar, 28 for a 56). Colour `sem.text.primary` (products may change it with `text`).
  - The Player hard-codes the family Brygada 1918 (KinSense's). The `avatar.size-*` tokens give Brygada 1918 in KinSense and Zalando Sans in Pyffe.
- **Picture**: when there is one, it covers the whole circle and the initials. It is scaled to fill the circle and cut to it.
- **Edge**: a 0.5 line `sem.border.subtle` round the circle, on its edge, drawn over the picture too.

## States

- **Initials**: no picture, or the picture is missing. The circle in its fill with the initials.
- **Picture**: the picture covers the initials.
- **KinSense product colours**: with no picture, the circle is blue (`#c7dcfd`) with blue initials (`#3b82f6`), from KinSense's product override.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Square (Figma `Square`): a square avatar, its corner radius.
- Strong (Figma `Strong`).
- An icon in place of initials (Figma `Icon`, `Swap Icon`).
- The badges: Badge Corner and Badge Center.
- A colour prop. The `comp.avatar.*` tokens hold 15 colour pairs (amber, blue, brand, deep, emerald, gray, green, indigo, orange, pink, red, sky, teal, violet, yellow; each with an `-alt` for the text). No code uses them, and which Figma property picks them was not read.
- Which fill and initials colour are the library's default. See Source.
- The initials' weight in Figma. The `avatar.size-*` tokens carry no weight; the Player draws bold.
- Sizes 16, 20, 24, 32, 72, 80 and 96. They follow the half-size rule in the Player, but none was compared with Figma.
- Pressed and selected states.
- Dark mode against Figma.

## Examples

A member row. KinSense `family/family-details@6-members`, Figma `25938:134850`:

```
ListItem title="Leisure hen" divider
  lead: Avatar size=40 initials="N" image=sample/animal-1
  trail: Icon ic-line-edit-alt 16, Icon ic-solid-dots-vertical 16
```

The family's members on a family card, overlapping. KinSense `family/family-switcher@many-families`, Figma `26270:242711`:

```
Stack horizontal gap=-8
  3 × (Avatar size=56, a family member's initials and picture, fill #f3f5f0 and text #40423c set on the screen)
```

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSAvatar`. It has no comment saying where its values were measured. How the props reach it: `ScreenRenderer.swift`, case `"Avatar"`. AvatarLocation and KinSense's MapPin both draw a `DSAvatar` of 48 inside them.
- **Manifest:** `design-system/systems/headless/components/Avatar.json`.
- **Product override:** `design-system/products/kinsense/overrides/components.json` (`Avatar.fill`, `Avatar.text`).
- **Screens:** 207 Avatars on 88 KinSense screens: size 40 on Family details (105), 56 on the family switcher and the home map (93), 64 on member location (9). None on KinShield. Not counted: the avatars inside AvatarLocation and MapPin.
- **Earlier notes:** `docs/tasks.md`, C-3: `ds-avatar` measured at 48 and 56, picture and initials.

Where these disagree with this spec:
- The manifest's `square`, `strong`, `icon`, `badgeCorner` and `badgeCenter` change nothing in the drawing. They are left out of Props and listed under Not measured yet.
- The manifest has no default size. The Player draws 48 when none is given, and accepts any number, not only the listed sizes.
- The manifest names `component.avatar` as its tokens. The code uses none of the `comp.avatar.*` tokens.
- Which colour is the library's is unclear. The Player's default is `sem.surface.tertiary` with `sem.text.primary`, with no note of where that was read. KinSense's override note calls the blue (`#c7dcfd`, `#3b82f6`) "the library's blue avatar colour", to become an Avatar colour prop once component tokens are generated. The family switcher screens then set a grey fill again. Until `ds-avatar` is read in Headless Figma, the spec gives the Player's default and lists the colour prop as not measured.
- The Player hard-codes the font family Brygada 1918 instead of reading the text style, so Pyffe's font would not be drawn. The spec gives the text style.
