# Sheet

Figma: `ds-sheet` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `18cf455ea47696e4469c2c3ce12b4f35f5c4d2e6`)
Status: draft
Measured on: KinSense only, 2026-12-04 to 2026-12-07. Inline: the home map (Places / Three places). Modal: the Family details sheets (actions menu `25935:128486`, plan details `27599:155323`), the add-place form (`26296:271542`), the leave-family sheet. KinShield does not use this component; its sheets are its own `PageSheet`.

## What it is

A panel that rises from the bottom edge of the screen, with a handle at the top. It comes in two builds:
- **Modal**: over a dimmed screen, for a menu, a picker, plan details or a short form. Tapping outside closes it.
- **Inline** (Figma calls it Suplementary): part of the screen, with no dimming. An example is the panel over the map on KinSense's home.

For a short centred decision, use Modal (the component) instead. For a whole new page, use a screen with NavTop.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| type | enum | modal, inline | (required) | Type (Modal, Suplementary) |
| height | enum | hug, full | hug | Height (Hug Content, Full Screen) |
| title | text | | none | Header |
| subtitle | text | | none | |
| titleSize | enum | S, M | S | |
| headerLead | icon | an icon name | none | |
| gap | length | a spacing token | spacing.12 | |
| children | slot | any | | Slot Content |
| buttons | slot | Button | none | Button Dock |
| header | slot | a row of Buttons, or a Stack | none | |

`height`, `title`, `subtitle`, `titleSize`, `headerLead`, `gap` and `buttons` apply to modal only. `header` applies to inline only.

Emits:
- `tapScrim`: a tap outside a modal sheet. A screen that names nothing closes the sheet ("dismiss").
- `tapLead`: a tap on the header's lead button. A screen that names nothing goes back ("back").

Products may change (inline only):
- `radius`: the top corners. KinSense's home sheet uses 32.
- `gradientTop`: a colour at the top of the sheet that fades to nothing towards the bottom. KinSense's home sheet uses literal `#f7fee7`, which has no token.
- `headerFill`: the fill behind a pulled-up sheet's header.

All three are set per screen on KinSense's map screens. None is set as a product-wide override.

Placement:
- A modal sheet sits over everything else on the screen, its scrim included.
- An inline sheet sits at the bottom at its own height. Or it is placed with its top edge at a given distance from the top of the screen, and then it reaches the bottom of the screen however short its content is.

## Anatomy and values

### Modal

From back to front, then top to bottom:

- **Scrim**: fills the whole screen, `sem.surface.scrim`.
- **Sheet**: full width, at the bottom.
  - Fill `sem.surface.cont`.
  - Top corners `radius.24`, bottom corners square.
  - Shadow `effect.shadow.up.200`.
- **Handle**: a 52 × 4 pill, black at 10% (a literal, no token), centred. 8 above and 8 below, so the handle row is 20 high.
- **Header**: one of the forms below. With no `title` and no `headerLead`, there is no header (menus).
  - *Title*: 56 high. The title is `heading-s` semibold, `sem.text.primary`, on one line, cut with "…" when too long. It sits 20 from the sides.
  - *Title and subtitle*: 70 high. Under the title, 2 apart, the subtitle is `caption-l` regular, `sem.text.tertiary`, on one line, cut with "…".
  - *titleSize M*: the title is `heading-m` semibold. Everything else is as above.
  - *headerLead*: 56 high, 12 from the sides. A Button (Ghost-Secondary, size M, icon only) with the lead icon, then the title in `body-l` semibold, `sem.text.primary`, 4 after the button.
- **Content**: the children in a column, `gap` apart (default `spacing.12`), 20 from the sides.
  - Space above the content:
    - 0 when `titleSize` is M
    - 8 under a title header
    - 20 under a header with `headerLead`, or when there is no header
  - Space below the content: 20 when there are buttons, 32 without.
- **Buttons**: a ButtonDock (see its spec): side by side, 12 apart, 12 above, 20 at the sides and below. There is no dock when the `buttons` slot is empty.
- **Home indicator space**: 20 at the very bottom.
- **Height**
  - `hug`: the sheet is as tall as its parts.
  - `full`: the sheet's top edge is 40 below the top of the screen, and the sheet reaches the bottom. The parts keep their order from the top. The extra room is left empty at the bottom: the button dock follows the content and is not pinned to the bottom edge.

### Inline

- **No scrim.**
- **Sheet**: full width.
  - Fill `sem.surface.base-alt`.
  - Top corners `radius.24` (products may change it).
  - Shadow `effect.shadow.up.400`.
- **Handle**: as in modal (52 × 4, black at 10%, a 20-high row).
- **Content**: the children in a column, 12 apart, 16 from the sides, 20 above and 20 below.
- **Pulled up, with a header** (the `header` slot has content):
  - The header area stays in place: the handle row, 8, the header slot, then 20 below, all 20 from the sides. With a row of 48-high buttons the area is 96 high. Its fill is `sem.surface.base-alt` (products may change it with `headerFill`).
  - The content sits under the header area, 16 from the sides and 12 apart. It scrolls under the header and is cut off at the header's lower edge.

## States

- **Modal, hug, no header**: a menu of tiles and rows. KinSense actions menu.
- **Modal, hug, title**: a picker or a list with a Save button.
- **Modal, hug, title and subtitle, titleSize M**: plan details.
- **Modal, full, headerLead**: a form, such as add a place, with a back chevron.
- **Inline, at its own height**: resting at the bottom.
- **Inline, placed**: its top edge at a set height, reaching the bottom.
- **Inline, pulled up and scrolled**: the header stays and the content scrolls under it.
- **Appearing (modal)**: in a played prototype the sheet slides up from below with a soft spring while the scrim fades in. The Player uses a spring with response 0.38 s and damping 0.88. This is not read from Figma.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Height Fixed.
- The scrollbar.
- A trailing button in the header (for example a close cross).
- A header with both `headerLead` and a subtitle.
- A title on two lines (the Player cuts it to one).
- A modal sheet whose content is taller than the screen (how it scrolls).
- The handle's token. The Player uses black at 10%, as a literal.
- Dark mode against Figma. The tokens above have dark values, but no KinSense dark design was compared.
- Whether `sem.surface.cont` (modal) and `sem.surface.base-alt` (inline) are the library's fills or KinSense's. Both are white in KinSense and Pyffe light.

## Examples

Plan details, as another member sees them. KinSense `family/family-details@plan-member-care`, Figma `27599:155323`:

```
Sheet type=modal title="Care plan for The Farmers" subtitle="Renews on 25 Dec 2027" titleSize=M gap=spacing.20
  Image illustration/plan-care-clear 240 × 240, centred
  Card style=shadow gap=spacing.8
    3 × (Icon pricing/check-on 16, text body-m regular), 16 apart in each row
  text caption-l regular sem.text.tertiary "This plan is managed by lehoangthao13@gmail.com. Contact them if you need to make changes.", the email in semibold sem.text.primary
  buttons: Button type=Primary-Alt size=XL "Done" fullWidth
```

Add a place. KinSense `places/add-place@home-default`, Figma `26296:271542`:

```
Sheet type=modal height=full title="Add home address" headerLead=ic-line-chevron-left gap=spacing.20
  InputInline size=L label="Place name" required value="Home" focus
  InputInline size=L label="Address" required value="456 Elm Street, Vehicle Bay" disabled, 24 below
  Button type=Primary size=XL "Add" fullWidth
```

The Add button is part of the content here, not the dock, so it follows the fields.

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSModalSheet` for modal, `DSSheet` for inline. How the props reach them: `ScreenRenderer.swift`, case `"Sheet"`.
- **Manifest:** `design-system/systems/headless/components/Sheet.json`.
- **Screens:** 66 Sheets on KinSense screens (41 inline, 25 modal: 15 hug, 10 full).

Where these disagree with this spec:
- The manifest's note says Full Screen and the header's lead are not built. The code and 10 KinSense screens use them, and its own later sentences say so. The note is stale.
- The manifest's `header`, `buttonDock` and `scrollbar` props change nothing in the drawing. A modal header appears when there is a title. The dock appears when the `buttons` slot has buttons. There is no scrollbar. They are left out of Props.
- The manifest's `scrollY` is Player-only: how far a pulled-up sheet's content is scrolled in one drawn state. It is described under States, not as a prop.
- The manifest lists `dismiss` as an event. The sheet emits `tapScrim` and `tapLead`, which fall back to "dismiss" and "back".
- The Player draws the shadows with SwiftUI radii (modal 3 at −4 and 1; inline 6 at −8 and 1). Those match `effect.shadow.up.200` and `.up.400` in the token repo's `effect.json` (blur 6 at −4 and 2; blur 12 at −8 and 2).
- headless-design-system's old `Sheet.jsx` agrees on the handle (52 × 4) and the corners (24). It has a fixed numeric height and a trailing header slot that this spec lists as not measured.
