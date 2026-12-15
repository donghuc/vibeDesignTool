# NavTop

Figma: `ds-nav-top` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `51fde467baadc560770d49071b7cb66c075328b6`)
Status: draft
Measured on: KinSense only, 2026-12-04. Three instances: Settings (`24974:77160`), Family details (`25835:25909`) and Join family (`25944:141307`), side by side in the specimen `specimen/nav-top@default`. Only the variant Multi-Lines Title=False, Stacked=False. KinShield does not use this component; its home screens start with its own `TopBar`.

## What it is

The bar at the top of a page: a round button at the start (back or close), a title, and actions at the end. It is the first thing on a screen and includes the space for the status bar.

KinSense uses it on almost every page that is not home, usually with no title: the page's title is a heading in the content under the bar. For a sheet's own header, use Sheet's `title` and `headerLead` instead.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| title | text | | none | Text Title |
| subtitle | text | | none | Text Subtitle |
| statusBar | boolean | | true | Status Bar |
| lead | boolean | | true | Lead |
| leadIcon | icon | an icon name | ic-line-chevron-left | (the lead button's nested icon instance) |
| trail | slot | Button, Avatar, Badge | none | |

`leadIcon` applies only when `lead` is true.

Emits:
- `tapLead`: a tap on the lead button. A screen that names nothing goes back ("back").

Products may change: nothing. The manifest has no `overridable` keys.

Placement:
- First on the screen, drawn from the very top: with `statusBar` the bar includes the status bar's 40, so the screen does not add its own space above it. The status bar itself is left to each tool (plan, decision 8).
- In a played prototype the bar stays in place while the content scrolls under it. The Player does this; it is not read from Figma.

## Anatomy and values

From the top:

- **Status bar area**: 40 high and empty, when `statusBar` is true. With `statusBar` false there is nothing.
- **Bar row**: full width. `spacing.12` at the sides, `spacing.2` above, `spacing.8` below. The parts are in one row, centred on each other vertically. With the usual 40-high buttons the row is 54 high (94 with the status bar area).
  - No fill, no border and no shadow. What is behind the bar shows through.
- **Lead button**: a Button (White-Secondary, size M, icon only; see its spec), 40 × 40, with `leadIcon` at 24. There is no button when `lead` is false.
- **Title area**: takes all the width left, at least 44 high, with 8 on every side. It overlaps the lead button and the trail by 4 on each side, so the title text starts 4 after the lead button and ends 4 before the trail. Without a lead button the text starts 20 from the screen's edge (12 + 8).
  - **Title**: `body-l` semibold, `sem.text.primary`, on one line, left-aligned.
  - **Subtitle**: right under the title, 0 apart, `caption-m` regular, `sem.text.tertiary`, on one line.
  - Title and subtitle are centred vertically in the area. With neither, the area is empty and still pushes the trail to the end.
- **Trail**: the `trail` slot's items in a row, `spacing.8` apart, at the end of the row. With no items there is nothing.

## States

- **Back**: the chevron lead button and no title. 129 KinSense bars (16 of them show the button only in some states of their screen).
- **Close**: `leadIcon=ic-line-x-mark`, for a page that opened over another (Settings, the paywall, the plan notices, the family switcher). 42 KinSense bars.
- **No lead button**: `lead` false. 31 KinSense bars, such as the onboarding reminders, which have only a Skip button at the end.
- **With a trail**: one or two size M buttons at the end (90 KinSense bars): an icon-only White-Secondary button (more), a Primary button with a label (Upgrade), a White-Secondary button with a label (Skip, Redeem code, Choose on map), an Outline-Primary button (language), or a Badge L followed by a button.
- **With a title**: only on the specimen (Join family, "Join a family"). No finished KinSense screen sets a title.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Multi-Lines Title=True.
- Stacked=True.
- The bottom slot, the title's lead and trail slots, the subtitle's lead and trail slots, and the title extra.
- A subtitle on a real screen. The values above are the Player's; no KinSense screen uses a subtitle, so they were not compared with a frame.
- A title too long for its area. The Player keeps it on one line and does not cut it.
- An Avatar in the trail. The manifest accepts it; no screen has one.
- Whether the bar gets a fill or a divider when content scrolls under it.
- Dark mode against Figma.

## Examples

Family details, with an upgrade action. KinSense `family/family-details@plan-limit`, Figma `27725:72358`:

```
NavTop
  trail: Button type=Primary size=M "Upgrade"
         Button type=White-Secondary size=M iconOnly leadIcon=ic-line-dots-horizontal
```

Join family, the specimen's third bar, with a title. KinSense `specimen/nav-top@default`, Figma `25944:141307`:

```
NavTop title="Join a family"
```

Settings, opened over home, so it closes instead of going back. KinSense `settings/settings@edit-name-edited`, Figma `24974:79135`:

```
NavTop leadIcon=ic-line-x-mark
  trail: Button type=White-Secondary size=M iconOnly leadIcon=ic-line-dots-horizontal
```

Here the bar lies over a full-width photo: the bar has no fill, so the photo shows behind it.

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSNavTop`. How the props reach it: `ScreenRenderer.swift`, case `"NavTop"`. The pinned bar in a played flow: `ScreenView` (`pinnedNav`) in the same file.
- **Manifest:** `design-system/systems/headless/components/NavTop.json`.
- **Screens:** 202 NavTops on 200 KinSense screen files (the specimen included). None on KinShield screens.

Where these disagree with this spec:
- The manifest's `multiLineTitle` and `stacked` have one value each (False) and change nothing in the drawing. They are left out of Props; the True variants are under "Not measured yet".
- `leadIcon` has no Figma property: in Figma the icon is a nested instance inside the lead button. The manifest's note says so.
- The manifest's `tokens` names `component.navigation-top`. The Player uses no component token for the bar, and the generated tokens have no component group for it.
- The lead button's values (fill, edge, shadow) belong to Button. Measured on KinSense; KinShield's product override draws White buttons without the edge and shadow, but KinShield does not use NavTop.
