# ListItem

Figma: `ds-list-item` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `c191aa436b5e4270a0b1b36de7169b3f6629b834`)
Status: draft
Measured on: KinSense first. Type=Default, Padding=False: the home map sheet (`27673:113438`, 2026-12-02) and Family details (`25835:25909`, 2026-12-04). Type=Setting: Single-Select: the Language screen (`24777:92996`, 2026-12-04). KinShield: the Settings screen (`4562:123924`, 2026-12-14), where the space before the trail and between trail items was read and set as KinShield's product override. The row's text styles were read on KinSense, where nearly every row restyles its title (see "Products may change").

## What it is

A row with a lead slot (an avatar, an icon, a picture), a title, an optional subtitle and a trail slot (icons, a button, a badge, a switch). Use it for a list of people, places or settings. The single-select type is one choice in a list where only one can be chosen, such as a language.

For the heading above a group of rows, use SectionTitle. For a block that holds more than one row or mixed content, use Card.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| title | text | | (required) | |
| subtitle | text | | none | |
| type | enum | default, single-select | default | Type (Default, Setting: Single-Select) |
| divider | boolean | | false | Divider |
| checked | boolean | | false | Checked |
| lead | slot | Avatar, Icon, Image, IconBox | none | Slot Lead |
| trail | slot | Icon, Button, Badge, Switch, Shape | none | Slot Trail |

`subtitle` and `trail` apply to default only. `checked` applies to single-select only.

Emits:
- `tap`: a tap anywhere on the row. The row has no action of its own when the screen names none.

Products may change:
- `trailGap`: the space between the text and the trail. KinShield sets 16 for the whole product. Without it the Player draws 0.
- `trailSpacing`: the space between trail items. KinShield sets 8 for the whole product. Without it the Player draws 16.
- `titleStyle`, `titleWeight`, `titleColor`, `subtitleStyle`, `subtitleColor`, `paddingTop`, `paddingBottom`, `leadOpacity`: set per row on screens, never product-wide.
  - KinSense (326 rows): `titleWeight` semibold on 291, `titleStyle` `body-l` on 183, `titleColor` `color.brand.950` on 176 (the map and Family details rows; Settings and Permissions keep `sem.text.primary`), `subtitleStyle` `caption-l` on 120 and `body-m` on 70, `subtitleColor` `sem.text.secondary` on 78, `paddingTop` `spacing.12` on 105, `paddingBottom` `spacing.12` on 19.
  - KinShield (144 rows): `titleWeight` medium on 25 and regular on 11, `titleStyle` `caption-l` on 4.
  - `leadOpacity` is set by no screen.

Placement:
- The row has no padding of its own. Its parent sets the space at the sides and between rows.
- The divider is drawn outside the row, 12 below it, and takes no space. In a list whose rows are 12 apart it shows at the top edge of the next row.

## Anatomy and values

### Default

Left to right:

- **Lead**: the slot's content at its own size, centred vertically on the text. 16 (`spacing.16`) after it, the text. With an empty lead slot the text starts at the row's edge.
- **Text**: a column that takes the width left over.
  - Title: `body-m` regular, `sem.text.primary`. It wraps onto more lines when it must.
  - Subtitle: 2 (`spacing.2`) under the title. `caption-m` regular, `sem.text.tertiary`. It wraps.
- **Space before the trail**: 0 in the Player. 16 where the product sets `trailGap` (KinShield). The code's comment calls 16 the library's value; see "Not measured yet".
- **Trail**: the slot's items side by side, centred vertically on the row. 16 apart in the Player, 8 where the product sets `trailSpacing` (KinShield; the library's value by the code's comment).
- **Padding**: 0 on every side. `paddingTop` and `paddingBottom` add space above and below.
- **Divider** (`divider` true): a 1 high line, `sem.border.base`, across the row's full width. Its lower edge is 12 (`spacing.12`) below the row's lower edge. It takes no space in the layout.

### Single-select

Left to right:

- **Lead place**: 24 × 24, kept even when the lead slot is empty. The slot's content is centred in it. `leadOpacity` fades it.
- **Title**: straight after the lead place, 0 apart. `body-m` regular, `sem.text.primary`, on one line, cut with "…" when too long.
- The lead place and the title are centred together, as one group, in the width left of the check.
- **Check**: `ic-line-check`, 24, `sem.icon.brand`, at the far right. It shows only when `checked` is true. On the other rows its place is kept, empty, so every row has the same layout.
- **Height**: 24 with a one-line title (the lead place, the title's line and the check are all 24).
- **Divider**: as in default.
- The title overrides (`titleStyle`, `titleWeight`, `titleColor`) apply. A subtitle and the trail slot are not drawn.

## States

- **Default, title only**: a single line, such as a settings row with an icon and a chevron.
- **Default, title and subtitle**: a member with a role, a setting with a description.
- **Default, with divider**: rows in a list, the line 12 under each row.
- **Single-select, checked**: the check in `sem.icon.brand` at the right.
- **Single-select, not checked**: the same row with the check's place empty.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Padding=True. The Player always draws the row without padding, and every screen here sets Padding=False.
- Disabled.
- The other types: form rows and the other setting rows.
- The top, bottom and inner slots.
- What the manifest calls second lines, beyond the one subtitle.
- A pressed or highlighted row.
- Which space around the trail is the library's. KinSense's rows are drawn with 0 before the trail and 16 between items, KinShield's with 16 and 8. The code's comment says 16 and 8 are the library's, but the Player's default is the other pair. Read `ds-list-item` to settle it.
- Whether the row's divider is 1 high (as the Player draws it) or 0.5 like the Divider component.
- Single-select: the space between the lead and the title. In Figma the lead is faded to 0 on every row of the Language screen, so it was never seen. The Player draws 0.
- Single-select: a title on two lines.
- Whether body-m regular is the library's title. KinSense restyles 291 of its 326 rows to semibold, often in `body-l`.
- Dark mode against Figma. The tokens above have dark values, but no dark design was compared.

## Examples

A settings row with a description. KinShield `settings/settings@owner`, Figma `4562:123924`:

```
ListItem title="Notification settings" subtitle="Manage alerts from KinShield"
  lead: Icon ic-solid-bell-notif 24
  trail: Shape ellipse 8 × 8 sem.surface.critical-alt, Icon ic-line-chevron-right 24
```

KinShield's product override puts 16 between the text and the trail and 8 between the dot and the chevron. The rows sit 24 apart in a column.

The language list. KinSense `settings/language@english`, Figma `24777:92996`:

```
4 × ListItem type=single-select, 24 apart
  "English" checked divider
  "Español (Latinoamérica)" divider
  "Filipino" divider
  "Tiếng Việt"
```

The lead slot is empty on every row. Its 24 place is kept.

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSListItem`. How the props reach it: `ScreenRenderer.swift`, case `"ListItem"`.
- **Manifest:** `design-system/systems/headless/components/ListItem.json`.
- **Product override:** `design-system/products/kinshield/overrides/components.json` (`trailGap` 16, `trailSpacing` 8).
- **Screens:** 326 ListItems on 111 KinSense screens (12 single-select, on the settings and onboarding Language screens), 144 on 42 KinShield screens (all default).

Where these disagree with this spec:
- The manifest's `padding` prop changes nothing in the drawing: the Player does not read it and always draws the row without padding. Its default in the manifest is true, yet all 470 rows set it to false. It is left out of Props.
- The manifest's `disabled` prop changes nothing in the drawing: the Player does not read it. It is left out of Props.
- The manifest says `trailGap` and `trailSpacing` default to the library's 16 and 8 only where a product sets them, and to 0 and 16 otherwise. So the Player's default is not the value the manifest calls the library's. KinSense's screens are drawn with the Player's default.
- `DSListItem`'s comment names Type=Default only. The same view also draws Setting: Single-Select.
- `leadOpacity` is typed as a number in the manifest and read as a length by the Player. No screen sets it.
