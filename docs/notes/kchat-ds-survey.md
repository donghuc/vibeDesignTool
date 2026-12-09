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

## Comparison with Headless (2026-12-09)

Variant axes, other properties and the default variant's measures and bound variables, read from both files. Colours and every variant were not compared.

| Verdict | Components |
|---|---|
| Same structure and measures, reuse as built (15) | Avatar (KChat has no "Strong" axis, adds "Clear"), AvatarImage (other sample pictures), ButtonDock, Card (radius 12 bound to unit/border/radius/12; no "Pressed"), InputInline and InputTextarea (sizes M and L only), InputVerify, Modal (.ds-m-modal; no "Close"), NavTop (.ds-m-nav-top; no "Stacked"), Radio, Scrim, SearchBar, Switch, Text, Tooltip |
| Same, values renamed (2) | Sheet (ds-m-sheet: "Supplementary", "Hug-Content", "Full-Screen", the header is "Top"); Badge ("Label" for Text, no Size axis) |
| KChat's own values or variants (4) | Button (types Safe, Critical, Secondary-Safe, Secondary-Critical, Ghost-Secondary-Ist, Ghost-Safe; no Outline-Primary, no Warning types; XS measures the same); Chip (pill shape by default, no Square axis, extra state Selected-Alt); ListItem (12 padding by default, no Padding axis; setting types Checkbox, Checked, Switch, Radio); Snackbar (20 padding top and bottom, up to three buttons, no bar types) |

All 21 bind the same variable names as Headless (unit/spacing, sem/..., comp/button/...). By the override-vs-local test, none needs a separate KChat component; the 6 in the last two rows need KChat values.

## The mobile screens file (KChat Core - Mobile C, J67A4Sznwbqe9Kjk4A6uzO)

Read 2026-12-09, read-only, page by page: the 11 pages marked DONE. Skipped: Sandbox, Design Review, UI Mockup (Backup), Illustration, Cover.

- 2,706 phone frames; 33,819 component instances placed in them (not counting what sits inside instances).
- Only 1 instance comes from the KChat design system file's ds- components (a ds-badge).
- Almost everything comes from the library "KChat - Mobile Library" (last updated 2026-12-08), a few from the older org library "[KChat] Design System" (standard-navigation, custom-navigation, bottom-navigation, chat-avatars).
- Those components are built on the KChat design system's variables (Primitive, Brand, Color Mode). Text styles are the design system's (body/s/semibold, subheading/m/semibold). So the token layer is shared; the components are not.
- Two brand collections appear in bindings: "- Brand" (the design system's) and "Brand" (t-shirt spacing names such as spacing-sm, spacing-xs). To check which file the second belongs to.
- The Mobile Library's button is a different design from ds-button: axes Type (11), Size (5), Icon (None, Left, Right, Icon Only), Intent (Critical, Safe, Default), Outline, Disabled.

Most used, at least (summed from each page's top 25):

| Component | Instances |
|---|---|
| list-chat | 3,422 |
| button | 2,482 |
| list-user | 2,437 |
| top-nav | 1,857 |
| item-list | 1,589 |
| field | 1,530 |
| chat-message-bubble | 1,118 |
| button-call | 882 |
| profile-action | 827 |
| Notification Card | 715 |
| avatarSquare | 677 |
| message-received | 590 |
| section-title | 536 |
| bottom-navigation | 505 |
| system-message | 480 |
| chat-bar | 472 |
| timestamp | 471 |
| avatarCircle | 416 |

Plus system parts (status bar 2,328+, home indicator, keyboards, iOS alerts and notifications).

## What it means

- Building the 21 ds- components for KChat would not let us draw KChat's real screens: they use the Mobile Library.
- The KinSense pattern still fits: tokens from the design system, product components where the screens use them. For KChat the product components are most of the library, not one map pin.
- Open for Hien: is the Mobile Library being replaced by the ds- components (then build ds- and expect the screens to move), or is the Mobile Library what ships (then build its components, on the shared tokens)?
