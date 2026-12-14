# vibeDesignTool: task breakdown

Version 1, 2026-12-02; statuses brought up to date 2026-12-14 from `context.md` and the code. Follows `brief.md`. Phases 0 and 1 are broken into tasks; later phases are listed as work packages and will be broken down when the phase before them ends, because the spikes can change them.

Sizes are relative: S (hours), M (a day or two), L (several days). They are guesses, not commitments.

Status: `[ ]` not started, `[~]` in progress, `[x]` done, `[-]` decided not to build.

## Next for the tool (agreed with Hien, 2026-12-14)

1. [x] Housekeeping: this file brought up to date; the extra-screenshot bug.
2. [x] Live play follows the light / dark switch.
3. [ ] Install on another designer's Mac (packaging, setup script, guide); this settles M-5 / M-6.
4. [ ] Keep the agent inside the project (S3-4).
5. [ ] Share projects between designers.
6. [ ] Export to Figma.
Then: comment pins, freestyle mode, zip, SwiftUI build, image tool. Open decisions (in `context.md`, Open): plain HTML/JS or React for the window; how production turns tokens into code.

## Before phase 0

| ID | Task | Owner | Size |
|---|---|---|---|
| P-1 | [x] Clone `donghuc/vibeDesignTool` locally and create the top-level folders from the brief | Hien | S |
| P-2 | [ ] Add the production token repo to the code repo as a read-only copy, with a sync command | Hien | S |
| P-3 | [ ] Rename `icon/24/terms-/-agreement` in Figma | DesignOps | S |
| P-4 | [ ] Give the 13 weather icons unique names for registration (four are currently "Sun-Cloud Streamline Plump") | DesignOps | S |
| P-5 | [x] Check the licences of Brygada 1918 and Hanken Grotesk for bundling | Hien | S |
| P-6 | [x] Confirm Xcode and an iOS Simulator runtime are installed on Hien's Mac; note the versions | Hien | S |
| P-7 | [ ] Fix 2 broken references in `kchat/component.json`: `unit.border-radius.24` to `unit.border.radius.24` (bottom sheet top corners) | DesignOps | S |
| P-8 | [x] Rename `ic-solid-face-kids` to `ic-solid-face-kid` in Headless Assets, to match its other three styles | DesignOps | S |
| P-9 | [ ] Decide heading letter spacing: per-size values in the tokens, or one value in the library styles. Note: `reviews/tokens/2026-12-02-heading-letter-spacing.md` (outside the repo). Then remove KinSense's temporary override | DesignOps | S |
| P-10 | [ ] `ic-solid-2t-face-kid`: three shapes are filled `black`, not the icon colour. Confirm `ic-solid-2t-gradient` is meant to use 40%, 60% and 80% | DesignOps | S |
| P-11 | [ ] Family details (25835:25909): the "Upgrade" button in the Routine safety card shows #B4E544; the same variable gives #C6EB6E in the top bar. The card's button points at an older version of `comp/button/primary/fill`; update the instance. Also the Share code button on Family details / Owner only (25988:86445) and Continue on the Join family frames | DesignOps | S |
| P-12 | [ ] The screen fade (brand.50 to white at half height) on Family details, Join family and others is typed-in colours; make it a style or variables | DesignOps | S |
| P-13 | [ ] Family details: the cards add a stroke by hand (outside, Color/Olive Gray/200) and the 16 pt edit icons carry a hand-added 0.5 stroke. Decide whether the library card and a 16 pt icon size should provide these | DesignOps | S |
| P-14 | [ ] Join family frames: code input is restyled by hand on every instance (underlined cells); line colours are typed in on eight of nine frames; Continue is faded with opacity instead of Disabled; the screen fade differs from Family details. Decide what belongs in the library or as KinSense variables | DesignOps | M |
| P-15 | [ ] L and XL buttons with a label have radius 16 set by hand on each instance (Family details, Join family, modals, the map's Upgrade), while the map's round L buttons stay full pills from `unit/button/border-radius/l`. Decide the rule and put it in the brand variables | DesignOps | S |
| P-16 | [ ] Settings and Permissions: cards are Style=Alpha restyled by hand on every instance (white, stroke, shadow, radius 16); icons are loose Streamline frames with typed-in colours per state. Make a card style and register the icons | DesignOps | M |
| P-18 | [ ] Settings page, Language screen: the three frames are named "Welcome screen" (24777:92996, 24777:93169, 24777:100296); name them. The rows hide the flag and the unchosen checks by fading them to 0 instead of switching them off, so layer data reads as four flags and four checks. (An earlier note here said the design was unfinished; that was a misreading, withdrawn 2026-12-04.) | DesignOps | S |
| P-19 | [ ] Family details actions menu: the two tiles and the row are frames named ds-grid-item and ds-list-item, detached from the library. Use the components or decide the tile is a new one | DesignOps | S |
| P-20 | [ ] Places list (home map, sheet pulled up): the help text under the invite code is the tertiary colour on Places / Empty and the secondary colour on the other frames; the content is a frame placed by hand above the header instead of a scrolled layout; the header buttons are detached frames named ds-button. Pick one colour and rebuild on the sheet component | DesignOps | S |
| P-21 | [ ] Add-place form: the heading under the sheet stays "Add home address" on the frames titled "Add a place"; the name placeholder is written two ways ("e.g. home, work, school" and "e.g home, work, school"); "Address without name" shows the clear button on an empty field | DesignOps | S |
| P-22 | [ ] Choose on map: the address in the card is built three ways across seven frames (a ds-list-item 50 high, a ds-text with 12 pt added above and below the whole content, a ds-text with 12 below), which gives cards of different heights for the same content. Pick one | DesignOps | S |

## Phase 0: spikes

Each spike ends with a short note in `reviews/` giving the answer, the evidence and what it changes. Throwaway code is fine.

### S1. Player in the Simulator

Question: can a prebuilt SwiftUI app render a screen file and return images fast enough, and can the live screen sit inside the app window?

| ID | Task | Size |
|---|---|---|
| S1-1 | [x] Minimal SwiftUI Player that reads a hand-written screen file with three hardcoded components and renders it | M |
| S1-2 | [x] Build it once for the Simulator; install and launch it from a script without opening Xcode | S |
| S1-3 | [x] Send a screen file from the Mac to the running Player and get a PNG back; measure time for 1 and for 20 screens | M |
| S1-4 | [x] Ask the Player which component is at a tapped point; return its node id | S |
| S1-5 | [ ] Try showing the live screen inside an Electron window; record how it feels and what breaks | M |
| S1-6 | [ ] Copy the built Player.app to a second Mac and install it into that Mac's Simulator without building; confirm it runs | S |

Done when: timings and a recommendation for the live frame are written down.

### S2. Figma through MCP

Question: can the MCP return a structured layer tree and place real component instances?

| ID | Task | Size |
|---|---|---|
| S2-1 | [x] For the map screen (node 27673:113341), get every layer's component, variant properties, text overrides and bound variables through the MCP, with Code Connect disabled | M |
| S2-2 | [x] Place three instances of library components with chosen variants into a scratch Figma file through the MCP | M |
| S2-3 | [x] Fetch Figma's own image of the frame at 1x, 2x and 3x. Done: get_screenshot (1x) and download_assets with a scale (up to 4x) | S |
| S2-4 | [ ] Repeat S2-1 from the Claude CLI and from the Codex CLI in their restricted modes | M |

Done when: each of the four has a yes or no, with the failing case described. If S2-1 or S2-2 is no, the fallback is a small Figma plugin.

### S3. Agent turn on both CLIs

Question: can both CLIs do a confined, validated edit, and how do they differ?

| ID | Task | Size |
|---|---|---|
| S3-1 | [x] A stub `vdt validate` command that accepts or rejects a screen file | S |
| S3-2 | [x] Run Claude headless in a folder: edit one screen file, run the validator, stop. Capture the output stream | M |
| S3-3 | [x] Same with Codex | M |
| S3-4 | [ ] Confine each to the folder and to the one command; confirm that writing elsewhere and running other commands are refused | M |
| S3-5 | [~] Resume a session for a follow-up on each CLI; then switch CLI mid-project using only assembled context. Done: sessions resume per project and agent; switching CLI mid-project not tested | M |
| S3-6 | [ ] Write down the differences: session, instructions file, permissions, output format | S |

Done when: a table of differences exists and a first adapter interface is sketched from it.

### S4. Token generator

Question: can the token stack be resolved and turned into Swift?

| ID | Task | Size |
|---|---|---|
| S4-1 | [x] Write the grammar for token values: hex, hex with alpha, reference with alpha, px, percent, number, keywords, expressions, empty | S |
| S4-2 | [x] Resolver for an ordered stack; resolve the KinSense stack for light mode | M |
| S4-3 | [x] Rule for references the repo leaves undefined (`font.family.subheading`), as a generator rule | S |
| S4-4 | [x] Generate Swift for colours, spacing, radius and text styles; compile it | M |
| S4-5 | [x] Spot-check ten generated values against the map screen's Figma variables | S |

Done when: generated Swift compiles and the spot-check passes.

### Phase 0 review

| ID | Task | Size |
|---|---|---|
| R0-1 | [ ] Read the four notes together; update `brief.md` risks and `context.md`; adjust phase 1 tasks | S |

## Phase 1: the slice

### 1a. Foundation

| ID | Task | Size |
|---|---|---|
| F-1 | [x] Write the file formats. Done in `docs/formats.md` (screen, flow, product, manifest), not in `schema/` | M |
| F-2 | [x] KinSense product file: extends, platform, Figma files, token stack, icon sources | S |
| F-3 | [~] Token generator, full set. Done: colours (sem, ramps, comp), spacing, radius, text styles, per product, light and dark. To do: sizing, border width, shadows, opacity | L |
| F-4 | [ ] Token linter as part of the generator: broken references, key parity across brands, declared extensions | M |
| F-4b | [~] Token drift check (`tools/drift/`; KinSense drift report 2026-12-08): compare Figma variable values against the token repo and report differences. The repo wins | M |
| F-5 | [x] Theme switching for product and colour mode: tokens read per product at run time; dark mode per screen or per project (2026-12-09); instant switch in the app (2026-12-14) | M |
| F-6 | [~] Bundle fonts (done: Brygada 1918, Hanken Grotesk; KChat uses the system font); confirm text metrics against Figma for each text style | M |
| F-7 | [~] Icon export and build. Done: pack format `vdt-icons/1`, converter and checker in `tools/icon-pack/`, colour rules per source, Player drawing code, validator check, all 3,145 system icons (0 differ from their SVG), the KinSense pack (69 icons, 2 of them weather), icon specimen screen. Built and viewed on the simulator. KChat icon pack added (34 icons). To do: the other KinSense weather icons (13 in Figma, P-4) | L |
| F-8 | [x] Layout primitives in SwiftUI: stack, text, image, icon, shape, spacer, scroll | L |
| F-9 | [x] Player proper: reads a screen file, resolves components from a registry, renders, returns snapshots, answers hit-tests | L |
| F-10 | [~] Validator (system mode done; freestyle mode not built): schema generated from the manifest; system and freestyle modes; errors and warnings | L |
| F-11 | [~] Specimen screen files (KinSense icons and nav; KChat tokens, buttons, rows, controls, sheets, forms and more): colour, type, spacing, radius, shadow, icons | M |
| F-12 | [~] Comparison tool: render versus Figma image, difference score and overlay image | M |
| F-13 | [x] Token generator: resolve the component layer (comp.* colours written and read since 2026-12-09) (`component.json`, `comp.*` colours) so components read their own tokens; Avatar colour prop replaces the fill/text override | M |
| F-14 | [ ] Compare specimens against the Figma Foundation pages; fix until they match | M |

Done when: every specimen matches its Figma page within the agreed difference.

### 1b. Components for the map screen

For each component: manifest entry, component tokens (from `component.json` or a KinSense override), SwiftUI implementation, a specimen screen showing its variants, comparison against Figma.

| ID | Component | Size |
|---|---|---|
| C-1 | [x] `ds-button`: text and icon-only, types White-Primary, White-Secondary, Ghost-Secondary, Outline-Secondary, sizes L and XS | L |
| C-2 | [x] `ds-badge`: Type=Text, Size=M, Style=Brand, Strong, Square | S |
| C-3 | [x] `ds-avatar` (48, 56; image and initials) and `ds-avatar-location` | M |
| C-4 | [x] `ds-text` | S |
| C-5 | [x] `ds-card`: Style=Shadow, with a content slot | M |
| C-6 | [x] `ds-list-item`: Type=Default, with lead slot and middle column | M |
| C-7 | [x] `ds-sheet`: Type=Suplementary, with handle and content slot | L |
| C-8 | [x] `ds-input-inline`: Size=L. First pass written for the invite code (value, underline, icon after it); built, sizes match Figma within 0.2 pt; pixel comparison to do; other states and properties not read | M |
| C-9 | [-] `u-status-bar` and `u-bottom` (home indicator): not built; iOS draws both in the Player. Revisit if the off-screen image needs them | S |
| C-10 | [x] Map layer (`Free` + `Image`), `MapPin` (KinSense local), `AvatarLocation`; whole map screen at Figma's positions, 3.6% pixel difference at 3x | M |
| C-11 | [ ] KinSense overrides for the components above, where the screen's instances differ from the library | M |

This list comes from the Figma layer tree (spike S2, `spikes/s2-figma/findings.md`). The screen is composed from global components with slots; "member card" and "invite code card" are compositions in the screen file, not components.


Done when: each component's specimen matches Figma for the variants the map screen uses.

### 1c. The screen

| ID | Task | Size |
|---|---|---|
| M-1 | [ ] Rough import helper, no interface: Figma layer tree to a draft screen file | M |
| M-2 | [x] Map screen file, `home/map-view@caregiver.default`, with sample data | M |
| M-3 | [x] Compare against Figma; fix components or tokens until it matches. Map 0.48%, sheet 2.45% at 3x; remaining differences listed in context.md | L |
| M-4 | [x] Two more states of the same screen, to test "each state is a complete file" | M |
| M-5 | [ ] Mac build of the Player; compare with the Simulator on pixel difference, time to snapshot, and feel of the live frame | L |
| M-6 | [ ] Decide Simulator or Mac Player for the canvas; record in `context.md` | S |

Done when: the map screen matches Figma and the renderer decision is recorded.

## Phases 2 to 7: work packages

Broken into tasks at the start of each phase.

### Phase 2: core loop
Status 2026-12-14: [x] built, [~] partly, [ ] not yet.
- [x] App shell: left rail, canvas, chat, design system view placeholder.
- [x] Product switcher; library browser (screen picker with titles, flows, tags, thumbnails); projects as folders.
- [x] Canvas: frames from live pictures, free placement, zoom, variant groups; light and dark switch.
- [~] Agent adapters for Claude and Codex behind one interface (done); conformance tests against fake CLIs (not done).
- [x] Context assembly: product rules, selection, project notes, recent turns with summary.
- [x] Turn pipeline: edit, self-validate, re-validate, render; retries; keep previous version on failure.
- [x] Edit in place with undo; explicit branch to variant.
- [x] Changes shown on the frame: highlight and before/after.
- [ ] Message queue; turn kinds (edit, create, variant, batch, question).
- [x] Settings: agents and their MCP servers, with readiness.

### Phase 3: point and inspect
- [x] Live frame; component selection by hit-test; selection chip in chat.
- [~] Scoped edits (done); out-of-selection changes outlined with revert (not checked).
- [~] Inspector: text, variant, state, icon, generated from the manifest (a side pane exists; coverage not checked).
- [ ] Comment pins on frames and components.
- [ ] Chat filtered by selected frame (not checked).

### Phase 4: library and Figma import
- [x] Library organised by area, screen and state, with search and tags.
- [~] Screen metadata: Figma node, title, flow, tags, Not Ready, Figma file (done); verified, last synced (not done).
- [ ] Import: classification rules, agent pass, drift markers on the frame, candidate-component counts. (Screens are built by hand from Figma reads so far.)
- [~] Comparison overlay; "verified" status (`tools/compare/` exists; not in the app).
- [ ] Design system pane: tokens, components, icons, specimens.
- [~] Sibling-state differences and "apply to all states" (shared layouts with `layoutFrom`; no app feature).

### Phase 5: flows and hand-off
- [x] Flow files; arrows on the canvas; Flow mode; play over pictures and live play in the Simulator.
- [ ] Export to Figma into an explorations file, with update on re-export.
- [~] Export to PDF (done: PNG per frame and a PDF sheet) and zip (not done).

### Phase 6: extras
- [ ] Freestyle mode with its visual treatment and conform report.
- [~] Reference cards (done); Mobbin through the agent's MCP (not done).
- [ ] Image creation tool: left rail, image slot, chat.
- [ ] Build: generate SwiftUI for a screen or flow.

### Later: a prototype that behaves, not only clicks through (noted 2026-12-04, to explore)
Live play today is a click-through with native behaviour: links, transitions, scrolling, switches, typing. It has no logic. To explore later, in this order:
- Carry values between screens (a name typed in a dialog shows on the next state).
- Controls that keep their own state in a play (chips select, stars fill) without a state per choice.
- Simple conditions on a link (go here when the field is empty, there when it is not).
- Gestures beyond tap and scroll: dragging a sheet between heights, moving the map.
- Turning a flow into SwiftUI code (already listed under phase 6; optional by the success measure).

### Phase 7: team rollout
- [ ] Packaging and install guide, including Xcode and Simulator setup.
- [ ] Shared projects through git.
- [ ] A short guide for designers; a maintenance guide for DesignOps.
- [ ] First real exploration by each designer; collect what breaks.

## Running alongside from phase 1: KinSense library

| ID | Task | Owner |
|---|---|---|
| L-1 | [~] List every KinSense 2.0 screen by area, screen and state. Counted per page and section on 2026-12-03 (`reviews/figma/2026-12-03-kinsense-inventory.md`); proper names for the frames still called "Map view - caregiver" are DesignOps' | DesignOps |
| L-2 | [x] Rank components by how many screens use them; build in that order. Done from Figma on 2026-12-03, same note; order starts with `ds-nav-top` | Hien |
| L-3 | [ ] Register local components and weather icons as KinSense product assets | DesignOps |
| L-4 | [~] Pre-built screens, verified against Figma, area by area: KinSense 275 screens (all Figma pages looked at), KChat 100 screens | Hien, DesignOps |
| L-5 | [ ] Run the token check after every token export | DesignOps |
