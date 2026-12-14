# vibeDesignTool: product brief

Version 1, 2026-12-02. Owner: Hien. Decisions behind this brief are logged in `context.md`; the work is broken down in `tasks.md`.

## 1. Summary

A Mac desktop app in which designers prototype on real product screens by prompting an AI agent. Screens are rendered by real SwiftUI components from our design system, so what a designer sees is pixel-accurate to the product and the same every time.

The first product is KinSense (2.0 design, Strazee brand). The tool is built by Hien with agents; DesignOps maintains the library of components and pre-built screens.

## 2. Why build it

Tools such as Claude Design and Figma Make work in a similar way, but for us they fall short in three places:

- Output is not precise or repeatable enough for production quality.
- They generate web interfaces, while our products are native mobile apps.
- Their workflow is general; ours has products, brands, a design system and DesignOps ownership.

## 3. Who it is for

- About 6 designers and several PMs, all on Macs.
- Each uses their own Claude or Codex subscription through its CLI.
- Xcode is installed on designers' Macs. There is no Apple Developer account and no TestFlight.

## 4. Success measure

Designers can prototype pixel-perfect screens and flows for KinSense. Building to Xcode is optional.

## 5. Principles

1. **Pixels come from components, not from the model.** The agent chooses and arranges; SwiftUI components draw.
2. **One source of truth per scope.** Our foundation (tokens and global components, seeded from the production token repo) for the design system; Figma for screen-level components and product screens. Drift is flagged, never silently corrected.
3. **Rules are enforced by the tool,** not by asking the agent nicely.
4. **Show, don't tell.** State, changes and problems appear on the canvas. Chat stays short. No instructional copy.
5. **Tailored to our workflow:** products, brands, library and projects, DesignOps ownership.
6. **Local first.** Projects are folders of small text files.
7. **Not a design editor.** Figma is where screens are designed and refined. This tool is for prototyping and exploring on real screens: states, edge cases, alternatives and flows. Direct editing stays minimal.

## 6. Core experiences

1. **Pull and branch.** Open a pre-built screen, fork variants side by side, explore edge cases without touching the original.
2. **Point and prompt.** Select a component on the canvas; the prompt applies to exactly that component.
3. **Compose from the system.** Build new ideas from registered components, with references (images, Mobbin) as inspiration.
4. **Sketch cheap, build on demand.** Screens render instantly without compiling. Exporting real SwiftUI is a separate, optional step.

## 7. Scope

### First release

| Area | What is included |
|---|---|
| Canvas | Screen frames, variant groups, flows, reference cards, comment pins. Snapshots for all screens; one live, interactive screen at a time |
| Chat | One chat per project. Selection sets scope: project, screen, component, or several screens |
| Editing | Prompts edit in place with undo history per frame. Branching into a variant is explicit. An inspector allows direct edits to text, variant, state and icon |
| Agents | Claude and Codex CLIs, both from the start, on each designer's own login |
| Library | Per product: tokens, components, icons, pre-built screens (area, screen, state), flows. Read-only for designers |
| Projects | Designers' explorations: pulled screens, variants, flows, references, assets |
| Design system pane | Separate view for reference: tokens, components, icons, specimens |
| Figma | Import a frame with drift markers and comparison against Figma's image. Export to a separate explorations file or page |
| Hand-off | Export to Figma, PDF, or zip |
| Freestyle | Per-screen mode with a relaxed validator, visibly distinct, with a conform report |
| Tools | Image creation, reachable from the left rail, from a selected image slot, and from chat |
| References | Images, markdown, and Mobbin through the agent's MCP |
| Build | Optional export of a screen or flow to real SwiftUI |
| Settings | Agents and the MCP servers each has available. No connector setup in the app |

### Later

- KChat's Electron desktop app, with a web renderer (KChat mobile and dark mode were brought forward and are built; see `context.md`).
- Viewing prototypes on a phone, and review links.
- Shared environment with the dev team: hosted previews, shared comments and sign-in, developer handoff mapping.
- Android.

### Not planned

- Free-form visual generation with no structure. Designers use Claude Design or image tools for that and bring results in as references.
- Editing the production token repo or product source files in Figma from the tool.
- Real-time co-editing.

## 8. How it works

```
Desktop app (Electron): chat, canvas, design system pane
   |  starts the designer's own Claude or Codex CLI in the project folder
   v
Project folder: screen files, flow files, assets      <- the agent edits these only
   |  checked by the validator against the component manifest
   v
Renderer (first: SwiftUI Player in the iOS Simulator)
   |- snapshot of every screen for the canvas
   |- one live screen for interaction and component selection
   '- Build -> generated SwiftUI source (optional)
```

### One turn

1. The app assembles context: product rules, the selection, project notes, recent turns.
2. The app starts the CLI in the project folder; a follow-up continues the same session.
3. The agent edits screen files and runs the validator itself.
4. The app validates again, independently.
5. If valid, the renderer updates the frame. If still invalid after retries, the frame keeps its previous version.
6. Changes are shown on the frame, computed from the file difference.

### Agent boundaries

- Writes inside the current project only; reads the library.
- Shell network access is blocked.
- Allowed: the validator (`vdt validate`), the library command (`app/agent/library.js`) and the MCP servers configured in the designer's own agent (Figma, Mobbin). Nothing else can be run with Claude (an allow list); Codex's sandbox does not limit commands yet (tasks.md S3-4). `vdt image` and `vdt reference` are not built.

## 9. The contract: four file types

All JSON. Draft examples are in `formats.md`.

| File | Purpose |
|---|---|
| Product file | What the product extends, its platforms, Figma files, ordered token stack and icon sources |
| Component manifest entry | Name, product, platforms, status, owner, Figma node, token key, props, slots, events |
| Screen file | Screen, state, product, platform, mode, source, sample data, and a tree of component nodes |
| Flow file | Start screen and the links between screens |

Key rules:

- The manifest generates the validator rules, the agent's component list, the Player registry check, the inspector controls and the Figma mapping.
- Each state of a screen is a complete file.
- Navigation lives in flows; screens only emit named events.
- Sample data is separate from layout, with repetition for lists.
- A token and a literal are distinguishable in the value. Literals are warnings in system mode.
- Comments and undo history are stored beside the screen file.

## 10. Design system model

- **Layers:** `foundation` (token structure, layout primitives) -> `systems/headless` (shared components) -> `products/<name>`.
- **The app never touches the design system.** It is locked: prebuilt tokens and global components. Sync is one-way: Figma -> production token repo -> our foundation.
- **Product customisation lives in the product's scope.** A customised component on the same foundation is a product override. A component with a completely different foundation is a product local component. The app resolves the design system plus the product's overrides and local components.
- **Promotion:** a product component reaches the foundation only by being added to the design system in Figma, exported and synced.
- **Local components** are allowed when registered: manifest entry, Figma node, SwiftUI implementation, owner.
- **Tokens:** our foundation is seeded from the production token repo and is then the source of truth inside the app; later changes are synced in. Where a Figma variable disagrees, the foundation value is used and the difference is flagged. A product's tokens are an ordered stack where later files win: the design system files first, then the product's own overrides. For KinSense these are `strazee-override.json` and its component overrides. Components read their numbers from component tokens.
- **Icons:** a stack as well. KinSense uses the Headless icon library plus its own 44 icons and 13 weather icons. Only `apple` and `google` keep their own colours.
- **Cross-product use is blocked** by the validator.

## 11. Repo structure

```
vibeDesignTool/                 (github.com/donghuc/vibeDesignTool)
  app/                          desktop shell
  player/                       SwiftUI app that renders screen files
  design-system/
    foundation/                 token schema, primitives, theme, generated tokens
    systems/headless/           shared components and icons (KinSense, KinShield)
    systems/kchat-mobile/       KChat Mobile components
    products/kinsense/          tokens, icons, images, components, screens (the library)
    products/kchat/             the same for KChat
  schema/                       index of the file formats (rules in docs/formats.md)
  tools/                        token generator, validator, icon build, vdt command
```

Designers' projects live in a separate location (`../projects`), each with its screens and its flow (`flows/main.json`). The app and the validator read `design-system/` directly.

## 12. Implementation defaults

Proposed 2026-12-02; what was actually built is in brackets (2026-12-14). Hien can veto any of them.

| Choice | Default | Reason |
|---|---|---|
| Shell | Electron, React, TypeScript [built: Electron with plain HTML/JS; React is open, context.md Open 7] | Proven in Troupe |
| App data (chat, settings) | Local SQLite [built: JSON files in each project's `.vdt/`] | Proven in Troupe; keeps project folders clean |
| Validator and `vdt` | TypeScript, schema generated from the manifest [built: JavaScript, `tools/vdt/vdt.mjs`, rules read from the manifests] | Same language as the app; one source for rules |
| Token generator | TypeScript, writes Swift source [built: Python, `tools/token-generator/generate.py`, writes JSON the Player reads at run time] | Runs in the same toolchain |
| Player | SwiftUI app, prebuilt, installed into the Simulator | No signing needed |
| App to Player link | Local connection on the same Mac [built: request and answer files in a shared folder, `app/core/player.js` and `ServeMode.swift`] | To be settled in the phase 0 spike |
| Canvas | An existing canvas library, chosen in phase 2 | Not worth building from scratch |
| Tests | Unit tests plus conformance tests against fake CLIs | Borrowed from Troupe |

## 13. Plan

| Phase | Outcome |
|---|---|
| 0. Spikes | Four yes-or-no answers: Player in Simulator, Figma through MCP, agent turn on both CLIs, token generator |
| 1. Slice | 1a foundation, 1b components for the map screen, 1c the map screen matching Figma. Simulator versus Mac Player decided |
| 2. Core loop | Pull a screen, prompt changes, branch variants |
| 3. Point and inspect | Change one component by pointing at it; inspector; comments |
| 4. Library and Figma import | Bring in a Figma screen and verify it; design system pane |
| 5. Flows and hand-off | Play a flow; export to Figma, PDF and zip |
| 6. Extras | Freestyle, Mobbin, image tool, Build |
| 7. Team rollout | Six designers using it |

KinSense component and screen build-out runs alongside from phase 1 and is the largest total effort. A rough import helper with no interface is built in phase 1 to draft screen files faster.

## 14. Risks

| Risk | How we find out | Fallback |
|---|---|---|
| The live frame feels clumsy through the Simulator | Phase 0 spike | Mac build of the Player |
| The Figma MCP cannot return a structured layer tree or place real instances | Phase 0 spike | A small Figma plugin |
| Codex cannot call MCP tools without its unrestricted mode | Phase 0 spike | Figma features on Claude only, until resolved |
| Component build-out is slower than expected | Progress in phase 1b | Narrow the first release to fewer screens |
| A CLI changes its flags or output | Conformance tests fail | Fix the adapter; one per CLI |
| Usage caps on subscriptions slow designers | Phase 2 use | Inspector for small edits; session resume |
| Freestyle becomes the default and recreates drift | Usage after rollout | Conform report; system mode as default |
| One maintainer | Ongoing | Small scope per phase; written decisions; tests |

## 15. Open questions

Kept in one place: the "Open" section of `context.md`.
