# KChat Mobile

The component system KChat's mobile app ships with: the Figma library "KChat - Mobile Library",
used by the screens in "KChat Core - Mobile C" (J67A4Sznwbqe9Kjk4A6uzO). Decided 2026-12-09.

- Its components are built on the KChat design system's variables and text styles
  (x9Nb2RjbO3jFUMHJTCxiVU), so the product's tokens come from KChat's own token files.
- It is a system beside Headless, not on top of it. KChat does not extend Headless.
- `components/` holds one manifest per component, in the same format as Headless. Empty until
  the first components are built (order of use in the screens: list-chat, button, list-user, top-nav).
