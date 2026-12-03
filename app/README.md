# app: the desktop shell

First slice (2026-12-03): pick a screen file, see it rendered by the Player in the Simulator,
click a component to inspect it, see the validator's findings. The canvas re-renders when any
file under `design-system/` changes. Chat is not connected yet.

```
bash player/run.sh        # once, and after any change to the Player's Swift code
cd app && npm install     # once
npm start
```

Needs Node 20 or later and the Player built by `player/run.sh`.

- `main.js`: window, file watching, the Player and the validator.
- `core/`: no Electron in here. `player.js` talks to the Player through request files;
  `hittest.js` matches a point to a component; `screens.js` lists screen files and finds a
  node from the Player's id path; `validate.js` runs `tools/vdt`.
- `renderer/`: the window. Plain HTML, CSS and JavaScript for this slice.
- `test/core.test.js`: `npm test`.
