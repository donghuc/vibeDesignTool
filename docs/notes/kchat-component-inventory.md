# KChat: components the screens use, built and not built

Read 2026-12-14 from the screens file (J67A4Sznwbqe9Kjk4A6uzO), the 11 DONE pages. Counts are instances placed straight in frames, not ones nested inside other instances. On the Chat Action page, half the frames were counted by layer name because the full read timed out.

Left out:
- Whole-screen components: `1-1` and `group`, 393 × 852.
- Annotations: `tip`, the arrows, the labels, `subheading-frame` (the "Not Ready" header), `Annotation_*`.
- System parts: status bar, home indicator, keyboards, Safari, iOS alerts, notifications, home screen.
- Single icons and avatars. These are drawn inside our components.

## Built (39)

ListChat, Button, ListUser, TopNav, ItemList, Field, ChatMessage (also message-received, attachment, image-inside-bubble), ButtonCall, ProfileAction, NotificationCard, SubNotification, SectionTitle (also section-title-alphabet), BottomNavigation, SystemMessage, ChatBar, Timestamp, CustomNavigation, Toggle, Input, InputVerification, InputPin, PinPad (custom-keyboard), Modal (also bottom-modal), SnackBar, Tag, Reaction (also emoji-received and emoji-send), EmojiBar, ContextMenu (also context-menu-chat-stack), MenuItem (context-menu-item), CardGathering, CardFeed, ChatAvatars, RepliesLine (also avatarGroup stacked), TabBar, ThreadItem, GatheringPost, TextField (field-basic), JumpButton, EmptyState.

## Not built, by use

| Figma name | About | Where |
|---|---|---|
| pip-call | 281 | Calls |
| badges | 400 (counts; KCCountBadge draws them inside other components) | everywhere |
| badges-verified | 200 | Notification, Invite, Starting a new chat |
| checkbox | 165 (drawn inside ListChat and ListUser) | Chat Action, Calls |
| message-status | 117 | Chat pages |
| sheet, top-sheet | 140 | everywhere; until now built from primitives |
| type-content-sheet | 130 | Onboarding, Account Switch, Invite |
| hint | 70 | Profile, sheets |
| play-pause, sound-element | 70 | File and Media Sharing, Profile |
| file-preview, document-type | 100 | File and Media Sharing |
| reply (quote in a message) | 45 | Chat pages |
| top-bar-mixed-calling | 38 | Calls, Profile |
| top-nav-pin | 36 | Chat Action |
| call (call record in a chat) | 31 | Chat Action |
| fields (input with a label) | 30 | Starting a new chat |
| Sticker | 30 | Chat Action |
| scrim | 22 | Home |
| tabs2 | 18 | Invite |
| tooltips | 15 | Home |
| skeleton-body-text, skeleton-thumbnail | 11 | Starting a new chat |
| radio | 3 | Profile |
| standard-navigation (older library) | 250 | older home layouts; TopNav covers the newer ones |

Local components of the screens file, not in the library: Notification Card, Sub Notification, Tab bar (built), item-list (built), `Type of notifications` (250), `sheet [local]`, `field-large`, `comp-ios`, `in-app notification`, `QR code`.
