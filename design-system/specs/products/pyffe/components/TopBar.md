# TopBar

Figma: `.top nav/Default` in Pyffe `PBk4F1PFus8LNKwIQgOMdf`
Status: draft
Measured on: Pyffe only. The owner's home, Family tab (`8367:150866`) and Device tab with the dot (`10519:202534`), 2026-12-14. The title: Alert OWNER, All devices (`4147:56305`), 2026-12-14. The logo: Home MEMBER, plan expired (`4147:198734`), 2026-12-14. The centre slot: family management, Statistic (`1989:195517`), and the call report form with a centred word (`7567:128008`), 2026-12-15.

## What it is

The top of a Pyffe screen: the space for the status bar, then one row with something at the start (the home tabs, a back button or the logo), an optional title, an optional part in the middle, and a round button at the end. It is always the first thing on the screen. vibeDesignTool calls this product KinShield; the pattern is the same.

It plays the part that [NavTop](../../../specs/components/NavTop.md) plays in the library, but Pyffe uses TopBar on every screen that has a bar. Use NavTop only outside Pyffe. For the top of a sheet, use the sheet's own content (PageSheet has no header).

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| title | text | | none | (kinshield-header-title, S, left) |
| trailDot | boolean | | false | (the red dot on the settings button) |
| lead | slot | Tabs, Button, or a picture (the logo, the mascot) | none | |
| center | slot | Button, or a line of text | none | |
| trail | slot | Button | none | |

Emits: nothing of its own. The buttons and tabs in its slots emit their own taps.

Products may change: None. The manifest has no `overridable` keys.

Placement: first on the screen, drawn from the very top edge: the bar includes the 40 of status bar space. It is 116 high with 40-high parts in it.

## Anatomy and values

From top to bottom, then from the start of the row to its end:

- **Status bar space**: 40 high, empty. The status bar itself is left to each tool (plan, section 0, decision 8).
- **Row**: 24 above, 12 below, 20 at the sides. With a 40-high lead or trail it is 76 high. No fill: the screen's background shows through.
  - **Lead** (the `lead` slot), at the start. One of:
    - the home tabs: a [Tabs](../../../specs/components/Tabs.md) of type Pills, 248 wide, "Your family" and "This device" (owner home, 17 screens);
    - a back or close [Button](../../../specs/components/Button.md), type White-Secondary, size M, icon only (`ic-line-arrow-left` or `ic-line-x-mark`) (60 screens);
    - the logo picture `assets/brand/lockup.png`, 137 × 30 (member home and the web protection homes, 7 screens);
    - the mascot picture `assets/mascot/protected.png`, 40 × 40, with the title "Pyffe" (the onboarding chat, 14 screens).
  - **Title** (`title`), 16 after the lead: `body-m` semibold, `sem.text.primary`, on one line, cut with "…" when too long.
  - The space between fills the rest of the row.
  - **Trail** (the `trail` slot), at the end. Usually a Button, type White-Secondary, size M, icon only (`ic-solid-settings-02` on home). On family management it is a Secondary M icon-only button (`ic-line-plus`); on the call report, a Primary M icon-only button (`ic-line-check`).
  - Parts in the row are 16 apart.
- **Dot** (`trailDot`): a circle 8 across, `sem.surface.critical-alt`, inside the trail's top-right corner, 6 in from its top and its end.
- **Centre** (the `center` slot): centred across the whole width of the bar and level with the lead and trail. It is placed over the row and does not push the lead or trail. Either:
  - the family chip: a Button, type White-Secondary, size M, with a label (the family's name) and the lead icon `ic-line-user-group-alt` (17 screens);
  - a word in `body-m` semibold, `sem.text.primary` ("KinShield" on the call report, 1 screen).

The buttons draw with Pyffe's Button overrides: White-Secondary is `comp.button.white.fill` with no edge or shadow (see the Button spec, "Products may change").

## States

- **Owner home**: tabs at the start, the settings button at the end.
- **Owner home, with the dot**: as above, with the red dot on the settings button (7 screens: the Device tab and the model-update and signed-out homes).
- **Member home**: the logo at the start, the settings button at the end.
- **Page**: a back button and a title, with or without a button at the end (52 screens have a title).
- **The onboarding chat**: the mascot picture and the title "Pyffe".
- **Trail only**: no lead, a close button at the end (the onboarding greeting, the account deletion pages).
- **Family management**: back button, the family chip in the centre, an add button at the end.

No pressed or scrolled state is drawn. The bar does not change when the screen scrolls.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- A title long enough to meet the trail or the centre part. The Player cuts the title to one line; Figma was not checked for this.
- A centre part wide enough to reach the lead or the trail. It is drawn over the row and would overlap them.
- A centre part and a title together. No screen has both.
- The bar on Android. No Android screen uses it.
- The bar over a scrolled screen (a fill or a shadow under it).
- Dark mode. The tokens above have dark values in Pyffe's dark file, but Pyffe has no dark design (decided by Hien, 2026-12-15).

## Examples

The owner's home, Family tab. Pyffe `home/home@family`, Figma `8367:150866`:

```
TopBar
  lead: Tabs type=Pills items="Your family, This device" selected=1 width=248
  trail: Button type=White-Secondary size=M leadIcon=ic-solid-settings-02 iconOnly
```

Family management, all devices. Pyffe `family/statistic@all`, Figma `1989:195517`:

```
TopBar
  lead: Button type=White-Secondary size=M leadIcon=ic-line-arrow-left iconOnly
  center: Button type=White-Secondary size=M leadIcon=ic-line-user-group-alt "Tran family"
  trail: Button type=Secondary size=M leadIcon=ic-line-plus iconOnly
```

Alerts. Pyffe `alerts/alerts@all`, Figma `4147:56305`:

```
TopBar title="Alert"
  lead: Button type=White-Secondary size=M leadIcon=ic-line-arrow-left iconOnly
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `KSTopBar`. How the props reach it: `KinShieldNode`, case `"TopBar"`.
- **Manifest:** `design-system/products/kinshield/components/TopBar.json`.
- **Measurements:** `docs/notes/kinshield-screens.md` (Home OWNER, `.top nav/Default` 393 × 76, padding 24 / 20 / 12 / 20); `docs/kinshield-plan.md` (the title, the back button, the centre slot and RawText in it).
- **Screens:** 107 TopBars on 107 Pyffe screens, all iOS. Lead: 60 Buttons, 21 pictures (7 logos, 14 mascots), 17 Tabs (9 have no lead). Trail: 65 (47 White-Secondary, 17 Secondary, 1 Primary). Centre: 18. Title: 52 (and 7 screens set an empty title). Dot: 7.

Where these disagree with this spec:
- The manifest's `center` slot accepts `RawText`, a Player primitive. Here it is "a line of text".
- The manifest's description says the bar is "the top of a home screen". It is on every Pyffe screen with a bar, pages included (back button and title).
- The code's comment says the row holds "the lead slot (the home tabs) and the trail slot (the settings button)"; the code takes any of the parts above.
- The dot is drawn in `sem.surface.critical-alt`, a surface token used for a mark. No icon or badge token is used.
