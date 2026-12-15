# vibeDesignTool: context and decisions

Running record of what has been decided, what is still open, and what was found in reviews.

- What we are building: `brief.md`.
- Work to do, including tasks waiting on DesignOps: `tasks.md`.
- Open questions and provisional decisions: only here, under "Open".

Last updated: 2026-12-14 (the "Decided" and "Open" sections were checked against the code that day; dated entries below are a log and are not rewritten).

## Goal

A desktop tool for the design team (about 6 designers, several PMs, all on Mac) to prototype on real product screens with AI.

**Success measure:** designers can prototype pixel-perfect screens and flows. Xcode build is optional.

Why not Claude Design or Figma Make: output is not precise or repeatable enough for production quality, and the workflow is generic, not ours.

## Decided

### Product and scope
- Independent app. Troupe is a reference only; borrow what works (CLI runner, message queue, ImageGen canvas).
- Agents run through each designer's own Claude or Codex CLI subscription.
- Native prototypes in SwiftUI. No web replica of the UI.
- First product: KinSense (2.0 design, Strazee brand). Pyffe stays on Claude Design and the old DS repo, untouched.
- Hien builds the SwiftUI components and pre-built screens himself with agents; DesignOps maintains the library.
- No Apple Developer account and no TestFlight. Xcode installed on designers' Macs is acceptable.

### Core approach: screen files rendered by a Player
- The agent writes a small declarative screen file (a tree of components with props and a small action vocabulary), never Swift, during exploration.
- A prebuilt SwiftUI Player renders screen files instantly, with no compile per change.
- A validator rejects unknown components, unknown prop values, wrong product and cross-product use before anything reaches the canvas.
- Build is optional and exports real SwiftUI for custom logic, animation or handoff.
- A flow is a file listing screens and the links between them.

### Design system rules
- Sources of truth, by scope (Hien, 2026-12-02):
  - Seed: the foundation is first built from the cloned production token repo in `DS Token repo/headless`.
  - After that, inside the app, the foundation is the source of truth for tokens and global components.
  - Screen-level components and product screens: Figma is the source of truth.
  - Drift between Figma and the foundation is flagged.
- Sync is always one-way: Figma -> production token repo -> our foundation. Nothing flows back.
- The app never touches the design system (DS). It is locked: prebuilt tokens and global components only.
- Product customisation is accepted and handled in the product's own scope, in one of two ways (Hien, 2026-12-02):
  - Same foundation, customised: the product keeps an override in its own scope. Overrides are never managed at DS level.
  - Completely different foundation: a product local component.
- The app resolves what to use: the DS, plus the product's overrides, plus the product's local components.
- The test (confirmed): same parts and props with different values is an override; different parts, props or behaviour is a local component.
- When Figma shows a customised global component, it is flagged and DesignOps chooses: record a product override, register a local component, or fix Figma.
- `strazee-override.json` is KinSense's own override, not part of the DS, even though it is delivered in the token repo. On sync it is placed in KinSense's scope. The Strazee brand file itself stays in the DS with the other brands.
- KChat: Hien's direction is that it is handled like KinSense, in its own scope. How its tokens are modelled is open after reviewing its token files; see Open.
- Overrides are applied by key before references are resolved, so an override can target any layer (KinSense's replaces the primitive black ramp).
- A component reaches the foundation only through the same one-way path: added to the design system in Figma, exported, then synced.
- The token check gains a second part: compare Figma variable values against the repo and report differences. Example already seen: Figma has a circle radius of 9898 in one collection; the repo has 9999.
- On import, a difference caused by a token value is reported as token drift, separately from screen drift, so the comparison against Figma's image stays readable.
- Local components are allowed if registered: manifest entry, Figma source node, SwiftUI implementation, owner.
- Figma import never maps to the "nearest" DS component. Drift is flagged and rebuilt from primitives. Hardcoded values are kept as literals and shown as warnings.
- A primitive-built block that recurs is the signal to promote it to a registered component.
- One product must never use another product's components.

### Freestyle mode
- Same screen files and Player, with a relaxed validator: any values, anything built from primitives.
- Labelled on the canvas, set per screen, system mode is the default.
- A "conform" report lists what the screen uses that the system lacks. Part of the first version of freestyle.
- Limited to primitives. Custom drawing or animation belongs under Build.

### Structure
- One code repo: `donghuc/vibeDesignTool` (private). Folders: app, player, design-system, schema, tools.
- Designers' projects live in a separate location.
- Inside a product: `screens/` is the library (DesignOps, read-only for designers). Designers' projects live outside the repo in `../projects`. Pulling a screen copies it into a project and records it in the project's `project.json`. (Superseded 2026-12-03: the first plan had `library/` and `projects/` inside the product.)
- Design system layers: `foundation` (primitives and token structure) → component systems (`systems/headless`; `systems/kchat-mobile` since 2026-12-09) → `products/<name>`.
- Components start in the product folder and are promoted only when a second product needs them.
- A product declares what it extends, its platforms, its Figma files and its token stack.

### Tokens
- The production token repo is brought in as it is and never edited in our repo. Product overrides live in the product's folder, not in the DS.
- A product's tokens are an ordered stack of files where later files win. For KinSense: primitive → strazee brand → color-mode → component (DS, locked), then KinSense's own overrides (product scope): `strazee-override.json` and its component overrides.
- A resolver and linter reads the stack, reports broken references and generates Swift per product and colour mode.
- SwiftUI components read their numbers from component tokens, not hardcoded values.

### App shell and rendering
- Desktop shell: Electron, with the Player as a separate native piece.
- Rendering: iOS Simulator first. A Mac build of the Player is kept open as an option.
- The app talks to a renderer through three requests (render snapshot, start live session, which component is at this point), so renderers can be swapped or added per platform.
- Canvas: every screen is a snapshot; one screen at a time is live and interactive.
- Decision point after the first vertical slice: compare Simulator and Mac Player on pixel difference against Figma, prompt-to-snapshot time, and feel of the live frame.

### Layout and working loop
- Layout: left = product switcher, library and projects; centre = canvas; right = chat. The design system pane is a separate view.
- Canvas objects: screen frame, variant group, flow, reference card, comment pin.
- Loop: pull, select, prompt, branch, compare, connect, hand off.
- Selection sets the chat's scope: nothing = project, a frame = that screen, a component = that component, several frames = all of them.
- A prompt edits in place, with full undo history per frame. Branching into a variant is an explicit action.
- A small inspector allows direct edits without prompting: text, component variant or state, icon. Layout changes stay prompt-only.
- Hand-off options: export to Figma, PDF, or a zip file.
- Library screens are organised by area, then screen, then state. State (empty, loading, error, role) is first-class. Each screen records its Figma node, role, verified status and last sync. Search and tags cut across; flows are listed separately.
- Tools such as Image Creation have three access points: a tools area in the left rail, from a selected image slot, and from chat. Tool output is saved to the project's assets.
- Context with one chat per project: each turn gets an assembled context (product rules, selection, project notes, recent turns plus a summary; the agent reads other files on demand). Messages are tagged with the selection so chat can be filtered per screen. Project notes are readable and editable by designers. A context inspector shows what was sent.
- Implementation details such as the UI library are proposed in the architecture document for Hien to veto, not decided one by one in discussion.

### Token check outcome (2026-12-02)
- 59 of 61 broken references fixed by DesignOps. Primitives were restructured to `unit.border.radius` and `unit.border.width`, matching Figma variable names.
- The remaining 2 (`font.family.subheading` in `typography.json`) are kept as they are; nothing is added to the brand files. Hien's decision.
- Consequence for our generator: it needs its own rule for this reference, defined in our override layer, not in the token repo.
- 112 empty values in `component.json` remain; treated as "not set".

### File formats (the contract)
- File types, all JSON: product file, component manifest entry, screen file, flow file, and (since 2026-12-02) icon pack. Reference: `docs/formats.md`.
- Product file: what it extends, platforms, Figma files, ordered token stack.
- Manifest entry per component: name, system (or product), platforms, status, Figma node and name, token key, description, props, slots (`children`), events. Prop types are limited to text, number, boolean, enum, icon, image, token, length. Full format: docs/formats.md.
- The manifest generates the validator rules, the agent's component list, the Player registry check, the inspector controls and the Figma variant mapping.
- Screen file: schema version, screen, state, product, platform, mode, source, sample `data`, and a `body` tree of nodes with `id`, `use`, props, children. Primitives (stack, text, image, icon, shape, spacer, scroll) use the same node shape.
- Token or literal is visible in the value: `"spacing.12"` is a token, `13` is a literal (warning in system mode, allowed in freestyle).
- In-screen actions: present, dismiss, set, toggle, emit.
- Comments and undo history are stored beside the screen file, not inside it.
- Navigation lives in the flow file. A screen only emits named events; the flow decides where they go.
- Each state is a complete screen file, not a patch on a default. The tool shows differences between sibling states and offers to apply a change to all states.
- Sample data and repetition (`each`, `{item.name}`) are part of the format.
- Component names are written like `MemberCard`; the Figma name and token key are recorded in the manifest.

### Agent loop
- One turn: the app assembles context, starts the designer's CLI in the project folder, the agent edits screen files directly and runs the validator itself, the app validates again independently, then the Player renders. If still invalid after a couple of retries, the frame keeps its previous version and the chat says what failed.
- The chat reports what changed from the file difference, not from the agent's summary.
- Agent permissions: write inside the current project only; read the library. Shell network access is blocked. Allowed: the `vdt` commands, and the MCP servers configured in the designer's own agent. Nothing else can be run.
- Turn kinds: edit, create, variant, batch, question. Messages sent while the agent is busy are queued.
- Edits apply immediately, with undo. No preview-and-accept step.
- Changes outside the selection are kept but flagged, with one click to revert that part.
- Claude and Codex are both supported from the first version, to test context management and tool calls against two CLIs early (Hien's experience from Troupe: adding the second agent later is hard). Both must pass the same conformance tests, run against fake CLIs.
- The app owns continuity, so a project can switch agents between turns.
- The agent reaches tools through the app's own command (today `vdt validate` and `app/agent/library.js`; `vdt image` and `vdt reference` were planned and are not built), not through MCP. Both CLIs use it the same way; the app does the real work behind the command under its own permissions.
- Local tools (validate, image generation) go through the app's command. External services (Figma, Mobbin) go through the MCP servers each designer has configured in their own agent; see Figma below. This reverses an earlier idea that the app would fetch from Figma itself.

### Design principle for the app's own interface
- Show, don't tell. Early Troupe had too much explanatory interface and text; real products are not like that.
- Consequences: changes, drift, warnings and comparisons are shown on the canvas (highlights, markers, overlays), not described in text. Chat replies stay short. No instructional copy. Diagnostic views such as the context inspector are kept out of the designers' way.

### Figma
- The app talks to Figma through the Figma MCP that each designer has configured in their own agent. The CLI inherits the agent's configured tools and connectors (Hien's experience from Troupe).
- The app has no MCP or connector setup screen. Settings has a page that lists the MCP servers available to each agent.
- Qualgo is on the Figma Organization plan; everyone has a full seat.
- Code Connect is not used. The mapping between Figma components and our components lives in our manifest (each entry records its Figma node and name). Figma MCP calls that offer Code Connect are made with it disabled.
- Import: fetch the frame's layer tree, classify each layer by rule (registered instance, modified instance, unregistered instance, auto-layout frame, frame without layout, bound value, unbound value, icon), agent pass for naming and sample data, validate, compare against Figma's image, report drift.
- Export to Figma lands in a separate explorations file or page, never the product's source file. An exported frame remembers its screen file, so re-export updates it.
- PDF: one screen per page with name and state; flows in order. Zip: screen files, assets, rendered images, plus SwiftUI if built.
- Image comparison against Figma gates the library's "verified" status (provisional; see Open).

### Plan (confirmed 2026-12-02)
- First slice: the KinSense "Map view - caregiver" screen, end to end.
- Phase 0, spikes: Player in the Simulator; Figma through MCP (structured tree out, real instances in); an agent turn on both CLIs including a Figma call from Codex; token generator for Strazee light mode.
- Phase 1: 1a foundation, 1b the components the map screen needs, 1c the screen. Each step is checked against Figma before the next.
- Foundation (1a) contains: generated Swift tokens, theme switching, bundled fonts, icons with a build step, layout primitives, and specimen screens compared against the Figma Foundation pages.
- Phase 2 core loop; 3 point and inspect; 4 library and Figma import; 5 flows and hand-off; 6 extras (freestyle, Mobbin, image tool, Build); 7 team rollout.
- Component and screen build-out for KinSense runs alongside from phase 1.
- After rollout: KChat's desktop app with a web renderer, phone viewing, review links, shared environment. (KChat mobile was brought forward and built from 2026-12-09.)
- Dark mode: first left for later; built from 2026-12-09 (KChat), with an instant switch in the app since 2026-12-14.
- Designer-facing import stays in phase 4. A rough import with no interface is built in phase 1 as a helper for drafting screen files.
- The brief is `docs/brief.md`; the task breakdown is `docs/tasks.md`.

### System icons and assets: decisions (2026-12-02)
- Media assets live in the Headless Assets Figma file, listed in the product file as `assets`.
- First icon batch: the "Full" frame (node 3:3084), 3,144 icons at 24 x 24 = 786 icons in each of four styles (`ic-line`, `ic-line-2t`, `ic-solid`, `ic-solid-2t`), in 20 categories. It has no `icc-` coloured icons, flags or logos; those and the "Fix-02" corrections are outside this batch.
- Icons ship as one data pack that the Player reads at run time, so a new or corrected icon needs no Player rebuild. Drawing two-tone icons this way is to be checked first.
- Figma component names are used unchanged as icon ids everywhere (`ic-line-2t-home-01`, `icon/24/notifications/filled`). This replaces the earlier `notifications.filled` renaming.
- Colour: `ic-` icons take the colour of the component they sit in; `icc-` icons keep their own. KinSense's own icons: see "Icon pack: built and checked" below, which replaces the earlier rule.
- Product logos (`logo-kinsense`, `ds-app-icon`) are registered as assets from this file.
- Icons sync one-way from Figma straight into our foundation through an export step; they are not in the token repo.
- Illustrations will be added later; the Illustration page is empty for now.
- One naming slip in the batch: `ic-solid-face-kids` should be `ic-solid-face-kid` to match its other three styles. No duplicate names.

### KinSense icons: decisions
- Weather icons are KinSense-only and are treated as registered local components.
- `icon/24/terms-/-agreement` will be renamed in Figma.
- `messages` has a filled style only; no outline is needed.
- `apple` and `google` keep their own literal colours. Earlier we recorded that all other KinSense icons take the colour of the component they sit in; Figma shows otherwise (2026-12-02): the `icon/24` icons checked are multi-colour and bound to three tokens. They are drawn with those tokens. See "Icon pack: built and checked".
- A product's icons are a stack: the system library first, then the product's own.
- Naming in screen files: Figma names unchanged (see system icons above); size comes from the component.

### Local setup and build loop
- The code repo is cloned to `vibeDesignTool/repo/` inside the project folder. `docs/` and `scripts/` live in the repo (moved 2026-12-02); `DS Token repo/`, `reviews/` and `references/` stay outside it.
- Claude writes files; Hien runs git (commit and push). Git is not run from Claude's shell.
- Claude's shell on the Mac is a Linux environment without Xcode, so it cannot build. Loop: Claude writes Swift, Hien runs one script that builds, installs, launches and screenshots, and the script saves the build log and screenshot where Claude can read them.
- Practices carried over from the earlier Xcode prototype (Kudo): pin the simulator by UDID, never by name; a synchronised source folder so new files need no project edits; launch arguments that open a given screen directly; a change is done only when a screenshot shows it; DerivedData stays outside the project.
- Hien's Mac: Xcode 27.0. Simulators installed on 2026-12-02: iPhone 17 Pro (iOS 26.4) and iPhone 17 (iOS 26.5).
- Player Xcode project (created 2026-12-02): `repo/player/Player/Player.xcodeproj`, sources in `repo/player/Player/Player/` as a synchronised folder. Target `Player`; the shared scheme is still named `MyApp`. It is a multiplatform target (iPhone, iPad, Mac, visionOS), so the Mac build of the Player comes from the same project. Minimum iOS 18.6. Bundle ID is Xcode's placeholder.
- `repo/player/run.sh` builds, installs, launches and screenshots, writing results to `repo/player/out/`. First run on 2026-12-02 succeeded: 6 second build, app launched on iPhone 17 (iOS 26.5), screenshot 1206 x 2622 pixels, which is 402 x 874 points at 3x.
- Scheme renamed to `Player`.
- For comparison against 393 x 852 Figma frames, a dedicated simulator is used: iPhone 16 on iOS 26.5, with its UDID in `repo/player/simulator-udid.txt` (per machine, not in git).
- KinSense Figma frames are 393 x 852. The comparison needs a render at exactly that size, so the simulator device or the Player's snapshot size must match.

### What designers set up
- Designers never create or open an Xcode project. The project setup done on 2026-12-02 is the maintainer's one-time setup.
- A designer's Mac needs Xcode installed and opened once (licence and components), plus one iOS Simulator runtime. Nothing else by hand.
- The Player reaches designers prebuilt. On first launch the desktop app checks for Xcode and a runtime, creates its own simulator device, installs the Player and starts it.
- When library components change, the maintainer rebuilds the Player and it ships with the library update. Designers do not build.
- To verify in spike S1: a Player built on one Mac installs and runs in another Mac's Simulator (task S1-6). Fallback: the app builds the Player in the background on the designer's Mac.

### Spike S4 result: token generator (2026-12-02)
- Answer: yes. The KinSense stack resolves and the generated Swift compiles and renders in the Simulator.
- Resolved for light mode: 153 of 153 semantic colours, 120 brand ramp colours, 23 spacing values, 14 radii, 32 text styles. No unresolved references.
- 21 of 21 values checked against Figma variables from the map screen match, including colours that depend on KinSense's override of the black ramp.
- The generator rule for `font.family.subheading` (treated as the heading family) works without touching the token files.
- Spike code: `repo/tools/token-generator/generate.py` (Python, throwaway). Output: `repo/player/Player/Player/Generated/Tokens.swift`.
- Possible drift to check: heading letter spacing is -2% in the tokens; Figma reported -1 for `heading/m/semibold` (unit uncertain).

### Spike S1 so far: Player in the Simulator (2026-12-02)
- The Player renders a screen file. Two files with the same layout and different sample data (2 members, 5 members) produced two different screens with no build in between.
- The Player, running in the Simulator, reads a screen file straight from the Mac's disk and can write a small report file back. No file transfer step is needed.
- Sample data, `{item.name}` placeholders, `{members.count}` and repetition over a list all work.
- An unknown component is drawn as a red dashed box naming it, and the rest of the screen still renders.
- Long names and long statuses are cut off with an ellipsis and do not break the layout.
- Serve mode: the Player starts once and shows screen files on request through a watched folder. 40 requests in one run, no failures.
- Timing in serve mode, after the first request (medians, measured inside the Player):
  - load and parse a screen file: 7 ms
  - show on screen and report component frames: 39 ms
  - off-screen snapshot at 393 x 852, 3x: 35 ms
  - whole request when shown on screen: 83 ms; off-screen only: 42 ms
- Seen from the Mac side, including the file hand-off: about 0.11 s per shown screen and 0.07 s per off-screen screen. 20 off-screen screens took 1.8 s.
- The first request after launch is slower (about 0.26 s), and the first off-screen snapshot can take over a second. This is one-time warm-up.
- Restarting the Player per screen, the earlier crude method, cost about 1.6 s per screen.
- Component frames: for each shown screen the Player writes every node's frame in screen points, keyed by node id path (for example `content/row#1`). Drawn over the live screenshot, the frames match the components exactly. The app can match a tap to a component itself and draw highlights from this data.
- Off-screen snapshots work, with the bundled fonts, colours and shadows. They have no status bar and no top inset, so content starts at the top; the live screen starts 59 points down. To compare with Figma frames, which include the status bar, either use the live screenshot or have the Player draw a status bar into the snapshot. Decide in phase 1.
- The status bar can be set to a fixed time, full battery and full signal. It shows "09:41"; Figma frames show "9:41" (simulator time format).
- Rendering works with no Simulator window open.
- Lessons: never wait a fixed time before a screenshot (the Player reports when a screen has appeared). In SwiftUI, an appear callback must sit inside the view's identity or it fires only once. Xcode 27 needs `import Combine` wherever `ObservableObject` is used.
- Still to do in S1: the live screen inside an Electron window (S1-5) and a second Mac (S1-6).
- Spike code: `repo/player/Player/Player/Spike/`, screen files in `repo/spikes/s1-player/screens/`, scripts `repo/player/run.sh`, `render.sh` and `serve-test.sh`.

### Spike S2 so far: Figma through MCP (2026-12-02)
- The MCP can return a structured layer tree. Its `use_figma` tool runs a read-only script in the file and returned component, variant, properties, overridden fields, bound-variable fields, text styles and slots for all 268 layers of the map screen. Details and scripts: `repo/spikes/s2-figma/`.
- Tested from Claude's own Figma connection, not yet from the Claude or Codex CLI on a designer's Mac.
- The map screen is composed from global design system components with slots (`ds-sheet`, `ds-card`, `ds-list-item`, `ds-button`, `ds-badge`, `ds-avatar`, `ds-text`, `ds-input-inline`), not from screen-specific components. The spike's `MemberCard` and `SectionHeading` were wrong guesses; the real "member card" is a `ds-card` whose slot holds a status row and a `ds-list-item`.
- Slots are a node type in Figma and map directly to slots in our manifest.
- Drift on this one screen: no auto layout on the top frame, two detached `ds-badge` frames (one holding 24 animation frames), map pins built from loose vectors, three stacked home indicators, and most library instances overriding fills, effects, strokes or radius.
- `get_screenshot` returns Figma's image at 1x only (393 x 852).
- The MCP can place real component instances. In the sandbox file, one script imported `ds-button` and `ds-avatar` by key, created instances of chosen variants and set a text label; a second set the Strazee brand mode on the wrapper frame, and the instances switched to KinSense's fonts and lime colour.
- Figma writes are allowed only in the sandbox file `VibeToolSandbox` (owcqGNGnSW50gsd1bsMH0M). Never write to the design system file without Hien's consent. Pages in the sandbox may be organised freely.
- The blue avatar colour on the map screen comes from an "Avatar Color" variable collection with a mode per colour; it is deliberate.
- Phase 1b's component list has been rewritten from this tree.

### Fonts
- Brygada 1918 and Hanken Grotesk are under the SIL Open Font License 1.1 (licence files read from the google/fonts repository). Both are bundled as variable fonts in `repo/player/Player/Player/Fonts/`, with their licence files beside them.
- Family names in the font files match the token values exactly. Weight ranges: Brygada 1918 400 to 700; Hanken Grotesk 100 to 900.
- Fonts are registered at app start in code, so no Info.plist entry is needed and the same code works for the Mac build.
- Verified in the Simulator on 2026-12-02: 4 font files registered; headings render in Brygada 1918 and body in Hanken Grotesk; the variable fonts respond to weight (500, 600, 700 and 400, 500, 600 are visibly distinct) through SwiftUI's standard weight setting.

### Formats and validator, first working version (2026-12-02)
- `tools/vdt/vdt.mjs validate` checks screen files against the product's manifest. Plain Node, no dependencies. It passes the real KinSense sheet screen and reports 13 errors on a deliberately broken fixture.
- Manifest entries for `Button`, `Sheet` and `Avatar` were written from Figma's own property definitions, read through the MCP; `Badge`, `Card`, `ListItem` and `Text` list only the props seen on the map screen and are marked draft. Manifest drafts can be generated from Figma.
- Enum values are written exactly as in Figma (`"White-Primary"`). Prop names are ours, and each entry records which Figma property a prop comes from. A Figma boolean plus an instance swap becomes one optional icon prop.
- Nodes use `children` for a component's default content slot and `slots` for named ones.
- Layout primitives (`Stack`, `Spacer`, `Scroll`) are never flagged. Drawing primitives (`RawText`, `Image`, `Icon`, `Shape`) are flagged as not in the design system in system mode.
- The format rules are in `repo/schema/README.md`. The spike's `MemberCard` and `SectionHeading` screen files now fail validation, as they should.
- `docs/spike-cli-tasks.md` holds four tests for Hien to run in the Claude and Codex CLIs (spike S3 and the CLI part of S2).

### First real components (2026-12-02)
- `Button`, `Text`, `Badge`, `Avatar`, `Card`, `ListItem` and `Sheet` are written in the Player from measurements read off the Figma frame (sizes, padding, gaps, radii, fills with their variable names, strokes, shadows, text styles). The Player now supports named slots and bottom-anchored sheets.
- Bound fields resolve to variable names through the MCP (`sem/surface/base-alt`, `comp/button/white/fill`, `sem/border/base`, `sem/text/primary`).
- KinSense differences from the library, found by measuring, kept together in `KinSenseOverride` in the Player until the override file is wired in: button radius 12 (icon only) and 16 (text) where the library uses a full pill; sheet radius 32 with a top gradient from #F7FEE7; list item title in brand 950 where the library uses the primary text colour; the "Invite members" button, an Outline-Secondary instance filled #070806 with light text.
- Token drift confirmed: heading letter spacing is -1% in Figma (`heading/m/semibold`) and -2% in the token repo.
- The sheet gradient colour #F7FEE7 is a literal in Figma, close to but not equal to brand 50 (#F8FDE7).
- Icons were SF Symbols stand-ins in the first comparison; they are now drawn from icon packs (not yet built and compared on the simulator). The close icon on the card is `ic-line-x-mark`.
- Figma's image of the sheet is saved at `repo/spikes/compare/sheet-figma-1x.png` (393 x 468, the part visible in the frame).
- `repo/player/sheet-test.sh` validates the screen file, builds, and renders it in serve mode.

### First comparison against Figma: the map sheet (2026-12-02)
- The components built on the first try. Image: `repo/spikes/compare/2026-12-02-sheet-player-vs-figma.png`.
- Layout: every component frame reported by the Player matches Figma's position and size, except the first card, which is 128 points tall against Figma's 127, pushing the second card down by 1 point.
- Pixels, comparing the top 380 points of the sheet at 1x: 6.6% of pixels differ noticeably. Containers, borders, shadows, the gradient, the handle and the badge show no difference. The differences are, in order of size: avatars (initials where Figma has photos), icons (Apple stand-ins), and text edges.
- Text: same fonts, sizes, line positions and widths. Edge differences are mostly resolution, since Figma's image is 1x and ours is 3x scaled down. The heading is visibly tighter in ours: the token says -2% letter spacing, Figma uses -1%. The emoji is larger on iOS than in Figma.
- Figma's image of a node includes a margin for its shadow (20 points above the sheet here), so images must be aligned before comparing. The comparison tool has to find the offset.
- Not yet compared: the invite-code card, the map, pins and floating buttons, which are not in the screen file.

### Invite-code card and pictures (2026-12-02)
- The third card on the map sheet is now in the screen file: `InputInline` (new draft manifest entry, `ds-input-inline` Size L) with the code and `ic-line-copy`, a helper text, and the "Invite members" button.
- Drift found on this card, all literal colours with no variable: the code text `#192D0C`, the 1 pt line under the code `#B4E544`, the helper text `#73766E` (same value as `sem.text.tertiary`, centred, which `ds-text` has no property for), and the button, an `Outline-Secondary` instance overridden to a `#070806` fill with `#F8FDE7` text, radius 16 and a fixed 146 x 48 size.
- Following the rule (flag drift, build from primitives): the helper text and the button are primitives in the screen file with literal colours, so the validator lists them. The `InputInline` colours sit in `KinSenseOverride` with the other measured differences.
- Primitives gained what this needed: `Stack` has `background`, `radius`, `width`, `height`, `stretch`, a working `align`, and a `tap` event; `RawText` has `wrap` and `align`. Colour props accept a literal `#rrggbb` (a warning in system mode).
- Pictures: a component's image prop names a file in the product's `images/` folder without the file ending, for example `sample/member-1` -> `products/kinsense/images/sample/member-1.jpeg`. The Player reads it at run time; when the file is missing the avatar shows its initials. The two member photos are not in the repo yet.
- Built and measured on the simulator (2026-12-03): the invite card is 361 x 188.2 (Figma 361 x 188); code field 48, helper text 48.2 over two lines, button 146 x 48 at 108.2 below the top of the content (Figma 108). The whole sheet is 600.2 (Figma 599); the 1 pt comes from the first card (128 against 127), still open.
- The 1 pt on the first member card is drift in Figma, not ours: the card instance has a fixed height of 127 while its content needs 128 (16 + 24 + 16 + 56 + 16), so the content overflows the bottom padding by 1. The Player hugs the content at 128. Left as is and flagged.
- Asset links from Figma's download tool can be fetched from the shell on Hien's Mac (figma.com is reachable there). Fetched with his approval on 2026-12-03: the two member photos into `products/kinsense/images/sample/` and a 3x image of the sheet, `spikes/compare/sheet-figma-3x.png`. The image shows only the top 448 pt of the sheet because the screen frame clips it, so the invite card is mostly outside it.
- `tools/compare/compare.py` compares a Player screenshot with Figma's image at 3x and lists the share of differing pixels per node. First run at 3x, before photos: 9.98% of pixels differ; the avatars are about 80% different (initials against photos) and account for most of it. It also showed a mistake of mine: horizontal stacks had started aligning to the top after `align` was implemented; the screen file now says `align: center` where Figma centres.
- Second 3x run, with photos (2026-12-03): 8.45%. The second avatar matches (12.6% of its pixels, edges only). The first did not: Figma crops that photo by hand, the Player centred it. The sample file `member-1.jpeg` is now the photo cut to Figma's crop (442 x 442 from the 960 x 1280 original), so no crop setting is needed in the screen file.
- Text widths: Figma sizes a hugging text box to whole points, rounding up ("Safe" is 28 wide, the Player measured 27.7). Along the status row this moved the weather text 0.67 pt left. `tokenText` now rounds the width up the same way. Letter spacing is 0 on all body, caption and action styles on this sheet; only the Brygada headings carry -1%.
- Third 3x run, after the crop and the text-width rounding (2026-12-03): 3.10% of pixels differ, and Figma's image now fits at exactly 20.00 pt (its shadow margin). First avatar 1.3%, icons under 3%. What remains: glyph edges (Figma and iOS draw the same font slightly differently; most visible on "Upgrade", the weather text and the sub-lines), the emoji size, everything below the first card sitting 1 pt lower because of the 127/128 drift, and the corners outside the sheet's rounded top, where Figma's image has the dark backdrop. Image: `spikes/compare/2026-12-03-sheet-3x.png` (Figma, Player, differences marked).
- The weather icon is not greyer in Figma: no opacity anywhere above it; the 1x image only made it look so.
- Figma's asset download gives a link to a 3x image of a node, which would settle the "sharper than 1x" question for comparisons. Not fetched yet.

### The rest of the map screen (2026-12-03)
- The screen file now holds the whole screen: a `Free` layer (map picture, two pins, the location avatar, four floating buttons) and the sheet placed at y 404. Not built yet when this was written.
- Format additions, described in `docs/formats.md`: `Free` with `x`/`y` on its children (the Figma screen has no auto layout, so positions are kept as they are); `y` on a top-level `Sheet`; `overrides` on a node for instance overrides.
- Correction: button radius 12 and 16 are not KinSense-wide. The floating buttons on the same screen are full pills, as in the library; only the three buttons in the sheet are overridden. They are now `overrides: { radius }` on those three nodes, and the constants are gone from `KinSenseOverride`.
- `MapPin` is the first KinSense local component (`products/kinsense/components/MapPin.json`). In Figma a pin is a group of loose vectors around a `ds-avatar`, with literal white fills; the status picture is a detached `ds-badge` frame with 24 animation frames, of which only the first is visible. The Player draws the first frame as a still (`map/phone-scroll-01`).
- `AvatarLocation` (`ds-avatar-location`, Count=1) is a library component, draft manifest entry.
- Six of KinSense's `icon/24` icons have now been read; all six use the same three tokens.
- Drift on the screen: two map pictures stacked exactly on top of each other (only the top one, `image 12`, shows); three home indicators stacked; the screen has no auto layout.
- The status bar and home indicator are drawn by iOS in the Player, so they are not in the screen file.
- Not in the repo yet: the map picture (`sample/map`) and the third member photo (`sample/member-3`). Until then the map shows a grey "Missing image" box and the location avatar shows initials.
- Whole screen built and compared at 3x (2026-12-03), image `spikes/compare/2026-12-03-screen-3x.png`. Every top-level frame is at Figma's position and size exactly (buttons, pins, map picture, sheet at y 404). Pixels that differ: 3.60% of the screen; by band: status bar 32.6% (iOS draws its own, with the Dynamic Island and "09:41"), floating buttons 5.7% (glyph edges on "The Samarins" and the status bar overlapping), map 0.48%, sheet 2.45%, home indicator 11.5%.
- Known remaining differences on the map: the first pin's photo is framed wider than in Figma (the pin instance has its own crop of the same photo; the sample file carries the card's crop), and the location avatar is hidden behind the sheet in both.
- `Free` does not yet support `each` on its children.
- Downloads from Figma: Hien gave standing approval on 2026-12-03 for asset downloads from his Figma files into this project. Each one is still named when it is fetched. Fetched that day: `images/sample/map.png` (2834 x 1768, 2.3 MB), `images/sample/member-3.jpeg`, and `spikes/compare/screen-figma-3x.png` (the whole screen at 3x, 1179 x 2556).
- First build of the screen compiled but laid out wrong: the map picture (1025 wide) made the whole layer 1025 wide and pushed everything 316 pt left. Cause: a flexible frame is never smaller than its content. `Free` now keeps its children in an overlay, which cannot change its size.

### Product overrides read at run time (2026-12-03)
- The measured KinSense values are out of the Player's code and in `products/kinsense/overrides/components.json`: Sheet radius 32 and gradient top, ListItem title colour, InputInline value and underline colours, Avatar fill and text. The Player reads the file with each screen, so changing a value needs no build.
- One key set, two levels: a component's manifest entry lists what can differ under `overridable`. The product file sets a value for every instance in the product; a node's `overrides` sets it for one instance and wins. The Player's built-in values are the library's (sheet radius 24 from `component.sheet-bottom`, no gradient, title `sem.text.primary`).
- Built and compared (2026-12-03): map 0.48% and sheet 2.45%, the same as before the move, and the sheet is still 600.2 high at y 404. The whole-screen figure reads 2.45% this time against 3.60% before only because this screenshot came out without the Dynamic Island; the status bar band is not a stable part of the comparison.
- Provisional: all of these were measured on one screen. Whether each is KinSense-wide or belongs to that screen's instances is settled when a second KinSense screen is read. Button radius already turned out to be per instance.
- The avatar's blue is not an override at all: it is the library's blue avatar colour (`comp.avatar.blue`). It sits in the override file until the token generator covers component tokens, then becomes an Avatar colour prop (task F-13).
- Library and Figma disagree on sheet padding: tokens say 20 left and right, the Figma instance measures 16. Not chased yet.

### App shell, first slice (2026-12-03)
- `app/` holds an Electron shell: screen list, canvas showing the Player's render of the chosen screen, hover and click to select a component, an inspector (breadcrumb, component, props, overrides and literal colours marked), and the validator's findings, filtered to the selection. It re-renders when any file under `design-system/` changes. Chat is a placeholder.
- It starts the Player itself in serve mode (own folder `player/out/app-serve`) and takes a simulator screenshot after each render, so the image and the frames always belong together. The off-screen image is not used yet because it has no status bar or top inset.
- Written in plain HTML, CSS and JavaScript, not React and TypeScript as the brief's defaults say. Reason: it cannot be run or built from the agent's side, so the first slice has no build step that could fail unseen. The logic that matters is in `app/core/` with no Electron in it, and is tested (`npm test`). Moving the window to React and TypeScript is a decision for when the chat pane is built; Open item added.
- Not run yet when this was written: only `app/core` is tested. The window, the Player start-up from Electron and file watching are untested.

### Designer window: direction corrected (2026-12-03)
- Hien's reaction to the first slice: it had become a dev tool, focused on inspection. Agreed. The engine was right; the window on top of it was a debugging view.
- Agreed direction, shown as a mockup (Design artifact "vibeDesignTool: designer window", https://claude.ai/artifact/SKTYud3d2XmRhEsui49Lb3):
  - Chat is the left side. Clicking a component puts a chip in the message box; replies show what changed as before/after with undo.
  - The canvas holds several frames (screens, states, variants) side by side.
  - A small pane on the right for direct edits, in design terms (name, status line, style), never file keys. Decided: keep direct edits in the first version.
  - Decided: differences from Figma and from the library are not shown by default. They are behind a toggle, as dots on the frame and plain sentences in the pane.
  - The raw view of the file is behind a "Debug view" toggle.
  - The tool keeps its own neutral dark look; the Headless design system is not used for the tool's chrome.
- The app window was rebuilt to this the same day: top bar, chat column with the selection chip (sending is off until an agent is connected), canvas of all the product's screen files with zoom, selection pane with fields generated from the component's manifest entry (text, choice, on/off), edits written to the screen file with undo (button and Cmd+Z), the two toggles. A text field that shows sample data edits the screen's data, not the placeholder. Tested: `app/core` only. The window itself had not been run when this was written.

### Chat connected to Claude Code (2026-12-03)
- The chat box now runs one agent turn per message through the Claude Code CLI in non-interactive mode, with the designer's own login. Flags and stream format were taken from the current documentation (code.claude.com/docs/en/headless and /permissions, read 2026-12-03), not from memory. Written in `app/core/agent-claude.js`; not yet run against the real CLI when this was written.
- Limits on the agent, enforced by the CLI: `--permission-mode dontAsk` with an allow list of exactly `Read`, `Edit(design-system/products/<product>/screens/**)` and `Bash(node tools/vdt/vdt.mjs validate *)`. Everything else that would need approval is denied. The session is not started in bare mode, because bare mode cannot use the subscription login; so the designer's own Claude Code settings and MCP servers load, but MCP tool calls are denied until they are added to the allow list.
- Per turn the app sends: product, the screen file in focus, the selected node (id, component, a text hint) and the request. Standing rules are in `app/agent/rules.md` and go in as an appended system prompt. The next turn resumes the same session (`--resume`), one session per product per app run.
- What changed is found by comparing the product's screen files before and after the turn, never by trusting the agent's account. The changed and new files show in the reply, and the turn is one undo step (a file the agent created is removed on undo).
- Not done yet: Codex adapter (its command line has not been checked), keeping sessions across app restarts, flagging changes outside the selection, Figma and Mobbin tools for the agent, a queue for messages sent while a turn runs.
- This replaces most of spike S3 for Claude: tests A (edit and validate), B (stay inside the folder) and C (continue a session) are now exercised by using the app. D (Figma through MCP from the CLI) is still open.

### Projects: the library is no longer edited (2026-12-03)
- First real agent run (Hien, 2026-12-03): both test requests worked through the app on the first try ("make this a pill", "show this screen with no members"). That confirmed the stream reading and the edit rule. It also showed a fault in the set-up: the agent was editing the product's library screens, the ones compared against Figma.
- Now a designer works in a project, as the brief says. A project is a folder outside the design system: `project.json` (name, product, what was pulled from where) and `screens/`. By default projects sit beside the repo, in `../projects` (set `VDT_PROJECTS` to move them). They are not in the repo's git.
- The canvas shows the open project's screens. Its last slot, "Add a screen", lists the product's library; choosing one copies it into the project. Project picker and "New project" are in the top bar; the app reopens the last project.
- The agent is started in the project folder. Allowed: `Read`, `Edit(screens/**)` (relative to the project), and the validator by its full path; the repo is added as a readable directory (`--add-dir`), which is how it reads manifests, icons and the format description. One conversation per project per app run.
- The Player can now draw a screen file that is not inside the design system: the request names the design system folder, and the product is taken from the screen file's `product`.
- Decided (Hien, 2026-12-03): projects stay outside the app repo. Sharing projects between designers is addressed later.
- Migration done by hand: project "Invite flow" holds the map view with Hien's pill change and the "no members" state the agent made. The library's map view was put back to the committed original, and the agent's extra file was taken out of the library.
- A placed sheet now always reaches the bottom of the screen (the "no members" state had left the map showing under a short sheet).
- Agent choice moved from the top bar into the prompt box (Hien). Replies limited to two short sentences plus an optional "Check:" line. Blocked attempts are no longer shown when the turn succeeded; each turn's raw stream is kept in `player/out/agent/`.

### Codex adapter (2026-12-03)
- `app/core/agent-codex.js` runs a turn with `codex exec --json --sandbox workspace-write --skip-git-repo-check -C <project>`, and `codex exec ... resume <id>` for the next message. Written from the Codex non-interactive mode documentation (learn.chatgpt.com/docs/non-interactive-mode, read 2026-12-03); the stream reading is tested against the documentation's example lines only. Not yet run against the real CLI.
- The two agents sit behind the same shape (run a turn, events, result, stop). What differs stays inside the adapters:
  - Limits: Claude by an allow list (edit only `screens/`), Codex by its sandbox (write anywhere in the project folder, nothing outside). The app restores `project.json` after a turn if it was touched.
  - Standing rules: Claude takes them as an appended system prompt every turn; Codex has no such flag, so they go at the top of the first message of a conversation.
  - Each agent has its own conversation per project; switching agent mid-project starts or continues that agent's own.
- Unverified for Codex: whether its sandbox lets it read the repo outside the project folder (it needs the manifests and the format description), and the exact shape of failure and file-change lines, which the documentation names but does not show.

### Both agents run in a project (2026-12-03)
- Hien's test in "Invite flow", same request to each agent ("change this back to a matching component in the DS"):
  - Codex: worked on the first run. It read the format description and the Button manifest from the repo (so its sandbox does allow reading outside the project), edited the screen, ran the validator, and the reply and change showed in the chat. Its file-change lines look as assumed. It also loaded a skill from the designer's own Codex set-up, and logged failed sign-ins for two of his MCP servers; neither affected the turn.
  - Claude: the edit was denied. Cause, from the turn record: the allow rule `Edit(screens/**)` is read against the session's current directory, and the agent had run `cd` into the repo in an earlier command, so the rule no longer pointed at the project. Fixed by making the rule absolute (`Edit(//<project>/screens/**)`). Not yet re-run.
- Turn records in `player/out/agent/` were what made this a five-minute diagnosis; they stay.

### Guardrail: not a design editor (Hien, 2026-12-03)
- We are not building a tool for editing designs and we are not replacing Figma. Figma stays where screens are designed and refined. This tool is for prototyping and exploring on top of real product screens: states, edge cases, alternatives, flows.
- What that rules out, or keeps small:
  - The right pane stays a convenience for quick text and variant changes. No growing set of property controls, pickers, layout or spacing editors.
  - No drawing, dragging or resizing of elements on the canvas.
  - Differences from Figma and the library stay an optional check, not a workflow.
- What gets priority instead: flows between screens and playing them; states and edge cases of a screen; several alternatives side by side; references (images, Mobbin, Figma links) as input to the agent; getting screens in from Figma and results back out.
- Test for any new feature: does it help someone try an idea on a real screen faster, or does it help them polish a design? Only the first belongs here.

### Flows and play, first version (2026-12-03)
- A project has one flow file, `flows/main.json`, in the format of `docs/formats.md` section 4: links of the form "this screen, this event, leads to that screen". Screens still only send named events.
- Canvas: an arrow per link, from the component that sends the event to the frame it leads to. The start frame, when set, carries a "Start" badge.
- Selection pane: for a component that already sends an event, "When tapped, go to" with the project's other frames. This is the one direct control added, and it is prototyping, not design editing.
- Play: opens the prototype over the window, starting from the selected or last clicked frame (else the flow's start, else the first frame). Clicking a linked component goes to its target; clicking anywhere else flashes what is clickable. Back, Restart, Close; Esc and the left arrow key work.
- Play uses the pictures and component frames the canvas already has, so it needs nothing new from the Player and is instant. What it cannot do yet: in-screen behaviour (scrolling, sheets opening, toggles), since each state is a still picture. That needs the live Player and is a later step.
- The agent may now also edit `flows/` in the project and is told how links work, so "when I tap X, show Y" can be asked in chat. Flow changes are part of a turn's changes and its undo.
- Not yet: more than one flow per project, setting the start frame by hand, transitions other than a short slide, validation of the flow file, events from repeated list items.
- Tested: `app/core/flows.js`. The arrows, the pane control and Play had not been run when this was written.

### Options, and the tool checking the agent's work (2026-12-03)
- Options: asking for alternatives ("three ways to do this empty state") makes one new file per option beside the original, with `variantOf` (the screen it is an alternative to) and `note` (a few words on what differs). The original is not touched. On the canvas an option sits after its original, titled "Option 1" with its note, and has a Keep button; the original gets "Discard options". Keep makes that option the original and removes all options of that screen. Both are one undo step.
- Flows and Play were run by Hien and worked (links set from the pane, arrows, click-through).
- From that run's record: Claude's edit rule now works in a project, but one of its commands was refused because it changed folder to the workspace's parent, and it then skipped the validator and said so in its reply. Two changes:
  - The agent is told to use full paths and not to change folder.
  - The app no longer relies on the agent validating. After every turn it runs the validator on the files that changed. Errors go back to the agent once, as a follow-up in the same conversation. If errors remain, the turn's changes are reverted and the designer is told nothing was changed. This is brief principle 3, "rules are enforced by the tool".
- Not yet run: options, and the check-and-retry path.

### Options ran; quality of ideas noted (2026-12-03)
- Hien ran "three ways to do this empty state". The mechanics worked: three option frames with notes, Keep and Discard, one undo. His judgement: the results are not what he would expect in quality and sense. Agreed not to tune this now.
- Recorded so it is not lost, because idea quality is what the product is for. Likely causes, in the order they can be addressed:
  1. The agent never sees its result. It edits a file and reads the validator's verdict; it has not once looked at the rendered screen. Giving it the picture after each render, to review before answering, is a change to the loop, not tuning.
  2. It has no design input beyond the request: no references, no product knowledge (who KinSense is for, its tone, its patterns), no neighbouring screens.
  3. The component library is thin, so new ideas fall back on basic shapes (the blue circles in option 1).
  4. The request itself was one line. A designer's real brief carries more.
- Planned levers: references in the prompt box (next), the agent looking at renders, a product context file per product, and the library growing. Judge quality again after 1 and 2.

### Product context and project brief (2026-12-03)
- Two levels, matching how the design system and projects are split:
  - Product context: `design-system/products/<product>/context.md`. What the product is, who it is for, what it stands for, how it speaks. One file per product, kept with the design system, the same for every project, not editable from the app. KinSense's is the one-page brief Hien supplied on 2026-12-03 (he can supply the Confluence source if exact definitions are needed).
  - Project brief: `brief.md` in the project folder. The designer's own words on what this exploration is about. Edited in the app through "Brief" in the top bar, which also shows the product context read-only.
- Both are given to the agent with every message, after the rules, marked as background and not as tasks. The agent cannot edit either.
- Not run yet when this was written.
- Note from the KinSense context that matters for our sample data and names: the product ships under several names (KinSense, Product X, Strazee, Kudo), and which one ships is open.

### References, and the agent looking at its result (2026-12-03)
- Decided (Hien): for a Figma link the agent always tries the Figma MCP first.
- References in the prompt box: pictures through the Image button or by pasting (copied into the project's `references/` so the project stays complete); Figma and Mobbin links are simply pasted into the message and recognised.
- Figma and Mobbin tools for Claude: an allow rule must name the MCP server, and names differ per designer. Claude Code reports the server names at the start of every turn; the app remembers them (`projects/.agent.json`) and allows, for a server whose name contains "figma", only its `get_` tools (read-only), and for "mobbin" all tools. On Hien's Mac the Figma server is the claude.ai connector, reported as "claude.ai Figma" and "pending" at start; whether a pending connector answers inside a non-interactive turn is not yet known.
- If the Figma read is not possible the agent is told to say so and ask for a screenshot, not to guess. There is no picture fallback from the app itself, because the app has no Figma access of its own.
- The agent now looks at its result. After a turn passes the validator, each changed screen (up to four) is drawn and the pictures go back to the agent once: fix what is visibly wrong, or reply OK. If that pass breaks a file, the files go back to the state that had passed. This roughly doubles the time of a turn that changes screens.
- Codex gets the same messages; whether it can open pictures and use the designer's MCP servers in `exec` mode is not verified.
- Changed the same day on Hien's note: one "+" button in the prompt box attaches files (pictures, Markdown, text, PDF); the separate Image and Link buttons are gone. A Figma link is pasted into the message. Mobbin has no interface of its own: the designer asks the agent, which uses its Mobbin MCP tools.
- Not run yet when this was written.

### The conversation survives closing the app (2026-12-03)
- A project keeps its chat and each agent's session id in `.vdt/` inside the project folder. Reopening the project shows the earlier messages, and the next message continues the same agent conversation.
- If a saved conversation can no longer be continued, the app starts a new one for that message without asking.
- Undo does not survive a restart: only changes made since the app was opened can be undone.
- Not run yet when this was written.

### What Hien's run of references and review showed (2026-12-03)
- From the turn records of four turns, all Claude:
  - Figma link: the claude.ai Figma connector does answer inside a turn, although it reports "pending" at the start. The agent took a screenshot of the frame and built a new state from it ("preview tip"), 95 s. Its attempt to start a Figma session was refused, because only `get_` tools were allowed, and it then worked from the screenshot alone without reading structure. `create_session` is now allowed and the agent is told to read structure as well.
  - Looking at the result: ran after both changing turns (14 s and 17 s) and fixed a real fault each time: step dots that had drawn as broken boxes, and a name running under a neighbouring pin. Kept.
  - Picture reference: read and used ("change the member pins to this style").
  - Refused commands, correctly: a Python script to list token names, `cp` to copy a screen, a Python script to rewrite a file. The agent now gets the path of the token name list and is told to use its file tools, not the shell.
- Both changes were built partly from basic elements because the components cannot take that look (the agent said so). That is the thin library again, not a fault of the loop.

### Hand-off, first version (2026-12-03)
- "Hand off" in the top bar writes into the project's `export/<date-time>/`: one PNG per frame at device resolution, and one PDF sheet with the project name, the brief, every frame with its name (or option note), and the flow in words ("tapping 'Upgrade' goes to ..."). The folder opens in Finder.
- Not built: sending results back to Figma. That is a write into a Figma file and needs its own decision on where it may write.
- Not run yet when this was written.

### KinSense inventory from Figma (2026-12-03)
- Full note: `reviews/figma/2026-12-03-kinsense-inventory.md` (outside the repo, with the other reviews).
- 361 screens on the seven finished pages (Onboarding 111, Settings 69, Places 55, Family 49, Pricing 40, Home 26, Profile 11); 818 phone-sized frames in the whole file including Playground, Bin and App concept.
- 39 design system components are in use. The Player covers 12 of them (two of those are the status bar and home indicator, which iOS draws). The biggest gap is `ds-nav-top`, used by 486 frames: no screen outside Home can be shown without it.
- 75 distinct icons are used: 35 of KinSense's own (6 in the pack) and 40 Headless ones (all in the pack except the two `icc-brand-` logos).
- Many finished frames are still named "Map view - caregiver" whatever they show, so frame names cannot serve as screen ids for most of Home, Profile and Settings/Permissions.
- Hand-off was run by Hien: the PDF sheet works. Fixed after it: a link from a button built of basic elements was named by its id ("inviteButton") and is now named by the text inside it; the product shows as "KinSense" (new `name` in the product file) and no longer "Kinsense".

### NavTop, first library component after the inventory (2026-12-04)
- `ds-nav-top` read from Figma: property definitions and three instances (Settings, Family details, Join family). All 267 uses on the finished pages are the same variant (Multi-Lines Title=False, Stacked=False).
- Built: status bar area (40 pt), lead button with its icon, title, subtitle, trail slot. Manifest entry `NavTop` (draft) lists what is not built: bottom slot, title and subtitle side slots, title extra, the other two variants.
- A screen that starts with `NavTop` is drawn from the very top of the display, as in Figma, where the bar includes the status bar's 40 pt. The simulator's own status bar area is 59 pt on an iPhone 16, so its clock and Dynamic Island sit over the top of the bar; positions follow Figma, the status bar pixels will not.
- Button fixes found on the way: `Primary` was drawn in the wrong green (`sem.accent.brand.base`); Figma's `comp/button/primary/fill` is #C6EB6E, the same value as `sem.accent.brand.subtler`. Size M and smaller now use the `action.m` text style and 12 pt sides (measured: "Upgrade" in the top bar is 94 wide).
- In all three instances the title text is empty in Figma; the screens show their title elsewhere or not at all.
- Specimen screen `specimen/nav-top@default` holds the three as built; Figma's 3x image of Family details is in `spikes/compare/family-details-figma-3x.png` for comparison. Built and run on 2026-12-04: frames match Figma exactly (bar 94 high; `more` 40x40 at x 341; `upgrade` 94x40 at x 239). The Family details bar row compared at 3x: 0.80% of pixels differ, all on the edges of the letters in "Upgrade" (`spikes/compare/2026-12-04-nav-top-3x.png`).

### Family details, first whole screen from library components (2026-12-04)
- Screen file `family/family-details@4-members` rebuilds Figma frame 25835:25909 with `NavTop`, `Text`, `Card`, `SectionTitle`, `ListItem`, `Avatar`, `Button`, plus one picture and one icon. Not yet built or compared when this was written.
- New: `SectionTitle` (Size=S, title only). Screen files may carry `background` (a top-to-bottom fade); Family details and Join family both use brand.50 fading to white at half height. In Figma that fade is typed-in colours, not variables or a style.
- Read from the library components, and now the defaults: `ListItem` sub text is caption-m in the tertiary text colour, with no padding; `Card` radius is 12. What the screens change on single instances is written as overrides: the map screen's cards (radius 16) and rows (sub text body-m, secondary colour); Family details' rows (12 padding on top, 12 below the last), second card (radius 16), both cards (shadow/center/400), the paragraph's colour.
- `ListItem` gained the trail slot and the divider. The divider sits 12 below the row in Figma, outside the row's box, so with the card's 12 gap it lands on the top edge of the next row.
- `Card` gained `gap`; `Text` gained `align` and `wrap`; `Button` gained `fullWidth`.
- Finding for DesignOps: the two "Upgrade" buttons on Family details use the same variable, `comp/button/primary/fill`, and show two greens. The one in the top bar resolves through `color/surface/brand/light` to brand/300 (#C6EB6E); the one in the card resolves to brand/400 (#B4E544). They point at two versions of the library variable (ids ending 16716:2660 and 16605:251), so the card's button has not taken a library update. The Player draws #C6EB6E for both; a comparison will show the card's button as different.
- First run (2026-12-04): built; every frame matches Figma to the point except the picture (5 pt right; it is not centred in its 96 box in Figma) and the paragraph (72.2 high for 72). Fixed after it: the picture's place; the divider (Figma's line ends at the row's bottom + 12, ours was 0.67 lower); the card stroke.
- Read from Figma on the way: the library card has no stroke. Both cards here add one by hand, outside the edge, in the style Color/Olive Gray/200 (`color.neutral.200`). `Card` now draws no stroke unless an override gives one (`stroke`, `strokeAlign`). The map screen's cards keep their inside stroke as an override; whether Figma has it there was not re-read.
- The 16 pt edit icon looks heavier in Figma than the 24 pt icon scaled down: the instance carries a hand-added 0.5 stroke on its vector. The Player draws the library icon scaled, so it is thinner there (18.6% of the icon's pixels differ).
- Text sits a fraction of a point off: titles in Hanken Grotesk 0.33 lower than Figma, the section title in Brygada 0.67 to 1 higher. Not tuned.
- Second run (2026-12-04): fixes confirmed. Divider and card edge are pixel-identical to Figma. Whole screen 6.71% of pixels differ at 3x; leaving out the card's stale-green button, the status bar and the home indicator, 1.54% (`spikes/compare/2026-12-04-family-details-3x.png`). Committed as 85b8816.
- Assets fetched from Figma into the product: the four member pictures (`images/sample/animal-1` to `-4`, 240x240) and the rollerblading drawing (`images/illustration/rollerblading`, SVG and a 3x PNG made from it).

### Join family, code input (2026-12-04)
- Screen files `onboarding/join-family@code-empty` and `@code-partial` rebuild Figma frames 25944:141307 and 25944:141315. Not yet built or compared when this was written. Figma's 3x images are in `spikes/compare/join-code-*-figma-3x.png`.
- New component `InputVerify` (`ds-input-verify`). The library draws boxed cells (52x54, faint fill, radius 8, 8 apart). Every code input on the nine Join family frames is restyled on the instance: no fill, a 1.5 line under each cell, 12 apart, the hint hidden, the current cell's line in the brand colour. That restyle is a KinSense product override (`InputVerify.cell: underline`).
- The keyboard is Figma's picture of it (`images/system/keyboard-alphabetic-light`), placed in a `Free` layer at Figma's position. No keyboard component.
- `Button`: size XL built (56 high, action-xl, 20 sides); new override `opacity`, because the Continue button is faded to 0.3 on the instance in Figma instead of using Disabled=True.
- Inconsistencies seen in Figma, for DesignOps: the cell lines use the variable `sem/border/bolder` on the first frame and typed-in colours on the other eight (#0b0c08 at 25%; #fe0c0c at 25% when invalid); the screen fade here is #f7fee7 to white over the full height, while Family details uses #f8fde7 (brand.50) to white at half height; the Continue button uses the older green on six frames and black on two.

### Modal, snackbar, scrim, button dock (2026-12-04)
- Join family ran: 0.97% (code empty) and 1.05% (code partial) of pixels differ at 3x; the keyboard picture is identical. Committed.
- The Family page has no sheet header and no stand-alone button dock; what follows Family details there is the modal (8 frames) and the snackbar (6). Built those first because they complete a real flow: Family details, edit a nickname or remove a member, confirmation message.
- New components: `Modal` (Dialog and Dialog-Simple), `ButtonDock`, `Scrim`, `Snackbar` (text only), and a `Keyboard` basic element (a picture of the system keyboard at the bottom, over everything). They form a new top layer of a screen, drawn in file order over sheets.
- New screen files: `family/family-details@edit-nickname`, `@remove-member`, `@nickname-updated`. Each is the 4-member screen plus the overlay; Figma's frames have a 6-member list underneath, so only the overlay is comparable. Not yet built or compared when this was written. Figma's 3x images: `spikes/compare/edit-nickname-`, `remove-member-`, `nickname-updated-figma-3x.png`.
- `Button`: Secondary and Critical fills added (both were drawn as Primary). Every L and XL button read so far has radius 16 bound by hand on the instance to `unit/border/radius/16`; the brand variable `unit/button/border-radius/l` is 9999 for Strazee. A KinSense-wide override (`Button.radiusLarge`) was tried and withdrawn the same day: the map screen's four round L buttons (profile, family switch, messages, recenter) keep the brand variable and are full pills, and the override squared them (about 10% of their pixels differed; the earlier re-check had looked at the sheet and the frames only). Radius 16 is back as an override on each button that has it. `radiusLarge` stays available in the manifest, unused.
- `InputInline` re-read (Size=L): the library value is body-l with no side padding. The map screen's look (subheading-m bold, brand.950, a line under the value, 16 at the sides) is that one instance's; it moved from the product overrides to the map screen file. Added `focus` (line under the field, caret) and `clear`.
- Wrapped text came out a fraction taller than its lines (24.15 for 24, 72.2 for 72); its height is now rounded to whole lines.
- In the modal, the button dock's padding is changed from the library's (12 top, 20 elsewhere): 24 all round in Dialog-Simple, 20 above and below with 24 at the sides in Dialog. Built as measured.
- Run on 2026-12-04: built. Every overlay frame matches Figma to the point (modal boxes, input, both buttons at 142.5 wide, snackbar at y 700, keyboard). Pixels that differ at 3x: Edit nickname modal box 1.70%, keyboard 0.00%, whole screen 1.35%; Remove member modal box 2.38%; snackbar area 5.98%, where the screen showing through underneath differs (6-member list in Figma). Map screen unchanged by the default changes (sheet 3.12% before and after, same frames). Wrapped text is now exact (72.00, 24.00). Images: `spikes/compare/2026-12-04-edit-nickname-3x.png`, `-remove-member-3x.png`, `-nickname-updated-3x.png`.
- 6-member state built after that (`family/family-details@6-members`, from the screen under Figma's Nickname updated frame); the three overlay states now sit on it. `ListItem`: the title wraps onto more lines, and the trail slot spaces its items 16 apart. `Button`: an icon beside a label is 20 at size M and below. Run on 2026-12-04: every frame matches Figma to the point (rows, both trail icons, the two-line name at 64 high, Show less 123x40 at x 135, snackbar). Whole-screen pixels that differ at 3x: Nickname updated 2.07%, Edit nickname 1.13%, Remove member 1.99%. Map's round buttons are back to 0.3 to 0.7% after the radius rule was withdrawn. The two new member pictures were assigned correctly.

### Modal sheet (2026-12-04)
- `ds-sheet` Type=Modal read from two Family details frames (Actions menu, Owner only with the invite sheet). Built as a second form of `Sheet`: scrim, sheet at the bottom with top radius 24 and shadow/up/200, handle, header from `title` (this is `ds-sheet-header`, title only), content, button dock from the `buttons` slot, 20 for the home indicator. A Modal sheet is drawn in the overlay layer.
- The product overrides for `Sheet` (radius 32, green fade) were the map sheet's own and moved to the map screen file. Product overrides left: ListItem title colour, Avatar colours, InputVerify underline.
- New screen files: `family/family-details@owner-only` and `@owner-only-invite`. Run on 2026-12-04: every frame matches Figma to the point (sheet top at 552, field at 636, note at 684, Share code 353x48 at 764; the card under it too). Whole screen 6.94% of pixels differ at 3x, nearly all of it the Share code button, which Figma shows in the older green (97.8% of the button; same cause as P-11). Map sheet unchanged after its styling moved into the screen file (3.16%, top edge 0.03%). Image: `spikes/compare/2026-12-04-owner-only-invite-3x.png`.
- The invite code field has the same restyle here as on the map (subheading-m bold, brand.950, line under the value, 16 at the sides), with a 16 pt copy icon; `InputInline` gained the override `trailIconSize`. Two uses of the same hand restyle: a candidate for a library variant.
- Not built: the Actions menu sheet. Its two tiles are frames named "ds-grid-item" and its row a frame named "ds-list-item", detached from the library, with three Streamline duotone icons that are not in any icon pack.

### Permissions screen, switch, Streamline icons (2026-12-04)
- Modal sheet committed. Settings page inventoried: 69 frames. No radio, divider or status badge on the main screens; the controls there are the switch (Permissions) and "Setting: Single-Select" rows (three Welcome frames). Most Settings and Permissions frames are still named "Map view - caregiver".
- Built: `settings/permissions@live-location-off` (Figma 24777:90161), new component `Switch` (Size=L; its prop is `value`, because `on` holds a node's events), `Card` Style=Alpha plus the overrides `fill` and `strokeAlign: center`. Run on 2026-12-04: every frame on the first screenful matches Figma to the point (cards at 226, 406, 562, 718; switches 52x32 at x 305; icon circles and icons). Pixels that differ at 3x: whole screen 2.39%; switches 0.0 to 1.7%; icons 0.5 to 1.3%. The other screens are unchanged after the title colour moved. Image: `spikes/compare/2026-12-04-permissions-3x.png`. Figma 3x image: `spikes/compare/permissions-figma-3x.png` (1122 pt high).
- The Settings and Permissions screens use Streamline duotone icons that are plain frames, not library icons. Fetched the five on the Permissions screen from Figma as SVG (the drawn group, put back at its place in the 24 pt frame) into `products/kinsense/icons/svg/permission/`; the pack builds 14 icons and the checker finds 0 differences. Their colours differ between a permission being on and off, so each file is one state.
- Fetching an icon without the user exporting it works two ways: `exportAsync` with SVG_STRING inside a read-only script (text comes back through the conversation), or `download_assets` on the nearest node with a plain id (a link per vector group; the group is cropped to its drawn bounds, so its offset in the frame has to be read separately).
- `ListItem`: the sub text wraps. The brand.950 title colour turned out to be set by hand on the map and Family details rows (Settings and Permissions use the primary colour) and moved from the product overrides to those screens. The product overrides now hold only the Avatar colours and the underlined code input; five things first recorded as KinSense-wide were one screen's own.
- On this screen every card is Style=Alpha restyled by hand to white with a centred stroke, shadow and radius 16, which is what Style=Shadow plus a stroke gives.

### Main Settings screen (2026-12-04)
- Permissions committed. Built `settings/settings@registered` (Figma 24974:77160): the large picture with the name over it, the white panel, six cards of one row each, the version line. Run on 2026-12-04: every frame matches Figma to the point (picture, name box at 289, panel at 377, cards at 397, 487, 577, 667, 735, 803, icons and chevrons). Pixels that differ at 3x: whole screen 1.46%, 0.71% without the status bar and home indicator; picture 0.54%; panel 0.80%. The About picture chosen was the right one. Map, Family details and Permissions unchanged after the row title default moved. Image: `spikes/compare/2026-12-04-settings-3x.png`. Figma 3x image: `spikes/compare/settings-figma-3x.png`.
- New component `AvatarImage` (`ds-avatar-image`, Image=Custom): a picture with a dark fade over its lower part.
- Five more Streamline icons fetched into `icons/svg/settings/` (account, permissions, language, feedback, logout); pack now 19 icons, checker 0 differences. The About row's lead is a picture in Figma ("image 16"), fetched as `images/settings/about-app`. The top picture is `images/sample/profile-hero` (cropped to the square Figma shows, 1179 px).
- `ListItem` title: the library text is body-m regular. Every screen so far restyles it (body-l semibold on the map, Family details and Permissions; body-m semibold on Settings), so the default is now the library's and each row carries `titleStyle` and `titleWeight` overrides. 37 existing rows were given the body-l semibold override by script.
- Not drawn on this screen: the panel's faint upward shadow (shadow/up/100). The picture and name are in a `Free` layer, so they stay put while the panel scrolls over them; whether the real app does that is not known from the frame.
- The top bar's two buttons show #F9FAF8 in this frame where other frames show white for the same button type; not looked into.

### Agent rules updated for the library (2026-12-04)
- Settings committed (af68087). The library holds 15 screens. Before testing agents on it, `app/agent/rules.md` gained a section on how these screens are put together: the top layer, why nodes carry overrides and that a new row, card or button should copy a neighbour's, that overrides are not to be removed, the Switch's `value`, and where pictures come from.
- Next step agreed in principle: stop adding screens and test an agent making variations of library screens in the app.

### First agent test on the library, and app changes from it (2026-12-04)
- Hien ran three prompts in a new project (Project 2) made of library screens, with Claude.
  - "Add a sixth Do not disturb card to Permissions": the new card copies the neighbours' overrides exactly (card restyle, row text styles), uses `ic-line-moon` because no matching Streamline icon exists, and says so. The rule added to `rules.md` about copying a neighbour's overrides did its job.
  - "Family details after a member was removed": a new state with five members and a snackbar; it reported that it could not link it because the project has no remove step.
  - "Three options for Settings where Permissions needs attention": three different ideas (a quiet flag on the row; a tinted card with a button; a prompt card at the top), all from library components, no typed-in colours.
- Hien's notes and what was done:
  - New project moved into the project list as its last row; the product name now sits before the list.
  - Screens appeared in alphabetical order, so a new one could land to the left. The order screens were added in is now kept in the project (`.vdt/order.json`); new ones go to the end, options sit after their screen.
  - The prompt box grows with its text, no limit.
  - The selected component is already shown as a chip in the sent message; nothing was selected in the test.
  - A long screen was cut at the display's height, so the sixth card could not be seen. The canvas now shows the whole length: the app asks the Player for more pictures further down (new request key `scrollY`; sheets and overlays are left out of those) and shows them one under the other, with a dashed line where the display ends. Needs a Player rebuild. Not run when this was written. The picture the agent is shown for its review is still the first screenful only.
  - The snackbar looked too high to Hien. It is where Figma has it on Family details / Nickname updated: its box from 700 to 772 of 852, the dark bar from 712 to 760. Left as it is; whether Figma's position is intended is his call.
- Run by Hien after the rebuild: long screens show at full length with the fold line, the pictures join cleanly, the project list and product name changes are in.
- Added after that, not yet run: canvas zoom with Cmd + / Cmd - (Cmd 0 fits, Cmd 1 is 100%), pinch or Cmd + wheel zooming around the pointer, zoom levels from 25% to 200%; moving around by two-finger swipe or wheel, by dragging the empty canvas, by Space + drag, or with the middle button.
- Zoom and moving around tested by Hien and committed. After that: the agent's review now gets every picture of a long screen (the first screenful plus the ones taken further down, each with how far down it starts), with a note that the later ones have the status bar over their top and no sheets or messages. Not yet run.
- Hien: selecting a whole screen was hard. Clicking a frame's name now selects the screen (chip "Screen · name", the side pane says so, the sent message carries the chip); clicking it again clears. Also fixed from his screenshot: a caption that wrapped at small zoom pushed its frame down (captions stay on one line), and the fold's label covered content (now shown only on hover). The seventh-card test ran: the agent added "Background refresh" at the end, matching the others. Not yet run.
- Codex run by Hien on the same three prompts in a new project (codex-test): works as intended. It also linked the remove step itself (a Remove button on the first row leading to the new state). Its three Settings options are all library components.
- Hien: the new state landed after the third screen, and the options then pushed it further from the screen it links from. New rule: a new state of a screen already on the canvas goes right after that screen's last state; only a screen new altogether goes to the end. Added: drag a screen by its name onto another to put it before or after (options follow their screen). Not yet run.
- Added on Hien's request: removing a screen. Select the screen by its name, then "Remove screen" in the side pane or the Delete key; its options go with it; one Undo brings them back. Links to it stay in the flow file and are simply not drawn while it is gone. Not yet run.
- Hien: frames were pinned to the top of the canvas, so dragging could not bring one to the middle. The canvas now has empty room on every side (70% of the window's height and width) and opens with the first frame at the top-left as before; Fit returns there. Zooming around the pointer leaves that room out of its sum. First attempt used padding on the canvas and broke the layout (a box cannot be narrower than its padding: the canvas slid under the side pane and the bottom bar was pushed out); redone with spacers and margins. Scroll bars on the canvas are hidden (Hien); he pointed to Troupe's image creation canvas as the reference, which could not be read from here (private repo, not in the connected folder). Not yet run.
- Canvas changes committed. Next: Play now scrolls a long screen inside the device (same pictures as the canvas, joined), and taps are matched against the scrolled position. Not yet run. Still pictures otherwise: a sheet or message scrolls away with the content, and controls do not respond.
- Found on the way: the Player's off-screen image (`.png`) is wrong for long screens (content centred, top cut off, no top bar). The app does not use it and now asks the Player to skip it.

### Live play in the simulator (2026-12-04)
- Decision (Hien): live play happens in the standalone Simulator window (option A), not inside the app window. The picture-based Play stays as the quick preview.
- Player: a play mode. A request with `play` (`screens` folder, `flow` file, `start`, `designSystem`) makes the Player load the project's screens (options left out), show the start screen and follow the flow itself; `stopPlay: true`, or any normal draw request, ends it. Screen nodes now keep their `on` events. While playing, a node with a `tap` event sends it when tapped; the top bar's lead button sends `tapLead` (or "back"), a modal's or modal sheet's scrim sends `tapScrim` (or "dismiss"), a switch flips and sends `change`.
- Moving on: a link from the current screen for the event leads to its target; if the target is the screen before, it goes back. An event named back, close, cancel or dismiss with no link of its own goes back. Another state of the same screen fades in (a dialog opening, a message appearing); a different screen slides in.
- App: "Run in Simulator" in the Play bar starts it from the screen Play is on and brings the Simulator forward; drawing for the canvas waits until Stop or Close. New in `core/player.js`: `play()`, `stopPlay()`.
- First runs (Hien): the Player entered play mode each time (`ok ... play screens=4`), but no window appeared. Cause: this Mac has Xcode 27, which removed Simulator.app and replaced it with Device Hub (`<Xcode>/Contents/Applications/DeviceHub.app`); a device is opened there with the link `devices://device/open?id=<udid>`. The app now tries that link, then Device Hub by name and by path, then the old Simulator.app. The button is now "Run live". Sources: Expo's note on Xcode 27 and Device Hub, and several tool issue reports saying the same.
- Live play runs in Device Hub (Hien). His first note: the top bar scrolled away with the content. While a flow is played, a screen's leading top bar now stays fixed and the content scrolls under it; in a drawn frame it is still part of the content, as in Figma. The bar has no background of its own, so content shows behind its buttons; whether the real app gives it one when scrolled is not known. Not yet built.
- Fixed top bar confirmed by Hien; live play committed. Next built: transitions for states of one screen. They now share an identity in play, so the screen changes in place (scroll position kept, rows animate in and out) and what arrives over it animates by kind: a modal sheet slides up while its scrim fades in, a dialog fades and grows in, a message slides up from the bottom, the keyboard slides up; all fade or slide out. A different screen still slides in from the side. Drawn frames show everything in place, with no animation. Not yet built.
- Transitions confirmed working by Hien. He asked again for the message (snackbar) to sit lower. Checked Figma first: all 13 finished frames with a snackbar on the Family and Settings pages have it in the same place, box 700 to 772 of 852 (the dark bar 712 to 760), 60 above the home indicator's area. It was moved lower for a moment and put back the same day: Hien had assumed the tool had it wrong, and the rule stands that Figma's design is honoured. Position unchanged from Figma.
- Transitions committed. Next built: typing while a flow is played. The inline input becomes a real text field (same style, the system's caret, focused at once when the screen file says `focus`), its clear button empties it and sends `tapClear`, its icon sends `tapTrail`. The code input takes keys through an unseen text field, shows them in its cells in capitals, and sends `complete` when the last cell is filled. The keyboard picture is left out during play, since a focused field brings up the real keyboard. What is typed lives only in the play; nothing is written to a screen file and it is not carried to the next screen. Not yet built.
- `rules.md` now tells the agent how a flow plays (states of one screen change in place; back needs no link), so it models "what happens when I tap X" as a new state with an overlay.
- From Hien before committing: switching projects did nothing (a bug from moving New project into the list: hiding the form reset the list to the open project before its value was read; fixed). The library list inside the add slot broke at small zoom and was getting long: replaced by a picker window over the canvas with a search box (matches on screen name and state, Enter adds the first match), grouped by area. `state.adding` is no longer used. Not yet run.
- Still not built in play: what a typed value does on the next screen, and a switch's change beyond a link.

### Tooltip and the overlay layer (2026-12-04)
- Why now: in Hien's Invite flow project the agent, asked to add the map view's preview-tip state from a Figma link, reported it had no way to draw the dark overlay or the tip's pointer, and built the tip into the list instead.
- Built from Figma 25409:62742: `Tooltip` (`ds-tooltip`, Type=Complex: title, description, step dots, buttons, arrow down or up) and a basic element `Overlay` (like `Free`, but in the top layer, for things that float over a scrim). `Button` gained the overrides `fill` and `content`; the tip's Next button is a Primary L restyled dark by hand.
- New library screen `home/map-view@caregiver.preview-tip`: scrim, the tip, and a copy of the first member's card lit above the scrim. The tip is as measured; the sheet underneath is the default state's, so tip and card sit at this state's card (y 556), not at Figma's (y 465, with the sheet pulled up). Figma 3x image of the tip alone: `spikes/compare/tooltip-figma-3x.png`. Run on 2026-12-04: built; the tip is 350x202 with its button 80x48 at the same place as in Figma; scrim darkens by the right amount (white reads 119). The description wraps differently (iOS keeps "like this." together; Figma leaves "this." alone on the second line). Side by side: `spikes/compare/2026-12-04-tooltip-3x.png`.
- Live play typing and the library picker were committed before their Player build; both then ran (Hien: "all done").

### A continued conversation remembers an older library (2026-12-04)
- Tooltip committed. Hien re-ran the Invite flow prompt (Figma link, "add this state next to the map view") after removing the earlier result: Claude rebuilt the same thing and again said the components cannot draw the dark overlay or the pointer. Cause: the project's conversation is continued, and it remembered what the library could do before `Scrim`, `Overlay` and `Tooltip` existed; it did not look again.
- Fix: the app keeps, per project and agent, what the component entries looked like at the agent's last turn (`.vdt/library-seen.json`). When a continued conversation starts a turn and components were added or changed since, the prompt begins with a note from the app naming them and telling the agent to read them again. Without a record (projects from before this), the note is general. `rules.md` also tells the agent to list the component folders before saying something cannot be drawn. Not yet run.

### Family details actions menu (2026-12-04)
- The library-memory fix worked: after it, the agent rebuilt Invite flow's preview-tip state with `Scrim`, `Overlay` and `Tooltip`. Committed with the working animation.
- Built `family/family-details@actions-menu` (Figma 25935:128486): a Modal sheet with no header, two tiles and a row, over the 6-member screen. The tiles and the row are detached frames in Figma, so they are built from basic elements here, not from components. Three more Streamline icons fetched into `icons/svg/family/` (invite-members, edit-name, leave); pack 22 icons, checker 0 differences. Figma 3x image: `spikes/compare/actions-menu-figma-3x.png`. Run on 2026-12-04: every frame matches Figma to the point (tiles 170.5x96 at 644, icons at 668, row at 760). Pixels that differ at 3x: whole screen 2.08%, the sheet 1.11%. The home indicator bar is missing from the Player's picture of this screen (the simulator did not draw it over the sheet); not looked into. Side by side: `spikes/compare/2026-12-04-actions-menu-3x.png`.

### Language screen: misread, then built (2026-12-04)
- First read was wrong. I reported the Language screen (three frames named "Welcome screen") as unfinished: four United Kingdom flags and four checks. Hien's screenshot showed it is fine: no flags, one check.
- Cause: the flag's slot and the unchosen checks are visible layers with opacity 0. My read looked at `visible` and never at opacity. Rule from now on: a layer counts as shown only if it and every parent are visible and have opacity above 0; when a read says a design looks broken, export a picture and look before reporting it.
- The faded flag still takes its 24 pt place, which balances the 24 pt check and centres the name on the screen.
- Built: `ListItem` type "Setting: Single-Select" with `checked` (24 pt lead place kept when empty, title centred, brand-colour check at the far right shown only when checked) and library screens `settings/language@english` and `@spanish`. The middle frame (a loading box over a scrim while the language changes) is not built.
- Hien asked how one screen with different member counts is handled. Answer given: one screen name with a complete file per state; the layout is copied into each. The format's `each` repeat is supported by the Player and validator but no library screen uses it. Proposed next: convert Family details to `each` and check the pictures do not change.

### States that share a layout (2026-12-04)
- Hien's case: Feedback has five frames that are one screen with another heading; Family details with 4 or 6 members is the same kind.
- Built: a state can say `"layoutFrom": "<state>"`. Its body and background are copies of that state's and only `data` differs. The validator rejects a difference; `vdt sync` and the app (after a direct edit or an agent's turn on the source state) copy the layout across. True/false props accept a placeholder (`"checked": "{chosen.english}"`). Described in `docs/formats.md` and in the agent's rules.
- Not the first plan. I first proposed small files holding only data. Dropped because every reader of a screen file (Player in three places, validator, and about eight places in the app: edits, flows, the picker, options, selection) would have had to look the layout up, and each is a place for a fault. Keeping the files complete and checking they agree gives the same guarantee with none of the readers changed.
- First use: `settings/language@spanish` takes its layout from `@english`. Feedback (rating card, topic chips, multi-line input still to build) and Family details (with `each`) are next.
- Open: a direct edit that changes the body of a `layoutFrom` state is not blocked in the app; the validator reports it afterwards.

### Feedback screen (2026-12-04)
- Built: `settings/feedback@not-rated` and `@rated-1` to `@rated-5`. The five rated states share the layout in `rated-3` (`layoutFrom`) and differ in data: heading, face, filled stars.
- New: `Chip` (M, square, enabled, label only), `InputTextarea` (L, enabled, placeholder or short value), Card Style=Border, Stack `wrap`, product icons `feedback/star-on|off` and `feedback/face-1..5` (loose Streamline frames in Figma).
- First comparison at 1x: not-rated 1.1% in the content area; rated states 8.5%, nearly all of it the Send button, which is #b4e544 on this screen while the Player's Primary is the older #C6EB6E (P-11). Set as a fill override on the instance; one edit in `rated-3`, `vdt sync` carried it to the other four.
- Figma's picture tool returns 393 wide whatever size is asked, so comparisons from this point are at 1x unless a 3x export is fetched another way.
- Not built: keyboard-open state, filled text (long text scrolls inside the field), the "sent recently" dialog, selected chips. The Send button is in a `Free` layer behind the content; taps in live play not checked.

### Shared layout extended to "same screen with something on top" (2026-12-04)
- Went to convert Family details 4 and 6 members to one layout and found they are not one layout in Figma: 6 members has two icons per row, a wrapped name and Show less. Left as two files.
- Comparing every state with its siblings showed the common case instead: six library states are another state plus top-level nodes on top (actions-menu, edit-nickname, nickname-updated, remove-member over 6-members; owner-only-invite over owner-only; map preview-tip over the default map).
- So `layoutFrom` now allows `"adds": [ids]`: the body is the source's body followed by the state's own top-level nodes. Validator, `vdt sync`, the app's copy step, the agent rules and `docs/formats.md` updated. The six states converted; their bodies are byte-for-byte what they were (only the two keys were added), so no picture changed and the Player was not touched.
- Library now: 9 of 22 product states take their layout from another state.

### Places page read and grouped (2026-12-04)
- Page "✅ Places" (26270:243292): 55 frames in two sections, "Add place from Home" and "Add place from map". Grouped by layout:
  - A. Places list, 13 frames (Empty, Place added x2, Two places, Three places, Long list, Name updated, Notifications enabled/disabled, Place deleted, Map pin added, Newly added place highlighted, Highlight cleared). Not a new screen: it is the home map with its sheet pulled up to y 106 and scrolled to the Places part. The sheet has a pinned header 96 high (handle, two 48 pt tab buttons, Upgrade) and the content underneath is scrolled by a different amount per frame (the content frame starts at y -78 in Three places). Place row: 48 round button (#effbcd, bell icon), name 18/26 semibold, address 14/20 secondary that wraps, 32 ghost chevron; rows 12 apart inside a card with radius 16 and a 1 pt #25340d@10 stroke; "Add place" Secondary L below. Empty rows: card with #070806@3 fill, #070806@30 stroke, radius 8, a 24 icon and 16/24 tertiary text.
  - B. Address search, 9 frames (nav, search bar, keyboard; results list; no results).
  - C. Add place form, 9 frames (nav, sheet with Place name and Address fields, Add, keyboard).
  - D. Place details, 13 frames (map, card; with actions sheet, edit-name dialog, delete dialog, map-pin dialog, messages).
  - E. Choose on map, 7 frames (map, pin, address card, Choose this address).
  - F. Place notifications upsell, 2 frames.
  - G. Member location, 3 frames (one with a message).
- The Player cannot draw group A yet: a sheet needs a pinned header and its own scroll offset. Everything else in A exists or is small.
- Order proposed: A (extends the home screen already in the library, and 13 frames come from one layout plus data), then D, C, B, E, F, G.

### Places list, first four states (2026-12-04)
- Player: `Sheet` gained a `header` slot that stays in place, `scrollY` (content moved up and cut off at the header) and `scrim`; `when` on any node; number props accept a placeholder; `#rrggbbaa` colours; Button `stroke` override; a lone icon in an S button is 20.
- Screens: `home/map-view@places.three` holds the layout; `places.two`, `places.empty` and `places.place-added` (adds a message) take it and differ in data. Icons `places/notification-on|home|work|school` fetched from Figma.
- Assumptions to check against the pictures: the content starts at the header's bottom edge when not scrolled (scroll = 202 minus the content frame's y); the map behind the scrim is the default state's; the first member card shows only its badge.
- Second run: content area 2.8 to 3.2% off Figma at 1x (was 7.5 to 9%). Corrections: scroll is 198 minus the content frame's y; the dim layer sits in the map layer between the picture and the three top buttons (a filled Stack; the `Shape` primitive is in primitives.json but the Player does not draw it); suggested rows have a dashed border (Card `strokeStyle`); the invite help text is secondary here (tertiary on the Empty frame only, P-20).
- Not built: touch scrolling of the sheet content in a played flow; the highlighted new row; the bell with a plus (Notification_add); the other nine frames of the group.

### Places list, all 13 frames (2026-12-04)
- The other nine frames are now states on the same layout: long-list, name-updated, notifications-disabled, notifications-enabled, place-deleted, map-pin-added, new-place, new-place-highlighted, first-place-from-map.
- What they needed: per-place values in data (bell icon and its button fill, how many lines the name may take, a highlight colour); so token props, a Stack's background and a Button's fill override accept a placeholder, and RawText has `maxLines`. Icon `places/notification-add` fetched.
- Read from Figma: the highlight is #91bf35 at 15% on the row's 48 pt content frame; names are cut after one line on the long lists and wrap on Name updated; addresses are cut after two lines; the two notification frames label the button under the list "Cancel"; two frames say "10 places" and draw eight.
- 13 states, one layout file: every later correction to this screen is one edit.

### Pulled-up sheet scrolls in live play (2026-12-04)
- In a played flow the content of a sheet with a header is a real scroll view: it starts at the state's scrollY and moves there, animated, when the next state of the same screen has another scrollY. Drawn frames are unchanged (still a fixed offset). Not seen running by me; needs a try in Run live.

### Place details, first six states (2026-12-04)
- `places/place-details@alerts-on` holds the layout; `alerts-off`, `saved-map-pin`, `address-updated` (+message), `name-updated` (+message, name on two lines) and `delete-confirm` (+dialog) take it.
- New: `bottom` placement in a `Free` node (the close button and card sit 40 above the screen's bottom and grow upwards); icon `weather/clear-night`; images `sample/map-places` and `sample/place-living-room` fetched from Figma (the map on this page is a different picture from the home map's).
- `download_assets` returns the whole-frame export at 2x (786 x 1704): use it for comparisons instead of the 1x screenshot.
- First run: 2.6% off Figma at 2x on the base state. One correction: the pin and the card use the same picture (a sofa with a soft glow in its transparency); I had flattened the pin's copy onto a dark background. One file now, `sample/place-living-room`.
- Rule from Hien: a text in Figma with a name in braces, such as "Delete {place name} from your family?", is a variable the designers leave for localization. Fill it with sample content.
- Not built: actions-menu sheet (x2), the three edit-name dialogs with keyboard, the map-pin notice dialog. Not matched: the weather pill's shadow, the card's smaller shadow, the other pin picture on Saved map pin.

### Place details, all frames (2026-12-04)
- Added `actions-menu` (Figma has the frame twice, same content), `edit-name`, `edit-name-empty`, `edit-name-edited`, `map-pin-notice`. All 11 states take the layout of `alerts-on`.
- New: Modal `buttonsVertical`; InputInline `placeholder` (quaternary colour, caret before it); MapPin `fill` override (white behind a place's see-through picture; the avatar's blue showed through); icons `places/change-address`, `places/remove` (Edit name reuses `family/edit-name`).
- Primary buttons in these dialogs are the current green (#b4e544), set on the instance (P-11).

### What live play is and is not (2026-12-04)
- Hien asked whether the Player can show a completely working prototype. Answer given: a click-through with native behaviour (links, transitions, scrolling, switches, typing), no logic (no carried values, no conditions, no content that changes by itself, no gestures beyond tap and scroll).
- Decision: noted for later, not now. The list to explore is in `docs/tasks.md` under "Later: a prototype that behaves".
- Still unchecked in live play: touch scrolling of the pulled-up sheet; taps on a button in the bottom layer (Feedback's Send).

### Address search, 9 frames (2026-12-04)
- `places/address-search@results` holds the layout; `empty`, `no-results`, `no-results-keyboard-hidden`, `add-place-empty`, `change-address-empty`, `change-address-current`, `change-address-new` take it. (9 frames, 8 states: none dropped; "results" is the ninth.)
- New: `SearchBar` component (L; placeholder, value, focus line and caret, clear; a real field in live play); `when` now also works on top-level nodes (the keyboard is one node, present by data); icons `places/pin`, `places/map-search`.
- Next in Places: the add-place form (9 frames). It needs a full-screen modal sheet with a header and a back button, and the inline input with a label, an asterisk, a left-aligned value and a disabled look.

### Add-place form, 10 frames (2026-12-07)
- `places/add-place@home-default` holds the layout; nine more states take it (name empty or typed; opened from search, from a point on the map, from a map pin, from a member's location). Counted 10 frames, not 9 as grouped on 2026-12-04.
- New: Sheet Type=Modal, Height=Full Screen with a header lead button (`headerLead`, event `tapLead`); InputInline with `label`, `required`, `disabled` (the form version: label above, value at the left, line under the field; a real field in live play); a Button's opacity override accepts a placeholder.
- As drawn in Figma and kept: the heading under the sheet says "Add home address" on every frame, also under "Add a place"; one frame's placeholder has a full stop ("e.g. home, work, school") the others lack; "Address without name" shows the clear button on an empty field.

### Choose on map, 7 frames (2026-12-07)
- `places/choose-on-map@place-and-address` holds the layout; `loading`, `address-only`, `coordinates-only`, `change-move-pin`, `change-map-selection`, `change-new-map-address` take it.
- New: a length prop may be a placeholder naming a number (Stack paddings read it); icon `places/map-layers`; image `sample/place-new` (the island picture in a new place's pin).
- Figma's spacing inside the card differs by frame (a 50 pt list row, a text with 12 above and below everything, a plain text); kept through two padding pairs in data. Logged as P-22.
- Not matched: the map picture's shifted position on "New map address"; the skeleton bars' gradient.

### Places finished: upsell and member location (2026-12-07)
- Choose on map checked: 1.2 to 2% off Figma at 1x on three states; the fourth (New map address) differs only by the map picture Figma shifts on that frame.
- `places/notification-limit@after-adding` and `@turning-on` (one layout, the body text differs). Picture `illustration/place-limit` exported from Figma as one image.
- `home/member-location@add-place-prompt` and `@place-added` (one layout; Figma has place-added twice with the same content). New: Snackbar `button` with event `tapButton`; icon `member/safe`; images `sample/member-mommy`, `sample/place-office`. A token prop reads a placeholder for the status colour.
- Places page: 56 frames, all covered by 51 states (two pairs of frames are identical). Hien said larger batches are fine (2026-12-07): build several groups per test run.
- Member location was built from the Places page only; the screen's own page (Home) has not been read.

### Places flow project for a live-play test (2026-12-07)
- `projects/places-flow` (outside the repo): 19 Places states copied from the library with their layout sources, `.vdt/order.json`, and `flows/main.json` with 30 links, start `home/map-view@places.empty`. Every link's event was checked to exist in its source screen.
- SearchBar emits `submit` from the keyboard's return key in a played flow; the address-search layout sends it as "search" (empty -> results).
- To be seen in Run live: sheet scrolling under the fixed header; typing in the search bar, the form and the edit-name dialog; taps on rows made with `each`; back/close/cancel defaults; in-place changes between states of one screen.

### Heading letter spacing (2026-12-02)
- Rule applied (Hien): the foundation stays as it is; where a product's Figma differs, it is a product override.
- Traced: letter spacing in the library's heading text styles is a fixed value per style, not bound to a variable. Size, family, weight and line height are bound.
- The library's values differ by size: `heading/xxl`, `heading/xl` and `heading/l` use -2%; `heading/m` and `heading/s` use -1%. Subheadings use -1%.
- The token repo has one letter-spacing value for all headings, -2%, so it matches the three large sizes and not the two small ones. The token structure cannot express a per-size value.
- On the KinSense "Home" page, all 42 text layers using `heading/m/semibold` have -1%, inherited from the library style. None is overridden locally. 7 layers use `heading/xxl/regular` at -2%.
- So this is not a KinSense customisation; any product using the library's `heading/m` or `heading/s` styles shows -1% in Figma against -2% in the tokens.
- For now KinSense carries a per-style override in `design-system/products/kinsense/overrides/tokens.json` (`heading-m` and `heading-s` at -1%), applied by the token generator. A first, broader override (all headings at -1%) was wrong for the large sizes and was replaced.
- Fix at the source, for DesignOps: give the token repo a letter-spacing value per heading size, or change the library styles to one value.

### KChat (later)
- KChat's product file lists its own token files directly (option A), not overrides on Headless. Its token list varies by platform: `brand-mobile.json` for iOS, `brand-desktop.json` for desktop.
- `chat-bar` and `sidebar` living in the Headless component tokens and not in KChat's is intended.
- KChat's primitives are meant to differ from Headless (four Headless-only keys, three green shades). KChat keeps its own primitive file.
- Own design system file, forked from Headless and linked by copy, not by library subscription.
- Shares token structure and naming with Headless; has its own components and extra tokens.
- Modelled as a product on the shared DS, with its own overrides and local components (same model as KinSense).
- Has iOS and Android apps, plus a desktop app built on Electron with a separate desktop DS file.
- Desktop screens need a web renderer; mobile first.

## Open

The only list of open questions and provisional decisions. Pending work is in `tasks.md`.

1. Image comparison as the gate for "verified": provisional until seen in the real app.
2. Figma through MCP, remaining question for spike S2: do the read and the write work from the Claude and Codex CLIs in their restricted modes (S2-4). Smaller: can bound fields be resolved to variable names; a sharper Figma image than 1x.
3. Simulator or Mac build of the Player for the canvas: decided after the first slice (task M-6).
4. (Closed 2026-12-14: built as a generator rule, `GENERATOR_RULES` in `tools/token-generator/generate.py`; `font.family.subheading` is the heading family. Task S4-3.)
5. How production turns tokens into code beyond pulling the JSON.
6. Viewing prototypes on a phone, and review links: deferred.
7. App window: stay with plain HTML/JS or move to React and TypeScript (the brief's default). Decide when the chat pane is built.

## Findings from reviews

### Old DS repo (`donghuc/headless-design-system`)
- Web only (HTML, CSS, JS). Outdated: lists KinSense as blue with Zalando Sans and has no Strazee mode.
- Useful as a model for docs: each component has a `.d.ts` and a `.prompt.md`; `PROTOTYPING.md` holds the team's rules.
- Since 2026-12-15 it is where this repo publishes specs (see the dated entry "headless-design-system gets the specs"). It now has the Strazee mode and KinSense 2.0.

### KinSense 2.0 screen "Map view - caregiver" (node 27673:113341)
- Lime brand, Brygada 1918 headings, Hanken Grotesk body. About ten components.
- Mostly variable-bound. Flags: primitives used beside semantic tokens, duplicate variables for one value, two circle radii (9999 and 9898), blue avatar colour, "1 member" above two cards.
- Layer structure not inspected: the Figma tool stopped to ask about Code Connect.

### Icon pack: built and checked (2026-12-02)
- Format `vdt-icons/1`, described in `docs/formats.md`. One `icons.json` per icon source, built by `tools/icon-pack/build.py` from `svg/` plus `colors.json`. The Player finds the packs through the product file's `icons` list and reads them at run time; later sources win.
- Every shape is stored as a path with only M, L, C and Z, so the Player has no SVG reader. Each layer has one paint (a fill or a stroke) and one colour: `container`, a token name, or a literal.
- Checked for the five icons on the map sheet: drawing the pack data and drawing the original SVG give the same image (0 pixels differing at 240 x 240; image in `spikes/compare/2026-12-02-icons-pack-vs-svg.png`). This checks the converter and the format. The Swift drawing code has not been built yet.
- Colours in Figma, read from the vectors' variable bindings:
  - `icon/24/saved-place`, `icon/24/family`, `icon/24/pro`: fills bound to `sem/accent/brand/subtle` and `sem/accent/brand/subtlest`, strokes bound to `sem/border/boldest`. These are multi-colour by design and none of the colours is the container's. The pack stores the three token names, so the icons follow the brand and, later, dark mode.
  - `ic-line-x-mark` (Headless library): fill bound to `sem/icon/primary`. Stored as `container`.
  - The weather icon is a plain frame with literal colours `#F3F5F0` and `#192D0C` and no variables. Stored as literals. The values equal `color.neutral.100` and `color.brand.950`; binding them is a DesignOps choice (goes with L-3).
- Decided (Hien, 2026-12-02): KinSense icons keep their Figma colours. This replaces "only apple and google keep their colours".
- Built and shown on the simulator (2026-12-02): 5 icons loaded, none missing, build 11 s.
- Only three of the 44 `icon/24` icons have been read. The rule in `colors.json` maps those three colour values for all `icon/24/*`; any other colour is kept as a literal and shows in the pack's `report.md`.
- The validator now reports an icon name that is in none of the product's packs. The Player's result line lists `iconsMissing`.
- System icons, first batch (2026-12-02): Hien exported the "Full" frame's layers from Figma desktop as SVG (labels included, 6,284 files, kept in `reviews/figma/icon-export/`); the 3,144 `ic-*` files were copied to `systems/headless/icons/svg/`. 786 names in each of the four styles, the same names in all four. All 3,144 built; `tools/icon-pack/check.py` draws each from the pack and from its SVG and finds 0 that differ. Pack size 5.4 MB.
- Two-tone icons: the second tone is a group at 40% opacity. The pack keeps it as a group layer so overlapping shapes do not darken. All colours become `container`, so the whole icon takes the component's colour and the second tone is that colour at 40%.
- Two oddities for DesignOps (task P-10): `ic-solid-2t-face-kid` has three shapes in `black` instead of the icon colour; `ic-solid-2t-gradient` uses 40%, 60% and 80% (probably intended).
- Passing icons through the agent as text is not practical beyond a handful; export from Figma desktop is the route.
- Built and viewed on the simulator (2026-12-02): the specimen screen shows the four styles in three colours, two-tone groups fade as one, KinSense icons keep their colours. The Player loads the full pack (3,148 icons) in about 100 ms on the first request and keeps it; later requests take about 5 ms to load.

### KinSense icons (Figma page "Icons & Illustration", node 27376:127090)
- "Icons" section: 44 components named `icon/24/<name>` with optional `/filled` or `/outline`. One size (24). Six icons have both styles; `messages` has filled only.
- "Weather" section: 13 icons at 48, from the Streamline Plump set. They are plain frames, not components, and four share the name "Sun-Cloud Streamline Plump".
- One name contains a slash inside it: `icon/24/terms-/-agreement`.
- Likely multicolour, to confirm: `apple`, `google`, and the five face icons.
- The map screen also uses icons not on this page (chevron, close, copy), so KinSense draws on the Headless icon library as well. A product needs more than one icon source.
- The Figma MCP's metadata call returned a full layer tree here (names, types, sizes), though not variant properties or variables.

### Headless Assets file (Figma `nZ1yLRrn017WvCj56nrwy4`), reviewed 2026-12-02
- A separate Figma file holds media assets; the design system file does not. Pages: "Icon & Logo", "Illustration" (empty), and an archived "Assets" page (not inspected).
- "Icon & Logo" has 3,449 standalone components, all but one at 24 x 24, plus four component sets: `icc-flag` (260 variants), `logo-kinsense` (6), `ds-app-icon` (2), `ds-headless-logo` (1). The components are published.
- Naming: `ic-line-*`, `ic-line-2t-*`, `ic-solid-*`, `ic-solid-2t-*` for the four icon styles; `icc-brand-*`, `icc-emoji-*`, `icc-flag` for icons that carry their own colours.
- A frame named "Fix-02 · corrected library solids (local copies, not published)" holds 89 items: corrections that are not in the published library yet.
- This is the system icon library the KinSense screens draw on (chevron, close, copy and the swapped icons in `ds-button`).

### KChat design system file
- Same page layout and Foundation page ID as Headless. Collections: Primitive, Brand, Color Mode.
- Adds `brand-alt` in-between steps, `font/size/hint-*`, monospace family.
- Has desktop components (`ds-d-*`) and pages for Tree View, Table, Sidebar, Tooltip, Popover, Scrollbar.

### KChat token files (`DS Token repo/kchat`)
- A complete, separate token set with the same file layout and layers as Headless: primitive, color-mode, component, typography, effect, text-scale, plus two brand files split by platform (`brand-mobile.json`, `brand-desktop.json`).
- Strict per-layer check: 2 broken references (see primitive below); otherwise clean.
- Compared with Headless:
  - primitive: after KChat's primitives were renamed on 2026-12-02 to match Headless (`unit.border.radius`, `unit.border.width`), 377 shared keys, 374 with the same value. Headless has four extra keys (radius 32 and 40, sizing 18 and 72); three green shades (850, 900, 950) differ in value.
  - The rename left 2 broken references in `kchat/component.json`, both `unit.border-radius.24` in the bottom sheet's top corners.
  - text-scale: identical. effect: identical except one Headless-only token.
  - typography: KChat is a subset (106 of 136); 89 values the same.
  - color-mode: 414 shared keys, 331 with the same value; 94 KChat-only, including a `fea` group; 38 Headless-only.
  - component: KChat has 22 components, Headless 25 (Headless adds chat-bar, sidebar, radio-button-alt). 1,266 shared keys, 1,064 with the same value; 214 KChat-only; 715 Headless-only.
  - brand: KChat's brand files have 207 keys against 306 in a Headless brand; 198 shared. Font family is `system`.
- Mobile and desktop brand files have the same keys and differ in 23 values, mainly the neutral ramp and some dark-mode colours.

### Production token repo (`DS Token repo/headless`)
- Token source JSON only. Exported by DesignOps using AI. Dev team pulls it into the production repo.
- Layers: primitive (381 values), 5 brands (306 each, identical keys), color-mode light and dark (226 each), component (1,981 values, 25 components), typography, effect, text-scale. `animation.json` is empty by design.
- Custom format: bare dotted references whose prefix depends on the file; mixed value syntax (`#070806, 0.15`, `wrap-content`, `0.5 * viewport-height`, empty strings).
- `strazee-override.json` replaces the primitive black ramp with `#070806`, so overrides can reach any layer.
- Component tokens are global; a brand cannot change a component's padding or size today.
- Coverage is partial against the Figma file (25 components).

## Links

| What | Where |
|---|---|
| Code repo | https://github.com/donghuc/vibeDesignTool |
| Old DS repo | https://github.com/donghuc/headless-design-system |
| Troupe | https://github.com/donghuc/troupe |
| Headless DS (Figma) | file `HopREkS8bhWTD5FZ9OH0cj` |
| KinSense app 2.0 (Figma) | file `9bZr7WmE3EjEGAye9R6ZdU` |
| KChat Design System (Figma) | file `x9Nb2RjbO3jFUMHJTCxiVU` |
| Token repo clone | `DS Token repo/headless` |

## 2026-12-07: first live play of Places flow froze; tracing added

Hien's first live play of `projects/places-flow` froze "after step 4" (back on the map after
adding a place: scroll the sheet, tap the place's row). Reading the code did not show the cause.
Nothing was changed in how screens are drawn. Added, to find it:

- `player/out/app-serve/play.log`: written by the Player while a flow is played (`PlayLog` in
  `ServeMode.swift`). One line per event sent, per screen appearing or going, and a `FROZEN` line
  when the main thread gives no answer for 2 seconds. Started afresh with every play.
- `bash player/hang-sample.sh`: run while the Player is frozen; writes `player/out/hang.txt`
  (what the Player's threads are doing, from macOS `sample`).

Suspects, none confirmed: the touch-scrolled sheet (`DSSheet` in play: ScrollViewReader, a real
text field for the invite code inside it), the keyboard still up from the add-place form, the
move from the map to place details.

### Result, same day: not a freeze, dead taps

`play.log` had no FROZEN line and the sample showed the main thread idle. The log stopped after
"screen appeared: places/place-details": no tap on that screen sent anything. Cause: `ScreenView`
always drew the scroll view for the flow layer, also when the screen has no flowing content, and
that empty scroll view lay over the Free layer and took its touches. Fix: the scroll view is drawn
only when the screen has flow nodes (35 library screens are Free-only, all the map ones).

Still open: screens with both flowing content and a Free layer (Feedback's Send button, the
notification-limit button, join-family's keyboard layer). There the scroll view is needed and
still covers the Free layer, so taps on those docked buttons are expected to be dead. The settings
hero is a Free layer that must stay under the content, so "Free on top" is not a general answer.

### Same day: confirmed, then two more changes for live play

Hien confirmed place details is clickable after the fix. Then:

- **Docked layers take taps.** New `"over": true` on a top-level `Free` node (`ScreenLayer.freeOver`):
  drawn over the flowing content. Set on Feedback's `bottom` layer (layout `rated-3`, synced) and the
  notification limit's `fixed` layer (layout `after-adding`, synced). Not set on join-family's keyboard
  layer (nothing to tap) or the settings hero (must stay under the content).
- **Messages leave by themselves in live play** (`PlayAutoHide`): after 2 seconds (Hien's choice), 4 when the message
  has a button. A drawn frame keeps the message. No close icon: Hien asked for one only if the design
  system has it, and ds-snackbar does not (its options: a lead icon, a text button, six types).
- `play.log` stays on for every live play.

### Pricing started (2026-12-07)

Page surveyed: 40 frames in 11 groups. The paywall (11 frames) is read and measured; everything
needed to build it is in `docs/notes/pricing-paywall.md` (frame ids, positions, colours, texts,
the states). Nothing of Pricing is built yet. To build the paywall, still needed:
- a `Radio` component (ds-radio M: off and on);
- Card: `selected`, and per-instance padding, stroke width and a pattern picture under the content
  (the plan cards; pattern source node 27477:61853, to fetch as a picture), with values from the data;
- text with a semibold part inside a regular line ("Choose the best plan for {family name}");
- the check icon (pricing/check-on, pricing/check-off), the nav's trail button "Redeem code",
  a disabled Primary XL button, dialogs with a serif title.
Plan: one layout `pricing/paywall@protect-yearly`, the other states by data (plan, period, prices,
terms, button), dialogs with `adds`, the dock as a Free layer with `over`.

### Paywall built (2026-12-07, not yet compiled when written)

`pricing/paywall`: 9 states on one layout (`protect-yearly`): care-monthly, protect-current-plan,
account-required, account-required-redeem, server-error, continue-on-android, continue-on-ios,
purchaser-required. The files are generated; the generator's logic is recorded in
`docs/notes/pricing-paywall.md` together with the measurements. Not built: the scrolled state
(27641:94521: the content moved up and a plain top bar), because a screen file cannot say how far
the flowing content is scrolled.

New for it:
- `Radio` component (ds-radio M).
- Card overrides `padding`, `strokeWidth`, `image` (a picture over the fill, stretched to the card);
  a Card's overrides may be placeholders. `selected` stays unbuilt as a prop: a selected card is data.
- ButtonDock `surface` (the dock of a whole screen: white, shadow up, room for the home indicator)
  and `gap`; its slot also takes Stack, RawText and Card.
- Modal `title` (Type=Dialog with a title and a text, 24 around).
- RawText: `**...**` is a semibold part with `boldColor`; `weight` may be a placeholder.
- Stack: `corners` (top / bottom), `radius` and `height` may be placeholders.
- Icons `pricing/check-on`, `pricing/check-off`; pictures `pricing/plan-pattern-care`,
  `pricing/plan-pattern-protect` (171 x 112 pt at 3x, transparent, cut from Figma's pattern frames
  27465:61797 and 27477:61853; Care's offset matches Figma, Protect's is by eye).
- KinSense text sizes, for the record: body-l 18/26, body-m 16/24, body-s 15/22, caption-l 14/20,
  caption-s 12/16.

### Paywall compared with Figma (2026-12-07)

First run: build ok, 62 screens, 0 failed. Difference from Figma's pictures (threshold 24): the
five plain states and account dialogs 3.0 to 4.6%. Remaining differences: the table's header text
half a point up, "Great for busy families" and "Continue on your Android device" wrap one word
earlier (iOS avoids a lone last word), the Protect pattern's place.
Found and fixed after the run (needs a rebuild to confirm): Primary-Alt buttons were drawn green;
they are now dark (#070806) with light text. The payer notice's sample text was shortened so it
takes four lines as in Figma.

### Plan notices built (2026-12-07, not yet compiled when written)

`pricing/plan-notice`: six states on one layout (`payment-failed-care`): payment failed and
cancelled for Care and Protect (button "Renew ..."), activated for Care and Protect (dark
"I understand", a line under the card). Pictures `illustration/payment-failed`, `plan-cancelled`,
`plan-care`, `plan-protect`: Figma's 240 pt frames exported at 3x; the export carries the screen's
pale background, so a transparent version is still needed for the plan details sheet (white).
Paywall confirmed after the second run: dark Primary-Alt buttons, notices 3 to 9% (the payer notice
differs by its sample text). Committed by Hien as e47e63a.
Still to build on the Pricing page: plan details x4 (a sheet over family details with a plan),
family map x3, family details x5, family switcher x4, leave family x2, sign in x2, redeem x2,
purchase system confirmation x1.

### Plan notices checked; Family details with a plan built (2026-12-07)

Plan notices, second run: 6.4 to 9.5% off Figma, the rest being iOS line breaks ("off-routine",
"for family members"). The pale square around the pictures came from the screen's fade: Figma's
reaches white near 0.7 of the height, so the paywall and notice backgrounds now end at 0.7.

Built, not yet compiled when written: ten more states of `family/family-details`.
- New layout `care-active` (Family details with a plan): pattern picture behind the content
  (`pattern/family-care`, `pattern/family-protect`, made from Figma's pattern frames 27599:156654
  and 27599:156585, centred; place not matched exactly), plan badge in the top bar (Badge size L
  with fill, stroke and text from the data), members by `each`, routine safety "Activated",
  a notifications prompt (`when`: notificationsOff).
  States on it: protect-active-notifications-off, care-actions-menu (the old menu plus "View your
  plan", icon `family/view-plan`), leave-paying (sheet), leave-confirm (dialog), plan-purchaser-care,
  plan-purchaser-protect, plan-member-care, plan-member-protect (the plan details sheet).
- `plan-limit`: the "can't purchase another plan" dialog over the existing `4-members` layout
  (Figma's Free plan frame is that screen).
- Sheet (Modal): `titleSize: "M"` and `subtitle`. Badge: size L and overrides.
- Pictures `illustration/plan-care-clear`, `plan-protect-clear`: the plan pictures with the
  background cut away, for the white sheet.
Left on the Pricing page: family switcher x4, family map x3, sign in x2, redeem x2, purchase
system confirmation x1 (see `docs/notes/pricing-rest.md`).

### Family details with a plan, first run (2026-12-07)

Build ok, 78 screens. care-active 6.9%, protect 5.1%, actions menu 3.1% off Figma. Found and fixed
(needs a rebuild to confirm): a sheet title longer than the screen made the whole sheet wider than
the screen (leave-paying, the plan details sheets): the title and subtitle are now cut at the edge,
and the sample titles use "The Farmers". The members' pictures were wrong; the three avatars are
now cut from Figma's card (`sample/family-daddy`, `family-mommy`, `family-child`).

### Family details with a plan confirmed; five small Pricing screens built (2026-12-07)

Second run of the family group (committed by Hien as f7d6ca9): leave-paying 3.7%, plan details
purchaser 4.0 / 4.5%, care-active 5.9%. Plan details for another member 13 to 14%: our sheet is 12
taller, because Figma puts the Done button inside the content there instead of in a dock. Left so.

Built, not yet compiled when written:
- `onboarding/create-account@purchase` and `@redeem` (the same frame twice in Figma): picture
  `illustration/create-account`, three Secondary L buttons docked 40 above the bottom, icons
  `icon/24/apple`, `icon/24/google` (new, kept as drawn) and `ic-solid-envelope`.
- `pricing/redeem-code@code-entered`: picture `illustration/app-icon`; the code is plain text in
  heading-xl, not an InputInline (Figma uses ds-input-inline there).
- `pricing/redeem-offer@confirmation`: picture `illustration/redeem-offer`, a white dock without shadow.
- `pricing/paywall@purchase-confirm`: Figma's placeholder for the system purchase sheet, as a titled dialog.
Left on the Pricing page: family switcher x4 and family map x3.

### Small Pricing screens confirmed; family switcher built (2026-12-07)

Run with 83 screens: create account 3.0%, redeem code 1.8%, redeem offer 3.1% off Figma. The
purchase placeholder differs by design (Figma shows a bare grey frame).

Built, not yet compiled when written: `family/family-switcher`, four states on the layout
`care-selected`: protect-selected, upgrade-reminder-trial, upgrade-reminder-no-trial (a sheet with
a close button in its header). Three family cards drawn from the data (`first`, `second`, `third`:
badge, name, detail, chosen or not, avatars by `each`), two dashed tiles. New: icons
`family/create-family`, `family/join-family`; pictures `sample/medici-1..4` (cut from Figma's
frame), `illustration/upgrade-shield`, `pattern/switcher-card`. A Modal sheet with
`titleSize: "M"` now always has its content directly under the header, also with a lead button.
Left on the Pricing page: family map x3 (27091:83910 free, 27725:72864 + plan-limit dialog,
27228:152857 Care active): the home map with three members, an Upgrade button or the plan badge.

### Family switcher confirmed; family map built: the Pricing page is covered (2026-12-07)

Switcher (committed by Hien as 7c8bfe8): care-selected 4.6%, protect-selected 4.4%, reminder 3.9%.
Hien asked whether every screen is built; answered: no, the Player is built once and draws a
screen from its JSON file when asked; rebuilds are only for new Player abilities.

Built, not yet compiled when written: `home/map-view@plan.free` (layout), `plan.free-limit`
(adds the plan-limit dialog), `plan.care-active`. The newer home sheet from the Pricing page:
actions row with Upgrade or the plan badge, one members card (members by `each`, badges Safe /
Low / weather by `when`), Invite members, Places with the three suggestions. It uses the plain
sheet (no pinned header), so it matches Figma's frame but does not scroll by touch in live play.
New icon `member/battery-low`. Not drawn: the pattern Figma lays over the Care sheet's content.

Pricing page, all 40 frames: built as 9 + 6 + 10 + 5 + 4 + 3 = 37 states (paywall 9 + purchase
placeholder, plan notices 6, family details 10, create account 2, redeem 2, switcher 4, map 3).
Not built: the scrolled paywall (27641:94521), the tall Protect paywall (same screen as the 852
one), and Figma's two Free-plan family details frames are covered by the existing 4-members
layout plus `plan-limit`.

### Family map, first run (2026-12-07)

Build ok, 90 screens. plan.free 9.1%, plan.care-active 9.9% off Figma. Two faults fixed in the
screen files after the run (no Player change; not re-run yet): the Places button was green (copied
from the Places states, where that tab is active) and is now white; everything under the
"3 members" title sat 4 high, because Figma gives that title a 36-high box. The rest of the
difference on Care is the pattern over the sheet, which is not drawn.
Next page: Onboarding (111 frames).

### Pricing closed; Onboarding surveyed (2026-12-07)

Family map after the fixes: confirmed by a run and committed by Hien (832497d). Onboarding page
surveyed: 111 frames, see `docs/notes/onboarding-survey.md`. About 54 are named or sit in named
sections; about 57 are unnamed copies ("Welcome screen", "Map view - caregiver", pulse prototypes).
Asked Hien which of the unnamed ones count before building.

### Correction to the Onboarding survey (2026-12-07)

The first survey was wrong: no frame is loose. All 111 sit in five sections: Caregiver onboarding
(40), Onboarding Dependant (24), Sign in (35), Reminder (6), Migrate from KinSense 1.0 (6). The
script had dropped the top-level section's name. `docs/notes/onboarding-survey.md` is rewritten.
What remains true: about 60 frames carry a copied layer name ("Welcome screen", "Map view -
caregiver"), so each must be looked at to know what it shows.

### Onboarding, first batch built (2026-12-07, not yet compiled when written)

Hien: "look at them to determine their state. Build all."
- `onboarding/set-name`: empty (layout), name-entered, offline (message), server-error (dialog),
  saving (new Modal type Loading: scrim, a box, a still ring). InputInline override `lineColor`
  (the line under a field at rest).
- `onboarding/app-tracking@introduction`; `onboarding/phone-activity@sharing-on` and
  `@sharing-off` (Figma's "alternate copy"; the Reminder section has the same frame again).
  Pictures `illustration/app-tracking`, `illustration/phone-activity`.
Next in Onboarding: the permissions on a map (notifications, location, motion, background
location) and their system prompts. They need the raw map pictures, pins made separately, and a
system-alert component; see `docs/notes/onboarding-survey.md`.

### Onboarding: first batch confirmed, map permissions built (2026-12-07)

Run with 98 screens: Set name 1.1 to 1.5% off Figma, app tracking 4.5%, phone activity 3.8%.

Built, not yet compiled when written (11 states):
- `onboarding/permission`: notifications (layout), location, motion, background-location, each
  with a `-prompt` state. One Free scene whose parts are chosen by the data (`sos`, `you`,
  `youRing`, `car`, `skip`): map picture cut to the screen, rings, badges, pin pictures, a white
  fade picture (`system/fade-white`), title and text at fixed places; Continue in a Free layer
  with `over`.
- `onboarding/permission-preview@sos` and `@location`: the map and pin alone.
- `onboarding/app-tracking@system-prompt`.
- New `SystemAlert` (the iOS alert as Figma draws it; fills the screen with its own scrim;
  actions separated by |, events tap1..tap3). The motion prompt frame in Figma only dims the
  screen, so that state adds a Scrim.
- Player: a Free node's children now honour `when`.
- Pictures in `images/onboarding/`: map-world, map-city-location, map-city-moving, pin-sister,
  pin-you (cut out of Figma's exports; shadows lost), cybertruck.
Caregiver onboarding still to build: Join family (8 more states), Create family success, Terms,
Privacy (2), Language, Welcome, Create or join (2), the two previews, the two animations. Then
Onboarding Dependant (24), Sign in (35), Reminder (6), Migrate (6).

### Map permissions confirmed; Hien: skip content-heavy screens (2026-12-07)

Run with 109 screens, committed by Hien (b7907fb). Off Figma: notifications 2.7%, location 2.4%,
motion 2.9%, background location 2.5%, SOS preview 1.2%, notification prompt 7.0%, location
prompt 5.2% (Figma's preferred action is semibold; ours are all regular; titles wrap one word
differently).
Hien: "We can skip contents heavy screen like privacy, terms". So not to build: Terms of Service
(24099:59162), Privacy policy (24099:59392, 24112:64185), and other screens that are mostly a long
text.

### Join family states and the two success screens built (2026-12-07, not yet compiled when written)

- `onboarding/join-family`: paste-available, joining-after-paste, code-complete, joining,
  invalid-code, made from the code-empty file (separate complete files, as the two older states).
  Figma's "Partial code — keyboard hidden" (24049:82341) in fact shows the keyboard and equals
  code-partial with three letters; not built as its own state.
- `onboarding/family-ready@joined` and `@created` (no back button, a centred title, a picture).
  Pictures `illustration/family-joined`, `illustration/family-created`.
Left in Caregiver onboarding: Language (24112:65514), Welcome (24303:85606), Create or join
(26419:105157, 26633:106428), the two previews (26438:175019, 26438:175067), the two animations.
Terms and Privacy are skipped on Hien's word.

### Join family states checked (2026-12-07)

Run with 116 screens, committed by Hien (102ec41). joining-after-paste 1.0%, family-ready 2.5%.
invalid-code was 8.0% off: the button sat 28 low (the hint must eat into the gap above the button)
and the invalid underline was a strong red where Figma's is pale (now `sem.border.critical-alt`).
Both fixed after the run; the underline change is in the Player and needs a rebuild to confirm.

### Rest of Caregiver onboarding built (2026-12-07, not yet compiled when written)

- `onboarding/family-setup@choose` and `@creating` (26419:105157, 26633:106428): two Shadow cards
  (radius 16, 1 pt border) with a picture, a text and a Primary L button; creating adds the Loading box.
  Pictures `illustration/family-setup-create`, `illustration/family-setup-join` (from Figma's SVG).
- `onboarding/language@english` (24112:65514): the same list as `settings/language`, copied from it.
- `onboarding/preview@family-location` and `@family-activity` (26438:175019, 26438:175067): the map,
  pin, activity label and name are one picture each (`onboarding/preview-family-*`, the map export
  with the pin area pasted in from the frame export, 0.00% off the frame above the fade); title and
  text live. Figma has a second, 60% fade under the white one; not drawn.
- `onboarding/welcome@default` (24303:85606): `onboarding/welcome-globe` (background plus the four
  pins from the frame export), language button in the top bar, two L buttons at y 640, legal line
  at y 776 with green links.
- New in the Player (needs a rebuild): top-level `systemBars: "light"` (white status bar and home
  indicator through the dark colour scheme), `[[...]]` runs with `linkColor` in RawText, Button
  override `iconSize`.
- Not built: the two onboarding animations (24076:100736, 24086:18874), which are in-between frames
  of a motion (pin without its label, car without its badge), not screens.
- `player/sheet-test.sh` now draws 122 screens (IN1..IN6 after JF7).
Caregiver onboarding is complete with this, bar Terms and Privacy (skipped on Hien's word) and the
two animations. Next: Onboarding Dependant (24), Sign in (35), Reminder (6), Migrate (6).

### Rest of Caregiver onboarding checked (2026-12-07)

Run with 122 screens, committed by Hien (5c6c9d0). invalid-code now 1.9%. family-setup 4.2% / 3.0%,
language 1.6%, previews 2.8% / 1.6%, welcome 2.0%. After the run, in JSON only (no rebuild): L
buttons on family-setup and welcome get radius 16 (they drew as pills); the previews get Figma's
second fade at 60% (`system/fade-white-60`, at y 530 on location and y 455 on activity). Left as is:
iOS wraps the titles and the first card's text one word earlier than Figma; "Sign in" on Welcome has
the white button's hairline and shadow, which Figma's instance does not show.

### Onboarding Dependant looked at and built (2026-12-07, not yet drawn when written)

Looked at all 24 frames. 13 are the Caregiver screens again (two previews, location, background
location, motion, phone activity, notifications, app tracking, in two rows: "1st time user" and
"Finished onboarding before"); covered by the Caregiver files. New:
- `onboarding/invite@loading` (24211:74714, skeleton boxes), `@invited` (26633:107419, the layout),
  `@joining` (26633:107500), `@link-expired` (26633:107674), `@server-error` (26633:107823).
  Picture `illustration/invite-join`. Links in the text are #91bf35, regular.
- `onboarding/invite-invalid@default` (26419:105014). Picture `illustration/invite-invalid`.
- `onboarding/family-ready@welcome` (25988:82534) and `@created-all-set` (26396:131992). The
  family-ready layout now places the picture at 76.5,306 in a Free layer (Figma keeps it there
  whatever the title's height) instead of 120 under the title.
- `onboarding/welcome@globe-only` (24112:66197); the welcome layout shows its bar and buttons only
  when `actions` is true.
Not built: 24151:71348, a placeholder that only says "Home".
`player/sheet-test.sh` draws 131 screens (DP1..DP9 after IN6). No Player change in this batch.
Next: Sign in (35), Reminder (6), Migrate (6).

### Dependant checked; Sign in and Reminder built (2026-12-07, not yet drawn when written)

Run with 131 screens (d5f366a): invite 0.9–3.4%, family-ready 2.5–3.3% (picture now at 76.5,306),
previews 3.4% / 1.9% with the second fade, welcome 1.8%, globe-only 0.8%.
Sign in (35 frames looked at): 16 are the Caregiver screens again or a "Home" placeholder
(24191:73829, 24112:62743); the Welcome frame 24303:85725 is `onboarding/welcome@default`. New:
- `onboarding/sign-in@default|apple|android` (26417:103141/103283/103441): the create-account layout
  with another title; the two sheets are Figma's stand-in dialogs.
- `onboarding/email@empty|entered|sending|link-expired|server-error|offline` (26755:74311…74354).
- `onboarding/email-verify@empty|typing|complete|verifying|too-many-attempts|invalid|resend-wait|
  resend-ready` (26755:74362…74442), complete files; resend line at y 336 and button at y 384 in a
  Free layer. New picture `system/keyboard-numeric-light`.
Reminder (6 frames): `onboarding/permission@reminder-location|reminder-background-location|
reminder-motion|reminder-notifications` and `onboarding/phone-activity@reminder-on|reminder-off`.
The permission and phone-activity layouts now take `back` (the top bar's lead as a placeholder) and
phone-activity takes `skip`. New pictures `onboarding/reminder-map-location` (another cut of the
map, ring and pin baked in) and `onboarding/reminder-map-moving` (photo pin baked in).
`player/sheet-test.sh` draws 154 screens (SI1..SI23 after DP9). No Player change.
Left on the Onboarding page: Migrate from KinSense 1.0 (6): Welcome to KinSense 2.0 (iOS 27799:150106,
Android 27820:185698) and a four-step tour over the home map (27799:155078, 27827:98650,
27799:155476, 27799:155277).

### Sign in and Reminder checked; Migrate built (2026-12-07, Player change not yet compiled when written)

Run with 154 screens (41eddbb): sign-in 2.9%, the Apple stand-in dialog 5.2% (title style), email
2.6–3.0%, email-verify 1.8–2.9%, reminder permissions 2.2–3.0%, phone activity 3.4–3.8%. The older
permission and phone-activity states draw as before (location 2.4%, sharing-on 3.8%).
Found there: Figma's switch on the phone-activity screens is dark (#191a16) where the Player's is
green. Now a Switch override `fill`, set on all phone-activity states.
Migrate from KinSense 1.0 (6 frames):
- `onboarding/migrate-welcome@ios|android` (27799:150106, 27820:185698). Picture
  `illustration/migrate-welcome`. Bullets drawn with heading-s (22/30) where Figma has 20/28.
- `home/map-view@tour.family|tour.places|tour.switcher|tour.profile` (27799:155078, 27827:98650,
  27799:155476, 27799:155277): caregiver.default plus a Scrim and an Overlay with the lit button
  and a Tooltip. Sheet-bound steps sit where this state's buttons are (family 72,444; places
  16,444), not at Figma's y. Picture `illustration/tour-arrow`. The white glow is not drawn.
- Player (needs a rebuild): Tooltip `arrow: "left"` and `arrowOffset`; the tooltip's bottom row is
  as high as its buttons (was at least 48); Switch override `fill`.
`player/sheet-test.sh` draws 160 screens (MG1..MG6 after SI23).
With this every frame on the Onboarding page has been looked at. Not built, on purpose: Terms,
Privacy (Hien), the two onboarding animations, the "Home" placeholders.

### Migrate checked; timed links; onboarding flow project (2026-12-07, Player change not yet compiled when written)

Run with 160 screens (e2ea09a): migrate-welcome 6.3% / 6.7% (bullets are heading-s, 22/30, where
Figma has 20/28; content sits a little differently), tour steps 8–25% off Figma's frames as
expected (sheet 18–30 lower, step 2's sheet not scrolled to Places, iOS wraps the tip texts one
word earlier); tooltips, pointers (down with offset, up, left) and lit buttons draw as intended.
The phone-activity switch is dark now (3.5%).
The app's screen picker folds its groups (click a heading; remembered while the app is open).
New in the Player: a flow link with `"on": "after:<seconds>"` leads on by itself and replaces the
timed screen (ServeMode.swift, PlaySession.armTimer). Documented in docs/formats.md section 4.
New test project outside the repo: `projects/onboarding-flow` (34 screens, 46 links): previews →
Welcome → name → create or join → permissions → phone activity → app tracking → map, and Sign in
with email → code → map. The app's flow panel does not show timed links yet (they are kept when
the app rewrites the flow file).

### Timed links in the app (2026-12-07, not run in the window when written)

- `app/core/flows.js`: `setTimed(project, from, seconds, to)`, `isTimed`, `secondsOf`; tested.
- Window: with a whole screen selected, the side panel has "By itself, go to" and "After (seconds)".
  A frame with a timed link carries a badge "Goes on after N s"; its arrow is dashed and leaves
  from the top of the screen. The in-app click-through play follows timed links too. The export
  lists them as "after N s goes to …".
- The 160-screen run that rebuilt the Player with timed links passed (build ok, 10:50 UTC); there
  was no play log afterwards, so live play of `projects/onboarding-flow` is still unconfirmed.

### Onboarding flow played live; Settings page surveyed (2026-12-07)

Play log of `projects/onboarding-flow` (11:02 UTC, after dc22964): timed links fired (previews,
creating, family-ready), every permission prompt led on, the flow reached the map in 33 s. What
the screens looked like is not in the log (Welcome's white status bar, typing): not yet confirmed.
Flow changed after it: set-name@empty and email@empty now go straight on at Continue (they went
through the "entered" state first, which needed a second tap after typing).
Next page chosen: Settings (69 frames, about 10 built). Survey with all frame ids in
docs/notes/settings-survey.md, with the order to build.

### Settings batch 1: Account and About (2026-12-07, not yet drawn when written)

- `settings/account@google|apple|email|guest` (24777:99586, 24777:98994, 24777:98559, 24777:81530):
  one layout; the sign-in row is chosen by the data (`signIn.social` with a subtitle, `signIn.plain`).
- `settings/about@default` (24777:101203). The long texts behind it are not built.
- Six icons in `icons/svg/settings/` (account-google, account-apple, account-email, about-faqs,
  about-privacy, about-terms). Fetched as SVG assets of the cards; those come cropped to the
  drawing, so each is wrapped in a 24 box with the offset read from Figma (as settings/account is).
  A way found for small vectors: `exportAsync({format:'SVG_STRING'})` in a read-only use_figma call
  returns the icon in its 24 box, but as text in the tool result, not as a file.
`player/sheet-test.sh` draws 165 screens (ST1..ST5 after MG6). No Player change.

### Profile photo replaced (2026-12-07)

Hien: "Please replace all screens that has that sleeping person background with some nice photo."
Figma's Settings frames use photos of sleeping colleagues as the profile picture (the hero on
Settings / Registered, and a second one on the name- and avatar-updated frames). They are not to be
used in the tool. `images/sample/profile-hero.jpeg` is now a square cut of the design system's own
sample portrait (the raw picture behind ds-avatar-image, 960x1280 in Figma); every screen that
names `sample/profile-hero` follows, in the library and in projects. For the other Figma photo
(the updated avatar) use another sample picture, never the Figma one. Figma itself is unchanged
(read-only for us).

### Settings batch 1 checked (2026-12-07)

Run with 165 screens (f9505f4): account 2.1–2.3%, about 1.7%. Fixed after the run, in files only:
the name row's icon is Figma's person-in-a-square (new `settings/account-user`), and "Delete
account" is red (#f76046; the Ghost-Critical button draws its label dark, so a content override).

### Settings batch 2: states of the main Settings screen (2026-12-07, not yet drawn when written)

On the `settings/settings@registered` layout (its row titles now come from `labels` in the data):
`@profile-actions` (24993:80847), `@edit-name-current|empty|edited` (24974:78517, 78826, 79135),
`@name-updated` (24974:78200 = 25270:157105), `@avatar-updated` (25270:157614, with
`sample/profile-hero-2`), `@data-replaced` (25270:160920), `@permissions-off` (25270:161494),
`@spanish` (24936:73286), `@logout-confirm` (25270:162684). Also
`onboarding/welcome@signed-out-elsewhere` (24777:95431).
New icons `settings/change-avatar`, `settings/edit-name` (Figma's pencil with a spark, not the
family one).
Not built: the scrolled screen (24974:77238, 25270:162366: a collapsed bar with the name; screen
files have no scroll position), "Account created" 25270:160600 (equals registered), the plain
Welcome 24777:95009 (equals onboarding/welcome@default).
Left for batch 2b: the guest states (24993:82208 default, 1033 tall, with the deer picture and the
"Keep your family data safe" card; 25270:158440 actions; 25270:158982 and 25270:159523 account
required; 25270:160136 = guest default).
`player/sheet-test.sh` draws 176 screens (SB1..SB11 after ST5). No Player change.

### Settings batch 2 checked; a quick test script (2026-12-07)

Run with 176 screens (461027b): the eleven new states draw as in Figma apart from the replaced
photos (looked at side by side; a pixel figure means nothing there because the photo differs).
Hien asked why sheet-test.sh takes longer each time: it rebuilds the Player and draws every
library screen twice (shown and off screen), about 2.5 min for the shown pass alone at 176 screens.
New `player/quick-test.sh`: draws only the screen files changed since the last commit (or the
files named), shown pass only, into `player/out/serve-quick/`, and rebuilds the Player only when a
Swift file is newer than `player/out/built.stamp` (touched by both scripts after a build).
`serve-test.sh` takes `SERVE_NAME` and `PASSES`. Rule: quick-test for a batch of new screens;
sheet-test before committing a Player change or a change to a shared layout.

### Settings batch 2b: guest states (2026-12-07, not yet drawn when written)

`settings/settings@guest` (24993:82208 = 25270:160136), `@guest-profile-actions` (25270:158440),
`@guest-avatar-account-required` (25270:158982), `@guest-name-account-required` (25270:159523).
The shared layout gained a promo card shown when `guest` and hides Log out unless `registered`;
all eleven older states were rewritten with the new body and the two flags. Pictures
`illustration/account-promo`, `sample/guest-avatar` (Figma's 240 px drawing of a deer).
`player/sheet-test.sh` lists 180 screens (SG1..SG4). No Player change; quick-test.sh draws the 15
changed files.

### Settings batch 3: Permissions list (2026-12-07, not yet drawn when written)

`settings/permissions@live-location-off` is now the layout of all permission states, with its
cards drawn from `items` in the data (icon, badge colour, switch, title, text). New states:
`@all-off` (24562:92494, four cards), `@all-on` (24625:100048), `@live-location-enabled`
(24777:90577), `@turn-off-confirm` (25011:85471), `@phone-activity-turn-off-confirm` (25011:85997),
`@phone-activity-disabled` (25011:86522). Figma shows the last four scrolled; built from the top.
In 25011:85471 and 25011:85997 the Family location card carries the live-location text (a slip
in Figma); the all-on texts are used.
New icons in `icons/svg/permission/`: notifications-off, family-location-off, movement-off,
phone-activity-off, live-location-on.
`player/sheet-test.sh` lists 186 screens (PL_A1..PL_A6 after SG4). No Player change.

### Quick test first run; guest and permissions checked; avatar fade corrected (2026-12-08)

quick-test.sh found no files at first (its git pathspec with a wildcard matched nothing); fixed to
list changes under design-system/products and filter on /screens/. Second run: 22 screens in 19 s,
no build.
Permissions: all-off 4.2%, all-on 3.6%, live-location-off 3.7% (the lead text wraps one word
earlier on iOS); the four states Figma shows scrolled cannot be compared by number.
Guest Settings was 31.8% off: the hero's dark fade was too strong. Read the real fill from Figma
on two ds-avatar-image instances: #070806 at 0 / 0.02 / 0.25 / 0.80 at 0 / 32.7% / 67.8% / 100%.
DSAvatarImage now uses these stops (it had 15% -> 0.9, measured off a photo on 2026-12-04). This
is a Player change: every Settings state with the hero gets lighter at the top.

### Free placement of frames and stronger connectors (2026-12-08, not run in the window when written)

Hien reviewed a connector brief with me, then narrowed it: keep the current connection rules, add
free placement and connector redraw, make the line a little stronger. Decisions in
docs/notes/free-placement.md (options stay attached; existing projects keep their row; tidying
later; no resize, no alignment tools).
Built: `app/core/projects.js` `placeScreens`, `setPosition` (tested); IPC `screen:place`; the
window places frames absolutely from `.vdt/positions.json`, drags a screen by its name with its
options, redraws arrows during the drag, keeps the view still when the top-left corner of the
frames changes; undo covers a move (the undo handler now sends `canvas:changed`). The old
drag-to-reorder is gone from the window (`moveScreen` stays in core, unused). Connector stroke 2
(it was 1.5, not 1.0 as Hien assumed).

## 2026-12-08: the app's interface, second pass

- **Nothing sits on the canvas but frames.** The "add a screen" slot is gone. New frame is in the toolbar; the screen picked lands in the middle of what the window shows (moved right while another screen is in the way). An empty project shows one centred "Add your first screen" button.
- **Toolbar**: floats at the bottom centre of the canvas, icons only with a tooltip on hover: New frame, Audit (the old "Show differences from Figma and the library"; lit while on), Brief, Play | Undo.
- **Selection panel** floats over the canvas, top right, and is only there while something is selected or Audit is on. Close button, or Escape.
- **Chat** folds away with the button at the left of the top bar; remembered between runs (localStorage `vdt.chat`). A green dot on the button while the agent works and the chat is folded.
- **Zoom** is a group of buttons at the bottom right (− 84% + | Fit); the percentage goes to 100%. Frame count and status are a quiet line at the bottom left.
- **Top bar**: Export (was "Hand off") opens a menu of what can be exported; one entry now, the hand-off pack. The "…" menu next to the project list has Rename (the name only; the folder keeps its name), Debug view, and Delete project (asks first, then moves the folder to the macOS Trash).
- **Icons**: the Headless line set, copied into `app/renderer/icons.js` by `python3 tools/app-icons/build.py` (add a name to its list to add an icon). 20 px in the toolbar, 16 px elsewhere, in the text colour. One floating look (`.floating`): panel colour, hairline border, 12 px radius, soft shadow.
- New IPC: `project:rename`, `project:delete`; `library:pull` takes a position. The new CSS is the last block in `styles.css` and has to stay last.

### Same day: audit panel, canvas speed, moving several screens

- **Audit list** is grouped by screen, each with a count and a button that pans to its frame. A difference opened from the list has "All differences" (back) and the same pan button above it.
- **Speed**: a frame's picture elements are kept between redraws (`pictureOf`) instead of being made again on every selection, zoom step and finished render; renders arriving together and pinch steps are drawn once per display frame (`drawSoon`).
- **Group move**: Shift-click or Cmd-click screen names, or Shift-drag a box on the empty canvas, then drag one of them by its name. Saved through `screen:place-many` as one Undo step. Options still follow their screen. A plain click or Escape drops the group. The group only moves; Delete and chat still act on one screen.

### Same day: Flow mode (step 1, read-only)

- **Switch** at the left of the toolbar: Canvas | Flow. A project always opens in Canvas mode. Flow mode is a layer over the canvas (`#flow`), so the canvas keeps its zoom and place underneath; each mode has its own zoom.
- **What it shows**: one node per plain screen (options are not shown), columns left to right by the shortest way from the start screen, one line per pair and direction with a count when it stands for several links, dotted when every link of the pair goes on by itself. Back and loop lines run under the nodes. Screens that cannot be reached from the start sit in a group underneath ("Not reached from the start"). Links to screens that are gone are left out, as on the canvas.
- **Layout** is worked out every time by `flowGraph` in `app/renderer/flowmap.js` (pure, tested); nothing is stored and no position file is touched. `flowMermaid` makes the text for Export > "Flow as Mermaid" (copied to the clipboard).
- **Behaviour**: click a node selects it (its lines light up; chat is then about that screen); double-click or Enter opens it in Canvas mode, selected and centred; click a line lists its links in the floating panel (component and trigger, or "Goes on after N s"). Fit never goes below 75%: a wider flow shows the start at the left and is panned.
- **Read-only**: New frame, Audit and Undo are off in Flow mode; Delete does nothing; Audit turns off on entering. The view redraws when the flow changes while it is open (chat can still change it).
- Not built, on purpose: editing links in Flow mode, wiring by prompt, pasting Mermaid in, tidying the canvas from this layout.
- **Flow layout, second pass**: screens in a column are ordered to cross fewer lines (four barycentre passes). A line that would pass behind a node runs in a lane above the nodes; every line going back, or coming from the unreached group, runs in a lane below them; both leave and arrive through the gaps between columns, so no line is hidden behind a node. Pointing at a node fades the lines that are not its own.

### Same day: Settings batch 4 (delete account, create-account errors, logged out)

- New screens: `settings/delete-account@{default,reason-selected,confirm,deleting}`, `settings/email-in-use@{default,replace-confirm}`, `settings/transfer-limit@default`, `onboarding/welcome@data-replaced`. In sheet-test as SD1 to SD8 (194 screens).
- Not built: "Create an account" in Settings (24777:80832) is the same screen as `onboarding/create-account`; "Welcome, guest account deleted" (24777:85379) is the same as `onboarding/welcome@default`.
- Player: Chip has State=Selected (pale green fill, green hairline). A titled dialog's text now breaks into paragraphs at a line break (8 apart) and draws `[[...]]` as a green link.

### Same day: Settings batch 5 (change avatar)

- New screens: `settings/settings@{photo-permission,photo-access-denied}`, `settings/photo-picker@{default,access-notice}`, `settings/avatar-crop@default`. In sheet-test as SE1 to SE5 (199 screens).
- The photo picker is the system's own screen and a screenshot in Figma too, so it is a picture here (`images/system/photo-picker-ios`): Figma's export with its photos of people replaced by the laptop photo already in it and the status bar painted out, plus two places to tap (close, first photo).
- The crop screen's photo is `images/sample/avatar-crop`: the sample portrait made taller with a blurred copy of its own edges. Figma's photo (a sleeping colleague) is not used. The crop square does not move yet.
- Project `change-avatar-flow` (outside git): Settings, profile actions, the photo alert, the picker, crop, avatar updated, with the two side branches (access denied, picker notice). Made to look at how the system's own screens are handled.

### Parked: native OS screens (noted 2026-12-08, to come back to)

Today there is no single rule for the system's own screens:
- The permission alerts are **built**: the `SystemAlert` component draws a look-alike of the iOS alert in code (title, message, up to three actions, each tappable). The canvas sees it as one component, so arrows from its different actions all start at the same dot.
- The photo picker is **an image**: Figma's screenshot shown full-screen (`images/system/photo-picker-ios`) with two unseen places to tap. Nothing else responds and it does not scroll. The keyboards are images too.
- To decide later: one rule for native UI (always built, always an image, or built only when simple); how a designer can tell a system screen from a product screen on the canvas; whether designers may edit them; per-action arrows for the alert; Android versions.
- Related canvas artefact: on a screen taller than the display, a scrim only covers the first display height, so the part below the fold is not dimmed on the canvas.

### Same day: Settings batch 6 (feedback leftovers); Settings page done

- New: `settings/feedback@{filled,sending,rate-limited}`, `settings/settings@feedback-sent`, `home/map-view@caregiver.feedback-sent`. In sheet-test as SF1 to SF5 (204 screens).
- The feedback layout (`feedback@rated-3`) now takes the picked topics (`topics`: Enabled or Selected per chip) and the note (`note`) from the data; the five rated states carry both.
- Not built: the two frames with the keyboard up (25176:97097, 25159:92916). They are scrolled, and the field's focus border and its "0/1000" counter are not in the InputTextarea component yet.
- With this the Settings page is looked at in full. Left out on purpose: scrolled Settings, the long About texts, "Account created" (same as registered), "Create an account" and "Welcome, guest account deleted" (same as existing screens).

### Same day: Family page, batches 1 to 3 (23 screens)

Survey and frame ids: `docs/notes/family-survey.md`. In sheet-test as FA1 to FA23 (227 screens).
- **Family details**: `@2-members`, `@3-members`, `@members-collapsed`, `@member-removed` (own layouts, made from the 4- and 6-member ones by a script, `~/scratch/family1.py` in the VM), and on the 6-member layout `@name-updated`, `@member-actions`, `@edit-family-name` (+ `-empty`, `-edited`), `@edit-nickname-empty`, `@edit-nickname-edited`.
- **Family switcher** without plans: `@default`, `@switching`, `@many-families`, `@actions-menu`, `@content-variations`. Cards are named first to fifth in the data; an avatar entry with no photo and initials like "+2" is the "more" circle.
- **Create family**: `family/create-family@{name-empty,name-entered,creating,invite-members}` (the first three on the layout of onboarding/set-name).
- **A fresh family**: `family/family-ready@{left-previous,removed-from-previous}`, with the new picture `illustration/family-new-home`.
- **Map**: `home/map-view@caregiver.family-created`.
- New icon `family/remove-member` (pack now 64).
- Not built here: the four other map states of the page (switched family, family left, removed from family, family joined). They show several members in one card with "Invite members", a map layout that is not in the library yet; it belongs to the Home page and they will be built with it. The scrolled copies and the join-family and notification-permission copies are left out.

### Same day: Home page, batches 1 to 3 (11 screens)

Survey: `docs/notes/home-survey.md`. In sheet-test as HM1 to HM11 (238 screens).
- The family-map layout was already in the library as `home/map-view@plan.free` (built from the Pricing page): members from the data in one card, Invite members, Places. It now also holds a **reminder card** (`reminder`: show, title, text, action) and an **offline banner** (`offline`), both off unless the data turns them on. The three plan states carry the new data, switched off.
- On it: `@family.reminder-{notifications,activity,location,live-location,phone-activity}`, `@family.offline`, `@family.phone-activity-enabled`, and the four states left from the Family page: `@family.switched`, `@family.left`, `@family.removed`, `@family.joined`.
- Not built: "names loading" (25243:109371): its grey bars in place of the status need a skeleton element the library does not have.

### Same day: Home page, batches 4 and 5 (6 screens); what is left of the page

In sheet-test as HN1 to HN6 (244 screens).
- **Activity demos**: `home/map-view@activity.{phone,cycling,walking,running,vehicle}`. Layout in `@activity.phone`: the caregiver map layer with this page's map picture (`images/sample/map-river`), the sheet of plan.free at y 390. The first pin's status comes from the data (`pin.status`); in a vehicle the pin has no picture and a chip with the speed stands beside it (`speed`). New icons `map/cycling`, `map/walking`, `map/running` (32, with their box, like `map/phone-scroll-01`) and `map/car`.
- **Code copied**: `home/map-view@caregiver.code-copied`, with the "See how your family will appear here" prompt (new icon `member/see-preview`).
- Not built, with the reason:
  - Preview (3 frames): the caregiver map again, older copy; the pin pictures they vary are covered by the activity demos.
  - Tip tour (3 frames): each needs a scrim with a cut-out round one element of a scrolled sheet; to do as its own piece of work.
  - Zoomed-out map (24664:120625): needs a grouped pin ("+2") and a "No location" pin, which the MapPin component does not draw.
  - Scrolled sheet (24718:156126), names loading (needs a skeleton), the system share sheet (a screenshot; see the note on native screens).
- Lesson: `download_assets` with format svg exports a node **with what lies behind it** (a grey box, the section's background shape, the badge's box). Such files drew a huge dark shape over the map. Strip everything that is not the icon before adding the file (done for `map/car`, `cycling`, `walking`, `running`); `exportAsync({format:'SVG_STRING'})` gives the clean icon.

### Same day: Profile page (7 screens); all Figma pages looked at

Figma page 25680:123902, one section "Member profile", 11 frames. Two are copies of screens already built (the map with the notifications reminder, family details collapsed), one equals `member-location@add-place-prompt`, one differs from at-work only by a picture on the pin.
- The member-location layout (`home/member-location@add-place-prompt`, from the Places page) now also holds, all off by default: a Low badge (`member.low`), a "No location" label on the pin at two places (`pin.lastSeen`, `pin.off`; `pin.here` is the plain pin), the blurred map with "Location unavailable" (`unavailable`, picture `sample/map-unavailable`), a button under the text (`action`), and switches for the weather chip (`weather.show`), the layers button (`layers`) and the place picture (`place.show`).
- New states: `@at-work`, `@at-home-low-battery`, `@at-school-low-battery`, `@no-location-last-seen`, `@location-unavailable`, `@own-location-off`, `@own-location-off-unavailable`. In sheet-test as PF1 to PF7 (251 screens). New picture `sample/place-school`.
- With this every page of the KinSense file has been surveyed and built as far as today's components go. What is left is listed per page above (tip tour, grouped pin, skeleton, keyboard-up feedback, scrolled views, long texts, native screens).


## 2026-12-08: KinSense design system drift report

- Report (a Claude doc): https://claude.ai/artifact/BSWVdqkjLRo6BRmNqaJ3ji. Script kept at `tools/drift/aggregate.py` (reads the validator output for every KinSense screen file plus the screen files; paths at the top point at a scratch folder and need adjusting before a re-run).
- Headline: 234 of 521 distinct component instances are restyled by hand (45%); Button 130 of 154, Card 43 of 47, ListItem 26 of 41 make up 199 of them. All 24 Headless components are in use, one local component (MapPin). Typography has no drift. 187 typed colours, 27 values, 87% equal a token colour; #F7FEE7 (22 uses) is the one real off-palette colour. 69 product icons against 10 Headless icons used.
- Figma scan (read-only, 362 phone frames on seven pages): 3,029 placed instances, 2,875 from the library, 154 a local check icon on Pricing; 395 of 440 cards have a hand-set stroke.
- Proposed order of fixes: button radius and Primary green in the brand variables (P-15, P-11), a KinSense card style (P-13, P-16), a member-row ListItem variant, bind typed colours, brand.50 for the fade (P-12), register product icons (L-3).

## 2026-12-08: decision for "Agent can pull library screens" (not built yet)

- Rule 7: at most 10 screens per turn. 10 or fewer matches: pull without asking. More: the agent names the count, proposes the first 10 in flow order and says what is left; "next" pulls the following 10. The limit is enforced in the app's pull command, not only in the agent's instructions. A layout owner counts toward the 10 and is pulled first. One turn is one undo.


## 2026-12-08: the agent can pull library screens

- How: the agent is a separate program, so it runs `app/agent/library.js` (`list <project> [words]`, `pull <project> [--copy] <area/screen@state>...`), which uses `app/core/pull.js`. Claude gets allow rules for exactly those two commands on its own project folder.
- Limit: 10 screens per message, enforced by the command. The app opens a turn (`.vdt/pull-turn.json`) before the agent starts and closes it after; outside a turn the command refuses. More than 10 matches: the rules tell the agent to propose the first 10 and wait.
- A screen the project already has is skipped unless `--copy`. A state is pulled after the state its layout comes from when both are named, so they stay linked; a state pulled alone stands on its own, as with the picker.
- Placement: a row starting where the designer is looking (the window sends the spot with the message), past screens in the way. In Flow mode, at the right end.
- Undo: one step for the whole message: pulled files, `project.json` and the positions. `project.json` after a turn is what it was before plus one record per pulled screen still there (`by: "agent"`), for Claude and Codex alike.
- Pulled screens the agent did not edit are not sent back to it for the "look at the result" pass. The chat marks them "Pulled".
- An empty project can now be talked to, so "pull the onboarding flow" works as a first message.
- Tested with plain node (limit, skip, order, placement, record, the list command). Not yet run through a real agent turn in the app; Codex still untested.

- Player fix (2026-12-08, found in the Pause location sharing test): `DSSwitch` kept its own tap flip when a flow moved to a state with another `value`, so a paused state (value false) showed the switch on. The flip is now dropped whenever the state's value changes. Still open: a flip survives when the flow moves between states with the same value (for example back from a sheet).
- App fixes (2026-12-08, same test): a screen with something modal over it (Modal, modal Sheet, Scrim, Keyboard, SystemAlert) is now drawn as one display, not as a long page in several pictures (`holdsStill` in `app/core/player.js`); before, a sheet over a long profile lost its lower 52 points and the rows behind it showed through undimmed, on the canvas and in the flow player. The Stop button now says "Stopping…" at once.

## 2026-12-08: first spec test, "Pause location sharing" (project pause-location-share)

- Three runs from a cleaned-up product spec (own compact profile, own full profile, what others see). 17 screens: 4 pulled, 13 built by the agent; 10 links; no validator errors.
- Audit (`python3 tools/drift/project_audit.py <project>`, compares each project screen with the library screen it came from): 34 distinct nodes added; 22 component instances, 7 layout, 5 hand-drawn (3 texts, 2 icons). 0 typed colours. 14 override values on 4 instances, all 14 already used in the library for that component. 21 literal numbers, all positions and sizes.
- Gaps the test showed: no blurred pin avatar; no "Sharing paused" pin label (built by hand twice from a box and a text, copying the "No location" label); no member full profile screen (built from Settings); no push notification; no switch row in the compact profile card (built from ListItem + Switch).
- Tool faults found and fixed during the test: switch state in play, modal over a long screen, Stop feedback, chat formatting, one state per option.
- Flow mode reads badly with several independent chains in one project: everything outside the start's chain lands in "Not reached from the start". Proposed: one lane per chain, and a separate tray for screens in no link.
- Flow mode layout (2026-12-08): screens joined by links form a chain and each chain is a band of its own, the start's first; lanes for long and backward lines belong to their band. Screens in no link sit in a tray ("In no link"). A band apart from the start's is labelled "Separate flow · n screens · not reached from the start". Only tray nodes are dashed now. `flowGraph` returns `groups` (was `group`) and nodes carry `band` and `linked`.
- Player (2026-12-08): scrolling inside the home map's member sheet in live play was tried and taken out again the same day (Hien): it is the wrong model for a bottom sheet. Members that do not fit stay cut off until the behaviour layer is decided (see "Parked: component behaviour layer").

## Parked: a motion spec layer per product (decided 2026-12-08)

- Decision (Hien): the product needs a motion spec layer. Not built yet.
- Today: live play on the simulator moves with fixed values written into the Player (screen slide 0.28 s, state change 0.25 s, modal sheet spring about 0.38 s, dialog 0.2 s, switch 0.15 s, snackbar leaves after 2 s or 4 s). They were chosen to look right, not taken from a spec. A link's "transition" field is written ("push") but the Player ignores it. The app's own Play window shows pictures only.
- Not possible today: choosing a transition per link, tuning duration or easing without Player code, micro-animations inside components (pressed states, loading, skeleton), slow motion.
- Proposed order when picked up: (1) the Player honours a link's transition (push, fade, sheet, none) with an optional duration; (2) motion tokens per product, named values the Player reads, in the same stack as the other tokens (design system first, product overrides after); (3) slow motion in live play; (4) component micro-animations, one at a time, only where Figma or a spec defines them.
- Open: whether KinSense or Headless has motion values anywhere (Figma prototypes, a document). The layer should take its values from there.

## Parked: component behaviour layer (raised 2026-12-08, Hien will come back to it)

- Problem (Hien): live play scrolls inside the home sheet, which is not how a real bottom sheet behaves. Without standard behaviours the live run is "another static prototype with some nice SwiftUI effect".
- Proposal, not decided: behaviour lives in the component, built once into the Player (a Sheet has resting positions, follows the finger, snaps, scrolls its content only when fully up); a screen file only sets parameters (which positions, where it starts); flow links stay for what leads somewhere new. Values come from the platform standard by default and from a product interaction spec for anything custom; same layer as the motion spec above.
- Evidence in the library: Figma shows the home sheet at two positions (top edge 404 and 106); they are built as separate static states today.
- If picked up: (1) rebuild Sheet with resting positions, on the home map, replacing the scroll-inside-a-fixed-sheet stopgap of 2026-12-08; (2) a behaviour audit of all 25 components; (3) the rule written into the docs and the agent's instructions.
- Limit to state plainly: this gives real behaviour under the finger, not app logic or real data.

## 2026-12-08: tokens are read per product at run time

- Decision (Hien): iOS only for now; make tokens run-time data per product before a second product.
- The Player reads `design-system/products/<product>/generated/tokens-light.json` (semantic colours, ramps, spacing, radius, text styles) whenever it is asked to draw a screen of that product, and again when the file changes. `TokenStore.swift` holds them; the generated enums (`SemColor`, `BrandColor`, `Spacing`, `Radius`, `TextStyles`) ask it first and fall back on the values compiled into `Generated/Tokens.swift`. No call site changed.
- `tools/token-generator/generate.py` writes both files. Run for KinSense on 2026-12-08: the resolved values are byte-identical to before, so every screen must draw exactly as it did.
- The validator and the agent's instructions take token names from the product's own generated file.
- Still compiled into the Player, to be dealt with when a second product needs them: the font files, each component's own measures (the component tokens are not in the file), and the generator itself is written for KinSense's stack (brand and override names are fixed in it).
- Known edge, not handled: a view that does not change between two draws of different products could keep the first product's colour. Does not occur while one product is drawn.

## 2026-12-09: three products, two component systems

- Decision (Hien): KChat's "KChat - Mobile Library" is what ships. KChat is treated as its own component system beside Headless; tokens stay KChat's own design system files. KChat does not extend Headless.
- Surveys: `docs/notes/kchat-ds-survey.md` (design system file, comparison with Headless, mobile screens), `docs/notes/kinshield-survey.md` (KinShield, for context).
- Resulting model: foundation (primitives) -> component systems (Headless; KChat Mobile) -> products (KinSense and KinShield on Headless; KChat on KChat Mobile), each with its own tokens, overrides and product components.
- KinShield builds most screens as instances of whole-screen components; an importer for it would have to read inside them.
- Decision (Hien, 2026-12-09): KinShield's work on Claude Design was cancelled. KinShield will be built in this tool; the Claude Design setup and the old DS repo stay untouched as legacy. (Supersedes "Pyffe stays on Claude Design".)

## 2026-12-09: KChat set up as a product (step 1)

- `design-system/products/kchat/product.json`: extends foundation + `kchat-mobile`; Figma files named (design system, Mobile Library, screens). Folders for components, overrides, icons, images, screens.
- `design-system/systems/kchat-mobile/`: the new component system beside Headless, empty until its first components (README says what it is).
- Token generator takes a product: `python3 tools/token-generator/generate.py kchat`. Each product.json says where its tokens are ("tokenSource": folder under "DS Token repo", brand file, overrides, mode). KinSense's output is byte-identical to before. KChat: brand-mobile, light; 159 semantic colours, 120 ramp colours, 23 spacing, 12 radius, 25 text styles, no problems. Checked against Figma variables (Light, KChat Mobile): text primary #1c1c1e, secondary #48484a, tertiary #636366, brand #553bd8, base #f2f2f7, border #0000001a, scrim #00000073, and five text styles (sizes, line heights, -1% tracking on heading and subheading) all match.
- KChat's font family token is "system" (Figma: SF Pro). The Player now draws "system" and "SF Pro" with the system font (`Font.token` in TokenStore.swift); every other family is a bundled font as before.
- The agent's instructions name the component folders and icon packs of the product being worked on (from its product.json), not Headless's.
- `products/kchat/screens/specimen/tokens@default.json`: colour swatches and text styles, to check KChat's tokens and font in the Player.
- Decided for step 2: KChat Mobile components that share a name with a Headless one (button) must not reach Headless's Swift view; the Player will choose a component's view by the product's system.
- Faster check while working on another product (2026-12-09): `bash player/smoke-test.sh` draws 25 KinSense screens that together use every component, every value of the main enum props, the common flags and screen-level options (129 features; list in `player/smoke-screens.txt`, made by `python3 tools/smoke/pick.py`). Results in `player/out/serve-smoke/`. The full `sheet-test.sh` (251 screens) is for now and then, and for changes to how every screen is laid out.
- Player: the foundation primitive `Shape` (rectangle or ellipse, filled with a token) was listed but never drawn ("Unknown component"); built 2026-12-09.

## 2026-12-09: first KChat Mobile component (step 2 begins)

- The Player chooses a component's view by the product's component systems (`ComponentSystems.of`, from product.json "extends"; environment `componentSystems`). A KChat Mobile name is drawn by `KChatMobileNode` (`KChatMobile.swift`) only for a product that extends `kchat-mobile`; KinSense never reaches it, so names may repeat across systems.
- `ListChat` (Figma list-chat, Mobile Library): Type single, group and community, read and unread, pin, mute, message icon, sender prefix, count badge, group avatar (three pictures) and community avatar (picture on two tilted cards with a group badge). These cover 538 of the 611 rows on the finished Home page. Not built: the other 10 types, calls, pressed background, action button, divider line.
- Measured on the Homepage frame 47991:86328. Read rows: the time is the tertiary colour (Figma binds primary; the frame shows it lighter, about #777778). To confirm with the KChat designers.
- KChat uses the Headless icon pack (same ic- names, same glyphs) besides its own: product.json "icons" lists both.
- Sample pictures for the rows: `products/kchat/images/sample/` (from the Figma frame, cropped square).
- Proof screen: `products/kchat/screens/home/chats@rows.json`, the ten rows of that frame without the top bar and bottom bar.
- Checked against the Figma frame (2026-12-09): rows match in layout, type, avatars and badges. Fixed after the first look: the screen's white background (the Home frame is white, `sem.surface.primary`; KChat's base surface is grey #f2f2f7), and the row icons' opacity. Drift for the KChat designers: the pin and mute icons are the secondary icon colour at 30% opacity and the message icon the tertiary colour at 70%, set by hand on the instances, not as tokens.
- 2026-12-09: `TopNav` (top-nav, Chats Tab with Center Title) and `BottomNavigation` (bottom-navigation, from the older "[KChat] Design System" library) built; the KChat Home screen `home/chats@default` is the chat list with both bars, in an over layer.
- The three tab icons are KChat's own (`.ic-nav-1` to 3): `products/kchat/icons/svg/nav/`, a KChat icon pack built with KChat's tokens (quick-test and smoke-test now build it). In Figma the active icon is a brand gradient; it is drawn in the active colour.
- The token generator now also writes the colour mode's component colours ("comp" in the JSON; 93 for KChat, 73 for KinSense); the Player reads them, the compiled fallback and the KinSense values are unchanged. Drift for DesignOps: the token repo gives `comp.nav.item` #636366, the Figma variable resolves to #8E8E93 (the tab labels and icons). The tool follows the token repo.
- Figma inconsistency to check with the KChat designers: on the Homepage frame the Activities tab is active while the title says Chats. The screen follows Figma.
- First look at the whole Home screen (2026-12-09): bars and rows match Figma. Fixed: the list started 59 too low (the flowing content of a screen without a leading top bar starts under the status bar, so the list needs no top padding of its own to sit at Figma's y 58), and the user's avatar showed black where the picture is see-through (Figma puts it on a purple-to-white gradient; the sample picture now carries it).
- 2026-12-09: KChat Mobile `Button` (Primary, Secondary, Gray, White, Ghost, Critical, Link; S, M, L; icon left or icon only) and `ListUser` (horizontal medium: default with a label badge, selection, action, 2-actions) built, measured on the Invite page. Specimen: `products/kchat/screens/specimen/buttons@default.json`. Guessed, to check against Figma: Ghost text colour (primary), Link default colour (brand), the label badge fill (secondary surface), the disabled opacity (40%).
- 2026-12-09: second KChat screen, `community/pending-requests@two-requests` (Figma 13067:149566, Invite page): three request rows (ListUser 2-actions) under Figma's custom-navigation top bar, assembled from a White icon button and two texts. `custom-navigation` (older library) is used on many Invite and Profile frames: a component candidate. ListUser's online flag became `status` (none, online, offline: green or the quaternary grey).
- 2026-12-09: KChat Mobile `CustomNavigation` (custom-navigation, Type title; the only variant the screens use), `ItemList` (item-list: default, toggle, link, file), `Field` (field: default, menu, switch, plain with a brand or critical label), `SectionTitle` (section-title: default, sub) and `Toggle` (toggle, size 24) built. `TopNav` gained `type: default` (a back button only, 56 high, in the page flow). Toggle state is `value` on Toggle and `checked` on ItemList and Field (`on` is the events key of a node); a flip sends `change`.
- Foundation: `Stack` has a new `clip` prop (cuts children to the rounded shape, Figma's clip content), so white rows in a radius-14 group keep the corners. Shared Player code: checked with the smoke test.
- Screens: `contact/chat-info@default` (Figma 42467:455674, the chat info of a one-to-one chat: fields, menu value, switch, plain actions), `specimen/rows@default` (every new row type), and `community/pending-requests` now uses CustomNavigation instead of the hand-built bar.
- New KChat icon: `products/kchat/icons/svg/ic-line-chat-bubble-out.svg` (Disappearing Chats; not in the Headless set), exported from the screens file. KChat's colors.json gives ic- icons the container colour.
- Guessed, to check against Figma: the file badge of item-list file (drawn as a pale brand badge with the file type; Figma uses a document-type component not built), the toggle knob has no shadow, section-title sub height (30 as default).
- Drift for the KChat designers: item-list is a local component of the screens file, not the Mobile Library, and its link and file types bind the old token names (surface/surface2, text/heading, text/neutral). The field plain "Report User" label binds a surface token (sem.surface.brand-active) to text. On chat info the name is 20 semibold with no text style (body-l 18 used), the page fade #c6b8fd to white has no token, the profile-action tiles carry soft shadows (the Stack has none; not drawn).
- First look at chat info (2026-12-09): fixed the page starting 56 too low (same lesson as Home: the flowing content already starts under the status bar). Found: a screen taller than the phone is drawn centred in the still picture (top and bottom cut), while the live Player scrolls it correctly from the top. The still picture's layout (`SnapshotScreen`) needs the flowing content pinned to the top; shared code, to fix with a full sheet test.

## 2026-12-09: KChat chat screen components

- Built from the group chat frame 48838:1362497 (Profile page): `ChatMessage` (chat-message-bubble, received and sent, text only: sender name, mention, time with read tick, reactions slot, thread line), `Reaction`, `Timestamp` (** marks medium parts), `SystemMessage` (text and a brand action), `ChatBar` (empty state) and `TopNav` type `group` (back button, chat pill with picture, name and member count, threads and call pill).
- New KChat icons exported from the screens file: `ic-line-read-receipts` (12), `ic-line-chat-bubbles` (20).
- Proof screen: `products/kchat/screens/chat/group@default.json`, the visible end of the conversation. In Figma the message instances keep fixed heights (a sent message is 70 high with a 40 bubble); the screen reproduces the spacing with Spacers.
- Drift for the KChat designers: on this frame the received message's sender picture is placed inside the bubble at its bottom-left (it lands on the thread line); on the Leeds call frame it sits beside the bubble. Built beside. The reaction emoji are pictures in Figma; the Player uses the system's emoji.
- Guessed: the fades of the group top bar and the chat bar (Figma gradients bound to comp.nav.underfill-base-chat, stops not read): chat background to clear.
- First look at the group chat (2026-12-09): bubbles were sized before their text wrapped (long text spilled over the next items, short sent bubbles filled 276). A bubble is now offered at most 276 and takes the size of its text (`KCMaxWidth`). Message lines are now 24 high as in Figma (single-line bubbles were 4 short). Found: the still picture also draws the flowing content without the status bar's room (about 60 higher than the live Player); the live Player matches Figma. Same family as the tall-screen issue above: `SnapshotScreen`.
- Correction (2026-12-09): the app shows live simulator screenshots (`.live.png`); the off-screen still (`SnapshotScreen`, `.png`) is only used by the test scripts. Its two quirks (no status-bar room, tall screens centred) do not reach designers, so it is left as is; checks of KChat screens look at the `.live.png`.

## 2026-12-09: KChat Notification page

- Built from Notification page frame 52097:102226 (Activity tab, All): `NotificationCard` (thread, mention, grouped mentions, reaction; unread tint; count badge; **bold** mentions in messages), `SubNotification` (one mention in a grouped card), `TabBar` (Activity / Invites segments with a red count) and `Tag` (filter pill, selected or not). `Reaction` gained `onCard` (the grey bordered style of notification cards).
- Notification Card, Sub Notification Card and Tab bar are local components of the screens file, not the Mobile Library (drift note for the KChat designers). The reaction chips on cards are an older `ds-d-chat-bubble--reaction-button-s` component, different from the chat's reaction.
- Proof screen: `products/kchat/screens/notification/activity@default.json` with the KChat BottomNavigation (Activities active).
- Guessed: the red count in the tab bar (drawn as the critical count badge), the header's fade (sem.surface.base to white; Figma: a gradient bound to sem/surface/base with a background blur).
- First look at the Notification page (2026-12-09): fixed the filter pills (centred; a horizontal Stack centres its content, so the row ends with a Spacer), the title row (4 too low), and message lines (20 high as in Figma). Still different: the Thread type icon is the Headless ic-solid-chat-bubble (round); Figma's KChat icon is squarer.
- 2026-12-09: KChat Mobile `ProfileAction` (profile-action, with its soft shadows); chat info's four tiles now use it.

## 2026-12-09: KChat Invite people

- Built from Invite page frame 13022:82924 (Invite people 7/100): `ListUser` gained `direction: vertical` (the picture-over-name item of the chosen strip, with a remove badge) and `disabled` (a pale tick: already a member); `Input` (type search); `SectionTitle` type `alphabet`; `TopNav` default takes an optional title; `Button` gained `floating` (shadows for the Add button over the list). New icon `ic-line-users-plus` (a stroke icon, exported from the screens file).
- Foundation `Stack`: `scroll` (a horizontal row that scrolls sideways; its side padding scrolls with it) and `shadow` (soft 6/2 or raised 16/8, black at 5%). Shared Player code: checked with the smoke test.
- Proof screen: `products/kchat/screens/community/invite-people@seven-chosen.json`.
- Figma inconsistency for the KChat designers: the title says 7 chosen, the strip shows 6 and three ticked rows are visible; a sibling frame says 0/100 with ticked rows. Titles again 20 semibold with no text style.
- The Notification and ProfileAction changes of the previous commit were not drawn yet (the last quick test ran the older file list); they are in this smoke run.
- First look at Invite people (2026-12-09, smoke test: 23 KinSense screens unchanged): layout, strip, ticks and Add button match Figma. Fixed: the pale (disabled) tick lost its white check (the 30% opacity now applies to the drawn checkbox as a whole, as in Figma), and the list sat 3 low (the flowing content starts under the status bar at 59, Figma's top bar at 56: the gap under the bar is 3, not 6).

## 2026-12-09: KChat calling screen

- Built from Voice & Video calls frame 39474:104637 (calling John Ackles): `ButtonCall` (button-call md: leave, video-mode, call, mute, speaker; optional label) and `TopNav` type `call` (dark minimise button, lock and "End-to-end Encrypted", switch-camera button, over a black fade). Proof screen `products/kchat/screens/call/outgoing@calling.json` with the light status bar.
- The background is the user's camera blurred (Figma: a 64 background blur over a picture, black at 50%); the Player has no blur, so `images/sample/camera-blur.jpg` is a pre-blurred sample picture under a 50% black Shape.
- Figma oddity for the KChat designers: the green call button is a detached "button-call/call/md/false" component, not a variant of button-call.
- Correction (2026-12-09): the "20 semibold, no text style" titles (chat info name, Notification, Invite people) are KChat's subheading-m (20/28); they now use it. The earlier drift notes about them are withdrawn.

## 2026-12-09: KChat Communities tab

- The screens file has no frame with the Communities or You tab active in the bottom bar (every bottom bar shows Activities, a variant override left unchanged). The Communities tab is "Home / 1.1 Community (Owner)" (Home - Core 29276:297551; also 16 frames on the Invite page). No You tab design was found; a profile screen exists as "Community/1.1 Community Profile" (a community's profile, not the user's).
- Built: `ChatAvatars` (the community switcher: icon with unread dot, community picture with the active bar, add action), `CardFeed` (social feed post, stacked), `CardGathering` (compact schedule card with the date tile and trophy), `ListChat` types `announcement` and `general` (community chats with a brand tile and role badge), `SectionTitle` type `header` (with chevron) and `centered`, `Button` `iconColor`; Gray S is the secondary grey with no shadow (Gray M/L on the Invite page are white with shadows). Icons exported from the screens file: ic-line-sport-padel, ic-line-link-03 (stroke), ic-solid-calendar-01, ic-solid-highlight, icc-trophy (keeps its colours; KChat colors.json gained the icc- rule).
- Proof screen: `products/kchat/screens/communities/home@owner.json`.
- Guessed: the switcher's active bar (a 32 x 4 dark bar 7 under the picture; Figma: a 4 x 32 shape rotated), the white sheet's corner radius (24) and shadow (raised), the card-gathering hairline (Figma: a 0-blur shadow at 7%).
- First look at the Communities tab (2026-12-09): matches Figma; fixed the title row (9 low) and the switcher's active bar (4 low).

## 2026-12-09: KChat agent test

- `products/kchat/context.md`: a first product brief for KChat (what it is, the four tabs, chats, chat info, communities, activities, calls; privacy stance; how the screens look), drafted from the screens file for the product team to correct. The agent reads it in every KChat project.
- Test brief (outside the repo): `kchat-disappearing-chats-brief.md`, chat info, then a Disappearing Chats choice screen, then the chat notice. It deliberately needs two parts KChat does not have yet (a choice list with a marked option, a one-to-one chat top bar) to see whether the agent reports gaps instead of faking them.

## 2026-12-09: KChat OTP verification

- Built from Onboarding page frame 52004:80401 (OTP Verification): `InputVerification` (6 or 4 boxes, active edge; digits and error state guessed). Proof screen `products/kchat/screens/onboarding/verify-code@empty.json`: title with "Code" in brand (RawText [[ ]] link colour), the email, the code boxes, the greyed resend countdown, and the dark number pad as a picture (`images/system/keyboard-numeric-dark.png`, exported from Figma at 1x and upscaled; in live play the real keyboard shows).
- Two earlier Button guesses settled by this frame: Link Default text is primary (was brand), disabled is 30% (was 40%).
- The test brief for the agent run (`kchat-disappearing-chats-brief.md`) is waiting; the screens it pulls are unchanged.

## 2026-12-09: KChat onboarding (batch)

- Five more onboarding screens from the Onboarding page: `onboarding/welcome@default` (52004:67117: logo, "Your communication, privately.", Personal and Work account cards, terms), `onboarding/create-pin@empty` (52004:80283: Your PIN, PIN dots, KChat's number pad), `onboarding/link-device@default` (52020:90566: QR to scan, Refresh QR, Seed Phrase and Personal Email options), `onboarding/move-chat@default` (52020:90145) and `onboarding/waiting-device@default` (52020:88510), with the device-transfer illustration and Continue / Cancel.
- Components: `InputPin` (input-pin; filled dots guessed), `PinPad` (custom-keyboard Numeric, emits key and delete), `Button` sizes XL (56, body-m) and type Secondary-Alt (pale brand); Gray S and XL now use comp.button.secondary.fill (black 5%) as Figma binds on Link this Device (the Community home's Gray S bound sem.surface.secondary; both read as light grey on white).
- Pictures: the welcome background exported at 1x and upscaled (`images/illustration/welcome-bg.jpg`); the logo and the device-transfer illustration rendered at 3x from Figma's SVG exports (`images/brand/kchat-logo.png`, `images/illustration/transfer-device.png`); a generated sample QR (`images/sample/qr-link-device.png`).
- Figma notes: Register on Welcome is a brand gradient (sem/accent/brand/base); drawn solid. The illustrations are at 80% opacity in Figma (a 20% white layer here). Link this Device puts the top bar 6 higher than the other onboarding screens (no gap under the status bar).
- First look at the onboarding batch (2026-12-09): fixed the PIN pad (its keys collapsed in the over layer; now fixed 120 x 75), the Work Account Log in (centred; the row ends with a Spacer) and the Welcome page bottom (black under the picture with the light status bar; the screen background is now white to lavender).
- Welcome background fix (2026-12-09): the exported picture had a transparent bottom that turned black as JPG; it is now flattened on white.

## 2026-12-09: KChat chat actions and empty states (batch)

- `chat/message-menu@received` (Chat Action 44614:227780): `EmojiBar` (quick reactions with more), the pressed message (`ChatMessage avatarSpace: false`), `ContextMenu` with `MenuItem` rows (Reply with quote, Forward, Copy text, Edit, Delete in red, Select in a new section). The blurred chat behind is not drawn (no blur in the Player): chat background under white at 80%, the message bar under it.
- `new-chat/new-message@no-contacts` (12156:94108): TopNav default with title and a right button (`rightIcon`), search, three full-width rows (`ItemList list: true`, primary icons, dividers), `EmptyState` (Empty contact list). Row icons guessed.
- `home/messages@empty` (13186:174731): an earlier home layout: Messages title, a three-button pill, the chat switcher (`ChatAvatars` icon active), a white sheet with `EmptyState` (Inbox is empty), the floating new-message button (icon exported: ic-line-new-message) and the bottom bar.
- Empty-state illustration rendered at 3x from Figma's SVG (`images/illustration/empty-chat.png`). Empty-state titles are 19 bold in Figma (no text style; body-l bold here).
- First look at the chat actions batch (2026-12-09): fixed the message bar showing through the veil on the context menu (bottom-anchored Free children are drawn after the others, so it is left out), the empty inbox sitting low (a Stack with a fixed height centres its content; the sheet now ends with a flexible Spacer), and the empty contact list's line break (Figma breaks after "start").
- 2026-12-09: KChat `Modal` (modal Type Default with bottom-modal: scrim at 45%, white 345 card, title, message, buttons slot, horizontal or vertical). Screens `onboarding/welcome@update-required` (Time to update, 52004:80049) and `chat/group@unpin-all` (Unpin all messages?, 44685:211641; in Figma over the pinned-messages view, which is not built). Button: Gray is black at 5% in every size (four Figma instances agree; the white-with-shadow look first noted on the Invite page belongs to the White type), and Primary with intent Critical is red.
- 2026-12-09: `forward/choose-chat@one-chosen` (Forward message, Chat Action 30524:222190): Recent chats and Contacts & Groups with round checkboxes. `ListChat` gained `selectable` and `checked` (the -action types) and brand place names in the message ("From [[General]]"); `SectionTitle` sub gained `spread` (chevron at the far right). Not drawn: the small community badge on thread pictures.
- First look at Forward message (2026-12-09): matches Figma; fixed the section chevron (it sat next to the title; the far-right placement now drops the row's trailing Spacer). Home chats re-checked against Figma 47991:86328: the first row sits under the top bar in Figma too.
- 2026-12-09: `gathering/event-detail@default` (Event Detail / 1.1 Default, 15755:121410), built from primitives and existing components: tournament link, title (heading-m), price (success), Check in and Manage, date with Add to calendar, place with a map thumbnail, attendees, host, album with a +78 tile. The +78 dimming is an over-layer Shape at Figma's position (it stays put if the page is scrolled in play). Sample pictures.
- Event Detail first look (2026-12-09): matches Figma. Link settled again: enabled links are brand and underlined (Add to calendar); the OTP's disabled link is primary at 30%.
- 2026-12-09: `chat/topics@default` (Group Chat / 1.1.1 Topic, 16665:117894): `TopNav` type `topic`, `Tag` outlined and icon-only (sort), `ThreadItem` (thread-genai-inside, local), `GatheringPost` (card-gathering in a message: game white with shadows, tournament dark blue gradient). Drift: the game card binds the older token names (text/heading, text/body, surface/gray), the tournament gradient is literal (#25415c to #2f5c94). Figma's first-row spacing: the body starts at y 107 under a 56 bar (12 above the filters here).
- Topic first look (2026-12-09): matches Figma; fixed the thread line (all semibold in Figma) and the filter divider (vertical).
- KChat batch (2026-12-09): Communities chat with the joined snack bar (communities/chat@joined), Notification Invites with the Contact Request card (notification/invites@contact-request), a thread with New Messages (thread/replies@new-messages). New: RepliesLine, SnackBar, Modal with a label (request card); ListChat community-general and not-joined; SectionTitle expanded; TopNav thread; NotificationCard invite types with an actions slot. Drift: invite icons use old palette colours in Figma (hex used); sem.text.link is purple in Figma and blue in our tokens; Figma's thread pictures sit under or inside bubbles (drawn beside, as on other chats); the Invites tab bar is 68 + 92 in Figma (90 + 90 kept); Accept and Decline differ in size in Figma (kept).
- Invites fix (2026-12-09): the request card is now Modal with a label (the shared Sheet name is the bottom-sheet layer and pushed the page up); Decline and Cancel are Button Gray (ds-button Secondary is the light grey fill).
- Modal fix (2026-12-09): KChat Modal and the request card now fill the overlay layer instead of a fixed 852; the fixed height pushed the page up behind the status bar.
- Unavailable community and group (2026-12-09): notification/invites@unavailable-community and @unavailable-group. NotificationCard contact-request is now the received request (Accept, Decline, a From chip with placeImage); the sent one is contact-request-sent. Figma copy "You are no longer have access" kept as written.
- 1-1 chat (2026-12-09): chat/direct@photo from File and Media Sharing. TopNav direct (online badge, video and call), ChatMessage photo (276 x 200 at the top of a 280 bubble), SystemMessage icon (the end-to-end line). Figma's list is scrolled past its top; the screen starts at the top. Photo is a sample.
- Dark mode (2026-12-09, Hien: "Build dark mode if available. KChat foundation cover darkmode on almost all core features"): the token generator takes `--mode dark` and writes `generated/tokens-dark.json` (KChat: 159 of 159 semantic colours resolved, no problems; light output unchanged). A screen file may say `"appearance": "dark"`; a serve request may set `"appearance"` for any screen. The Player loads the matching tokens per screen (ScreenView and SnapshotScreen), falls back to light when a product has no dark file, and turns the system bars white. First dark screens from the Account Switch page: onboarding/welcome@account-switch and onboarding/link-device@account-switch. TopNav gained leadIcon (close instead of back). Next: an appearance switch in the app so any screen can be viewed dark.
- Dark switch in the app (2026-12-09): a moon button in the canvas toolbar (shown only when the product has generated/tokens-dark.json) draws every screen of the project in dark, and a sun button switches back. The choice is kept per project in .vdt/settings.json ("appearance"). The app passes "appearance" on every render and in the play spec; the Player applies it to every screen of a played flow. Screen files are not changed.
- Dark fixes (2026-12-09): the bottom bar's fade, the chats-tab bar fade and the ItemList divider used literal white or black; now tokens (no change in light).
- Account Switch batch 2 (2026-12-10), all dark: account-switch/choose-account@default, enter-pin@empty, limit-reached@two-chosen, remove-account@default. New: ListUser account (64 row, 40 picture, handle and note; icon for Add another account) and card (list-checkbox with a round checkbox); TextField (field-basic input). Colour tokens may carry a percentage ("sem.surface.primary@80"); the white veils on message-menu and the empty Messages now use it. Drift: Figma's Account Switch frames have white fills under dark variables (drawn on the dark surfaces); Enter PIN's empty right button left out; Forgot PIN? drawn as Link (brand). Communities home gap under Regular schedule is the still image only (the horizontal scroll is not drawn in stills; the live screen is fine).
- Account Switch batch 3 (2026-12-10): join-workspace@invited and @work-login (dark), remove-account@unverified (dark, the Unverified Account dialog over Remove Account), choose-account@grouped (light: Personal with "2 left" and Work, each list scrolling in its card). Stack: a vertical stack with "scroll" and a height now scrolls inside that height from the top (Choose an account lists); before, a fixed-height stack centred overflowing content. Spot pictures exported: images/illustration/email-spot, profile-spot. Not built yet: the Limit Reached dialog with its spot picture (needs a picture in Modal), Delete Account, Personal Email with the keyboard.
- Account Switch batch 4 (2026-12-10), dark: personal-email@limit-reached (the email step with the dark keyboard and the Limit Reached dialog) and delete-account@default. Modal gained "image" (a 77 spot picture over the title; images/illustration/company-spot exported from Figma). Dark alphabetic keyboard picture: Figma's 1x render enlarged to 3x (images/system/keyboard-alphabetic-dark; a little soft, replace with a sharp export when convenient). The email field's placeholder uses "sem.text.tertiary@30". That finishes the Account Switch page.
- File and Media Sharing batch 1 (2026-12-10): chat/direct@attach-menu, @photo-grid, @reply-video, chat/photo-preview@caption (dark). ChatBar gained open (cross instead of plus), focus (caret, no home band; sits on a Keyboard), reply (replyName, replyText, replyIcon) and type media (caption bar with send). ChatMessage gained a 2 x 2 photo grid (photo2-photo4, more) and video (play button). ContextMenu width (180 for the attach menu); MenuItem iconColor. Light alphabetic keyboard copied into KChat's images. Chat lists start where Figma's scrolled frames show them (earlier messages left out).
- File and Media Sharing batch 2 (2026-12-10): chat/direct@file-sent (PDF with a message), @file-received (XLS, no message), chat/file-preview@pdf and @unsupported (dark). ChatMessage gained file, fileInfo, fileType (attachment box; images/file/file-pdf|xls|doc|zip drawn from Figma's file shape with the type in Inter Bold). ChatBar media: an empty, unfocused field is the 40 capsule ("Add a caption"). Photo preview round buttons now have a ring (sem.border.base, white 15% in dark). PDF page picture from Figma at 1x (images/sample/pdf-design-systems).
- Chat Action batch (2026-12-10): chat/group@search-received, @search-sent (Jump to Searched Text: highlight ring sem.border.active 2, searched word in brand) and @jump-newest (JumpButton: round chevron with a count badge; a photo with no text drawn on its own with the sender pill, time on the picture, reactions under it). Figma has light and dark copies of these frames; ours switch with the app's dark button. File preview page pill now sem.surface.primary@40 (white text was unreadable on the light pill).
- Search fix (2026-12-10): the searched word on a sent bubble uses comp.chat.mention (brand in light; in dark the brand matched the bubble and vanished). Search and jump lists moved up to Figma's positions.
- Chat Action batch 2 (2026-12-10): chat/direct@deleted (Deleted message bubble), @edited ("Edited ·" before the time), chat/message-menu@sent (the user's own message pressed: menu of 7 above, reactions, the message; 192 wide). ChatMessage gained deleted and edited.

## 2026-12-10 — KChat Universal search (Starting a new chat, Search section 21785:91479)

Five screens under `screens/search/`: `universal@empty` (39074:221239), `universal@recent` (39074:221199), `universal@results` ("He", 39074:221020), `universal@global` ("Hello", 39074:221044), `universal@no-result` ("Padel", 39074:220979).

Components:
- TopNav `search` (Search Focus): back button, a round field (sem.surface.alpha-bold, which is black at 5%) with the brand search icon, `value` and a 1×24 brand caret, and a clear button (ic-solid-x-mark-circle, secondary at 80%). Events tapLead, clear.
- SectionTitle `action`: a Ghost S text button on the right ("Clear all"), event tapAction.
- Tag `filled`: the grey recent-search chip (sem.surface.secondary, radius 14, caption-m medium primary).
- EmptyState `messageWidth` (No result found: 259).
- ListChat: a rich message (`[[word]]` in brand) now shows `sender` first, then the message icon, then the message (search hits).
- New picture `illustration/search-no-result.png` (rebuilt from Figma's SVG; the dashed card edges are approximated).

Drift:
- Figma's keyboard has a blue Go key; the shared keyboard picture is used.
- Thread rows: Figma's small badge is the place's picture; here it is the group icon (community-general).
- Figma frames differ in where the bar sits: empty and recent at y50 with content at 112; result frames at y56 with content at 124. Both followed.
- `universal@global`: only the rows above the keyboard are built.
- No dark frames in Figma; in dark the illustration stays light.

Fix and more search states (same day):
- Fixed the search field fill: sem.surface.alpha-bold is already black at 5%, so Figma's "5%" is the token's own alpha. The extra opacity is removed.
- Fixed a double gap between the sender and the camera icon.
- Added `universal@expanded`: keyboard put away, the full "Hello" list scrolling under the bar. CHATS & CONTACTS ends with a "View more chats & contacts" line, and MESSAGES ends with a similar-result row.
- Added `universal@recent-picked` (John Ackles), `universal@handle` and `universal@handle-no-result` (search by "@").
- RepliesLine `more`: stacked 24 pictures, brand label, brand chevron-down.
- ListChat `more` (similar-result): a brand "View 3 matching results" line, and a 40 grid avatar at the top. The time stays tertiary; Figma has primary at 60%.
- Both Figma sections (Universal search, Search result) are labelled "Not Ready".
- Search no-result picture re-exported from Figma at 3x (download_assets with a scale works; get_screenshot is 1x only). It replaces the hand-made SVG.

## 2026-12-10: KChat 1-1 chat states (Starting a new chat, Send contact request section; Figma marks it Not Ready)

Screens added under `screens/chat/`, all with the "{name}" data John Ackles:
- `direct@not-sent` (34798:306321)
- `direct@cant-display` (34798:304228)
- `direct@update-app` (34798:303586)
- `direct@desktop-only` (35224:79738)
- `direct@offline` (34798:304433) and `direct@online` (34798:304693)
- `direct@links` (34798:308232)
- `direct@typing` (34792:357976)
- `direct@long-message` (34798:307203)
- `direct@e2e-info` (41476:591266, the bottom sheet behind Learn more)
- `direct@add-contact` (34962:224924, receiving side, the sender is not a contact)

Components:
- ChatMessage `failed`: "Not sent. Tap to retry" in critical, event retry.
- ChatMessage type `notice`: a white bubble with a brand alert icon, tertiary text and an optional `action`, event action.
- ChatMessage `link`: text in sem.text.link.
- ChatMessage `deleted` with its own text now shows a brand info icon instead of the trash.
- ChatBar type default `value`: the typed text and caret; send replaces the microphone (event send). Over 28 characters, the field becomes a 12-radius box of up to 6 lines.
- The toast, the request bar, the add-contact card, the blocked bar and the e2e sheet are built from primitives.
- New picture `illustration/e2e-spot.png` (Figma 3x export).

Drift:
- Message lists are top-anchored, with paddingTop = Figma's e2e line y − 70 (the same offset as `direct@deleted`). Keyboard screens start further down the list.
- Not built: the tinted chip on a long-pressed link.
- The toast's size and place are measured from the picture (its Figma layers are not readable).
- The caret in a typed field is a brand "|" character.
- The e2e sheet scrim is sem.surface.primary-inv at 10%.
- The request bar sits at y 114, under our 118-high direct bar. Figma has no 6 gap there.
- Checked live, 2026-12-10, on Xcode 27.2: all 1-1 states match Figma.
- Fixed `direct@typing`: it now starts at "Today, 1:50 AM", because the first bubble showed through the gap in the top bar.
- Fixed the e2e sheet title: it uses non-breaking hyphens, so "end-to-end" no longer splits across lines.

## 2026-12-10: Homepage pressed row, and the Contact list (Starting a new chat page; Figma marks both Not Ready)

- `home/chats@pressed` (35871:55851): the World Cup row pressed. New ListChat prop `pressed`: a sem.surface.secondary band, 68 high, edge to edge.
- `new-chat/new-message@contacts` (35561:291515): the newer New message page. It has no contacts button, and "Share my profile" replaces "Invite by link". Contacts are grouped A and B under alphabet titles, with an A–Z index on the right (hint-l medium brand, built from primitives; the letters cannot be tapped yet).
- `new-chat/new-message@empty` (35561:291539): the same page with the index and the empty state. The older `new-message@no-contacts` (12156:94108) is kept.
- Not built: the Homepage scrolled state. It only shows the title fading behind the list.

## 2026-12-14: screen picker with titles, flows, tags, Figma links and thumbnails

- Screen files gain optional `title`, `flow`, `tags` and `source.status` (`not-ready`), documented in docs/formats.md section 3. The validator checks their types.
- All 81 KChat screens now have a title, a flow and tags. The 23 screens Figma labels Not Ready (1-1 chat states, Search, Homepage pressed, the two new contact-list screens) have `source.status: "not-ready"`.
- Flows:
  - Account switch
  - Calls
  - 1-1 chat states
  - Chat actions
  - File and media sharing
  - Group chat
  - Chat info
  - Communities
  - Gathering
  - Homepage
  - New message
  - Notifications
  - Onboarding
  - Search
  - Specimens
- App:
  - `app/core/picker.js` (pickerEntry, figmaNode, matches; tested in core.test.js). The window keeps a copy of the matching code.
  - The picker groups by flow, and its rows show a thumbnail, the title, tags, Not Ready and the file name. A pasted Figma link lists the screens built from that frame.
  - Thumbnails come from the Player's off-screen snapshot (`player.snapshot`, show false), shrunk to 120 px. They are kept in the app's userData/thumbs folder and named by file and last change. They are made one at a time, only while the picker is open.
- KinSense screens have no titles yet. They show their file names and group by area, as before.

## 2026-12-14: Homepage follows the newer frames (Starting a new chat page, Homepage section)

- `home/chats@default` now follows 35561:291649: the Search bar under the title (an Input on a white band at y 106, 60 high, in the over layer), the list starting at Figma y 178, and the Chats tab active. The earlier frame (47991:86328) had no search bar and the Activities tab active.
- `home/chats@pressed` (35871:55851) and the new `home/chats@empty` (35561:291598, Inbox is empty) have the same top bar. As in their Figma frames, both have the Activities tab active and no count. Both are Not Ready.
- `home/chats@rows` (the first proof) and `home/messages@empty` (an earlier layout) are unchanged.
- First look (2026-12-14, live pictures against 35561:291649, 35871:55851, 35561:291598): all three match. Fixed: the Activities count is gone. Figma has a `badges` instance at (90, 772), but it sits under `bottom-navigation`, so the frame shows no count. The empty state now uses `illustration/empty-chat-brand` (purple dot, exported at 3x from 35561:291609). The older orange-dot `empty-chat` stays the EmptyState default for `home/messages@empty` and the New message screens.

## 2026-12-14: KChat components still to build (the plan from here)

- The list of unbuilt Mobile Library components, counted from the screens file, is `docs/notes/kchat-component-inventory.md`. It is the build order for the rest of KChat, most used first. Hien asked to build them all and check back when done.
- Each component gets a manifest (`design-system/systems/kchat-mobile/components/<Name>.json`), a view in `player/Player/Player/Spike/KChatMobile.swift` (listed in `KChatMobile.names`, a case in `KChatMobileNode`), one or more proof screens checked against the live picture (`bash player/quick-test.sh <files>`), and a note here. Each one is committed with this file updated. Commits are local only; no push.

## 2026-12-14: KChat CallTopBar and PipCall (Voice & Video calls page)

- `CallTopBar` (top-bar-mixed-calling, Type voice and video): the dark 140-high bar of a call that is still running while the user is in a chat. Mute (white at 30%), the call or video icon, the name, a dot and the status, then the red leave button. `live` turns the icon, name, dot and time green (connected, 38066:271363). The bar keeps the chat surface's 24 top corners black, so it goes in the over layer after the chat's own TopNav, with that TopNav at y 61. Events tap, tapMute, tapLeave.
- `PipCall` (pip-call, InGroup true, size large; all 281 placed instances are this variant): the floating 160 × 187 call window. It shows the person's picture blurred under black at 50% with their 72 round picture. `video` shows the video picture alone. The blur is SwiftUI's `.blur` inside the component (radius 16 for Figma's 32 background blur). Event tap.
- Screens:
  - `chat/direct@calling-voice` (38045:95001)
  - `chat/direct@calling-video` (38066:271363, connected, with the floating video)
  - `call/minimised@pip` (11885:41939, over the iPhone home screen)
  - All three are in flow Calls and checked against Figma (live pictures).
- Pictures:
  - `images/system/home-screen-ios.jpg`: Figma's home screen at 2x. Its status bar was painted out with the wallpaper rows below it, so the Player's own status bar shows alone. There is a faint streak at the top where the wallpaper's curve crosses.
  - `images/sample/video-caller.jpg`: the video sample from Figma.
- Not drawn: pip-call's name tag and talking ring (hidden on every instance read). The mute button's microphone icon when `muted` is a guess; no muted frame was found.

## 2026-12-14: KChat TopNavPin and MessageStatus (Chat Action page)

- `TopNavPin` (top-nav-pin): the pinned message under a chat's top bar. A white card, radius 14, with soft shadows. It holds the count line (one segment per pinned message; `count` and `position`), "Pinned Message" in brand, the message, and the 20 list-pin button. Types:
  - text: `[[@You]]` marks the user's own mention, in brand
  - file: a 48 file badge and the name
  - call-voice, call-video
  - translation: "Translate to English" with a grey more button
  - Not built: Image (Figma's thumbnail is empty in the component) and Sound (an emoji in the text; use type text).
  - Events tap, tapList, tapMore.
- `MessageStatus` (message-status): the status line under the user's last message, at the right. Types sending, sent, delivered, error ("Not sent. Tap to retry", event retry), seen (one to three 12 pictures) and more (three pictures and "+3").
- New KChat icon `icons/svg/ic-line-list-pin.svg` (exported from the pinned bar as an SVG string).
- Screens:
  - `chat/direct@pinned` (44640:270540): the 1-1 chat with a pinned message, checked against Figma. The message gaps are Figma's (wider than the other chats).
  - `specimen/chat-status@default`: every MessageStatus and TopNavPin type. The only frames with a status line in use (Group Chat / 1.1 Default, 17832:144011) are greyed out in Figma, so the statuses were checked against the component set instead.
- Not drawn: the small pin marker under the pinned bubble ("Cool!"). No layer named for it could be found; a ChatMessage `pinned` prop would need Figma's exact marker.

## 2026-12-14: KChat stickers (ChatMessage `sticker`)

- `ChatMessage` gained `sticker` (Figma Sticker, type single): no bubble fill. The sender is in a white pill, the 131 sticker below, the time in a black 30% pill at its bottom-right. The sender's picture sits beside it as on other received messages. `text` stays required by the manifest; pass "".
- Picture `images/sticker/bee.png`: the sticker exported from Figma as an SVG string and rendered at 3x. The renderer is a small AppKit script (NSImage reads SVG). It is not in the repo; recreate it if needed: draw the NSImage into a transparent NSBitmapImageRep at 3x and save it as PNG.
- Screen `chat/message-menu@sticker` (48204:710043, dark): the menu above (Create thread, Forward, Copy text, Translate; 192 wide), quick reactions, then the pressed sticker. Checked against Figma. As on the other message menus, the blurred chat behind is a plain veil.
- Checked and found already covered:
  - `reply` in the composer is ChatBar's reply (`chat/direct@reply-video`).
  - `play-pause` is ChatMessage's video play button.
  - `file-preview` is a whole screen (`chat/file-preview@*`).
  - `document-type` is the file badge (images/file).
- Still open from this batch:
  - A reply quoted inside a sent bubble (Figma reply "In Chat Message", seen in dark group frame 48204:710027).
  - The in-chat call record (`call`): no visible instance was found on any page, so it was not built.

## 2026-12-14: KChat Sheet and Hint

- `Sheet` (sheet with top-sheet, Mobile Library): a bottom sheet, full width, sem.surface.primary, 32 top corners, with a content slot. `top`:
  - handle: a 48 × 4 pill in sem.surface.alpha-bolder, 8 from the top, in a 20 row
  - title: subheading-m semibold at the left, 48 high
  - title-center
  - user: a 40 picture and the name in body-l semibold
  - With a title, the handle is drawn above it. `height` fixes the height (otherwise the sheet hugs its content). The Swift view is `KCBottomSheet`; `KCSheet` was already the Modal-with-label card.
- `Hint` (hint): a 16 icon and caption-m text. States normal, info, success, warning, error; `icon: false` leaves the icon out.
- `chat/direct@e2e-info` now uses Sheet. That fixed it: the old hand-built Stack had a fixed height, so it centred its content and the handle sat at y 310. Figma puts it at y 292, which is where Sheet draws it; the OK button moved up about 10 to Figma's place. The handle is now Figma's lighter alpha-bolder (it was sem.border.handle).
- Specimen `specimen/sheet@default`: the four sheet tops and every hint state, checked against the component sets.
- Other screens still hand-build sheets from Stacks (Account Switch dialogs, attach menu). They can move to Sheet when next touched.

## 2026-12-14: KChat Badge, Checkbox, Radio, VerifiedBadge

- `Badge` (badges, 152 variants), read from the component set:
  - type dot (8 / 10), number (18 / 20, caption-s medium) or label (20 / 24, caption-m)
  - size XS or S
  - tone brand, gray, white, warning, critical or success
  - fill subtle, solid or none (labels only)
  - shape rounded or square (radius 2 on dots, 4 otherwise)
  - The token for each tone and fill is in the view's comment (`KCBadge`).
- `Checkbox` (checkbox): 20 or 16, square (radius 4) or `circle`. Off is white with a 1 sem.border.bold edge; on is brand with Figma's exact tick shape; disabled is 30%. Event change.
- `Radio` (radio): 20 or 16. On is brand with an 8 white dot. Both are drawn by `KCCheckControl`.
- `VerifiedBadge` (badges-verified): the green seal, from the new fixed-colour KChat icon `icons/svg/icc-badge-verified.svg` (exported from Figma). `size` defaults to 24.
- ListChat and ListUser keep their own private checkbox and count badge. They match these, but were not switched over.
- Specimen `specimen/controls@default`: every tone and type, plus the checkbox, radio and verified states. Checked against the component sets.

## 2026-12-14: KChat Tabs and Tooltip

- `Tabs` (tabs2, Items 2 to 7): line tabs, 40 high, with a 1 base line along the bottom. Labels in body-s; the chosen one is semibold primary on a 2 sem.border.boldest underline, the others medium secondary. `tabs` is a comma list, `selected` counts from 1. Events tap1 to tap7.
- `Tooltip` (tooltips): a card, radius 12, 12 inside, body-s, with a 14 × 8 arrow.
  - Styles: dark (sem.surface.secondary-inv, text primary-inv) or light (sem.surface.primary, text secondary).
  - `arrow`: up-left, up, up-right, down, left or right.
  - `close` is Figma's Skip (a 14 cross); `action` is Figma's Link (a Primary S button). Events close, action.
  - It fits its text; with an action it spreads.
  - Headless also has a `Tooltip`. KChat products draw the KChat one, as with Button.
- Specimen `specimen/tips@default`. The Figma screens that use these (the Invite group profile with tabs, the New Message tip) are greyed out in Figma, so the specimen was checked against the component sets.
- `scrim` was not made a component: every instance found is nested or hidden, and screens already dim with a Shape (black at 45% on the Modal).

## 2026-12-14: KChat Skeleton and LabeledField

- `Skeleton` (skeleton-body-text, skeleton-thumbnail), on sem.surface.alpha-bold:
  - text: 1 to 6 bars, 8 high, radius 4, 12 apart, `width` 250 by default
  - thumbnail: extraSmall 24, small 40, medium 60 (radius 4), large 80 (radius 12)
- `LabeledField` (fields, "input name"): a white card, radius 12, 12 inside. The label in body-s medium with a counter at the right; the value in 18 semibold secondary, or the placeholder at 50%.
  - States: default; focus (a 1.5 × 28 caret before the placeholder); filled; typing (the caret after the value); disabled (quaternary); error (red counter).
  - Event field.
- Specimen `specimen/fields@default`: every field state, the thumbnail sizes and three loading rows. The Figma screens that use these (Create Gathering, Add to contact, the Group Message loading list) are greyed out, so it was checked against the component sets.

## 2026-12-14: KChat VideoControls; type-content-sheet checked

- `VideoControls` (play-pause, timeline, sound-element): the player bar under a video, 393 × 60, white on dark. A 48 play or pause box, an 8-high timeline (white at 40%, the played part in sem.surface.primary-sta), and a 48 speaker box (crossed when `muted`). `progress` runs 0 to 1. Events playPause, mute.
- Screen `chat/video-preview@default` (48109:449091, dark): the video picked to send, 312 × 556, radius 12, with a pause in the middle, then the player bar and the caption bar ("Add a caption"). Checked against Figma. The video picture is Figma's (`images/sample/video-pattern.jpg`, 2x). Figma's caption field is white, a light fill under dark variables as on other dark frames; ours follows the dark tokens.
- `type-content-sheet` (a local component, 130 uses) is the account row of the account pickers. `ListUser` type account already draws it (`account-switch/choose-account@*`). Nothing new to build.

## 2026-12-14: KChat StandardNavigation (older header)

- `StandardNavigation` (standard-navigation, Type private, Right Action three-icons, from the older "[KChat] Design System" library): 393 × 48, the title in subheading-m semibold, and a pill of up to three 44 nav buttons (`icons`, default search, user, settings). Events tap1 to tap3.
- `home/messages@empty` now uses it in place of its hand-built header. The only change: the icons used to sit a few points low and are now centred, as in Figma.
- Checked on Starting a new chat: of the layers named standard-navigation, the types used are:
  - private (35): this component
  - default with a back button and title (33): TopNav default with `title`
  - grey with back, title and one right button (48, greyed Create Gathering frames): TopNav default with `title` and `rightIcon`
  - The rest are top-nav variants under the old layer name (Search Focus, Direct, Group, Chats Tab), all already built.
  - The other 28 standard-navigation variants were not seen in use and were not built.

## 2026-12-14: KChat InviteRow (Type of notifications)

- `InviteRow` (Type of notifications, a local component of the screens file, about 250 uses): one row of the newer Invites list. A 48 picture in a 52 ring (two halves with `image2`, square with radius 12 for a crest with `square`), the name, and the message (**bold** parts in semibold primary).
  - Options: `place` (the From chip of a contact request), `chip` (a gathering's group), `action` (a Gray S button: Cancel, View), `respond` (Accept and Decline under the text), `unread` (sem.surface.active).
  - Events tap, action, accept, decline.
  - It covers the 22 variants: requests sent, approved, join and add for groups and communities; contact requests; invitations; gathering notices.
- Screen `notification/invites@requests` (34759:151555): six rows, checked against Figma (rows within about 4). In this frame Figma's header sits at y 49, above where the page flow starts, so the header is in the over layer.
- Pictures from the frame: `images/sample/miranda.jpg`, `hailey.jpg`, `sam.jpg`, `movie-1.jpg`, `movie-2.jpg`, `leeds.png` (the Leeds crest).
- The older `notification/invites@*` screens use NotificationCard's invite cards, an earlier design, and are kept.
- Not drawn: Figma's long invite message fits on one line ("…community Qney Technologies"); ours cuts it with "…".

## 2026-12-14: KChat quoted replies; the component list is done

- `ChatMessage` gained `quoteName`, `quoteText` and `quoteImage` (reply "In Chat Message"): the quoted message at the top of the bubble. A 2 brand line, the sender in caption-s medium brand, an optional 20 picture and the text in body-m. Event openQuote. Shown in `specimen/chat-status@default` (sent with a quoted sticker, received with a quoted text). The only Figma frame with it (48204:710027, dark) is broken: the quote is wider than its bubble and hides the name. So there is no screen copy.
- `docs/notes/kchat-component-inventory.md` now has a status for every row. Every Mobile Library component the screens use is built, except the in-chat call record (`call`), which has no visible instance on any page.
- Next, for Hien to decide:
  - the call record, if a design exists elsewhere
  - moving hand-built sheets and checkboxes onto Sheet and Checkbox
  - the open drift questions for the KChat designers listed in the sections above

## 2026-12-14: Hien's answers; other KChat files reviewed; private checkbox and badge removed

- Hien (2026-12-14): (1) the call record design: Hien will find it; wait. (2) Yes, move hand-built parts onto the new components. (3) Review the other KChat files and update the plan.
- Other files reviewed: KChat Settings - Mobile C and KChat Community - Mobile C. Findings and the new build list are in `docs/notes/kchat-component-inventory.md`, section "Other KChat files". In short:
  - The Settings file holds only four whole-screen components.
  - The Community file holds the Settings screens (1,170 frames, mostly built parts) and the community and gathering pages.
  - About 13 new components are listed there, most used first.
- ListChat, ListUser and TabBar now use `KCBadge` and `KCCheckControl`; the private `KCCountBadge` and `KCCheckbox` are gone.
  - Checked by rendering all 94 KChat screens before and after.
  - Count badges are identical.
  - Checkboxes in four screens now draw Figma's exact tick (a little bolder than the old icon): `forward/choose-chat@one-chosen`, `community/invite-people@seven-chosen`, `account-switch/limit-reached@two-chosen`, `specimen/buttons`.
- A tool for this check (not in the repo): render every KChat screen with quick-test, copy the live pictures to a folder, and diff two folders (pixels differing by more than 24 in any channel, over 50 pixels counts as changed). The Dynamic Island area can differ between runs: a capture flake, not a change.

## 2026-12-14: KChat CommunityCard and SearchBox (Community file)

- `CommunityCard` (test-component/community-card-op1, Mobile Library):
  - sm: a 361 × 72 row with the 72 picture, the name, and members and level meta. The meta icons are sem.icon.primary at 30%; Figma binds primary and the frame measures 187,187,191, which is that opacity. A 32 grey corner square holds the category icon.
  - md and lg: cards with a cover picture, tag, friends line, about, gatherings and metas. Built from the component set and not yet compared with a screen.
  - Event tap.
- `SearchBox` (search-box, Type community, a local component of the Community file): a 44 back button with a primary arrow, and a 40 grey pill with the search icon, value or placeholder, a primary caret when focused, and a subject chip ("All Subjects"). Events tapLead, tapSubject.
- New KChat icons `icons/svg/ic-cat-tennis`, `-running`, `-padel`, `-basketball`, `-swimming`, `-generic` (the local icon-categories set, exported as SVG strings). Not yet exported: badminton, soccer, yoga, education, gaming, lifestyle, finance, entertainment, people.
- Screen `community/explore@search` (23747:45811, in the Community file `d3IVNdmQACIFzdJCxdvIdv`): the focused search, "Recommended communities", five sm cards and the dark keyboard, as in Figma. Checked against Figma. The corner icons are Headless solid icons, as in Figma (skipping-rope, run-alt, weight-bench, stopwatch, dumbbell). Pictures: `images/sample/community-*.jpg` from the frame.
- Screen files from other Figma files carry `source.file` with the file key.

## 2026-12-14: KChat DateElement, BottomDock, ProgressBar, FloatingField; Skeleton display; LabeledField strong

All read from the Community file's component sets and shown in `specimen/forms@default`. Checked against the sets; no full screen yet.
- `DateElement` (date-element): a 30-high chip, radius 12, sem.surface.secondary, body-s medium.
- `BottomDock` (bottom-dock): vertical (Primary L, then a Gray L or a hint) or horizontal (Gray and Primary). 20 inside, no background. `disabled` dims the primary to 30%.
- `ProgressBar` (progress-bar): 4 high. Styles brand, neutral and white; determinate with `value`, otherwise an indeterminate piece (drawn still).
- `FloatingField` (field-large): a 56 grey field, radius 14. The label moves up (11 tertiary) when there is a value; a caret when focused.
- `Skeleton` type `display` (skeleton-display-text): one bar, 12 / 16 / 24 high.
- `LabeledField` `strong`: field Type "Input Title" (Create Gathering) is the same layout with the value in primary.
- Not made a component: `channel-msg` is the 72 picture inside CommunityCard. The Account Switch docks stay hand-built: they are single XL Critical buttons, not Figma's bottom-dock.

## 2026-12-14: KChat CheckRow, Stepper, TimeTabs (Create Gathering sheets)

- From sheet/create-event (Community file):
  - `CheckRow`: the label and a square checkbox, with a line under it.
  - `Stepper`: − / the number in 49 semibold / +, with 32 outlined round buttons.
  - `TimeTabs`: the Start / End switch, 60 high, the chosen half white.
  - Shown inside Sheets in `specimen/gathering-sheets@default`.
- Drift for the KChat designers: sheet/create-event binds the older token names (surface/action, which is the orange tick; text/heading, surface/surface1 and surface2, border/checkbox, border/darkest), like item-list's link type. These are drawn with KChat's current tokens, so the tick is brand, not orange.
- Not drawn: the iOS wheel date picker (a system control; export it as a picture when a screen needs it), the location search sheet, and the "Level details" field's grey style (TextField used).
- The status of every row in the Community file list is in `docs/notes/kchat-component-inventory.md`.

## 2026-12-14: Community file, local pieces done; Claude's decisions on the two open questions

- Hien asked Claude to decide.
  - The announcement test components are built: the community chats use them about 260 times. Each manifest names the test component it comes from.
  - Old-token components (sheet/create-event, item-list's link type) are drawn with KChat's current tokens, so the tick is brand, not orange, and this is listed as drift for the designers. Reason: those token names no longer exist in KChat's tokens, and the library's own checkbox is brand.
- New:
  - `TagIcon` (tag-icon, a 112 × 68 category tile, active with a brand edge)
  - `CommunityAvatar` (community-avatar, the 12 category pictures at 3x in `images/community/`)
  - `NameField` (Title: an edit icon and the name in 16 semibold, with a brand caret when typing)
  - `DayChip` (item: a 40 weekday circle, default, pressed or active)
  - Button `iconRight` (button-animation, "1 of 2 ›")
  - `SetupCard` (finish-community-2: step, title, message, Try out, progress ring)
  - `AnnouncementCard` (anouncemen-2 post, -1.1 cover, -3 more)
- The nine remaining category icons are added as `ic-cat-*`. They were exported with download_assets as SVG and cleaned: kept only the #0F131E paths, because the export also carried the component set's background rectangles.
- Screens:
  - `communities/chat@setup` (23835:93722, checked against Figma)
  - `specimen/community-parts@default` (the pieces, checked against their component sets)
- Not built:
  - The active category glyphs (filled); the outline ones are drawn in both states.
  - `wrap` (a composed card, not a component).
  - The iOS wheel picker.
  - The full Create Gathering screen (all its parts now exist).

## 2026-12-14: Create Gathering screen assembled

- Screen `gathering/create@filled` (15028:33682 in the Community file): the filled Create Gathering form, 1131 tall, so it scrolls. Checked against Figma: the live picture covers the top, and the off-screen still shows the whole form.
  - A white header (CustomNavigation, "Create new gathering").
  - The title field (LabeledField strong).
  - The Start and End card with timeline icons, date chips and a brand "Duration 3 hours" label.
  - Location and Participants (Field menu strong).
  - Skill level with three removable level chips.
  - The type row.
  - Gathering images (an add tile and two pictures with White S remove buttons).
  - A fixed Save button.
- Field gained `strong` (Figma's State Filled: icon, value and chevron in primary; the label keeps its width and the value takes the rest) and `medium` (label and value in medium).
- New KChat icons `ic-line-timeline-start` and `ic-line-timeline-end`, taken from Figma's SVG export with the frame's background shapes removed. Pictures: `images/sample/gathering-1.jpg`, `gathering-2.jpg`.
- Not drawn: the dashed line between the Start and End icons, and the add tile's dashed edge. Shape has no dash.
- Found while building: a RawText that does not wrap keeps its full width and can push a screen wider than the phone. A long one-line value needs a component that cuts it (Field, KCLine-based parts).
- Checked: all 99 earlier KChat screens re-rendered, identical except the home indicator band (y 2517 to 2532 at 3x), which the simulator draws differently between runs.

## 2026-12-14: Instant light / dark switch (Hien: "instantly switch to dark/light mode screens")

- What was wrong:
  - The moon / sun button re-rendered every screen of the project through the Player, one at a time. Each render is a request plus a Simulator screenshot: measured 0.7 to 1.6 s a screen, of which the Player's drawing is 0.15 to 0.3 s. A 34-screen project took about 30 s, and screens changed one by one while it ran.
  - During live play every render waits until play stops, so a switch then showed nothing until play ended.
  - Three simulators were booted on Hien's Mac (vdt-iPhone16, iPhone 17, iPhone Duo), which slows every screenshot.
- Now: every screen is drawn in both modes.
  - **main.js:** a small worker. The project's mode goes first (`pending`); the other mode follows in the background (`pendingOther`) whenever nothing in the project's mode is waiting. `drawn.light` and `drawn.dark` track which pictures are up to date. A changed screen loses both and is drawn again, current mode first. Switching modes re-renders nothing that is already drawn; it only queues what is missing. Products without dark tokens (KinSense) draw one mode, as before.
  - **player.js:** `render(file, { appearance })`. The pictures are kept per screen and mode (`latest` key `file|mode`), so pruning no longer deletes the other mode's picture.
  - **renderer.js:** each frame keeps `modes.light` and `modes.dark` (picture, slices, frames, height). The button swaps them at once, then tells the main process. A picture from a mode switch or a background pass leaves the other mode's picture alone; a picture of a changed screen clears it.
- Checked in the running app, driven through the Chrome DevTools Protocol (Electron started with `--remote-debugging-port`), on test-kchat:
  - Both modes were ready within 20 s of opening.
  - The switch swapped all four frames in 33 to 37 ms, both ways, with no re-render after it.
  - Editing a screen redrew it dark, then light in the background.
- Player: a picture named `...-light` now uses its `...-dark` pair in dark mode. The light keyboard picture used to stay light in dark screens; it now switches.
- Checked and left as designed: the snack bar and the date-tile headers turn white in dark. They use sem.surface.primary-inv, the inverse colour.
- Still open:
  - Live play keeps the mode it started in; a switch during play shows on the canvas but not in the Simulator until play is started again.
  - The picker's thumbnails are light only.
  - "Light" still means "as each file says", so screens whose files say dark (the Account Switch frames) stay dark in light mode.
  - Found while measuring: the same screen sometimes takes a second screenshot slice and sometimes not (direct@photo: one slice, then two). That costs time in the background but no longer affects the switch.

## 2026-12-14: Housekeeping

- `docs/tasks.md` brought up to date from this file and the code: statuses for the spikes, foundation, components and phases 2 to 7. A "Next for the tool" list sits at the top. It had not been touched since 2026-12-07 and still showed built work (Player, primitives, components, flows) as not started.
- The extra-screenshot slice, found while making the dark switch instant: the Player wrote a screen's frames after a fixed 30 ms pause. When the simulator was busy, a top-level part's frame could be missing, so the app measured the content too short and cut a tall screen to one picture. Before writing frames, ServeMode now waits until every top-level part that scrolls has one: not Free / Sheet / Scrim / Modal / Snackbar / Keyboard / Overlay, and not a `when` or `each` node. It waits at most 300 ms. Checked: direct@photo gives the same frames and two slices over five renders.
- Smoke test: one screen fails with "NO ANSWER after 10s", a different one each run, at about the 11th to 13th request. Each renders on its own in 0.28 s. It happens without today's ServeMode change too, so it is not caused by it. At the time three simulators were booted (vdt-iPhone16, iPhone 17, iPhone Duo) and the Mac's load average was about 3.7. Suspected cause: load. To check again with only vdt-iPhone16 booted.
- The two open decisions stay in "Open" for Hien: plain HTML/JS or React for the window (7); how production turns tokens into code (5).

## 2026-12-14: Live play follows the light / dark switch

- A flow playing in the Simulator now switches mode with the app's button, on the screen it is on: no restart, the flow keeps its place.
  - Player: a `playAppearance` request ("dark" or "light") calls `PlaySession.setAppearance`. The session keeps each screen's own appearance, so "light" goes back to what each file says, as on the canvas.
  - The screen's identity in PlayView now includes its mode (`file.screen|file.appearance`). Without that, SwiftUI kept the components' old colours and only the status bar changed.
  - App: `appearance:set` calls `player.setPlayAppearance`.
- Checked on test-kchat (chat/direct@photo): light, dark, light. Each switch is answered in 23 to 34 ms, and the Simulator shows the same screen in the new mode. The scroll position resets on a switch.

## 2026-12-14: Code and docs review, part 1 (Player, KChat, icon build)

A review of the code base and docs by four read-only reviewers, one each for the app, the Player core, KChat against its manifests, and the docs. Each finding was checked before fixing. The Player and KChat fixes:
- **Bad input no longer crashes the Player.** Numbers from screen files go through `Double.clampedInt`: InputVerify length and Stepper steps 0 to 64, maxLines 1 to 1000. `JSONValue.stringValue` no longer converts huge, infinite or NaN numbers with `Int(...)`; `"length": -1` or `"id": 1e19` crashed the serve loop before.
- **Pictures are cached.** `loadProductImage` keeps decoded pictures by path, checked against the file's date (`ProductImageCache`), instead of reading up to 9 paths from disk on every redraw.
- **Overrides are cached.** `ComponentOverrides.of(productFolder)` reads overrides/components.json once and again only when it changes. ScreenView used to parse it on every body run.
- **Repeated nodes at the top level.** A top-level `each` node whose `when` names the item is no longer dropped before NodeList expands it.
- **Live play** loads only real screen files (with `screen` and `body`); any other JSON in the screens folder used to become "untitled@default". PlaySession no longer reads the token file once per screen at start.
- **The frame wait uses `ScreenLayer.flow`**, so a SystemAlert no longer makes a scrolled slice wait the full 300 ms. `appearMs` is measured before frames.json is written.
- **Taps.** KChat components that put "tap" on one part, such as CallTopBar's name or InviteRow, were also wrapped whole in "tap", so a tap anywhere fired it. `KChatMobile.ownsTap` lists them, and the renderer leaves them alone.
- **The keyboard picture, corrected.**
  - The `-light` to `-dark` swap added earlier today also turned the deliberately light keyboard of chat/photo-preview@caption (a dark screen, light keyboard, as in Figma) dark. It is removed.
  - The rule now: `system/keyboard-alphabetic` (a new neutral copy of the light picture) follows the mode through the existing `<name>-dark` rule, while a name ending in `-light` stays light.
  - The 10 light KChat screens with a keyboard use the neutral name, as does test-kchat's direct@long-message.
  - KinSense has no dark mode and is unchanged.
- **KChat manifests and comments.**
  - ChatMessage lists its `openQuote` event.
  - ProfileAction.icon and StandardNavigation.icons have the defaults Swift uses.
  - ChatBar's description and the Button, ListUser, ChatMessage and ChatBar comments no longer say built things are "not built".
  - The `fade` comment says what it does: it only shortens the animation.
- **Icon packs** are rebuilt only when an SVG, a folder, colors.json, the tokens or build.py is newer than icons.json; `--force` rebuilds. This saves about 2 to 3 s on every quick and smoke test.
- **Checked.**
  - All 100 KChat screens were rendered before and after: pixel-identical, outside the home-indicator band.
  - The KinSense smoke test (25 screens) has no failures. Its two differing pictures were broken in the old run (a Simulator app switcher, a status bar), not in the new one.
- **Not done, noted.**
  - TokenStore stays a global switched per screen. It is safe today, because the client holds snapshots behind the play gate. Passing tokens through the environment would be the proper fix.
  - The serve loop still polls the folder every 10 ms.
  - Free and overlay children ignore `each`.
  - The `.png` snapshot ignores scrollY; the client uses Simulator screenshots for slices.
  - The PlayLog watchdog runs after a play ends.
  - Icon paths are parsed on every draw.

## 2026-12-14: Code review, part 2 (app)

Each finding was checked against the code; then the fixes were tried in the running app through the DevTools protocol, on test-kchat.
- **Play.**
  - Restart in Play kept the live-play flag no more: closing Play afterwards left the Simulator playing and every canvas render, export and thumbnail waiting. Restart keeps `live` now.
  - Opening Play again ends a live play still running.
  - A timed link whose target screen went away after a reload no longer throws.
- **Stale pictures (light / dark).** A render that started before a screen changed marked the new version as drawn, so the switch could show an old picture. Each change now bumps the screen's generation (`generation` in main.js), and only a render of the current generation counts.
- **No full redraw on reload.**
  - `canvas:load` used to queue every screen in both modes. It runs on any flow edit, undo, reorder, pull, or library change.
  - It now draws only what is missing (`drawMissing`). Checked: two reloads redraw nothing; an edited screen still redraws in both modes, and only that screen.
- **Player restart.** When the Player is started again after not answering, it deletes all pictures. The client now calls `onRestart`, and the app clears its record of drawn pictures and draws again.
- **Export** draws through `renderFile`, so the canvas gets the new pictures. Before, it kept pictures the Player had just deleted.
- **Agent turn.**
  - Stop ends the whole turn (`stopRequested`): no "new conversation" retry, no fix-errors turn, no review turn after it.
  - A turn holds `turnRunning` from start to end; the busy flag used to drop between its steps.
  - The pictures shown to the agent for review are copied to a temp folder, so a redraw meanwhile cannot delete them.
- **Less work.**
  - Validator results are cached by file and modification time, and cleared when the design system changes.
  - The library list is cached and cleared when a library screen changes.
  - The project watcher ignores `.vdt/` and `export/`, the app's own files.
  - Both watchers have an error listener.
- **Comments.** The misplaced "Copies a screen…" comment and the "Ends the play" comment are back above their handlers.
- **Not done, noted.**
  - A group move still lists the project once per screen.
  - Thumbnail clean-up reads the folder once per thumbnail.
  - Some flow and undo handlers have no try/catch.
  - A failed turn can leave pull-turn.json behind.

## 2026-12-14: Docs and validator review, part 3

Docs, script headers and the validator were checked against the code and the files on disk.
- **Validator** (tools/vdt/vdt.mjs). It now reports an error when `appearance` or `systemBars` is anything other than "light" or "dark", and a warning for unknown top-level keys. All 375 library screens still pass.
- **docs/formats.md.**
  - Product and manifest examples now match the real files.
  - Added `source.note`, `appearance`, `variantOf`, `note`, the Overlay and SystemAlert layers, and the flow file (`flows/main.json`).
  - Notes that `title`, `flow` and `tags` are used only by KChat so far.
- **schema/README.md** is now an index of live examples.
- **Agent.** The Claude agent may also use Grep and Glob (app/core/agent-claude.js; the test was updated). Fixed the wording of rules.md and the Codex header.
- **README.md, app/README.md, docs/brief.md, docs/tasks.md** now match what is built: status, module list, the Later list, the folder tree, KChat's 100 screens.
- **Scripts.**
  - player/sheet-test.sh draws every library screen it finds (375 now). It used to draw a fixed list of 251 KinSense screens, so it skipped KChat and newer KinSense screens.
  - Fixed the header counts of the smoke and serve tests.
- **Headers.** generate.py, ScreenFile.swift and serve-test.sh no longer call themselves throwaway spikes. generate.py lists the files it really writes, per mode.
- **kchat-mobile README and the inventory note** now say 71 components.
- **tools/drift.** The scripts find the repo from their own location; aggregate.py reads `DRIFT_DIR`. Before, they used the hard-coded path `~/mnt/vibeDesignTool`.
- **Git.** The committed `.pyc` file was removed from git, and `__pycache__/` and `*.pyc` are now ignored.
- **Kept on purpose.**
  - `tools/token-generator/out` stays, because the validator falls back to it.
  - `spikes/` (38 files, about 26 MB of screenshots) stays until Hien decides.

## 2026-12-14: Review, part 4 (leftovers from the four reviews)

The four review reports (app, Player, KChat, docs) were checked again against the code after parts 1 to 3. Fixed:
- **App** (app/main.js, app/core/projects.js).
  - A group move lists the project and writes positions.json once (`setPositions`), not once per screen.
  - One undo helper (`pushUndo`) holds every step to 200; before, only node edits did.
  - The flow, discard-options and undo handlers return a problem instead of throwing.
  - Thumbnail clean-up reads the thumbs folder once per run.
  - A turn that throws no longer leaves pull-turn.json behind; the send wrapper removes it and clears `agentBusy`.
  - The header comment says a reload draws only what is missing.
  - Test added for the group move.
- **Player.**
  - The freeze watchdog of the play log stops when the play ends (a generation number, so a quick restart does not leave two running).
  - product.json's `extends` is read again on each request (`ComponentSystems.reset`); before, a change needed a Player restart.
  - An icon outline is parsed the first time it is drawn and then kept (`ParsedOutline`). Before, it was parsed on every draw.
  - The `scrollY` comment now says the off-screen .png always shows the top.
- **Docs.**
  - The kchat-mobile README now says KChat uses the Headless icon pack and then its own; part 3 wrongly said "not from Headless".
  - The context.md manifest line now lists `length` and `children`.
  - The `vdt image` and `vdt reference` commands are marked as not built.
- **Checked.**
  - The Player builds with no warnings in the changed files.
  - All 100 KChat screens match the run before these changes outside the home-indicator band, at most 1 level out of 255 (rounding).
  - Smoke test: 25 of 25.
  - Core tests pass.
  - Live play was not run after the watchdog change.
- **Found already fixed or not a problem.**
  - An old project's screen queued after a project switch was already guarded.
  - The serve folder does not grow without end, because the client prunes it to the newest pictures. Polling it every 10 ms is still a cost; left as is.
- **Still open** (not changed, larger work).
  - Token state is global in the Player (TokenStore).
  - Free, placed-sheet and overlay children ignore `each`.
  - A product without tokens-dark.json draws light pictures on a dark screen.
  - PlaySession reads tokens once per screen at start.
  - The hairline on CardGathering and GatheringPost is not a token.
  - Thumbnails are light only.
  - Codex's sandbox does not limit commands (S3-4).
- **Git.** From 2026-12-14 on, Hien allows pushing to origin (github.com/donghuc/vibeDesignTool) once a piece of work is finished and tested. Before that, commits stayed local.

## 2026-12-14: spikes/ trimmed; KinShield started

- Hien: "you can delete the spikes if nothing important". Removed `spikes/compare/` (33 comparison images, about 26 MB) and `spikes/s1-player/` (two early test screens, replaced by the library). The results they showed are written in the dated entries above. To see an image again: `git show 6c48e32ng > x.png`. Kept `spikes/s2-figma/` (12 KB), whose findings tasks.md and this file cite.
- KinShield work started. The plan, steps and progress are in `docs/kinshield-plan.md`; a new session continues from there.

## 2026-12-14: KinShield, product set up and Home OWNER built

- Plan and progress: `docs/kinshield-plan.md`. Figma measurements: `docs/notes/kinshield-screens.md`. Product brief (written from Figma only): `design-system/products/kinshield/context.md`.
- **Product.** `products/kinshield/product.json` on Headless with the Pyffe brand.
  - Tokens generated for light and dark.
  - Font: Zalando Sans (OFL), bundled in the Player.
- **Components.**
  - New Headless components: Tabs (Pills), Divider, Callout.
  - 11 KinShield components in `products/kinshield/components/`, drawn by `player/Player/Player/Spike/KinShield.swift`. They apply only to screens whose product folder is `kinshield`.
- **Screens.** `kinshield/screens/home/home@family` and `@device`. Every frame checked matches Figma to the point.
- **Shared changes.**
  - The token generator writes `palette`, the primitive colours.
  - `resolveColor`, the validator and the Player know `comp` and `palette` names.
  - Headless Button takes product overrides for its fills and its small sizes. KinSense is unchanged: it sets none.
  - `TopBar` counts as a top bar, like NavTop: the screen is drawn from the very top.
  - Off-screen pictures of long screens show their top. Before, they showed the middle, which affected thumbnails of every product.
- **Checked.**
  - KChat: 100 screens unchanged.
  - KinSense: smoke test 25 of 25.
  - Core tests pass.
- **Next:** Scam Check (the AI chat), then Alerts, then Home MEMBER. See the plan.
- **Scam Check (the AI chat), same day.**
  - Built four components (ChatSheet, MascotTitle, ChatBubble, ScanResult) and two AskBar states.
  - Five screens in `kinshield/screens/check/`. They match Figma's frames to the point.
  - Next: Check result, Alerts, Home MEMBER (`docs/kinshield-plan.md`).
- **Check results, same day.**
  - Chat verdicts: medium, safe, unverified.
  - The result detail screen: RiskGauge, StatusGlow, three verdict states.
  - All KinShield screens so far: 2 home, 8 chat, 3 result.
- **First round done, same day.** 19 KinShield screens:
  - Home: owner, both tabs, and member with the plan expired.
  - Scam Check: 8 chat states.
  - Check result: 3.
  - Alerts: 2.
  - Paywall: 2.
  - Settings: 1.

  Components and shared changes:
  - 20 KinShield components.
  - New Headless pieces: Tabs, Divider, Callout, Link, SectionTitle size S.
  - Headless Button and ListItem take product overrides; only KinShield sets them.

  Checks: KChat 100 screens unchanged; KinSense smoke test 25 of 25. The next steps, most useful first, are in `docs/kinshield-plan.md` under "Next".
- **2026-12-15, Web and Call Protection.** 6 KinShield screens (web, call, home@all-clear); new component CallAlert. Fixed a clipping bug: HeaderCard and PageSheet clipped to their 509-wide blurred ellipse, not to themselves. Details are in `docs/kinshield-plan.md`.
- **2026-12-15, Alert MEMBER.** 5 KinShield screens (member alerts: list, empty, expired, Basic plan; home@member). Headless Callout gained the Critical style.
- **2026-12-15, Subscription OWNER.** 13 KinShield screens: plan expired and ending, upgraded, restore states, paywall notices, welcome, compare features, privacy policy. New options: MascotBubble eyebrow and chevron, Toast critical, DeviceAvatars critical.
- **2026-12-15, Update App + AI version.** 13 KinShield screens (force update, offline, maintenance, the model update flow, home during a model update). New component ProgressRing; MascotBubble icon.
- **2026-12-15, Mode and Permission.** 4 iOS permission guides and the call-protection incomplete state. New component Step; PageSheet align top; fixed Callout text wrapping at half width.
- **2026-12-15, Family blocklist.** 16 KinShield screens: the family Settings tab, the blocklist and its states, blocklist settings, and the Block number sheet. TextField prefix and error; TagChip XS.
- **2026-12-15, Scam Check errors.** 7 KinShield chat states (limits, suspended device, languages, no connection). ChatBubble failed state.
- **2026-12-15, Targeted paywalls.** 3 KinShield paywalls opened from Scam Check limits, each with its own hero picture.
- **2026-12-15, Alert OWNER plan states.** 8 KinShield screens (locked alerts, expired, Basic, plan ending, upgraded, family-alerts paywall). Fixed: snapshots (ImageRenderer) drew sideways-scrolling rows blank; the `isSnapshot` environment value now makes them draw at rest. Live rendering unchanged.
- **2026-12-15, Onboarding states.** 9 KinShield screens (verify code errors and resend, email errors, connection code). Toast wraps; Headless InputVerify hint wraps (KChat unchanged).
- **2026-12-15, two-plan paywall and member home.** 2 more KinShield screens; MiniStat label no longer cut. 165 KinShield screens in all; what is left is listed under "Next" in `docs/kinshield-plan.md`.
- **2026-12-15, Device page and Paywall OWNER.** 13 KinShield screens (remove and leave, removed notice, no family, family picker, three targeted paywalls). Dialog icon and bullets.
- **2026-12-15, Settings, the rest.** 20 KinShield screens (About, the terms update, account deletion and sign out, rating follow-ups, plan details).
- **2026-12-15, VPN.** 6 KinShield screens (Web Protection on, pause, paused, reconnecting, the VPN explanation). Toast neutral tone.
- **2026-12-15, Scam Check limits.** 3 KinShield typing states; AskBar wraps long text, error state, live send button.
- **2026-12-15, KinShield build finished.** 206 screens, 38 components. Left: the Android guides (no Android platform in the Player) and dark mode (KinShield's cards are hard-coded white; no dark design in Figma). See "Next" in `docs/kinshield-plan.md`.
- **2026-12-15, KinShield on Android.** KinShield now lists Android; the Player draws Android's status bar for Android screens. 7 Android screens (5 permission guides, 2 enable sheets). 213 KinShield screens in all. Dark mode skipped (Hien).
- **2026-12-15, greyed-out designs.** 4 targeted paywalls and 7 Android guides (DNS protection, Call Redirection). 224 KinShield screens, 14 of them Android.

## 2026-12-15: headless-design-system gets the specs

- **Decisions (Hien, 2026-12-15).** Plan: `docs/notes/headless-ds-migration-plan.md`.
  - This repo holds the latest tokens and foundation and is upstream of headless-design-system.
  - PMs get a plain spec per component, not React. The React components there are rebuilt from the specs later.
  - KChat is out; headless-design-system keeps only its brand.
  - Pyffe there is this repo's KinShield, and KinSense there is KinSense 2.0.
- **Written here, in `design-system/specs/`.**
  - 27 core component specs, `README.md` and `recipes.md`.
  - `tokens/`, from `tools/token-generator/export-specs.py`. `generate.py` gained `--brand`/`--out` for the default, ShieldNet and SkyTrack brands; product output is byte-identical.
  - `products/pyffe/`: 38 pattern specs, README, overrides, screen catalogue.
  - `products/kinsense/`: MapPin, README, overrides, screen catalogue.
- **The rules.**
  - Format and rules: `docs/notes/component-spec-template.md`.
  - Checker: `tools/specs/check.py`. 66 of 66 specs pass.
  - Generated files: `tools/specs/overrides.py`, `tools/specs/screens-catalogue.py`.
- **Published** with `tools/specs/publish.py`. It records what it copied in the checkout's `specs/.published.json` and stops if a published file was edited there. headless-design-system commit `d94d7bf`:
  - Its `Py*` layer and KinSense 1 were retired.
  - Its Pyffe, KinSense and KChat ramps were updated.
  - SKILL.md, readme.md, PROTOTYPING.md and CHANGELOG were rewritten.
- **Keep the specs in step.** When a component, pattern, product override or screen changes here, update its spec, run `check.py`, regenerate the catalogue or overrides, and publish.
- **Found while writing the specs, not fixed yet.**
  - Many Headless defaults in the Player are KinSense's values: the Button fills, the Badge, Chip, Radio and Switch colours, and Brygada as the Avatar initials font. Each core spec marks them. Fix: read those components in Headless Figma, then move KinSense's values into KinSense's overrides.
  - KinShield bugs are listed in the plan, step 8.

