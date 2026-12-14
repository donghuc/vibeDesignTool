# vibeDesignTool

A Mac desktop app in which designers prototype on real product screens by prompting an AI agent. Screens are rendered by real SwiftUI components from the design system.

Status (2026-12-14): the app works end to end on Hien's Mac: projects, canvas, chat with Claude or Codex, flows and live play, light and dark, hand-off to PNG and PDF. Products: KinSense (275 library screens) and KChat (100). Next: install on other designers' Macs (`docs/tasks.md`, "Next for the tool").

## Read first

| File | What it is |
|---|---|
| `docs/brief.md` | What we are building and why |
| `docs/tasks.md` | The work, by phase |
| `docs/formats.md` | The file formats (product, manifest, screen, flow, icon pack) |
| `docs/context.md` | Decisions, open questions and findings |
| `docs/spike-cli-tasks.md` | Tests to run in the Claude and Codex CLIs |

## What is here

| Path | What it is |
|---|---|
| `app/` | The desktop app (Electron); see `app/README.md` |
| `player/` | The SwiftUI Player (Xcode project); `run.sh` builds it; `quick-test.sh`, `smoke-test.sh` and `sheet-test.sh` draw screens to check them |
| `tools/token-generator/` | Resolves a product's token stack into `generated/tokens-<mode>.json` |
| `tools/icon-pack/` | Builds icon packs (`icons.json`) from SVG folders |
| `scripts/check-token-refs.py` | Checks the token files for broken references |
| `tools/vdt/` | `vdt validate`: checks screen files against the component manifest |
| `design-system/` | Product files, component manifest entries, primitives and screen files |
| `schema/README.md` | Index of live examples of each format |

## Build and run the Player

```bash
bash player/run.sh
```

Builds, installs into the Simulator, launches and screenshots. Results are written to `player/out/`.

To show screen files in the installed Player without building:

```bash
bash player/render.sh spikes/s1-player/screens/*.json
```
 The simulator is the UDID in `player/simulator-udid.txt`, or the first booted one.

To create the comparison simulator (393 x 852, matching the Figma frames):

```bash
xcrun simctl create "vdt-iPhone16" "iPhone 16" com.apple.CoreSimulator.SimRuntime.iOS-26-5 > player/simulator-udid.txt
```

## Regenerate tokens

The token files live outside this repo for now, in `../DS Token repo/`.

```bash
python3 tools/token-generator/generate.py kinsense
python3 tools/token-generator/generate.py kchat
python3 tools/token-generator/generate.py kchat --mode dark
python3 scripts/check-token-refs.py "../DS Token repo/headless"
```
