# SearchBar

Figma: `ds-search-bar` in Headless DS `HopREkS8bhWTD5FZ9OH0cj` (key `66221537341126bb16d243f0b04e0c903bc098f7`)
Status: draft
Measured on: KinSense only, 2026-12-04. The address search of Places: empty (`26278:256085`) and with results (`26296:270602`). Size L only. KinShield does not use this component.

## What it is

A search field with no box: a search icon, the value (or a placeholder while it is empty) and a line under the whole field. Use it at the top of a page that searches and lists results under it.

For a value typed into a form, use InputInline. For a field that writes several lines, use InputTextarea.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| value | text | | empty | |
| placeholder | text | | none | |
| focus | boolean | | false | Focus |

Emits:
- `tapClear`: a tap on the clear button. In a played prototype the value is also emptied.
- `submit`: the keyboard's return key (labelled Search) in a played prototype.

Products may change: nothing. The manifest has no `overridable` keys.

Placement: nothing special. On KinSense it sits under the page's heading, `spacing.20` apart, with the results under it.

## Anatomy and values

From the start to the end:

- **Field**: full width, 50 high. No fill and no side padding.
- **Search icon**: `ic-line-search`, 24, `sem.icon.primary`.
- **Value**: `spacing.12` after the icon, taking the width left. `body-l` regular, `sem.text.primary`, on one line, cut with "…" at the end when too long.
  - While the value is empty, the placeholder in its place, `body-l` regular, `sem.text.quaternary`.
- **Caret**: with `focus`, a 1 × 22 line in `sem.border.active`, right after the value (before the placeholder when there is no value).
- **Clear button**: with `focus` and a value, `spacing.12` after the value. A 24 circle filled `sem.surface.alpha`, with `ic-line-x-mark` at 16 in `sem.icon.primary`.
- **Line**: 1 high, along the bottom edge inside the field, across the whole width.
  - With `focus`: `sem.border.active`.
  - Without: literal `#070806` at 15%. It has no token in the code, so it has no dark value yet.

## States

- **Empty, focused**: the placeholder, the caret before it, the active line. KinSense address search before typing.
- **Typed, focused**: the value, the caret after it, the clear button, the active line. KinSense address search with results.
- **Not focused**: no caret, no clear button, the 15% line. Used on KinSense when the keyboard is down (no results, keyboard hidden).

## Not measured yet

Do not draw these from a guess. Say they are missing.

- The other sizes (only L is measured).
- A cancel button beside the field.
- A lead or trail outside the field.
- A disabled state.
- The token for the line when not focused. The Player uses literal `#070806` at 15%. In KinSense light that is the value of `sem.border.bold`, but no Figma binding was read.
- Dark mode against Figma.

## Examples

Address search with results. KinSense `places/address-search@results`, Figma `26296:270602`:

```
text heading-m semibold "Add home address"
SearchBar value="Maple" placeholder="Search for a place or address" focus, spacing.20 below the heading
6 × (ListItem title subtitle, lead Icon places/pin 24, divider), spacing.24 apart, spacing.20 below the field
```

Before typing. KinSense `places/address-search@empty`, Figma `26278:256085`:

```
SearchBar value="" placeholder="Search for a place or address" focus
```

## Source

- **Code:** `player/Player/Player/Spike/Components.swift`: `DSSearchBar`. How the props reach it: `ScreenRenderer.swift`, case `"SearchBar"`.
- **Manifest:** `design-system/systems/headless/components/SearchBar.json`.
- **Screens:** 8 SearchBars on KinSense screens, all in `places/address-search`. None on KinShield screens.

Where these disagree with this spec:
- The manifest's `size` has one value (L) and changes nothing in the drawing. It is left out of Props.
- The code's comment gives the focused line as `#91bf35`. That is KinSense's value of `sem.border.active`; the code uses the token, and so does this spec.
- The unfocused line (`#070806` at 15%) is a literal in the code. `#070806` is KinSense's dark neutral (KinShield's neutrals are based on `#000000`), so this value may be KinSense's rather than the library's.
- The caret uses `sem.border.active` here, while InputInline's plain field uses `sem.border.brand` for its caret and focus line. Both were measured on KinSense; which one the library means is not known.
