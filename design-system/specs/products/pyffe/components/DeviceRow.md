# DeviceRow

Figma: `KS_single_card` with a `ds-list-item` (family devices) in Pyffe `PBk4F1PFus8LNKwIQgOMdf`. The manifest has no component key.
Status: draft
Measured on: Pyffe only, iOS screens, 2026-12-15. Safe: Family, Devices (`2355:349306`). The "This device" tag: Family, Devices, only this device (`4894:155327`). Critical and warning: Family, Devices, not protected (`4894:161871`).

## What it is

One device in a family's device list: its avatar, an optional tag such as "This device", its name and its protection status, and a button to remove it. It goes inside a SingleCard, one device per card. The product is called Pyffe here; vibeDesignTool calls it KinShield.

In Figma it is a core [ListItem](../../../specs/components/ListItem.md) with a [DeviceAvatar](DeviceAvatar.md) lead, a [Badge](../../../specs/components/Badge.md) as the tag and a round [Button](../../../specs/components/Button.md) as the trail. For an alert about a device, use AlertItem.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| initials | text | the device's initials | (required) | |
| name | text | | (required) | |
| status | text | "Protected", "Not protected", "Need action" | (required) | |
| state | enum | safe, critical, warning | safe | |
| tag | text | "This device" | none | |

Emits:
- `remove`: a tap on the trash button. Every screen emits it to ask whether to remove the device.

Products may change: nothing. The manifest has no `overridable` keys.

Placement: inside a SingleCard, which Pyffe's screens give 20 above (`paddingTop` `spacing.20`) and 24 at the sides and below. Under the row the card can hold a Callout and an action button.

## Anatomy and values

Side by side, 16 apart, centred on the row's height:

- **Lead**: a DeviceAvatar, size 48, in `state`. It has no badge when safe. When critical or warning it carries the state's badge (a red alert circle or an amber alert triangle).
- **Text**, 2 apart, filling the row:
  - **Tag** (when `tag` is set): 20 high, 8 inside at the sides, fill `sem.surface.active`, corners `radius.4`. The text is `caption-s` semibold, `sem.accent.brand.base`, one line.
  - **Name**: `body-m` medium, `sem.text.primary`, one line, cut with "…", with 2 above and 2 below it (a 28-high line).
  - **Status**: `caption-m` regular, `sem.text.tertiary`, one line, cut with "…".
- **Remove button**: at the end, a 32 circle in `comp.button.secondary.fill` with `ic-solid-trash` 16 in `sem.icon.primary`.

The row is 48 high without a tag and 70 high with one. The status text does not change colour with the state; only the avatar does.

Every colour is a token. Pyffe has no dark design.

## States

- **Safe**: pale blue avatar, no badge. Status "Protected".
- **Critical**: pale red avatar with the red badge. Status "Not protected".
- **Warning**: pale amber avatar with the amber badge. Status "Need action".
- **This device**: the tag above the name.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The remove button's pressed state, and a row without it (a member who may not remove devices).
- Tags other than "This device".
- A name or status too long for one line, against Figma (the Player cuts both).
- Pressed state of the whole row.
- Dark mode.

## Examples

A device that lost protection. Pyffe `family/devices@not-protected`, Figma `4894:161871`:

```
SingleCard paddingTop=spacing.20 gap=spacing.16
  DeviceRow initials="HH" name="Hanh H" status="Not protected" state=critical
  action: Button type=Secondary size=L "Reactivate" fullWidth
```

The device the user is holding. Pyffe `family/devices@this-device`, Figma `4894:155327`:

```
SingleCard paddingTop=spacing.20 gap=spacing.16
  DeviceRow initials="DN" name="Tien's iPhone" status="Protected" tag="This device"
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `KSDeviceRow`, with `KSDeviceAvatar` as its lead. How the props reach it: `KinShieldNode`, case `"DeviceRow"`.
- **Manifest:** `design-system/products/kinshield/components/DeviceRow.json`.
- **Screens:** 26 DeviceRows on 10 Pyffe screens (the Devices screens): 20 safe, 3 critical, 3 warning; 2 with the "This device" tag. All 26 emit `remove`.
- **Notes:** `docs/kinshield-plan.md`, Family management.

Where these disagree with this spec:
- The code comment says the tag is "ds-badge Label, Brand". The core Badge spec measured only KinSense's badges, and this tag's values (`radius.4`, 20 high, `sem.surface.active`, `caption-s` semibold) are Pyffe's as the code draws them, not read from `ds-badge`.
- The remove button is drawn by DeviceRow's own code, not by the core Button. Its fill is `comp.button.secondary.fill`, the token Pyffe's Button override uses for Secondary, and it is as big as a Button size S icon-only (a 32 circle). But its icon is 16, where the Button spec gives 20 at size S, and its icon colour is `sem.icon.primary`. Which is right for `ds-button` was not read.
