# Callout

Figma: `ds-callout` (Style=Neutral, Title=False) in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (the manifest has no component key)
Status: draft
Measured on: KinShield only, built 2026-12-14. Neutral: Home, owner with a device that needs setup (`10519:202534`) and Home, member whose plan has expired (`4147:198734`), both 2026-12-14. The manifest says Warning and Critical were built the same day, but names no frame for them; they are used on screens built 2026-12-15: the Devices list (`4894:161871`) and Alerts (`7493:148962`, `8429:152700`). KinSense does not use this component.

## What it is

A short note in a lightly tinted box, with an icon before it: a fact the person should know (neutral), something not finished (warning), or something that stopped working (critical). It has no title and no buttons so far.

For a message that comes and goes after an action, use Snackbar. For a decision the person must make, use Modal.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| text | text | | none | |
| style | enum | neutral, warning, critical | neutral | Style (Neutral, Warning, Critical) |
| icon | icon | an icon name | ic-line-info-circle | |

`icon` applies to neutral only. Warning and critical always show `ic-line-alert-triangle`.

Emits: none.

Products may change: none.

Placement:
- The callout takes the full width of its parent and is as tall as its text.

## Anatomy and values

- **Box**: full width.
  - Fill: neutral `sem.surface.alpha`, warning `sem.surface.warning`, critical `sem.surface.critical`.
  - Corners `radius.8`.
  - 10 above and below the content, 12 at the sides. With one line of text the box is 40 high.
- **Icon**: 20, at the top left.
  - neutral: the `icon` prop, `sem.icon.secondary`.
  - warning: `ic-line-alert-triangle`, `sem.icon.warning`.
  - critical: `ic-line-alert-triangle`, `sem.icon.critical`.
- **Text**: 8 after the icon, taking the rest of the width. `caption-l` regular, `sem.text.primary`. It wraps onto as many lines as it needs. Its first line is level with the icon (both are 20 high).

## States

- **Neutral**: grey box, info icon in the secondary icon colour.
- **Warning**: amber box, triangle icon in the warning colour.
- **Critical**: red box, triangle icon in the critical colour.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Title=True: a callout with a title.
- Buttons or a link in the callout.
- A close button.
- Any other Style that `ds-callout` has in Figma.
- Whether warning and critical take their triangle from Figma's component or only from the instances read. The Player gives them no other icon.
- Where Warning and Critical were read. The manifest names only Style=Neutral as its Figma source; the code does not name a frame for the other two. They appear only on screens built 2026-12-15 and were seen only with KinShield's token values.
- The text's colour in warning and critical. The Player keeps `sem.text.primary`.
- Dark mode against Figma. The tokens above have dark values, but no dark design was compared.

## Examples

A setup note under the device's name. KinShield `home/home@device`, Figma `10519:202534`:

```
column, 24 apart
  column, 4 apart
    text subheading-m semibold sem.text.primary "This device"
    row, 8 apart: text caption-m regular sem.text.secondary "Family: …", Image badge/subscription-paid 18 × 18
  Callout "2 protections need to be enabled"
```

A device that is not set up. KinShield `family/devices@not-protected`, Figma `4894:161871`:

```
SingleCard paddingTop=spacing.20 gap=spacing.16
  DeviceRow initials="HN" name="Iphone" status="Need action" state=warning
  Callout style=warning "Protection setup is not complete. Set it up now to start protecting this device."
  action: Button type=Secondary size=L "Set up" fullWidth
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `DSCallout`. It is a Headless component, but its view lives in the KinShield file because it was built for KinShield. How the props reach it: `ScreenRenderer.swift`, case `"Callout"`.
- **Manifest:** `design-system/systems/headless/components/Callout.json`.
- **Screens:** 16 Callouts on 16 KinShield screens (8 neutral, 6 warning, 2 critical). None on KinSense.

Where these disagree with this spec:
- `DSCallout`'s comment says 8 above and below. The code adds 2 more on each side, so the box has 10 above and below. This spec follows the code. Which one Figma has is to be checked.
- The `icon` prop does nothing on warning and critical: the Player always draws `ic-line-alert-triangle` there. It stays in Props because it works on neutral.
- The manifest does not mark `text` as required. Without it the Player draws an empty box.
- On the View by sheets (`family/view-by@all`, `@device`) a Callout stands in for what Figma draws as a plain line with an info icon. Those screens are not a source for this spec.
- headless-design-system's old Callout has radius 12 (plan, section 4, C6). This spec follows this repo: radius 8.
