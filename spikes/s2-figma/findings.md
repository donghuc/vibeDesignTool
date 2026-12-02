# Spike S2: Figma through MCP, findings so far

Date: 2026-12-02. Tested from Claude's own Figma connection in the planning chat, not yet from the Claude or Codex CLI on a designer's Mac (task S2-4).

## S2-1. Can the MCP return a structured layer tree? Yes

The MCP's `use_figma` tool runs a script inside the Figma file. With the two read-only scripts in this folder it returned, for the "Map view - caregiver" frame (node 27673:113341):

- every layer's type, size and auto-layout settings (direction, gap, padding)
- for instances: component set name, variant, component properties (including text labels and swapped icons), whether the component comes from a library, its key, and which fields are overridden
- which fields are bound to variables
- text content and text style names
- slots, as their own node type (`SLOT`)

268 layers came back as 27 KB of JSON. The other MCP tools were not enough: `get_metadata` returned only the top frame for this node, and `get_design_context` stopped on a Code Connect prompt.

Not yet tested: resolving bound fields to variable names.

## What the screen is actually made of

The screen is composed from global design system components with slots, not from screen-specific components.

| On screen | In Figma |
|---|---|
| Bottom sheet | `ds-sheet`, Type=Suplementary, with a content slot (vertical, gap 12, padding 20/16) |
| Round buttons on the map and in the sheet | `ds-button`, Button Icon=True, Type=White-Primary, Size=L, with a swapped icon |
| "The Samarins" selector | `ds-button`, Type=White-Primary, Size=L, with a trailing icon |
| "Upgrade" | `ds-button`, Type=White-Secondary, Size=L, with `icon/24/pro` |
| "1 member" | `ds-text`, text style `heading/m/semibold` |
| Member card | `ds-card`, Style=Shadow, with a content slot holding a status row and a `ds-list-item` |
| Member row | `ds-list-item`, Type=Default, with a lead slot (avatar) and a middle column |
| "Safe" | `ds-badge`, Type=Text, Size=M, Style=Brand, Strong=True, Square=True |
| Close on the card | `ds-button`, Type=Ghost-Secondary, Size=XS, icon only |
| Invite code card | `ds-card` holding `ds-input-inline`, `ds-text` and a `ds-button` Outline-Secondary |
| Avatars on pins | `ds-avatar`, Size=48 |
| Avatar at top left | `ds-avatar-location` |
| Status bar, home indicator | `u-status-bar`, `u-bottom` |

Design system components come from a library. KinSense's own icons (`icon/24/...`) are local components in the file.

## Drift found on this one screen

- The top frame has no auto layout; everything on the map is positioned absolutely.
- Two layers named `ds-badge` are plain frames, not instances (detached): the weather badge on the card, and a badge on a map pin.
- The detached badge on the map pin contains 24 frames named "Phone scroll / 01" to "24", which look like animation frames.
- Map pins are built from loose vectors and groups, with a `ds-avatar` inside.
- There are three stacked "Home indicator" instances.
- Most library instances override fills, effects, strokes or corner radius. Under the agreed rules these are product overrides: same parts and props, different values.

## S2-3. Figma's own image of the frame

`get_screenshot` returns the frame at its natural size, 393 x 852. Asking for a larger size returned the same size, so it gives 1x only. Options: compare at 1x by scaling our 3x render down, or try the script route (`node.screenshot` with a scale). Not yet tested.

## S2-2. Can the MCP place real component instances? Yes

Tested in the sandbox file `VibeToolSandbox` (owcqGNGnSW50gsd1bsMH0M), on a new page "S2 spike - instances". Writing is allowed only in this file.

One script placed three instances of published design system components and read their properties back:

| Instance | Variant | What was set |
|---|---|---|
| `ds-button` | Button Icon=False, Type=White-Primary, Size=L | Text Label = "The Samarins", Trail = true |
| `ds-button` | Button Icon=True, Type=White-Primary, Size=L | nothing |
| `ds-avatar` | Size=48, Square=False, Strong=False | nothing |

They are real instances linked to the library, not copies or flattened shapes.

A second script set the brand: it followed the instances' variable bindings to the library's collections, found the "- Brand" collection, and set its "Strazee" mode on the wrapper frame. The instances then rendered in Hanken Grotesk and Brygada 1918 with the lime brand colour.

How it works, for the export feature:

- `figma.importComponentSetByKeyAsync(key)` with the component set's key, then pick the variant by its name and call `createInstance()`.
- `instance.setProperties({...})` for text and boolean properties. Property names carry an id suffix, so match on the part before `#`.
- Load the fonts of an instance's text before setting text, and load every font of the target brand before switching mode.
- `frame.setExplicitVariableModeForCollection(collection, modeId)` to apply a brand or colour mode to everything inside a frame.
- Component set keys came from instances in the KinSense file (spike S2-1), so import needs no search step.

Library variable collections seen from the sandbox: Primitive; "- Brand" (Default, Pyffe, Strazee, ShieldNet 360, SkyTrack); "- Color Mode" (Light, Dark); Icon Size; Avatar Color (15 colour modes).

Two observations:

- The plain library button's label is lime in Strazee. On the KinSense screen the same button has dark text, because the instance overrides its fills. This is the "customised global component" case, handled as a KinSense override.
- The avatar's blue comes from the "Avatar Color" collection, which has a mode per colour. The blue avatar on the map screen is a deliberate colour mode, not a leftover.

## Still to do

- S2-4: repeat the read from the Claude CLI and the Codex CLI in their restricted modes.
