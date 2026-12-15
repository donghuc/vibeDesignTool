# DeviceAvatars

Figma: `KS-device_perview` in Pyffe `PBk4F1PFus8LNKwIQgOMdf`. The manifest has no component key.
Status: draft
Measured on: Pyffe only, iOS screens. Size 72 in the family card of Home, Your family (`8367:150866`, 2026-12-14). Size 56 on the Statistic and Devices screens (Family, Statistic, all devices `1989:195517`, 2026-12-15). Size 24 on Settings, Account information (`1490:96535`, 2026-12-15). State critical on Home, Plan expired (`7493:134373`, 2026-12-15).

## What it is

A family's devices as a row of overlapping DeviceAvatars, then a "+N" count for the ones not shown. It sums up a family at the top of home, of the family pages and of the account page. The product is called Pyffe here; vibeDesignTool calls it KinShield.

For one device, use DeviceAvatar. For a device with its name and status, use DeviceRow.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| initials | text | the devices' initials, comma-separated ("TT, TT, E, TT") | (required) | |
| more | text | the count after them, such as "+2" | none | |
| size | enum | 72, 56, 24 | 72 | |
| state | enum | safe, critical | safe | |

Emits: nothing of its own.

Products may change: nothing. The manifest has no `overridable` keys.

Placement: centred in a column at sizes 72 and 56. At 24 (the account page) it sits in a row with other content, centred on the row's height.

## Anatomy and values

- **Avatars**: one [DeviceAvatar](DeviceAvatar.md) per initial, in order, all at `size` and all in `state`. No badge is given, so a safe avatar has none.
- **Count**: when `more` is set, one more DeviceAvatar in state `more` with the count as its text (grey, no ring, bold).
- **Overlap**: each avatar sits over the one before it.

  | Size | Overlap |
  |---|---|
  | 72 | 24 |
  | 56 | 16 |
  | 24 | 8 |

  The code takes a third of the size for any size but 56.
- **State critical**: every avatar is pale red with red initials and carries the critical badge (a red circle with `ic-solid-alert-circle`), as DeviceAvatar draws it. Each badge reaches 4 past its avatar's right edge, where the next avatar is drawn over it, so only the last avatar's badge shows in full when there is no count. The count stays grey.

Colours are DeviceAvatar's tokens. Pyffe has no dark design.

## States

- **Safe**: pale blue avatars with blue initials.
- **Critical**: the family's plan has expired. Pale red avatars with red initials, each with its red badge.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Whether Figma draws a badge on every avatar in the critical state, and how the overlap hides it. The badges come from DeviceAvatar's code, and the Home, Plan expired screen was not compared badge by badge.
- How many avatars show before the count. Every screen gives four initials or fewer; nothing in the component limits them.
- A warning state for the whole row.
- Size 48.
- Dark mode.

## Examples

The family at the top of home. Pyffe `home/home@family`, Figma `8367:150866`:

```
DeviceAvatars initials="TT, TT, E, TT" more="+2" size=72
text heading-s semibold sem.text.link-active "6 devices protected", centred, 32 below
```

The family on the account page. Pyffe `settings/account@info`, Figma `1490:96535`:

```
DeviceAvatars initials="HN, HN" more="+5" size=24
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `KSDeviceAvatars`, which draws `KSDeviceAvatar`s. How the props reach it: `KinShieldNode`, case `"DeviceAvatars"`.
- **Manifest:** `design-system/products/kinshield/components/DeviceAvatars.json`.
- **Screens:** 23 DeviceAvatars on 23 Pyffe screens: size 56 on 12 (family Statistic and Devices), 72 on 9 (home), 24 on 2 (the account page and its sign-out sheet). One sets state critical.
- **Notes:** `docs/notes/kinshield-screens.md`, Home OWNER: avatars 72, overlap −24, the "+2" in bold 16 `sem.text.secondary` on `sem.surface.base` with no ring.

Where these disagree with this spec:
- The code comment says the avatars overlap "by 24". That holds at 72 only: 56 overlaps by 16 and 24 by 8.
- The manifest does not say that critical avatars carry a badge. The code draws one on each, because DeviceAvatar gives critical a badge when none is set.
