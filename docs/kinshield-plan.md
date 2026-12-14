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

1. [ ] Product setup: `product.json`, tokens (light; dark too if the colour-mode file has it), icons list, a product brief (`context.md` in the product folder), and a specimen screen to check that tokens and fonts are right.
2. [ ] Survey the finished pages in detail: which flows, which screens, and what is inside the whole-screen components. Pick the screens to build first. Output: `docs/notes/kinshield-screens.md`.
3. [ ] Headless components KinShield uses that the Player lacks (survey: EmptyState, Tabs, Link, Callout, Divider, Indicator). Build the ones the chosen screens need.
4. [ ] KinShield's own components, most used first (survey: bubble_chat, chatbot-header-mascot, bottom-AI, Pyffe_single_card, KS_single_card, KS-sheet, KS-title, the ".top nav/Default" top bar, illustrations).
5. [ ] Screens of the chosen flows, compared against Figma.
6. [ ] Report to Hien.

## Progress log

(Newest last. One line per finished piece, with the commit.)

## Decided without Hien

## Open
