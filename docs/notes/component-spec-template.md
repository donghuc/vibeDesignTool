# Component spec: template and rules

Step 1 of `docs/notes/headless-ds-migration-plan.md`. A component spec is a plain Markdown description of one design system component, written so that any AI tool, or a person, can draw the component correctly without the Player, Swift or React. Specs are written here and published to headless-design-system by a script (plan, section 6).

The worked example is `design-system/specs/components/Sheet.md`. Read it beside this file.

## Where specs live

| Kind | Here | Published to (headless-design-system) |
|---|---|---|
| Core component | `design-system/specs/components/<Name>.md` | `specs/components/<Name>.md` |
| Product pattern | `design-system/specs/products/<product>/components/<Name>.md` | `products/<product>/components/<Name>.md` |

`<Name>` is the manifest's `name` (`Sheet`, `MapPin`), never the Figma layer name. KinShield's folder is `pyffe` (plan, section 0).

## Sections, in this order

Every spec has all of these headings, even when a section only says "None". An AI tool can then look for a heading without guessing.

1. **Title line and header block.** Each of these fields on its own line:
   - `Figma:` the component name and the file it lives in (`ds-sheet` in Headless DS `HopREkS8bhWTD5FZ9OH0cj`), and the component key if the manifest has one.
   - `Status:` the manifest's status (all `draft` today).
   - `Measured on:` the product, the screens or frames, the Figma node ids and the dates. A value measured on one product can be that product's choice rather than the library's (plan, section 4, "A risk in the core specs"). This line is what lets a reader judge that.
2. **What it is.** Two or three sentences: what the component is, when to use it, and the nearest component to use instead.
3. **Props.** A table: prop, type, values, default, Figma property. Types are the manifest's types (text, number, boolean, enum, icon, image, token, length), plus `slot` for what goes inside. Then three lines:
   - `Emits:` the events.
   - `Products may change:` the manifest's `overridable` keys, with which product uses each.
   - `Placement:` where it sits on a screen, if anything is special about that.
4. **Anatomy and values.** From the outside in, or top to bottom. Every value as a token name (3.1 of the plan). One subsection per build when a component has more than one (Sheet: modal and inline).
5. **States.** Every state that has been drawn, one per line, with what changes.
6. **Not measured yet.** What Figma has and nobody has read. A reader must not invent these; they draw what is measured and say the rest is missing.
7. **Examples.** One or two real uses from the screens here, in the notation below, each with its screen file and Figma node.
8. **Source.** The files this spec was written from, and anything in them that disagrees with the spec (a stale manifest note, a prop that does nothing).

## Rules for writing

**Where values come from, strongest first:**
1. The Swift view (`Components.swift`, `KinShield.swift`): the code, then its comment.
2. The manifest: props, slots, events, `overridable`, `note`.
3. The screen files, for real values and examples.
4. headless-design-system's old JSX: never as a source of values. A prop it has and this repo does not goes under "Not measured yet".

When the code and the manifest's note disagree, the code wins and the spec says so under Source. Example: Sheet's note says Full Screen is not built, but the code and ten KinSense screens use it.

**What the spec describes:**
- It describes what the component does, not what the Player's file format calls things. Figma's spellings become plain lower-case values (`Suplementary` → `inline`, `Hug Content` → `hug`), with the Figma name in the last column of the Props table.
- Props that change nothing in the drawing are left out of Props and named under Source. Sheet's `header`, `buttonDock` and `scrollbar` are examples.
- Player-only props (`x`, `y`, `scrollY`, `when`, `each`, `overrides`) are not props in a spec. Where they stand for a real design fact (a placed sheet's top edge, a pulled-up sheet's scroll), the fact goes in Placement or States, in words.

**Values:**
- **Colours** are `sem.*`, `comp.*` or `color.*` tokens. A literal is written only where the Swift uses one, as `literal #0708061a` or `black at 10%`, and the spec notes that it has no token.
- **Spacing** is a plain number of points when the Swift uses a plain number. When it uses a spacing token (`Spacing.s20`), write `spacing.20`. Both mean the same length; the token says it follows the scale.
- **Radius** is written `radius.24`.
- **Text styles** are written `heading-s semibold`, `caption-l regular`, plus the colour token.
- **Shadows** are written by their effect token: `effect.shadow.up.200`. The token repo's `effect.json` holds them; the tokens export (plan, step 2) must include them.
- **SwiftUI radius vs blur.** The Player's shadow radius is about half the CSS or Figma blur. When reading a shadow from Swift, match it to the effect token, not to the number.
- **Sizes** are points at 1x on a 393-wide screen.
- **Dark mode:** never write a light-only value. A token covers both modes. Where the Swift hard-codes a colour, the spec says the component has no dark value yet.

**Words:** plain sentences, sentence case, no emoji, as in this repo's other docs.

## Example notation

Examples are a short indented tree, not JSON or JSX, so any tool can read them:

```
Sheet type=modal title="Care plan for The Farmers" subtitle="Renews on 25 Dec 2027" titleSize=M gap=spacing.20
  Image illustration/plan-care-clear 240 × 240, centred
  Card style=shadow gap=spacing.8
    3 × (Icon pricing/check-on 16, text body-m regular)
  text caption-l regular sem.text.tertiary, the email in semibold sem.text.primary
  buttons: Button type=Primary-Alt size=XL "Done" fullWidth
```

- A line is a component or a primitive, then its props as `name=value`.
- Text in quotes is real copy from the screen.
- Children are indented under their parent. A named slot is written `slot: …`.
- `n × (…)` repeats a part.
- Layout without a component is said in words ("centred", "two side by side").

## Checking a spec

1. Every prop in the manifest is either in Props or named under Source as left out.
2. Every value in Anatomy can be found in the Swift, or is marked as coming from a screen file.
3. Every token name exists in this repo's generated tokens. The exception is `effect.*`, which is not generated yet.
4. The spec says which product each measurement came from.
5. Nothing under "Not measured yet" appears in Props or Anatomy.

The checker script (plan, step 4) automates 1 and 3.
