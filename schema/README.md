# File formats

The contract between the app, the agent, the validator and the Player. Draft: the validator in `tools/vdt/vdt.mjs` is the working definition, and the files under `design-system/` are the live examples.

| Format | Live example |
|---|---|
| Product file | `design-system/products/kinsense/product.json` |
| Component manifest entry | `design-system/systems/headless/components/Button.json` |
| Primitives | `design-system/foundation/primitives.json` |
| Screen file | `design-system/products/kinsense/screens/home/map-view@caregiver.default.json` |
| Flow file | not written yet; see `docs/formats.md` |

## Screen file

Header: `schema`, `screen`, `state`, `product`, `platform`, `mode` (`system` or `freestyle`), optional `source` and `data`, then `body`, a list of nodes.

A node:

| Key | Meaning |
|---|---|
| `id` | Required. Unique among its siblings. A node's path, such as `sheet/content/count`, identifies it everywhere: frames, comments, scoped prompts |
| `use` | Required. A component or primitive available to the product |
| `each` | Optional. A list in `data`; the node repeats once per item, and `{item.x}` reads from the item |
| `children` | Nodes for the component's default content slot, if it has one |
| `slots` | Named slots, each a list of nodes: `"slots": { "lead": [ ... ] }` |
| `on` | Events to actions: `"on": { "tap": { "emit": "openMember" } }`. Actions: `present`, `dismiss`, `set`, `toggle`, `emit` |
| anything else | A prop of the component |

Text props may contain placeholders: `{members.count}`, `{item.name}`.

## Prop types

| Type | Value in a screen file |
|---|---|
| `text` | A string, may contain placeholders |
| `boolean`, `number` | As in JSON |
| `enum` | One of the manifest's `values`, written exactly as in Figma (`"White-Primary"`) |
| `icon`, `image` | The asset's name. Icons use their Figma component name unchanged; once a pack is built, a name that is in none of the product's icon sources is an error |
| `length` | A spacing or radius token (`"spacing.12"`) or a number |
| `token` | A token from the group the manifest names (`"typography.heading-m"`, `"sem.text.primary"`) |

A literal where a token is expected (a number, a hex colour) is a warning in system mode and allowed in freestyle.

## Component manifest entry

`name`, `system` or `product`, `platforms`, `status` (`draft`, `verified`, `deprecated`), `owner`, `figma` (component name, key, and how each of our props maps to Figma's properties and slots), `tokens`, `description`, `props`, `children` (whether it has a default content slot), `slots`, `events`.

Prop values and option names are taken from Figma unchanged. Prop names are ours (`label`, `leadIcon`), and the `figma.props` map records which Figma property each one comes from. A Figma boolean plus an instance swap (`Lead` and `Swap Lead`) becomes one optional icon prop.

## What the validator checks

Errors: missing header fields; unknown product, component, prop, slot or event; a prop of the wrong type or outside its options; a missing required prop; a component in a slot that does not accept it; children given to a component with no content slot; `each` that is not a list; a placeholder that is not in the data; an unknown token; duplicate ids among siblings; an action outside the five.

Warnings, system mode only: a literal where a token is expected; a drawing primitive (`RawText`, `Image`, `Icon`, `Shape`), marked as not in the design system. Layout primitives (`Stack`, `Spacer`, `Scroll`) are never flagged.

Not checked yet: icon and image names, since the icon pack does not exist yet.

## Placement and overrides

`x`, `y` and `overrides` are node keys, not props. `x`/`y` are allowed on a child of `Free` (and `y` on a top-level `Sheet`) and must be numbers. `overrides` must be an object whose keys are listed under `overridable` in the component's manifest entry; each one used is a warning in system mode.

