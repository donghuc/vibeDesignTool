# app: the desktop shell

The designer window (2026-12-03): a canvas with one frame per screen file, rendered by the
Player in the Simulator. Click a component to select it: it becomes a chip in the chat box
and its editable parts appear on the right, in design terms. Edits are written to the screen
file and can be undone. Differences from Figma and the library, and the raw view of the
file, are off by default (toggles in the bottom bar). The chat box runs Claude Code
(`claude` must work in the terminal you start the app from); see `agent/rules.md` for
what the agent is told and `core/agent-claude.js` for what it is allowed to do.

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
  `edit.js` changes one prop in a screen file; `validate.js` runs `tools/vdt`.
- `renderer/`: the window. Plain HTML, CSS and JavaScript for this slice.
- `test/core.test.js`: `npm test`.
