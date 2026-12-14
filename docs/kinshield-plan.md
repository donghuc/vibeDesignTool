# KinShield build plan (started 2026-12-14)

The working plan for building KinShield in the tool. It is written so a new session can pick up from the repo alone. If a session stops mid-step (usage limit, crash), the next one reads this file, then `git log`, and continues with the first step not marked done.

- Figma: "Pyffe" (PBk4F1PFus8LNKwIQgOMdf). Read-only: nothing is written to Figma.
- Product folder: `design-system/products/kinshield/`. Brand in the screens and copy: Pyffe.
- Component system: Headless (`design-system/systems/headless`), like KinSense. KinShield's own components live in the product folder (`products/kinshield/components/`) and are drawn by `player/Player/Player/Spike/KinShield.swift`.
- Tokens: the Headless token repo (`../DS Token repo/headless`) with `brand/pyffe-brand-tokens.json`.
- Earlier survey: `docs/notes/kinshield-survey.md`.
- Hien's brief (2026-12-14): "Go ahead next with KinShield. You decide what to build and what not without asking for my approval. Report back when done."

## Rules for every step

- After each step: quick-test the screens touched, run `node app/test/core.test.js`, validate all screens, update this file and `docs/context.md`, then commit and push (see the push rule in context.md).
- Run `player/smoke-test.sh` when a step changes the Player's shared code (ScreenRenderer, Components, ServeMode). Also run the KChat regression when it does.
- Record anything decided without Hien under "Decided without Hien" below, so it can be reviewed.

## Steps

Status: [ ] not started, [~] in progress, [x] done, [-] dropped (with the reason).

1. [x] Product setup: `product.json`, tokens (light; dark too if the colour-mode file has it), icons list, a product brief (`context.md` in the product folder), and a specimen screen to check that tokens and fonts are right.
2. [~] Survey the finished pages in detail: which flows, which screens, and what is inside the whole-screen components. Pick the screens to build first. Output: `docs/notes/kinshield-screens.md`.
3. [ ] Headless components KinShield uses that the Player lacks (survey: EmptyState, Tabs, Link, Callout, Divider, Indicator). Build the ones the chosen screens need.
4. [ ] KinShield's own components, most used first (survey: bubble_chat, chatbot-header-mascot, bottom-AI, Pyffe_single_card, KS_single_card, KS-sheet, KS-title, the ".top nav/Default" top bar, illustrations).
5. [ ] Screens of the chosen flows, compared against Figma.
6. [ ] Report to Hien.

## Progress log

(Newest last. One line per finished piece, with the commit.)

- Step 1:
  - `products/kinshield/product.json` (Headless, Pyffe brand, Headless icons plus its own).
  - Tokens: `generate.py kinshield` and `--mode dark`. Text, surface and border colours checked against Figma's variables; they match.
  - Font: Zalando Sans (OFL, Google Fonts) bundled in `player/Player/Player/Fonts/`.
  - Product brief `products/kinshield/context.md`, written from Figma only.
  - Pictures: the screen background, the Protected mascot, the subscription badge.
  - `tools/assets/svg-to-png.sh` turns gradient SVGs into transparent PNGs.

## Decided without Hien

- **First scope:**
  - Home OWNER, both tabs, built from KinShield components.
  - Then Scam Check, the AI chat, which is the most used component in the file (bubble_chat 541).
  - Then Alerts.
  - Other pages follow only if there is time. Reason: home and the AI chat carry most of the product's own components; the settings pages mostly reuse Headless parts that are already built.
- **KinShield's own components** live in `products/kinshield/components/` and are drawn by `KinShield.swift`. They are not a separate component system: KinShield extends Headless, as the Figma file does.
- **Pictures instead of drawing:**
  - The soft background glows (blur 100 to 244) are one picture behind the screen.
  - The mascot is a picture: in Figma it is too.
  - The subscription badge has gradients, so it is a picture too.

## Open
