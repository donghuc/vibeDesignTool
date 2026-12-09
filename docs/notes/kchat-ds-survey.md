# KChat design system: first survey

Read on 2026-12-09 from Figma "KChat - Design System" (x9Nb2RjbO3jFUMHJTCxiVU), read-only. Scope decided the day before: iOS only.

## Variables and styles

| Collection | Variables | Modes |
|---|---|---|
| Primitive | 378 (284 colours, 94 numbers) | one |
| Brand | 202 (140 colours, 52 numbers, 10 strings) | KChat Desktop, KChat Mobile |
| Color Mode | 256 (254 colours, 2 booleans) | Light, Dark |
| Font Native | 2 strings (system, monospace) | iOS/MacOS, Android, Window |
| Icon Size | 1 number | 17 sizes, 8 to 80 |
| Avatar Color | 2 colours (subtle, bold) | 15 colours |

- 51 text styles, all in SF Pro (the system font). 20 effect styles. 2 paint styles.
- The same three layers as Headless (primitive, brand, colour mode) with the same naming (`sem/text/primary`). The brand layer's modes are platforms, not brands.

## Components

55 component sets and 9 single components on 28 component pages. "Navigation Bottom" and "Header" pages hold none.

Prefix convention seen in the names: `ds-m-` mobile, `ds-d-` desktop, `ds-dc-` desktop (community), no prefix shared.

- Same name as a Headless component we have built (21 of our 24): ds-avatar, ds-avatar-image, ds-badge, ds-button, ds-bottom-dock, ds-card, ds-chip, ds-input-inline, ds-input-textarea, ds-input-verify, ds-list-item, .ds-m-modal, .ds-m-nav-top, ds-radio, ds-scrim, ds-search-bar, ds-m-sheet, ds-snackbar, ds-switch, ds-text, ds-tooltip. Same name does not mean same component: variants and props have not been compared yet (ds-button has 320 variants here).
- Headless components KChat does not have: AvatarLocation, SectionTitle, SystemAlert.
- Not built in the Player, usable on mobile (about 23): ds-link, ds-callout, ds-badge-status, ds-checkbox, ds-tabs (with ds-tabs--item and ds-tabs--pill-item), ds-grid-item, ds-list-item-user, ds-list-item-search-result, ds-list-item-menu, ds-input-verify-alt, ds-popover, popover-placement, ds-empty-state, ds-progress-bar, ds-spinner, ds-indicator, ds-divider, ds-skeleton-thumb, ds-skeleton-text, ds-skeleton-comp, .ds-m-nav-top-center, ds-thumb-media, ds-m-sheet--top.
- Desktop only by name, out of scope (11): ds-d-list-item-chat-full, ds-d-list-item-chat-compact, ds-dc-list-item-gathering, ds-dc-list-item-notification and its item, ds-d-modal, ds-d-slider, ds-d-sidebar-item, ds-d-banner-top, ds-d-responsive, ds-d-window.
- Probably desktop, to confirm: ds-tree-view, ds-table, ds-table-item, ds-data-list, ds-data-item, ds-scrollbar, ds-logo-webhook.

## What it means for the tool

- Tokens: the run-time token file fits. KChat's file is primitive + Brand in mode "KChat Mobile" + Color Mode "Light". The generator needs a product parameter (it is written for KinSense's stack).
- Fonts: SF Pro is the system font, so nothing to bundle; the Player must draw "SF Pro" with the system font instead of looking for a font file.
- Dark mode exists here; the tool is light only so far.
- Not surveyed yet: the icon page, and which components KChat's mobile screens really use (needs the screens file).
