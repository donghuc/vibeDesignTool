# ChoiceCard

Figma: `KS_single_card with ds-list-item and ds-radio` in Pyffe `PBk4F1PFus8LNKwIQgOMdf` (component key not in the manifest)
Status: draft
Measured on: Pyffe only, 2026-12-15. With device avatars: Family, View by (`family/view-by@all`, `9618:218781`; `family/view-by@device`, `9618:219202`). With flags: the Language sheet (`settings/language@sheet`, `7904:226449`). With an icon and subtitle: Statistic, choose a family (`family/statistic@family-picker`, `3892:115917`). As rows in one card: Scam Detection (`settings/scam-detection@default`, `1709:174556`). All on iOS screens.

## What it is

One choice in a list where only one can be picked: an optional avatar, flag or icon, a title with an optional line and note under it, and a radio at the end. The chosen card has a blue edge. vibeDesignTool calls the product KinShield; it is Pyffe here.

It is Pyffe's card with the core Radio in it ([Radio](../../../specs/components/Radio.md)), drawn with Pyffe's values below: Pyffe's radio is blue. When any number can be picked, use SelectCard (a checkbox). For a single setting that takes effect at once, use a ListItem with a Switch.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| title | text | | empty | not read |
| subtitle | text | | none | not read |
| note | text | | none | not read |
| initials | text | | none | not read |
| icon | icon | an icon name | none | not read |
| selected | boolean | true, false | false | not read |
| disabled | boolean | true, false | false | not read |
| card | boolean | true, false | true | not read |

`initials` draws a device avatar before the title. `icon` is a 24 lead icon, such as a flag. `card=false` draws the row alone, to stack several inside one SingleCard.

Emits:
- `tap`: a tap anywhere on the card (or row). The screen decides whether that chooses it.

Products may change: None (the manifest lists no overridable keys).

Placement:
- As cards: stacked in a column, full width, `spacing.12` apart (Language, family picker) or `spacing.16` apart (View by).
- As rows (`card=false`): inside one SingleCard, with a Divider between them (Scam Detection).

## Anatomy and values

From the start to the end:

- **Card** (`card=true`, the default): full width, as tall as its content.
  - Fill white at 80% (a literal, no token).
  - Corners `radius.20`.
  - Edge inside the card: 1, `sem.border.base`; chosen: 1.5, `sem.border.info`.
  - No shadow.
  - 24 inside on every side. Its parts are centred on the card's height.
- **Row** (`card=false`): no fill, edge or padding. Its parts are aligned to the top.
- **Device avatar**: with `initials`, a DeviceAvatar (Pyffe pattern, see [DeviceAvatar](DeviceAvatar.md)) at 48, state safe. 16 to the next part.
- **Lead icon**: with `icon`, at 24, 12 before the title. The code gives it no colour: a flag keeps its own colours.
- **Text**, a column 2 apart:
  - Title: `body-m` regular, `sem.text.primary`, one line, cut with "…".
  - Subtitle: `caption-l` regular, `sem.text.secondary`, wrapping onto as many lines as it needs.
  - Note: `ic-line-info-circle` at 12 in `sem.icon.secondary`, then 4 after it the note in `caption-s` regular, `sem.text.tertiary`, one line.
- **Radio**: at the end, at least 16 after the text. Pyffe's `ds-radio` M:
  - 24, no fill.
  - Ring 1.5 wide inside the circle: `sem.border.bolder`; chosen: `sem.border.info`.
  - Chosen: a 12 dot, centred, `sem.icon.info`.
  - Disabled: the radio at 40%. The rest of the card does not change.

## States

- **Not chosen**: grey hairline edge, grey ring.
- **Chosen**: blue 1.5 edge and a blue ring with a 12 blue dot.
- **Disabled**: as not chosen, with the radio faded to 40%. On View by it goes with a note saying why ("Not supported on iOS devices").
- **Row, chosen or not**: as above without the card; only the radio shows the choice.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Figma's property names and the component key.
- Pressed.
- A disabled card that is also chosen.
- Whether disabled fades the title and avatar in Figma. The Player fades only the radio.
- The lead icon's colour for a line icon (the family picker's `ic-line-user-group-alt`). The code sets none.
- A title too long for one line (the Player cuts it).
- The fill's token. The Player uses white at 80% as a literal.
- Where the note sits. Scam Detection's Figma puts "Download required" between the title and the subtitle; the Player puts it last (the screen file's note says so).
- Android. Every ChoiceCard is on an iOS screen.
- Dark mode. Pyffe has no dark design, and the white fill is a literal with no dark value.

## Examples

View by, one device chosen. Pyffe `family/view-by@device`, Figma `9618:219202`:

```
PageSheet
  column gap=spacing.16, full width
    ChoiceCard title="All devices"
    ChoiceCard title="KinShield device" initials="HN" note="Not supported on iOS devices" disabled
    ChoiceCard title="Mito phone" initials="MP" selected
    ChoiceCard title="Dad’s iPad" initials="DI"
    ChoiceCard title="Mom’s phone" initials="MP"
  Callout
```

Scam detection model, two rows in one card. Pyffe `settings/scam-detection@default`, Figma `1709:174556`:

```
SingleCard
  ChoiceCard card=false title="Default" subtitle="Personal information will be redacted before sending to server" selected
  Divider
  ChoiceCard card=false title="On device only" subtitle="All information will be processed on this device." note="Download required"
```

Language: `ChoiceCard title="English" icon=icc-flag-united-states selected`, then five more flags, `spacing.12` apart (`settings/language@sheet`, `7904:226449`).

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSChoiceCard`, which draws the radio itself. How the props reach it: `KinShieldNode`, case `"ChoiceCard"`. The tap is put on the whole card by `ScreenRenderer.swift` (`TapEmit`).
- **Manifest:** `design-system/products/kinshield/components/ChoiceCard.json`.
- **Screens:** 21 ChoiceCards on 5 screens: View by (5 on each of 2), Language (6), the family picker (3), Scam Detection (2 rows). 8 have initials, 9 an icon, 5 a subtitle, 3 a note, 2 are disabled.
- **Platforms:** the manifest lists iOS only. All 5 screens are iOS; none of Pyffe's 14 Android screens uses it.
- **Core spec:** `design-system/specs/components/Radio.md`. Its values were measured on KinSense (green, a 14 dot, a white fill); Pyffe's radio here is blue, has a 12 dot and no fill.

Where these disagree with this spec:
- The code's comment calls the parts "the title (body-m) and a note under it". The code also draws the subtitle and the lead icon, added later (`docs/kinshield-plan.md`, settings sub-pages).
- The manifest's description says "One choice in a View by sheet". It is also used on Language, the family picker and Scam Detection.
- The lead icon is drawn 16 apart with −4 after it, so it sits 12 before the title.
- Pyffe's Headless radios on other screens (the report form, block a number) are drawn by the core Radio in Pyffe's `sem.accent.brand.base` (cyan). Pyffe's Figma draws them blue, as here (`docs/kinshield-plan.md`: "Figma draws the Switch and Radio in blue").
