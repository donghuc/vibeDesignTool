# vibeDesignTool: file formats

The file formats that form the contract: product, component manifest, screen, flow and icon pack. This is the reference the validator (`tools/vdt/vdt.mjs`), the Player (`ScreenFile.swift`) and the agents' rules follow; `schema/README.md` points here. Component names in the examples are illustrative.

## 1. Product file

```json
{
  "product": "kinsense",
  "name": "KinSense",
  "extends": ["foundation", "headless"],
  "platforms": ["ios"],
  "figma": {
    "designSystem": "HopREkS8bhWTD5FZ9OH0cj",
    "componentLibrary": "Headless Design System",
    "assets": "nZ1yLRrn017WvCj56nrwy4",
    "screens": "9bZr7WmE3EjEGAye9R6ZdU"
  },
  "tokenSource": { "repo": "headless", "brand": "brand/strazee-brand-tokens.json", "overrides": ["strazee-override.json"], "mode": "light" },
  "tokens": [
    "primitive.json",
    "brand/strazee-brand-tokens.json",
    "color-mode.json",
    "component.json"
  ],
  "overrides": [
    "products/kinsense/overrides/strazee-override.json",
    "products/kinsense/overrides/components.json",
    "products/kinsense/overrides/tokens.json"
  ],
  "icons": ["systems/headless/icons", "products/kinsense/icons"]
}
```

`tokenSource` tells the token generator (`tools/token-generator/generate.py <product>`) where the product's tokens are in the token repo; it writes `generated/tokens-light.json` (and `tokens-dark.json` with `--mode dark`). Later files in `tokens` win. Later entries in `icons` win. `tokens` lists design system files, which are locked. `overrides` lists the product's own files, kept in the product's folder and applied on top. `strazee-override.json` is delivered in the token repo but belongs to KinSense, so sync places it here.

The generated token file holds `sem` (semantic colours), `ramps` (the brand's colour ramps), `comp` (component colours), `palette` (every primitive colour the brand ramps do not cover, such as `color.yellow.500` and `color.white.a80`; added 2026-12-14, because Figma layers bind to primitives directly), `spacing`, `radius` and `textStyles`. A colour prop or override may name any of them.

A product's own values for library components go in `overrides/components.json`, under `"component": { "<Component>": { "<key>": value } }`; the keys must be listed under `overridable` in the component's manifest entry. Example: KinShield gives the Headless Button its Pyffe fills (`"fillPrimary": "comp.button.primary.fill"`, `"contentPrimary"`, `"fillSecondary"`, `"fillWhiteSecondary"`), `"smallSizes": "library"` (XS and S as the library measures them) and `"whiteEdge": false`.

Example of a product override (same component, different values):

```json
{
  "component": {
    "button": { "unit": { "l": { "padding-left": "20px", "padding-right": "20px" } } }
  }
}
```

## 2. Component manifest entry

```json
{
  "name": "MemberCard",
  "system": "headless",
  "platforms": ["ios"],
  "status": "verified",
  "owner": "designops",
  "figma": { "node": "1234:5678", "name": "ds-member-card" },
  "tokens": "component.member-card",
  "description": "A family member with avatar, name and current status.",
  "props": {
    "name":        { "type": "text", "required": true },
    "status":      { "type": "text" },
    "avatar":      { "type": "image" },
    "badge":       { "type": "enum", "values": ["none", "safe", "alert"], "default": "none" },
    "dismissible": { "type": "boolean", "default": false }
  },
  "children": false,
  "slots": { "trailing": { "accepts": ["IconButton"] } },
  "overridable": ["radius"],
  "note": "Measured on Family details, 2026-12-04.",
  "events": ["tap", "dismiss"]
}
```

`system` names the component system the entry belongs to (`headless`, `kchat-mobile`); a product's own components (KinSense's MapPin) name the product instead. `children`: whether the component takes child nodes. `overridable`: what a screen may change on one instance (see overrides below). `tokens` (optional): the component's token group. Layout primitives (foundation) carry `primitive` and `layout`.

Prop types: text, number, boolean, enum, icon, image, token, length.

## 3. Screen file

```json
{
  "schema": 1,
  "screen": "home/map-view",
  "state": "caregiver.location-off",
  "product": "kinsense",
  "platform": "ios",
  "mode": "system",
  "source": { "figma": "27673:113341", "note": "Measured on the Figma frame, 2026-12-02." },

  "data": {
    "family": "The Samarins",
    "members": [
      { "name": "Mommy", "status": "Using the phone at work", "badge": "safe" },
      { "name": "Yulia Samarin", "status": "Location unavailable" }
    ]
  },

  "body": [
    { "id": "map", "use": "MapCanvas", "src": "map-hcmc" },
    { "id": "sheet", "use": "Sheet", "detent": "medium", "children": [
      { "id": "count", "use": "SectionHeading", "text": "{members.count} members" },
      { "id": "row", "use": "MemberCard", "each": "members",
        "name": "{item.name}", "status": "{item.status}", "badge": "{item.badge}",
        "on": { "tap": { "emit": "openMember" } } }
    ]}
  ]
}
```

- `mode` is `system` or `freestyle`.
- `source.figma`: the Figma frame's node id. `source.note`: what the screen was built from and what differs, in plain words (searched by the picker). A pull from the library is recorded in the project's `project.json`, not in the screen.
- `appearance`: `"dark"` draws the screen with the product's dark tokens (see below); `"light"` or left out, light.
- `variantOf` and `note` (top level): an option the agent made beside another state (`variantOf` names that state's file; `note` says what differs). Options are not part of a flow.
- A value such as `"spacing.12"` is a token; a value such as `13` is a literal.
- In-screen actions: `present`, `dismiss`, `set`, `toggle`, `emit`.
- Each state of a screen is a complete file.

### Finding a screen: title, flow, tags (added 2026-12-14)

The app's screen picker shows and searches these. All are optional:

```json
"title": "No internet: Offline toast",
"flow": "1-1 chat states",
"tags": ["network", "toast", "offline"],
"source": { "figma": "34798:304433", "status": "not-ready", "note": "…" }
```

- `title`: what a designer would call the screen, in plain words. Without it the picker shows the file name (`Chat / Direct · offline`).
- `flow`: the group it is listed under, usually the Figma page or section ("Search", "Account switch"). Without it the picker groups by the first part of `screen`.
- `tags`: a few words to search by (what is on the screen, the kind of state).
- `source.file`: the key of the Figma file the frame is in, when it is not the product's screens file (`product.json` figma.screens). Example: KChat's Community file `d3IVNdmQACIFzdJCxdvIdv`. Added 2026-12-14. The picker still matches a pasted link by node id only.
- `source.status`: `"not-ready"` when Figma marks the frame or section Not Ready; the picker shows a red Not Ready chip. `"ready"` or no status otherwise.
- Search matches every word typed against the title, flow, tags, `source.note` and the file name. A pasted Figma link (or node id) finds the screens whose `source.figma` is that frame.
- KChat screens all have a title, a flow and tags; KinSense screens do not yet (they show their file names). New library screens should have them.

### States that share a layout (added 2026-12-04)

Many frames in Figma are one screen with other content: Feedback with five different headings, a family with 4 or 6 members, a list with another row chosen. Those states share a layout:

- The state the layout comes from is an ordinary, complete file. Everything that varies is in its `data` and the body reads it with placeholders (`"text": "{title}"`, `"each": "members"`).
- Every other such state has a top-level `"layoutFrom": "<state>"`, naming that state of the same screen (the file `<screen>@<state>.json` in the same folder). Its `body` and `background` are copies; only `data` (and `state`, `source`) differ.
- The files stay complete on purpose: the Player, the app and the agents read any state without looking anything up.
- The validator reports an error when a `layoutFrom` state's body or background differs from its source, when the source is missing, or when the source itself has `layoutFrom`.
- `node tools/vdt/vdt.mjs sync <file or folder>` copies the layout into every `layoutFrom` state. The app does the same after a direct edit or an agent's turn changes a source state.
- A true/false prop may be one placeholder naming a true/false value in the data: `"checked": "{chosen.english}"`. A number prop may be one placeholder naming a number: `"scrollY": "{scroll}"`. A token prop or override may be one placeholder naming a token or a literal colour in the data: `"background": "{item.highlight}"`.
- `"when": "<path>"` sits beside `id` and `use`: the node is drawn only when the value at that path in the data is true, a list with items, or text that is not empty. Inside a repeat the path may start with `item.`. It lets states with different content share one layout (a card that is there only when there are places; a button some states have).
- The same screen with something on top (a dialog, a sheet, a message, a keyboard) is the most common case in the library. Such a state also uses `layoutFrom`, and lists the ids of its own top-level nodes in `"adds": ["removeMember"]`. Its body is the source state's body followed by those nodes. An id in `adds` may not be an id the source uses.
- A screen pulled from the library into a project without its source state loses `layoutFrom` and stands on its own.

### Placement and instance overrides (added 2026-12-03)

Three keys sit beside `id` and `use` on a node and are not props:

- `x`, `y`: where a child of a `Free` (or `Overlay`) node sits, in points from the `Free` node's top-left corner. `Free` is the layout primitive for screens that have no auto layout in Figma. At the top level of a screen a `Free` node fills the whole screen from the very top (under the status bar) and is drawn behind everything else.
- `bottom` (added 2026-12-04): instead of `y`, a child of a `Free` node can be placed from the bottom edge: its bottom sits that many points above the `Free` node's bottom, whatever its height. For a panel that grows upwards when its text takes more lines.
- `y` on a top-level `Sheet`: where the sheet's top sits, in points from the top of the screen. Without it the sheet sits at the bottom at its own height.
- `overrides`: values the design changes on this one instance, as Figma's instance overrides do. A component's manifest entry lists what can be overridden under `overridable`. The validator accepts them and lists each one as a warning in system mode, because an override is drift from the component.

```json
{ "id": "map", "use": "Free", "children": [
    { "id": "image", "use": "Image", "x": -618, "y": -15, "src": "{map}", "width": 1025, "height": 865 },
    { "id": "pin1", "use": "MapPin", "x": 71, "y": 168, "image": "{members.0.photo}" },
    { "id": "profile", "use": "Button", "x": 12, "y": 44, "type": "White-Primary", "size": "L", "iconOnly": true, "leadIcon": "icon/24/profile" } ] }

{ "id": "places", "use": "Button", "type": "White-Primary", "size": "L", "iconOnly": true,
  "leadIcon": "icon/24/saved-place", "overrides": { "radius": "radius.12" } }
```

### Screen background (added 2026-12-04)
A screen file may carry `background` at the top level: `{ "top": "color.brand.50", "bottom": "sem.surface.base-alt", "end": 0.5 }`. It is a top-to-bottom fade behind everything, reaching the bottom colour at `end` of the screen's height (1 when left out). `bottom` defaults to `sem.surface.base-alt`. Without `background` the screen sits on `sem.surface.base`.

### Layers of a screen (added 2026-12-04)
Top-level nodes are drawn in layers, back to front: `background`; `Free` nodes; everything else, stacked from the top and scrolling; `Sheet` nodes; then `Scrim`, `Modal`, `Snackbar`, `Keyboard`, `Overlay` and `SystemAlert`, in file order, each over the whole screen. Children of an `Overlay` are placed with `x` / `y` / `bottom`, as in `Free`.

A screen file may carry `"systemBars": "light"` at the top level (added 2026-12-07): a dark screen asks for the white status bar and home indicator. Left out, the bars are dark.

In a `RawText`, `**...**` marks a semibold part (in `boldColor` when given) and `[[...]]` marks a part in `linkColor` with the weight unchanged (added 2026-12-07).

A top-level `Free` node with `"over": true` is drawn over the flowing content instead of behind it (added 2026-12-07). Use it for what is docked on the screen while the content scrolls, such as a button at the bottom: it stays in view and takes its own taps in live play. Without `over`, a `Free` layer under flowing content cannot be tapped, because the scrolling content lies over it.

## 4. Flow file

A project has one flow, at `<project>/flows/main.json` (a screen's own `"flow"` key, above, is only the picker's group name).

```json
{
  "schema": 1,
  "flow": "enable-location",
  "product": "kinsense",
  "start": "home/map-view@caregiver.location-off",
  "links": [
    { "from": "home/map-view@caregiver.location-off", "on": "openMember",
      "to": "home/member-detail@no-location", "transition": "push" }
  ]
}
```

Navigation lives here. A screen only emits named events; the flow decides where they go.

### How a flow is played (added 2026-12-04)
The Player plays a flow itself. A tapped node sends the name under its `on` event (`tap` for most; `tapLead` for the top bar's button; `tapScrim` for a modal or a modal sheet; `change` for a switch). A link `from` the current screen `on` that name leads to its `to`. With no link, the names back, close, cancel and dismiss return to the screen before. A top bar button, or a scrim, that names no event sends "back" or "dismiss".

A link whose `on` is `after:<seconds>` (for example `"on": "after:2"`) leads on by itself once its screen has been shown that long: for a splash, a preview or a success screen that has nothing to tap (added 2026-12-07). The timed screen is replaced, so going back from the next screen does not return to it. One timed link per screen.

## 5. Icon pack

One `icons.json` per icon source (`systems/headless/icons`, `products/kinsense/icons`). The product file's `icons` list names the sources; later sources win. The Player reads the packs at run time, so a new or corrected icon needs no Player build.

Source folder:

```
products/kinsense/icons/
  svg/icon/24/pro.svg      exported from Figma; path under svg/ = the icon's id = its Figma name
  svg/weather/fog-cloud.svg
  colors.json              colour rules, written by hand
  icons.json               the pack, generated
  report.md                generated: what was built, what needs attention
```

Build:

```
python3 tools/icon-pack/build.py design-system/products/kinsense/icons --tokens tools/token-generator/out/resolved-kinsense-light.json
```

`colors.json`. The first rule whose `match` fits the icon's id is used. Each colour in the SVG maps to `container` (the colour of the component the icon sits in), a token name, or `keep` (stay literal). `*` covers every colour not listed; without it, unlisted colours are kept.

```json
{
  "rules": [
    { "match": "icon/24/apple", "colors": { "*": "keep" } },
    { "match": "icon/24/*", "colors": {
        "#b4e544": "sem.accent.brand.subtle",
        "#e9f8bb": "sem.accent.brand.subtlest",
        "#191a16": "sem.border.boldest" } },
    { "match": "weather/*", "colors": { "*": "keep" } }
  ]
}
```

SVG export drops Figma's variable bindings, which is why the rules exist: they put the token names back. With `--tokens`, the converter stops on a rule that names an unknown token and notes any colour whose token value differs from the exported value.

`icons.json`:

```json
{
  "format": "vdt-icons/1",
  "icons": {
    "icon/24/pro": {
      "w": 24, "h": 24,
      "layers": [
        { "d": "M 7.7671 8.2367 C 8.6438 7.0677 ... Z", "fill": "sem.accent.brand.subtle" },
        { "d": "M 7.7671 8.2367 C ... Z", "stroke": "sem.border.boldest", "width": 1.5, "join": "round" }
      ]
    }
  }
}
```

- A layer can be a group, `{ "opacity": 0.4, "layers": [ ... ] }`: its layers are drawn together and faded as one, so overlapping shapes do not darken. Two-tone icons use this.
- Layers draw in order. Each has one paint: `fill` (optional `rule: "evenodd"`) or `stroke` (`width`, optional `cap`, `join`, `miter`). Optional `opacity`.
- `d` uses only `M`, `L`, `C`, `Z` with absolute coordinates, separated by spaces. The converter turns every SVG shape, arc, relative command and transform into this form.
- A colour is `container`, a token name (`sem.*` or `color.*`), or `#rrggbb`.
- Not supported, and reported per icon instead of drawn wrongly: gradients, masks, filters, images, text. Clip paths other than the icon's own box are ignored with a note.
- The icon is fitted and centred in the size the component asks for; stroke widths scale with it.


A screen file may carry `"appearance": "dark"` at the top level (added 2026-12-09): the screen is drawn with the product's dark tokens (`generated/tokens-dark.json`, made by `python3 tools/token-generator/generate.py <product> --mode dark`), and the status bar and home indicator turn white. Left out, it is `"light"`. A serve request may carry `"appearance"` too, to draw any screen in either mode without editing its file. A product without a dark file draws its light tokens.

A colour token may carry a percentage after `@` (added 2026-12-10): `"sem.surface.primary@80"` is that token at 80%, for a veil or tint that should follow light and dark. Prefer it to a literal `#rrggbbaa`.
