# Toast

Figma: `Pyffe - snackbar` (Success) in Pyffe `PBk4F1PFus8LNKwIQgOMdf`
Status: draft
Measured on: Pyffe only, 2026-12-15. Success: family management, device removed (`4894:159424`). Two lines: onboarding, verify, code resent (`7595:110646`). Critical: the paywall, restore failed (`7493:141481`). Neutral: Web Protection, connecting (`10092:168944`). Android: the Android DNS guide, code copied (`1465:107321`).

## What it is

A short message in a pill near the top of the screen, with Pyffe's mascot hanging off its left end. It says that something has happened ("Successfully removed device"), has failed ("Failed to restore"), or is under way ("Connecting your DNS..."). It needs no answer. vibeDesignTool calls this product KinShield; the pattern is the same.

It takes the place of the library's [Snackbar](../../../specs/components/Snackbar.md) in Pyffe: Pyffe's sits at the top, in a colour by tone, with the mascot. For a message that needs a decision, use Pyffe's [Dialog](Dialog.md). For a message that stays on the page, use the library's [Callout](../../../specs/components/Callout.md).

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| text | text | | (required) | |
| tone | enum | success, critical, neutral | success | (the snackbar's variant) |
| mascot | image | a mascot picture | mascot/check | (Pyffe-illus) |

The mascot goes with the tone on the screens: `mascot/check` with success, `mascot/fail` (or `mascot/no-internet` for a lost connection) with critical, `mascot/investigating` with neutral. The component does not choose it; the screen names it.

Emits: nothing. A tap on the toast does nothing.

Products may change: None. The manifest has no `overridable` keys.

Placement: at the top level of a screen, over everything else, with no scrim. The pill's top is 64 below the top of the screen, under the status bar. The same place on iOS and Android.

## Anatomy and values

From back to front, then from the start of the pill to its end:

- **Pill**: 20 from each side of the screen (353 wide), its top 64 from the top of the screen, at least 48 high. Fully round (`radius.circle`).
  - Fill and edge by `tone`, the edge 0.5 inside the pill:

    | Tone | Fill | Edge |
    |---|---|---|
    | success | `sem.surface.success` | `sem.border.success` |
    | critical | `sem.surface.critical` | `sem.border.critical` |
    | neutral | `sem.surface.primary` | `sem.border.base` |

  - No shadow.
- **Text**: `caption-l` regular, `sem.text.primary`, left-aligned. It starts 64 from the pill's left edge (84 from the screen's) and ends at least 16 from the pill's right edge, with 8 above and below. A text too long for one line wraps to two, and the pill grows taller.
- **Mascot**, in front of the pill: a 72 × 72 picture at 16 from the left of the screen and 37 from its top. That is 4 left of the pill and 27 above it, so the mascot stands on the pill's left end and rises above it. Pictures: `assets/mascot/check.png`, `assets/mascot/fail.png`, `assets/mascot/investigating.png`, `assets/mascot/no-internet.png`.

## States

- **Success** (14 screens): green. "Successfully removed device", "Plan upgraded successfully", "Number added to family blocklist".
- **Critical** (7 screens): red. "Failed to restore", "Something went wrong, try again!", "Your email is too short".
- **Neutral** (2 screens): white. "Connecting your DNS...".
- **Two lines**: "A new code has been sent, please check your email.", "You reached the limit code request. Please try again later."

No appearing or leaving motion is drawn, and no time on screen.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- A button in the toast (such as Undo or Retry).
- Text longer than two lines.
- How the toast comes and goes, and how long it stays.
- A toast over a sheet. Two such toasts (number already added, invalid number) were not built.
- Whether the mascot's place changes with a two-line pill. The Player keeps it at the same place, so it stands on the top half of a taller pill.
- Figma's other snackbar variants by name. The manifest names Success only; critical and neutral were read from their screens.
- Dark mode. The tokens above have dark values in Pyffe's dark file, but Pyffe has no dark design (decided by Hien, 2026-12-15).

## Examples

A device removed. Pyffe `family/devices@removed`, Figma `4894:159424`:

```
Toast tone=success mascot=mascot/check "Successfully removed device"
```

Restore failed, over the paywall. Pyffe `subscription/paywall@restore-failed`, Figma `7493:141481`:

```
Toast tone=critical mascot=mascot/fail "Failed to restore"
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`, `KSToast` (and `KSPicture` for the mascot). How the props reach it: `KinShieldNode`, case `"Toast"`.
- **Manifest:** `design-system/products/kinshield/components/Toast.json`.
- **Measurements:** the comment on `KSToast`; `docs/kinshield-plan.md` (Family management for the component, Subscription OWNER for `tone` critical, VPN for `tone` neutral, onboarding for two lines, all 2026-12-15). `docs/notes/kinshield-screens.md` has no entry for this component.
- **Screens:** 23 Toasts on 23 Pyffe screens (20 iOS, 3 Android). `tone`: success 14 (4 by default), critical 7, neutral 2. `mascot`: check 14, fail 6, investigating 2, no-internet 1.

Where these disagree with this spec:
- The manifest's description says "a green message pill". It is green only in the success tone; critical is red and neutral is white.
- The comment on `KSToast` says the text is "84 in": 84 from the screen's edge, 64 from the pill's. The code pads 64 inside the pill.
- The manifest names the Figma component `Pyffe - snackbar (Success)`; the pattern is not the library's Snackbar.
