# app: the desktop shell

The designer window. A designer works in a project: a folder beside the repo (`../projects`,
or `VDT_PROJECTS`) with copies of screens pulled from the product's library. The canvas shows
the project's screens as frames, rendered by the Player in the Simulator. Click a component
to select it: it becomes a chip in the chat box and its editable parts appear on the right,
in design terms. The chat box runs Claude Code (`claude` must work in the terminal you start
the app from), started in the project folder and allowed to edit only the project's screens;
see `agent/rules.md` and `core/agent-claude.js`. Edits and agent turns can be undone.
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
  `edit.js` changes one prop in a screen file; `projects.js` creates projects and pulls
  screens from the library; `agent-claude.js` runs one agent turn; `validate.js` runs `tools/vdt`.
- `renderer/`: the window. Plain HTML, CSS and JavaScript for this slice.
- `test/core.test.js`: `npm test`.
