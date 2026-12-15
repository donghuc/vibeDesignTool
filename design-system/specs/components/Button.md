# Button

Figma: `ds-button` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `32e6d21e575cbbef63176224f55fb89852224690`)
Status: draft
Measured on: KinSense first, 2026-12-02 to 2026-12-07: the home map sheet (`27673:113438`), the Welcome screen's language button, a place row's chevron button, the "Show less" button, the paywall notices (Primary-Alt). Then KinShield, 2026-12-14: Home OWNER (`8367:150866`, `10519:202534`), for its own fills and the small sizes (Manage S 82 × 32, Enable now XS 90 × 24). The defaults below were first drawn for KinSense, and KinShield's override note says the Player's Button "otherwise draws KinSense's values". Values marked *possibly KinSense's* have not been read from `ds-button` itself.

## What it is

A tappable pill with a label, an optional icon before or after it, or an icon alone. Use it for any action on a screen, in a sheet or in a dialog.

For a short text action inside a line of text or under a price, use Link. For a choice that stays chosen, use Chip or Tabs.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| type | enum | Primary, Primary-Alt, Secondary, Critical, Ghost-Primary, Ghost-Secondary, Ghost-Critical, Outline-Primary, Outline-Secondary, Outline-Critical, White-Primary, White-Secondary, White-Critical | Primary | Type |
| size | enum | XS, S, M, L, XL | M | Size |
| label | text | | none | Text Label |
| leadIcon | icon | an icon name | none | Lead, Swap Lead |
| trailIcon | icon | an icon name | none | Trail, Swap Trail |
| iconOnly | boolean | | false | Button Icon |
| fullWidth | boolean | | false | (the button is set to fill its container) |

Only the drawn types are listed. The Warning types are left out (see Source).

Emits:
- `tap`: a tap anywhere on the button.

Products may change:
- Product-wide, in `overrides/components.json`. KinShield sets all of these. KinSense sets none.
  - `fill<Type>`: the fill of one type. KinShield: `fillPrimary` `comp.button.primary.fill`, `fillSecondary` `comp.button.secondary.fill`, `fillWhitePrimary` and `fillWhiteSecondary` `comp.button.white.fill`, `fillOutlinePrimary` `comp.button.outline-primary.fill`, `fillCritical` `comp.button.critical.fill`.
  - `content<Type>`: the label and icon colour of one type. KinShield: `contentPrimary` and `contentCritical` `comp.button.content`, `contentOutlinePrimary` and `contentGhostPrimary` `sem.text.brand`.
  - `stroke<Type>`: the edge colour of one type. KinShield: `strokeOutlinePrimary` `comp.button.outline-primary.border`.
  - `smallSizes`: `library` draws XS and S with their own sides and label styles (Anatomy, "Sides and label"). KinShield.
  - `whiteEdge`: `false` draws the White types without their edge and shadow. KinShield.
  - `radiusLarge`: one radius for sizes L and XL. No product sets it.
- Per button, on a screen:
  - `radius`. KinSense: `radius.16` on 464 buttons and `radius.12` on 22, mostly L and XL (430 of the 464). KinShield: none.
  - `fill`. KinSense: 199 buttons, 174 of them `sem.accent.brand.subtle` on Primary and White-Primary (the current brand green, see Source).
  - `content`. KinSense: 18 (red on Ghost-Critical, light on dark fills). KinShield: 15, `sem.text.critical`.
  - `stroke`: a 1 pt edge in that colour. KinSense: 17 (the chosen tab on the map sheet).
  - `opacity`. KinSense: 55 (0.3, 1, or a value from the screen's data), KinShield: 21 (all 0.3). See States, "Unavailable".
  - `iconSize`. KinSense: 4 (24 on the Welcome screen's language button).

Placement: nothing special. A full-width button fills the width its container gives it. Buttons at the bottom of a sheet or screen go in a ButtonDock.

## Anatomy and values

From the outside in.

- **Container**
  - Height by size: XS 24, S 32, M 40, L 48, XL 56.
  - Corners: a full pill (half the height). A product or a screen may change it (Products may change).
  - With `iconOnly`: a circle, as wide as it is high. `fullWidth` does nothing then.
  - Without `iconOnly`: as wide as its content, or the full width given with `fullWidth`, content centred.
- **Fill and content colour, by type**

  | Type | Fill | Label and icon | Edge |
  |---|---|---|---|
  | Primary | `sem.accent.brand.subtler` (*possibly KinSense's*, and an older green, see Source) | `sem.text.primary` | none |
  | Primary-Alt | literal `#070806`, no token in the Swift (*possibly KinSense's*) | `sem.text.primary-inv` | none |
  | Secondary | literal `#070806` at 10%, no token in the Swift (*possibly KinSense's*) | `sem.text.primary` | none |
  | Critical | literal `#ff917c`, no token in the Swift (*possibly KinSense's*) | `sem.text.primary` | none |
  | Ghost-Primary, Ghost-Secondary, Ghost-Critical | none | `sem.text.primary` | none |
  | Outline-Primary, Outline-Secondary, Outline-Critical | none | `sem.text.primary` | 1, `sem.border.base` |
  | White-Primary, White-Secondary, White-Critical | `sem.surface.base-alt` | `sem.text.primary` | 1, `sem.border.base`, and shadow `effect.shadow.center.200` |

  The three literals have no dark value. Within the Ghost, Outline and White families, the -Primary, -Secondary and -Critical types are drawn the same unless a product or a screen changes them.
- **Lead icon**, then the **label**, then the **trail icon**, in one row with no gap of their own.
  - Icon size: 20 at XS and S. At M, 20 beside a label and 24 alone. At L and XL, 24.
  - The label is one line, semibold, in the content colour.
- **Sides and label**, the default (KinSense, as measured on its screens):

  | Size | Label style | Container sides | Label sides | Total each side |
  |---|---|---|---|---|
  | XS, S, M | `action.m` semibold | `spacing.12` | `spacing.8` | 20 |
  | L | `action.l` semibold | `spacing.16` | `spacing.8` | 24 |
  | XL | `action.xl` semibold | `spacing.20` | `spacing.8` | 28 |

  "Label sides" sit on both sides of the label, so a lead icon is 8 from the label and the button's edge is 12 (or 16, 20) from the icon.
- **Sides and label with `smallSizes` library** (KinShield, "as the Headless library measures them"): XS `action.xs` semibold, 8 container sides and 4 label sides. S `action.s` semibold, 10 and 6. M, L and XL are as above.

## States

- **Default**: as in Anatomy.
- **Unavailable**: screens fade the whole button to 30% with a per-button `opacity`. KinSense and KinShield both do this. It is not the Figma `Disabled` property, which the Player does not draw.
- **Chosen tab** (KinSense map sheet): a 1 pt edge in a set colour, per button.

No hover, pressed or focus state is drawn.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Every default above, against `ds-button` in Headless Figma. Check the Primary, Primary-Alt, Secondary and Critical fills, the content colours, the pill radius, the Outline and White edge colour (`sem.border.base`), the White shadow and the XS and S sides. KinSense measured them on its own screens, so they may be KinSense's (plan, section 4).
- Disabled (Figma's `Disabled`). The tokens have no disabled fill; only the 30% fade above is in use.
- Hover, pressed and focus (Figma's `Hover`, `Pressed`, `Focus`). The tokens have `comp.button.*.fill-active` values that nothing here draws.
- The Warning types (Warning, Ghost-Warning, Outline-Warning, White-Warning).
- Red labels on Ghost-Critical, Outline-Critical and White-Critical, and a red edge on Outline-Critical. Screens set them per button today.
- The Outline-Secondary edge from its component token (`comp.button.outline-secondary.border` is 15% in KinSense; the Player draws `sem.border.base`, 10%).
- A label that is too long for its button (cut or wrapped).
- A loading state.
- Dark mode against Figma.

## Examples

Send feedback. KinSense `settings/feedback@rated-3`, Figma `24562:84479`:

```
Button type=Primary size=XL "Send feedback" fullWidth
```

The screen sets the corners to `radius.16` and the fill to `sem.accent.brand.subtle` on this button, as most KinSense L and XL buttons do.

The owner row and the alert card on KinShield's home. KinShield `home/home@family`, Figma `8367:150866`:

```
Button type=White-Secondary size=M leadIcon=ic-solid-settings-02 iconOnly
Button type=White-Secondary size=S "Manage"
Button type=Secondary size=L "See all" fullWidth
```

With KinShield's overrides: the White buttons are plain `comp.button.white.fill` with no edge or shadow, "Manage" is `action.s` with 16 each side, and "See all" is `comp.button.secondary.fill`. All three are full pills.

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`, `DSButton` (and `CenterShadow200`, `ShadowIf`). How the props reach it: `ScreenRenderer.swift`, case `"Button"`.
- **Manifest:** `design-system/systems/headless/components/Button.json`.
- **Overrides:** `design-system/products/kinshield/overrides/components.json` (Button). KinSense's file sets nothing for Button.
- **Screens:** 829 Buttons on 249 KinSense screens, 462 on 195 KinShield screens. Most used: KinSense White-Primary L icon-only (175, the map's round buttons), Primary L and XL full width; KinShield White-Secondary M icon-only (107), Primary XL full width (75).

Where these disagree with this spec:
- The manifest's `disabled` and `state` props change nothing in the drawing. They are left out of Props.
- The manifest lists the Warning types, but the Player has no Warning colours: Warning draws as Primary, and Ghost-, Outline- and White-Warning draw as their families. They are left out of Props and listed under Not measured yet. The note's "Built: ... the White, Ghost and Outline families" is true of the shapes only: the -Critical members of those families have no red of their own.
- `Components.swift`'s header says "the defaults written here are the library's". KinShield's override note says the Button's defaults are KinSense's. Neither was checked against `ds-button`.
- The Primary fill: the code uses `sem.accent.brand.subtler` (`#c6eb6e` in KinSense) and its comment says Figma's `comp/button/primary/fill` is `#C6EB6E`. KinSense's generated `comp.button.primary.fill` is now `#b4e544` (`sem.accent.brand.subtle`), and 174 KinSense buttons set that fill by hand. The feedback screen's note calls `#b4e544` "the current brand green" and the other "the older green" (task P-11). The default is out of date for KinSense.
- The Secondary, Critical and Primary-Alt literals equal KinSense's `comp.button.secondary.fill`, `comp.button.critical.fill` and `comp.button.primary-alt.fill`. The code writes them as literals because component tokens were not generated when it was written (task F-13). They are now.
- The Player draws the White shadow as SwiftUI radii 4 and 2 in `sem.effect.shadow`. That matches `effect.shadow.center.200` in the token repo's `effect.json` (blur 4 and 8).
- The pill radius: KinShield's buttons are pills. Most of KinSense's L and XL buttons are not (radius 16, set per button), which suggests KinSense wants a product-wide `radiusLarge` rather than 486 instance overrides.
