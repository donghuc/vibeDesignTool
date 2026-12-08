# Free placement of frames (agreed with Hien 2026-12-08)

Frames sit anywhere on the canvas instead of in one row.

- A screen's place is kept per project in `.vdt/positions.json` (canvas points; a screen is 393
  wide), by its file name under `screens/`. Screen files and the flow file are not touched.
- Drag a screen by its name to move it. Connectors are redrawn while it moves.
- Options stay attached to their screen: drawn under it, moving with it, not draggable on their
  own. Kept, an option becomes the screen and is then draggable; discarded, it is gone.
- An existing project opens as before: its row becomes the first positions.
- A new screen goes to the right end of the row of the screen before it in the order.
- Moving a screen is one step in the app's undo.
- Not included, on purpose: resizing frames, alignment tools or guides, snapping, sections, notes,
  multi-select. Tidying (an automatic layout by flow order) is saved for later.
- Connector rules are unchanged (one per flow entry, from the emitting component or, for a timed
  link, from the top of the screen, to the target frame). Line weight 2 (was 1.5).
