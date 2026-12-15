# Modal

Figma: `ds-modal` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `f34ace40f64cf5d626944f3d6693b790cf340f66`)
Status: draft
Measured on: KinSense only. Dialog and Dialog-Simple: Remove member (`25944:136168`) and Edit nickname (`25938:133119`), 2026-12-04. A dialog with a title: the paywall's three notices (`27607:166066`, `27607:166347`, `27607:166627`), 2026-12-07. Paragraphs, semibold parts and links in the text: "You have been logged out" (`24897:71093`) and "Replace all data?" (`24777:101580`), 2026-12-08. Loading: Set name / Saving (`24052:85375`), 2026-12-07, by eye. KinShield does not use this component; its dialogs are its own `Dialog`.

## What it is

A box in the middle of the screen over a scrim, for a short decision or notice: confirm a deletion, edit one name, tell the person why something cannot be done. It comes in three builds:
- **Dialog**: either a title with a text, or the screen's own content (such as one input).
- **Dialog-Simple**: one text, no title.
- **Loading**: a small box with a ring, while something is being saved or sent.

For a menu, a picker or a form longer than one field, use Sheet type=modal. For a message that needs no answer, use Snackbar.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| type | enum | dialog, dialog-simple, loading | dialog | Type (Dialog, Dialog-Simple, Loading) |
| title | text | | none | |
| text | text | | none | Text Desc |
| buttonsVertical | boolean | | false | Button Vertical, on the dock inside |
| children | slot | any | | Slot Content |
| buttons | slot | Button | none | |

`title`, `text`, `buttonsVertical`, `children` and `buttons` apply to dialog and dialog-simple. Loading takes none of them.

`children` applies to a dialog with no `title`. With a `title`, the box shows the title and the text, and the children are not drawn. Without a `title`, a dialog shows its children and not the text. A dialog-simple shows the text.

In `text`:
- a line break starts a new paragraph;
- `**…**` is a semibold part, in `sem.text.primary`;
- `[[…]]` is a link (see Anatomy for its colour). The links on the screens are also inside `**…**`, so they are semibold too.

Emits:
- `tapScrim`: a tap on the scrim, outside the box. A screen that names nothing closes the dialog ("dismiss"). KinSense screens name "cancel", "dismiss" or "back". Loading emits nothing.

The buttons emit their own taps.

Products may change: None. The manifest has no `overridable` keys, and no product sets any.

Placement:
- At the top level of a screen only. It sits over everything else on the screen, its scrim included.
- The box is centred top to bottom and side to side.

## Anatomy and values

### Dialog and Dialog-Simple

From back to front, then top to bottom:

- **Scrim**: fills the whole screen, `sem.surface.scrim`.
- **Box**: 24 from the sides of the screen (345 wide on a 393-wide screen), centred top to bottom, at least 24 from the top and bottom.
  - Fill `sem.surface.cont`.
  - Corners `radius.16`.
  - No stroke and no shadow.
- **Text part**: one of the forms below.
  - *Dialog-Simple* (no title): the text in `body-l` regular, `sem.text.secondary`, left-aligned, wrapping. 24 above, 24 at the sides. Paragraphs 8 apart.
  - *Title and text*: the title in `heading-m` semibold, `sem.text.primary`, left-aligned, wrapping. Then 8, then the text in `body-m` regular, `sem.text.secondary`. Paragraphs 8 apart. 24 above, 24 at the sides. A title with no text is drawn alone.
  - *Content* (dialog, no title): the children in a column, 20 apart, each as wide as the box less the sides. 20 above, 24 at the sides.
  - Semibold parts of the text are `sem.text.primary`. Links are literal `#91bf35`, which has no token (see Not measured yet).
- **Buttons**: a ButtonDock (see its spec), 12 apart.
  - Side by side by default. Each button on the screens is `fullWidth`, so they share the row equally.
  - With `buttonsVertical`, one under another, each as wide as the box less the sides.
  - Under a text part (dialog-simple, or title and text): 24 above, 24 at the sides, 24 below.
  - Under content: 20 above, 24 at the sides, 20 below.
- **Height**: the box is as tall as its parts.

### Loading

- **Scrim**: as above.
- **Box**: 100 × 100, centred on the screen, fill `sem.surface.tertiary`, corners `radius.16`.
- **Ring**: 44 across, centred in the box, a 4-wide line.
  - The track is a full circle in `sem.accent.brand.subtlest`.
  - Over it, 30% of the circle in `sem.accent.brand.base`, with round ends, starting at the top and running clockwise.

## States

- **Dialog-Simple, buttons side by side**: a confirmation with Cancel and a Critical or Primary button. Remove member, delete a place.
- **Dialog-Simple, one button**: a notice with "I understand". Link expired, feedback sent too recently.
- **Dialog-Simple, buttons one under another**: account required, server error, log out.
- **Dialog with a title and a text, buttons one under another**: the paywall's notices, "You have been logged out", "Turn off this permission?".
- **Dialog with a title only, no buttons**: a stand-in for the system's sign-in sheet (Apple sign-in, Android sign-in, the store's purchase confirmation).
- **Dialog with content**: an input, with Cancel and Save side by side. Edit nickname, edit family name, edit place name (each empty, current and edited).
- **Loading**: saving, sending, joining, switching. The ring does not turn.
- **Appearing (dialog)**: in a played prototype the box fades in and grows from 94% to full size, and the scrim fades in, over 0.2 s, easing out. It fades out when it goes. This is the Player's choice, not read from Figma.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Type=Promotional.
- The image in the dialog.
- The close button.
- A box taller than the screen (how it scrolls).
- A dialog with neither text nor buttons except the title-only stand-ins above. With no buttons, the Player keeps the dock's space under the title (24 + 24); this was not compared with Figma.
- The link colour's token. The Player uses literal `#91bf35`, which is KinSense's brand green (`sem.text.brand` on KinSense). It would stay green on any other product. It is most likely KinSense's choice, not the library's.
- The button shape. All 73 buttons in KinSense's modals are size L or XL with a `radius.16` override set on the Button in the screen file. Whether `ds-modal` holds buttons with radius 16, or KinSense does, was not read.
- The Loading box and ring against Figma. They were measured by eye, and the ring's turning is not drawn.
- Dark mode against Figma. The tokens above have dark values in Pyffe's tokens; KinSense has no dark token file, and no dark design was compared.
- Whether `sem.surface.cont` (the box) is the library's fill or KinSense's. It is white in KinSense and Pyffe light.

## Examples

Remove a member. KinSense `family/family-details@remove-member`, Figma `25944:136168`:

```
Modal type=dialog-simple text="Remove Leisure hen from your family?" tapScrim=cancel
  buttons: Button type=Secondary size=L "Cancel" fullWidth, Button type=Critical size=L "Delete" fullWidth, side by side
```

Edit a nickname. KinSense `family/family-details@edit-nickname`, Figma `25938:133119`:

```
Modal type=dialog tapScrim=cancel
  InputInline size=L filled value="Grumpy hawk" focus clear
  buttons: Button type=Secondary size=L "Cancel" fullWidth, Button type=Primary size=L "Save" fullWidth, side by side
```

Logged out, with a title, two paragraphs, semibold parts and a link. KinSense `onboarding/welcome@data-replaced`, Figma `24897:71093`:

```
Modal type=dialog title="You have been logged out" buttonsVertical tapScrim=dismiss
  text "The data linked to **casanova@gmail.com** has been replaced by another device using the same email address.\nIf you need help, please contact us at **[[support@getkinsense.com]]**."
  buttons: Button type=Primary-Alt size=L "Contact KinSense" fullWidth, Button type=Secondary size=L "Close" fullWidth, one under another
```

In this screen the Contact button also has its own fill and label colours, as literals (`#191a16`, `#f9faf8`).

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSModal` for Dialog and Dialog-Simple, `DSLoading` for Loading, and `DSButtonDock` for the buttons. How the props reach them: `ScreenRenderer.swift`, cases `"Modal" where type == "Loading"` and `"Modal"`. The text's `**…**` and `[[…]]`: `richText` in `ScreenRenderer.swift`.
- **Manifest:** `design-system/systems/headless/components/Modal.json`.
- **Screens:** 56 Modals on KinSense screens: 21 Dialog-Simple, 24 Dialog (12 with content, 9 with a title and a text, 3 with a title only), 11 Loading. None on KinShield.

Where these disagree with this spec:
- The manifest's note lists Loading as not built, then describes how it is built. The code and 11 KinSense screens draw it. The first half of the note is stale.
- The comment on `DSModal` lists the title as not built. The code draws it, and 12 KinSense screens use it. The comment is stale.
- The manifest's description says "Dialog shows its children". With a `title`, a dialog shows the title and the text instead, and its children are not drawn. Without a `title`, a dialog's `text` is not drawn.
- With a `title`, dialog and dialog-simple draw the same: the code treats any modal with a title as the title-and-text form.
- The manifest has no Figma property for `title`, `buttonsVertical` or `buttons`. `buttonsVertical` is the dock's Button Vertical, per the code's comment.
- headless-design-system's old JSX was not compared for this spec.
