# Step

Figma: `step (permission guide)` in file "Pyffe" `PBk4F1PFus8LNKwIQgOMdf`. No component key in the manifest.
Status: draft
Measured on: Pyffe only, 2026-12-15. iOS guides: Call Blocking & Identification (`permission/guide@call-blocking`, `1465:94316`), Live Caller ID Lookup (`permission/guide@caller-id`, `7493:129223`), Safari (`1465:96483`), Notifications (`1465:96162`). Android guides: Call Logs (`permission/guide@android-call-logs`, `1465:108238`) and nine more under `1465:*`, six of them greyed out in Figma and rebuilt with the overlay divided out.

## What it is

One numbered step of a permission guide ("How to enable … permission"): a number in a circle, the instruction, an optional note, and under it a screenshot of the system screen. In the instruction, the words to tap are in blue, and an app can be shown by its icon in the line. (vibeDesignTool calls the product KinShield.)

For the progress of a setup sheet, use StepDots. For a plain list of points, use BulletList.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| number | text | "1", "2" … | (required) | |
| text | text | the instruction, with the markup below | (required) | |
| note | text | | none | |
| children | slot | Image (a screenshot), or a row | none | |

The `text` markup:
- `[[words]]`: the words to tap or look for. Drawn in medium weight and `sem.text.link-active`. They are not tappable.
- `<app/name>`: an app's icon in the line, 18 × 18, sitting 3 below the text's baseline. The picture is `assets/app/<name>.png`. The six that exist: `assets/app/settings.png`, `assets/app/apps.png`, `assets/app/phone.png`, `assets/app/safari.png`, `assets/app/notifications.png`, `assets/app/kinshield.png`. A name with no picture draws nothing.
- A line break in the text starts a new line.
- Everything else is plain text.

Emits: none.

Products may change: none.

Placement:
- Steps sit 20 apart (`spacing.20`) in a column inside a PageSheet, under the guide's heading (`subheading-m` semibold). On Android a line of small print sits between them: "The screenshots are for reference only. Actual screens may vary depending on your Android device and version."
- The last step is usually "Go back to KinShield", with no screenshot.

## Anatomy and values

Left to right, top-aligned:

- **Number**: a 24 × 24 circle filled `sem.surface.alpha`. The number in the middle, `caption-s` semibold, `sem.text.secondary`.
- **Column**: 16 after the circle, taking the width left over (313 on a 393-wide screen in a PageSheet).
  - *Text*: `caption-l` regular, `sem.text.primary`, wrapping. 2 above it, so its first 20-high line is centred on the circle. Tap words and app icons as in Props.
  - *Note* (when there is one): 4 under the text. `caption-s` regular, `sem.text.tertiary`, wrapping.
  - *Children*: 16 under the text (or the note).
    - A screenshot: an Image as wide as the column (313) at its own height (162 to 189 in the screens). The card around the screenshot, its corners and its edge are part of the picture. iOS pictures: `assets/permission/call-blocking-1.png`, `caller-id-1.png`, `safari-1.png`, `notifications-1.png` and their `-2`. Android: `assets/permission/android-<permission>-1.png` and `-2`.
    - Or a row: on the Android DNS guide, the DNS address in `caption-l` regular `sem.text.primary` with a Button type=Outline-Primary size=XS "Copy" at the end, 8 apart, 8 above.

## States

- **Text only**: the open, enter and go-back steps.
- **Text with an app icon**: iOS steps that name an app ("Open <settings icon> Settings").
- **Text with a screenshot**: the step where the person finds and turns on the permission, usually two per guide.
- **Text, note and screenshot**: Call Blocking's step 5, with the note "Not all items will be together, scroll down to check the entire list and enable all KinShield items."
- **Android**: the same step. The Android guides use no app icons; their screenshots are the `android-` pictures.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The `step (permission guide)` component's properties in Figma (Figma has Eng and VN variants on the left of the page, not built).
- A done or checked step. Steps have no state of their own.
- The iOS DNS profile steps, not built.
- App icons for Android. None of the Android guides use them, and no Android icon pictures exist.
- Dark mode. Pyffe has no dark design (Hien, 2026-12-15: skip). The tokens above have dark values that nobody has compared, and the app icons and screenshots have no dark pictures (the Player would use `<name>-dark` if there were one).

## Examples

Call Blocking & Identification. Pyffe `permission/guide@call-blocking`, Figma `1465:94316`:

```
text subheading-m semibold sem.text.primary "How to enable Call Blocking & Identification permission"
column, 20 apart
  Step number="1" text="Open <app/settings> [[Settings]]"
  Step number="2" text="Enter <app/apps> [[Apps]]"
  Step number="3" text="Scroll down and enter <app/phone> [[Phone]]"
  Step number="4" text="Scroll down and enter\n[[Call Blocking & Identification]]"
    Image assets/permission/call-blocking-1.png 313 × 179
  Step number="5" text="Turn on all [[KinShield]]" note="Not all items will be together, scroll down to check the entire list and enable all KinShield items."
    Image assets/permission/call-blocking-2.png 313 × 169
  Step number="6" text="Go back to KinShield"
buttons: Button type=Primary size=XL "Open settings" fullWidth
```

Call Logs on Android. Pyffe `permission/guide@android-call-logs`, Figma `1465:108238`:

```
column, 20 apart
  Step number="1" text="Open [[App settings]]"
  Step number="2" text="Enter [[Permission]]"
  Step number="3" text="Under [[Not allowed]] enter [[Call logs]]"
    Image assets/permission/android-call-logs-1.png 313 × 179
  Step number="4" text="Select [[Allow]]"
    Image assets/permission/android-call-logs-2.png 313 × 179
  Step number="5" text="Go back to KinShield"
```

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSStep` (the markup is read in its `line`). How the props reach it: `KinShieldNode`, case `"Step"`. App icons are loaded by `loadProductImage` in `Components.swift`, from `images/<name>` in the product folder.
- **Manifest:** `design-system/products/kinshield/components/Step.json` (platforms iOS and Android).
- **Screens:** 75 Steps on 14 guide screens in `permission/` (4 iOS, 10 Android). 30 have children: 28 screenshots and 2 DNS rows. One has a note. 14 app icons, all on iOS.
- **Pictures:** `design-system/products/kinshield/images/app/` (6) and `images/permission/` (24), published as `assets/app/` and `assets/permission/`.

Where these disagree with this spec, or something looks off:
- The manifest says the app icon comes from `images/app/`. In the Player the name between `<` and `>` is any picture path under `images/`; every screen happens to use `app/…`.
- The tap words use `sem.text.link-active`. Other blue words on Pyffe screens (the small print on the Web Protection sheet) use `sem.text.info`. Not checked against Figma which is right for the guide.
- Figma numbers the Caller ID steps 1, 2, 2, 3, 4, 5; the screen numbers them 1 to 6 (the screen file's note).
- The Caller ID screen has two spaces in "Turn on  [[KinShield - Identify Call]]".
- headless-design-system's old Py* JSX was not used.
