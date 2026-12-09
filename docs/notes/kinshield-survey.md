# KinShield screens: first survey

Read on 2026-12-09 from Figma "Pyffe" (PBk4F1PFus8LNKwIQgOMdf), read-only. Nothing is built for KinShield yet. Decision (Hien, 2026-12-09): the KinShield work on Claude Design was cancelled; KinShield will be built in this tool, and that legacy setup is not touched.

- 61 pages; 28 finished pages (ticked "R2d"), plus "Foundation rules", "Component" and "Screen component". WIP pages skipped.
- Libraries added: Headless Design System, Headless Assets, and "Pyffe" (this file, published). Only 2 local variables and no local text styles: tokens come from Headless (brand Pyffe).
- 566 phone screens. 515 of them are instances of whole-screen components (KS_screen 189, KS-sheet 133, Pyffe-home-owner 46, Pyffe-Settings 32, Pyffe-family-management-screen 32, Pyffe-paywall 19, ...); 51 are plain frames.
- 2,621 component instances inside the screens (first level inside each screen), 74 distinct:

| Origin | Instances | Share |
|---|---|---|
| This file's own components | 1,060 | 40% |
| Headless ds- components | 779 | 30% |
| Other libraries (status bar, a ".top nav/Default", Pyffe_single_card, overlay.screen, ...) | 782 | 30% |

- Headless components used: ds-buttom-dock 273, ds-text 202, ds-button 77, ds-chip 75, ds-list-item 33, ds-search-bar 29, ds-empty-state 24, ds-input-inline 12, ds-input-verify 10, ds-tabs 10, ds-link 9, ds-callout 6, ds-divider 5, ds-button-dock 4, ds-indicator 3. Not built in the Player yet: ds-empty-state, ds-tabs, ds-link, ds-callout, ds-divider, ds-indicator.
- Product components most used: bubble_chat 541 (an AI chat, with chatbot-header-mascot 79 and bottom-AI 64), cards (Pyffe_single_card 172, KS_single_card 167), KS-sheet, KS-title, Pyffe illustrations.
- The top bar on most screens (".top nav/Default", 216) is not ds-nav-top.
- Not checked: fonts, colour values, icon set, what is inside the whole-screen components.

## The three products side by side

| | KinSense | KinShield | KChat |
|---|---|---|---|
| Component system | Headless | Headless | KChat Mobile Library (its own) |
| Product components | 1 (map pin) | many (about 40 distinct in use) | few beyond the library |
| Tokens | Headless + Strazee overrides | Headless + Pyffe brand | KChat design system's own files |
| Screens in Figma | frames | mostly whole-screen component instances | frames |
