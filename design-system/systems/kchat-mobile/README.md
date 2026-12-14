# KChat Mobile

The component system KChat's mobile app ships with: the Figma library "KChat - Mobile Library",
used by the screens in "KChat Core - Mobile C" (J67A4Sznwbqe9Kjk4A6uzO). Decided 2026-12-09.

- Its components are built on the KChat design system's variables and text styles
  (x9Nb2RjbO3jFUMHJTCxiVU), so the product's tokens come from KChat's own token files.
- It is a system beside Headless, not on top of it. KChat does not extend Headless.
- `components/` holds one manifest per component, in the same format as Headless: 71 so far.
  The list with each one's status is in docs/notes/kchat-component-inventory.md; the drawing
  code is player/Player/Player/Spike/KChatMobile.swift.
- Icons: kchat/product.json lists the Headless icon pack and then KChat's own
  (design-system/products/kchat/icons); a KChat icon wins over a Headless one of the same name.
  This is the one thing KChat takes from Headless.
- ItemList is a local component of the screens file, not of the Mobile Library; it is used too
  often (1,451 rows) to leave out. Its link and file types use the old token names.
