# Recipes

Small things to compose from tokens and specs. None of them carries states or recurs enough to be a component of its own. A recipe says what to use. It never adds a value that is not in the tokens or a spec.

## Text

There is no text component. Use a text style from `tokens/README.md`, a weight, and a colour token.

- The default colour is `sem.text.primary`. Secondary lines use `sem.text.secondary`, captions and hints use `sem.text.tertiary`, and disabled text uses `sem.text.quaternary`.
- A line that does not fit is cut with "…". Only text meant to wrap (a description, a message) runs onto more lines.
- Text is aligned to the start unless the layout centres it (empty states, dialogs).

The Figma component `ds-text` also has the states Success, Critical, Warning and Link, and lead and trail icons. None of them was measured in vibeDesignTool. For those, use the matching `sem.text.*` token and say the state is not measured.

## Text with a bold part or a link

One paragraph with some words stressed, such as "This plan is managed by **name@example.com**." or "By continuing, you agree to our Terms and Conditions."

- The paragraph is in its style and colour, for example `caption-l regular sem.text.tertiary`.
- A bold part is in the same style, semibold, and usually `sem.text.primary`.
- A link part keeps the paragraph's weight, in the link colour (`sem.text.link`, or `sem.text.brand` where the product's design uses the brand colour). For a separate link on its own line, use the Link spec.

## System alert

The phone's own alert, such as the iOS permission prompt. It is not a design system component: the phone draws it, and a prototype only shows where it appears. Draw it as iOS does, not with the product's tokens:
- the screen dimmed with `sem.surface.scrim`
- a centred box, 270 wide, radius 14, light grey `#f2f2f2` at 94%
- a centred title (17 semibold, black) and message (13, black), 16 at the sides, 18 above and 17 below
- the actions in system blue `#007aff`, 17, each 44 high, with 0.5 hairlines of `#3c3c43` at 36% between them. Two actions sit side by side; three or more go one under another.

These values were measured on KinSense's onboarding permission prompts (2026-12-07). Android's permission dialog was not measured.

## Not included

The KinShield-era recipes in headless-design-system's old `SKILL.md` (pull-to-refresh, consent and limit-reached dialogs) were not checked against the current designs. Use the Modal spec for any dialog until one of them is measured.
