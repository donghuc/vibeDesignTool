# app: the desktop shell

The designer window. A designer works in a project: a folder beside the repo (`../projects`,
or `VDT_PROJECTS`) with copies of screens pulled from the product's library. The canvas shows
the project's screens as frames, rendered by the Player in the Simulator. Click a component
to select it: it becomes a chip in the chat box and its editable parts appear on the right,
in design terms. The chat box runs Claude Code or Codex (`claude` or `codex` must work in the terminal you
start the app from), started in the project folder and allowed to edit only the project's
screens and flow; see `agent/rules.md`, `core/agent-claude.js` and `core/agent-codex.js`. Edits and agent turns can be undone.
Differences from Figma and the library, and the raw view, are toggles in the bottom bar.

```
bash player/run.sh        # once, and after any change to the Player's Swift code
cd app && npm install     # once
npm start
```

Needs Node 20 or later and the Player built by `player/run.sh`.

- `main.js`: window, file watching, the Player and the validator.
- `core/`: no Electron in here. `player.js` talks to the Player through request files;
  `hittest.js` matches a point to a component; `screens.js` lists screen files and finds a
  node from the Player's id path; `manifest.js` reads the components a product can use;
  `edit.js` changes one prop in a screen file; `projects.js` creates projects and places
  screens; `pull.js` copies library screens into a project and records it; `flows.js` reads and
  writes the project's flow; `layouts.js` keeps states that share a layout in step;
  `picker.js` builds the screen picker's entries; `agent-claude.js` and `agent-codex.js` run
  one agent turn; `validate.js` runs `tools/vdt`.
- `agent/`: the agent's rules (`rules.md`) and its library command (`library.js`).
- `renderer/`: the window. Plain HTML, CSS and JavaScript (`renderer.js`, `flowmap.js` for Flow mode).
- `test/core.test.js`: `npm test`.
