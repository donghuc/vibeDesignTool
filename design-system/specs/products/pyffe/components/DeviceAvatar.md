# DeviceAvatar

Figma: `KS-device-ava` (also named `Pyffe-device-ava`) in Pyffe `PBk4F1PFus8LNKwIQgOMdf`. The manifest has no component key.
Status: draft
Measured on: Pyffe only, iOS screens. Size 72 in the family card of Home, Your family (`8367:150866`, 2026-12-14). Size 48 with a status badge in the same screen's alert card. Size 24 on Alerts, All devices (`4147:56305`, 2026-12-14). Size 56 and the critical and warning states on Family, Devices, not protected (`4894:161871`, 2026-12-15). None of Pyffe's 14 Android screens uses it.

## What it is

A device shown as its initials in a circle, with an optional status badge at the bottom right. Pyffe uses it for a family's devices: on its own in a row, overlapping in DeviceAvatars, and as the lead of AlertItem, DeviceRow and FilterChip. The product is called Pyffe here; vibeDesignTool calls it KinShield.

For a person, with a photo or initials, use the core [Avatar](../../../specs/components/Avatar.md). For several devices overlapping, use DeviceAvatars.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| initials | text | one to two letters | (required) | |
| size | enum | 72, 56, 48, 24 | 48 | |
| state | enum | safe, critical, warning, more | safe | |
| badge | icon | an icon name, such as `ic-solid-call` | none (safe), set by the state (critical, warning) | |

`more` is the "+N" count at the end of DeviceAvatars: `initials` then holds the count, such as "+2".

Emits: nothing of its own.

Products may change: nothing. The manifest has no `overridable` keys.

Placement: when avatars sit side by side on their own (not in DeviceAvatars), Pyffe's screens overlap them by 16 at size 56, each over the one before.

## Anatomy and values

- **Circle**: `size` across.
  - Fill by state:

    | State | Fill | Initials colour | Default badge | Badge fill |
    |---|---|---|---|---|
    | safe | `sem.surface.info` | `sem.text.link-active` | none | `sem.surface.info-alt` |
    | critical (not protected) | `sem.surface.critical` | `sem.text.critical` | `ic-solid-alert-circle` | `sem.surface.critical-alt` |
    | warning (needs action) | `sem.surface.warning` | `sem.text.warning` | `ic-solid-alert-triangle` | `sem.surface.warning-alt` |
    | more | `sem.surface.base` | `sem.text.secondary` | none | |

  - Ring, inside the circle's edge, `sem.border.white`: 2 at sizes 56 and 72, 1 at 48 and 24. The `more` circle has no ring.
- **Initials**: centred, one line.

  | Size | Text style |
  |---|---|
  | 72 | `body-l` semibold |
  | 56 | `body-l` medium |
  | 48 | `caption-l` medium |
  | 24 | `hint-m` semibold |
  | more, above 24 | `body-m` bold |
  | more, 24 | `hint-m` bold |

- **Badge** (`badge`, or the state's default): a 24 circle in the state's badge fill, with a 2 ring in `sem.border.outer-primary` (white) inside its edge, and the icon at 12 in `sem.icon.primary-inv` in the middle. Its top-left corner sits at (size − 20, size − 22) from the avatar's top-left: (28, 26) at size 48, (36, 34) at 56. It reaches 4 past the avatar's right edge and 2 past its bottom, and that overhang takes no space in the layout. An empty `badge` on a safe avatar draws no badge.

Dark mode: every value above is a token. Pyffe has no dark design, so no dark value was compared.

## States

- **Safe**: pale blue with blue initials. With a badge (an alert's kind: a call, a website) when one is given.
- **Critical**: pale red with red initials, and a red badge with an alert circle. The device is not protected.
- **Warning**: pale amber with amber initials, and an amber badge with an alert triangle. The device needs action.
- **More**: grey, no ring, the count in bold. Only at the end of DeviceAvatars.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- A badge at size 24 or 72. No screen draws one. At 24 the code would place it at (4, 2), over the avatar itself.
- A picture instead of initials.
- Sizes other than 72, 56, 48 and 24 (the code takes any number, with the rules above).
- Whether the 72 avatar's fill is `sem.surface.info` or `color.info.100`. Figma binds the family card's avatars to `color.info.100`; the code uses `sem.surface.info`. Both are `#dbe9fe` in Pyffe light.
- Pressed and selected states.
- Dark mode.

## Examples

Three devices in three states, overlapping. Pyffe `family/devices@not-protected`, Figma `4894:161871`:

```
Stack horizontal gap=-16, centred
  DeviceAvatar initials="HH" size=56 state=critical
  DeviceAvatar initials="IP" size=56 state=warning
  DeviceAvatar initials="HN" size=56 state=safe badge=ic-solid-call
text subheading-m semibold sem.text.critical "Not protected", 20 below
```

An alert's lead, inside AlertItem. Pyffe `home/home@family`, Figma `8367:150866`:

```
DeviceAvatar initials="AR" size=48 badge=ic-solid-call
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `KSDeviceAvatar` (and its `tone` table). How the props reach it: `KinShieldNode`, case `"DeviceAvatar"`.
- **Manifest:** `design-system/products/kinshield/components/DeviceAvatar.json`.
- **Screens:** 12 DeviceAvatars on 4 Pyffe screens (the Devices header row, all size 56: 4 safe with a call badge, 4 critical, 4 warning). Many more are drawn inside AlertItem (48), DeviceRow (48), FilterChip (24) and DeviceAvatars (72, 56, 24).
- **Notes:** `docs/notes/kinshield-screens.md` (Home OWNER, the family card and the alert card); `docs/kinshield-plan.md` (Family management: size 56 and the critical and warning tones).

Where these disagree with this spec:
- The manifest's description of `badge` says "an icon in a blue circle". The circle takes the state's colour: red for critical, amber for warning.
- The manifest does not say that critical and warning draw a badge when none is given. The code does.
- The manifest's `size` is an enum, but the code takes any number.
- Before 2026-12-15 the Player ignored `size` given as text ("56") and drew every avatar at 48 (`docs/kinshield-plan.md`, fixed).
