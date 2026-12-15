# IconBox

Figma: `Pyffe-Icon-box (Size=L-48*48)` in file "Pyffe" `PBk4F1PFus8LNKwIQgOMdf`. No component key in the manifest.
Status: draft
Measured on: Pyffe only. Brand and neutral: Home OWNER, This device (`home/home@device`, `10519:202534`), 2026-12-14, where every frame was checked against Figma. Critical: Delete account (`settings/account@delete`, `1490:98672`), 2026-12-15.

## What it is

A 48 rounded square holding a 24 icon. It is the lead of a feature row (Call Protection, Web Protection, "How we count this") and the icon above the title of a warning page (delete account). (vibeDesignTool calls the product KinShield.)

For a person or a device, use DeviceAvatar or an [Avatar](../../../specs/components/Avatar.md). For an icon with no box, use a plain icon at 24.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| icon | icon | an icon name | (required) | |
| tone | enum | brand, neutral, critical | brand | |

Emits: none. A row that holds it may be tappable.

Products may change: none.

Placement:
- In the lead slot of a [ListItem](../../../specs/components/ListItem.md), 16 before the title, centred on the text.
- Or alone, centred, 16 above the title of a page in a column.

## Anatomy and values

- **Box**: 48 × 48, `radius.12` with smooth (continuous) corners.
- **Edge**: 0.5, drawn on the box's outline.
- **Icon**: 24, centred.
- **Colours by tone**:

  | Tone | Fill | Edge | Icon |
  |---|---|---|---|
  | brand | `color.brand.50` | `sem.border.brand` | `sem.icon.brand-active` |
  | neutral | `sem.surface.tertiary`, with white at 50% over it (a literal, no token) | `sem.border.base` | `sem.icon.primary` |
  | critical | `sem.surface.critical` | `sem.border.critical` | `sem.icon.critical` |

## States

- **Brand**: a protection that is on, or a help row. Home's Call Protection and Web Protection, statistics' "How we count this", the family blocklist row.
- **Neutral**: a protection that is not set up (Web Protection on home with no subtitle), or an empty state (no devices left, `ic-line-mobile-add`).
- **Critical**: the delete-account and remove-devices pages, with `ic-solid-trash` or `ic-solid-alert-circle`.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The other sizes of `Pyffe-Icon-box`. Only Size=L (48) is built.
- Whether the neutral fill is one Figma colour. The Player lays white at 50% over `sem.surface.tertiary`, as the frame was built.
- A pressed or disabled box.
- Android. The manifest lists iOS only, and no Android screen uses it.
- Dark mode. Pyffe has no dark design (Hien, 2026-12-15: skip). The neutral tone's white layer is a literal with no dark value.

## Examples

The protections on home. Pyffe `home/home@device`, Figma `10519:202534`:

```
ListItem title="Call Protection" subtitle="Active", title medium
  lead: IconBox icon=ic-solid-call tone=brand
ListItem title="Web Protection"
  lead: IconBox icon=ic-solid-globe tone=neutral
  trail: Button type=Primary size=XS "Enable"
```

Each row is in its own SingleCard. Web Protection is not set up on this device, so its box is neutral and the row offers Enable.

Delete account. Pyffe `settings/account@delete`, Figma `1490:98672`:

```
column, centred, 16 apart
  IconBox icon=ic-solid-trash tone=critical
  (the page's title and text)
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSIconBox`. How the props reach it: `KinShieldNode`, case `"IconBox"`.
- **Manifest:** `design-system/products/kinshield/components/IconBox.json` (platforms iOS).
- **Screens:** 39 IconBoxes on 26 screens: 31 in a ListItem's lead (home, family statistics, family settings), 8 alone in a column (7 critical on the account pages, 1 neutral on the empty devices list). Tones: 29 brand, 7 critical, 3 neutral.

Where these disagree with this spec, or something looks off:
- The manifest gives `icon` no default. When a screen leaves it out, the Player draws `ic-solid-call`. Every screen sets it.
- The neutral tone's white at 50% is a literal in the Swift. The palette's `color.white.a50` is the same value, but the Swift does not use it.
- The brand fill is a ramp step (`color.brand.50`), not a semantic token, so it does not change with the theme the way `sem.*` tokens are meant to.
- The manifest's description says "as the lead of a feature row"; the critical tone is also used alone on the account pages.
- headless-design-system's old Py* JSX was not used.
