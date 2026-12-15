# Headless design system: specs

Plain descriptions of the design system's components, written so that any AI tool or person can build screens with them correctly. They are written and checked in vibeDesignTool, which holds the latest tokens and measurements, and published to headless-design-system. **Where a spec and older material disagree (the `.jsx` components, the cards, `SKILL.md` lists), the spec is right.** The React components will be rebuilt from these specs later.

## How to use them

1. **Pick the product first.** Every screen belongs to one product, which sets its tokens. The modes are pyffe, kinsense, kchat (brand only), default, shieldnet-360 and skytrack (`tokens/README.md`). Never mix two products' parts on one screen.
2. **Compose screens from the components below.** Read a component's spec before using it.
3. **Respect each spec's limits.** "Not measured yet" lists what nobody has read from Figma. Do not invent it; say it is missing.
4. **Write every value as a token.** No colour, size or font outside `tokens/`.
5. **Words:** sentence case everywhere, verbs first on buttons, no emoji.
6. **Shapes:** buttons, avatars and search fields are fully round. Badges and chips are not always round: Badge and Chip have square variants. Follow each spec, not a general rule.
7. **Leave out the status bar, home indicator and keyboard.** They are not specified here. Draw them as the platform does.

## Components

| Component | What it is |
|---|---|
| [Sheet](components/Sheet.md) | A panel rising from the bottom: modal (over a dimmed screen) or inline |
| [Modal](components/Modal.md) | A centred dialog over a dimmed screen |
| [Scrim](components/Scrim.md) | The dimming layer behind a sheet or a dialog |
| [Snackbar](components/Snackbar.md) | A short message near the bottom of the screen |
| [Tooltip](components/Tooltip.md) | A tip pointing at something, with steps and buttons |
| [Button](components/Button.md) | A button with a label, icons, or an icon only |
| [ButtonDock](components/ButtonDock.md) | The row or column of buttons at the bottom of a sheet, a dialog or a screen |
| [NavTop](components/NavTop.md) | The bar at the top of a screen |
| [Tabs](components/Tabs.md) | Pills in a track, or labels with an underline |
| [ListItem](components/ListItem.md) | A row with a lead, a title, a subtitle and a trail |
| [Card](components/Card.md) | A container: shadow, alpha or border |
| [Divider](components/Divider.md) | A thin line between rows or blocks |
| [SectionTitle](components/SectionTitle.md) | The title above a group |
| [Callout](components/Callout.md) | A short note in a tinted box with an icon |
| [Badge](components/Badge.md) | A small label for a status or a count |
| [Chip](components/Chip.md) | A small choice in a group |
| [Link](components/Link.md) | A text link |
| [Avatar](components/Avatar.md) | A person or group: picture, initials or icon |
| [AvatarImage](components/AvatarImage.md) | A large picture with a dark fade for text on top |
| [AvatarLocation](components/AvatarLocation.md) | An avatar pin on a map |
| [Switch](components/Switch.md) | On or off |
| [Radio](components/Radio.md) | One choice of a set |
| [Checkbox](components/Checkbox.md) | Partial: the checked colour is not measured |
| [SearchBar](components/SearchBar.md) | A search field |
| [InputInline](components/InputInline.md) | A value with a line under it, or the labelled form field |
| [InputTextarea](components/InputTextarea.md) | A field for several lines |
| [InputVerify](components/InputVerify.md) | A code input, one cell per character |

[recipes.md](recipes.md) covers text, text with bold or linked words, and the phone's system alert.

## Product layers

Each product's own patterns, its overrides of these components and a catalogue of its screens live in `products/<product>/`, written the same way. They are coming: Pyffe first, then KinSense 2.0.

## For maintainers

- These files are generated or written in vibeDesignTool (`design-system/specs/`) and copied here. Edit them there, not here.
- The format and rules are in vibeDesignTool `docs/notes/component-spec-template.md`.
- The checker `tools/specs/check.py` keeps the specs in step with the components and the tokens.
