# InputVerify

Figma: `ds-input-verify` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `041dfc668f1520de03775d514d7dadea42c39a1b`)
Status: draft
Measured on: the component set (cells, fill, radius, the invalid edge) and KinSense's Join family frames, 2026-12-04 (`25944:141307`, `25944:141315`, `24099:40666`). The focused cell's edge and the wrapping hint: KinShield's verify-email screens (Figma file Pyffe `PBk4F1PFus8LNKwIQgOMdf`: `7911:20860`, `7595:111945`), 2026-12-15. KinSense draws this component in its own underlined look (Products may change); KinShield draws the library's boxes.

## What it is

A code input with one cell per character, for a one-time code sent by email or a family's invite code. The hint line under the cells explains an error or what to do.

For a value that is not a fixed-length code, use InputInline.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| value | text | the characters typed so far | empty | |
| length | number | | 6 | |
| state | enum | empty, typing, filled, invalid | empty | State (Empty, Typing-Show, Filled-Show, Invalid) |
| focus | boolean | | false | Focus |
| hint | text | | none | Text Hint |

Only `invalid` changes the drawing. Empty, typing and filled follow from `value`: each character fills the next cell.

Emits:
- `complete`: in a played prototype, when the last cell is filled.

Products may change:
- `cell`: `box` (the library) or `underline`. KinSense sets `underline` for every instance, as a product-wide override. KinSense's underlined look belongs to its product layer, not to the library values below: no fill and no corners, `spacing.12` between cells, and a 1.5 line under each cell, centred on its bottom edge. The line is `sem.border.bolder`; the cell waiting for a character has it in `sem.border.brand`; when invalid, every cell has it in `sem.border.critical-alt`.
- `valueColor`: the characters' colour. No product sets it.

Placement: nothing special.

## Anatomy and values

From the top:

- **Cells**: one per character, `length` of them, in a row across the full width. All cells are the same width; they share what the gaps leave.
  - Each cell is 54 high.
  - **Character**: centred in its cell, `heading-m` bold, `sem.text.primary` (products may change it with `valueColor`).
  - **Box** (the library, `cell` box):
    - `spacing.8` between cells.
    - Fill black at 3% (literal `#000000` at 3%, no token in the code), corners `radius.8`, no edge.
    - With `focus`, the cell waiting for the next character has a 1.5 `sem.border.active` edge, inside the cell. Measured on KinShield, not on the library (see Not measured yet).
- **Hint**: when `hint` is given, `spacing.12` under the cells, full width. `caption-s` regular, `sem.text.tertiary`, centred, wrapping onto more lines when long.

## States

- **Empty**: no characters. With `focus`, the first cell is marked (box: the 1.5 `sem.border.active` edge).
- **Typing**: some characters; with `focus` the next empty cell is marked.
- **Filled**: every cell has a character. No cell is marked.
- **Invalid**:
  - Box: every cell gets a 1 `sem.border.critical` edge, inside the cell. The fill stays.
  - The hint is in `sem.text.critical`.
  - No cell is marked, even with `focus`.
  - KinShield shows it with empty cells and a two-line hint ("You've entered the wrong code 3 times. Please double-check your code or request a new one.").
- **Typing (played)**: in a played prototype an unseen text field takes the keys, the characters are made upper case, and the cells show them. The Player does this; it is not read from Figma.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Hidden characters (the Typing-Hide and Filled-Hide states).
- The validating states and Invalid-Disabled.
- The library's own focused cell. The 1.5 `sem.border.active` edge was read on KinShield's frames, so it may be Pyffe's choice.
- The token for the box fill. The Player uses black at 3% as a literal. That is the value of `sem.surface.alpha` and `comp.input.fill` in KinShield (Pyffe) light, but no Figma binding was read.
- Lengths other than 6.
- Dark mode against Figma.

## Examples

Verify your email, a wrong code three times. KinShield `onboarding/verify@too-many`, Figma `7595:111945`:

```
text body-m sem.text.secondary "Enter the code we sent to abc***@email.com", centred
InputVerify length=6 value="" state=invalid hint="You've entered the wrong code 3 times. Please double-check your code or request a new one.", spacing.24 below the text
Button type=Ghost-Primary size=XS "Resend in 0:30", faded to 0.3 on the screen, spacing.24 below
```

Join family, two letters typed. KinSense `onboarding/join-family@code-partial`, Figma `25944:141315` (KinSense's `cell` underline):

```
InputVerify value="LH" state=typing focus
```

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSInputVerify`. How the props reach it: `ScreenRenderer.swift`, case `"InputVerify"`.
- **Manifest:** `design-system/systems/headless/components/InputVerify.json`.
- **Product override:** `design-system/products/kinsense/overrides/components.json`, `InputVerify.cell` = `underline`.
- **Screens:** 15 InputVerifys on KinSense screens (Join family, email verify) and 7 on KinShield screens (verify email).

Where these disagree with this spec:
- The manifest's note says "The library look of a focused cell was not read". The code now draws one, read on KinShield's frames (2026-12-15). The note is out of date, but the library's own value is still not read.
- The manifest's `state` values are Figma's spellings; this spec writes them `empty`, `typing`, `filled`, `invalid`. Only `invalid` changes the drawing; Typing-Show and Filled-Show draw the same as Empty with the same `value`.
- The manifest lists `change` as an event. Nothing emits it.
- The code's comment says the hint is 12 below in caption/s; it now also says it wraps and is centred (changed 2026-12-15, after KinShield's long hint widened the field).
- The box fill is `#000000` at 3%, while KinSense's neutrals are based on `#070806`. KinSense never shows the box, so this value was not compared with a KinSense frame.
