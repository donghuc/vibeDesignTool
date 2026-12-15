# AlertItem

Figma: `Pyffe-home-alert-card` row (a `ds-list-item` with `KS-device-ava` as its lead) in Pyffe `PBk4F1PFus8LNKwIQgOMdf`. The manifest has no component key.
Status: draft
Measured on: Pyffe only, iOS screens. With the chevron: the alert card of Home, Your family (`8367:150866`, 2026-12-14). Without it: Alerts, All devices (`4147:56305`, 2026-12-14). Dimmed: Alerts, Other devices locked (`7493:148672`, 2026-12-15).

## What it is

One alert about a device: what the family's device met (a scam call, a scam website), when and where, and what Pyffe did. It is a row in Figma's core list item, [ListItem](../../../specs/components/ListItem.md), with a [DeviceAvatar](DeviceAvatar.md) as its lead and the message under the row. The product is called Pyffe here; vibeDesignTool calls it KinShield.

Use it in the home alert card (several, with a Divider between them) and on the Alerts page (one per card, with a View details button). For a device in the family list, use DeviceRow. For a plain row, use ListItem.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| initials | text | the device's initials | (required) | |
| badge | icon | the alert's kind: `ic-solid-call`, `ic-solid-globe` | `ic-solid-call` | |
| title | text | the device's name | (required) | |
| time | text | "2m ago", "12/12/2026" | (required) | |
| device | text | where it happened: "This device", "Family" | none | |
| message | text | | none | |
| chevron | boolean | | true | |
| dim | boolean | | false | |

Emits:
- `tap`: a tap anywhere on the alert. Home's alerts emit it to open the alert. On the Alerts page the alert itself has no tap; its card's View details button opens it.

Products may change: nothing. The manifest has no `overridable` keys.

Placement: the alert has no padding of its own. Its card sets the space around it (SingleCard: 24 at the sides) and between alerts (16 on home, with a Divider between them).

## Anatomy and values

Top to bottom, 8 apart:

- **Row**: 48 high, side by side, 16 apart, centred on the row's height.
  - **Lead**: a DeviceAvatar, size 48, state safe, with `badge` (a 24 `sem.surface.info-alt` circle at its bottom right, the icon at 12 in `sem.icon.primary-inv`). The avatar is always safe: an alert has no critical or warning tone.
  - **Text**, 2 apart, filling the row:
    - Title: `body-m` regular, `sem.text.primary`, one line, cut with "…".
    - Under it, 8 apart, in `caption-s` regular `sem.text.tertiary`: the time (never cut), "•", then `device` (cut with "…"). An empty `device` leaves out the dot and the device.
  - **Chevron**: `ic-line-chevron-right` 16, `sem.icon.secondary`, at the end. Left out when `chevron` is false.
- **Message**: `body-m` regular, `sem.text.secondary`, wrapped onto as many lines as it needs. Left out when empty.
- **Dim**: the whole alert at 15% opacity.

Every colour is a token. Pyffe has no dark design.

## States

- **With chevron** (home): the alert opens on a tap.
- **Without chevron** (the Alerts page): the card's button opens it.
- **Dimmed**: the sample alert behind a locked card (the Basic plan), at 15%. Figma blurs it instead.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The blur Figma uses on the locked sample. The Player fades it; the blur's size was not read.
- A message cut to a set number of lines.
- An unread or new state.
- Pressed.
- Badge icons other than the call and the globe.
- Dark mode.

## Examples

The home alert card. Pyffe `home/home@family`, Figma `8367:150866`:

```
SingleCard shadow=soft
  AlertItem initials="AR" badge=ic-solid-call title="A really long device name will show like this" time="2m ago" device="This device" message="Blocked a scam call"
  Divider
  AlertItem initials="TT" badge=ic-solid-call title="Tien's iPhone" time="1h ago" device="This device" message="Blocked a fake bank message"
  Divider
  AlertItem initials="E" badge=ic-solid-call title="Emma's iPad" time="3h ago" device="Family" message="Blocked a suspicious link"
  action: Button type=Secondary size=L "See all" fullWidth
```

One alert on the Alerts page. Pyffe `alerts/alerts@all`, Figma `4147:56305`:

```
SingleCard shadow=soft gap=spacing.12
  AlertItem initials="IP" badge=ic-solid-globe title="A really long device name will show like this" time="2m ago" device="This device" message="A scam website was blocked in Safari before it opened." chevron=false
  Button type=Secondary size=S "View details"
```

The copy is sample data: Figma shows placeholders ("%s ago", "Demo content for alert").

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `KSAlertItem`, with `KSDeviceAvatar` as its lead. How the props reach it: `KinShieldNode`, case `"AlertItem"`, which also applies `dim` as 15% opacity. The tap is attached to the whole node by `ScreenRenderer.swift`.
- **Manifest:** `design-system/products/kinshield/components/AlertItem.json`.
- **Screens:** 88 AlertItems on 33 Pyffe screens: 66 on 22 home screens (three each, with the chevron and the tap), 22 on 11 Alerts screens (no chevron), 2 of them dimmed.
- **Notes:** `docs/notes/kinshield-screens.md`, Home OWNER, "Alerts": each alert 80 high, gap 8; the list item 48 high; the title in `body-m` 16; the time line in `caption-s` 12 tertiary, 8 apart; the message in `body-m` secondary.

Where these disagree with this spec:
- Figma builds the row from the core `ds-list-item`. The Player draws it with its own view, not with ListItem, so ListItem's spacing rules (its trail spacing, its divider) do not apply here.
- The prop names can mislead: `title` holds the device's name and `device` holds where it happened ("This device", "Family"), as the manifest's description of `device` says. The screens' data keys are the other way round (`device` feeds `title`, `where` feeds `device`).
- The manifest gives `dim` as "faded to 15%". That is the Player's stand-in; Figma blurs the sample.
