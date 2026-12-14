# KChat: components the screens use, built and not built

Read 2026-12-14 from the screens file (J67A4Sznwbqe9Kjk4A6uzO), the 11 DONE pages. Counts are instances placed straight in frames, not ones nested inside other instances. On the Chat Action page, half the frames were counted by layer name because the full read timed out.

Left out:
- Whole-screen components: `1-1` and `group`, 393 × 852.
- Annotations: `tip`, the arrows, the labels, `subheading-frame` (the "Not Ready" header), `Annotation_*`.
- System parts: status bar, home indicator, keyboards, Safari, iOS alerts, notifications, home screen.
- Single icons and avatars. These are drawn inside our components.

## Built before the 2026-12-14 build (39)

71 components in all now; the tables below list what was added.


ListChat, Button, ListUser, TopNav, ItemList, Field, ChatMessage (also message-received, attachment, image-inside-bubble), ButtonCall, ProfileAction, NotificationCard, SubNotification, SectionTitle (also section-title-alphabet), BottomNavigation, SystemMessage, ChatBar, Timestamp, CustomNavigation, Toggle, Input, InputVerification, InputPin, PinPad (custom-keyboard), Modal (also bottom-modal), SnackBar, Tag, Reaction (also emoji-received and emoji-send), EmojiBar, ContextMenu (also context-menu-chat-stack), MenuItem (context-menu-item), CardGathering, CardFeed, ChatAvatars, RepliesLine (also avatarGroup stacked), TabBar, ThreadItem, GatheringPost, TextField (field-basic), JumpButton, EmptyState.

## Status after the 2026-12-14 build (see docs/context.md for each)

| Figma name | Now |
|---|---|
| pip-call | `PipCall` |
| top-bar-mixed-calling | `CallTopBar` |
| top-nav-pin | `TopNavPin` |
| message-status | `MessageStatus` |
| Sticker | ChatMessage `sticker` |
| reply in a bubble | ChatMessage `quoteName` / `quoteText` / `quoteImage` |
| reply in the composer | ChatBar's reply (was already built) |
| sheet, top-sheet | `Sheet` |
| hint | `Hint` |
| badges | `Badge` |
| badges-verified | `VerifiedBadge` |
| checkbox | `Checkbox` |
| radio | `Radio` |
| tabs2 | `Tabs` |
| tooltips | `Tooltip` |
| skeleton-body-text, skeleton-thumbnail | `Skeleton` |
| fields | `LabeledField` |
| play-pause, sound-element (player bar) | `VideoControls` |
| standard-navigation, Type private | `StandardNavigation` (the other types in use are TopNav) |
| Type of notifications (local) | `InviteRow` |
| type-content-sheet (local) | ListUser account (was already built) |
| file-preview, document-type | whole screens and file badges (were already built) |
| scrim | not a component: screens dim with a Shape |
| call (call record in a chat) | not built: no visible instance on any page |

## Not built, by use (as counted on 2026-12-14, before the build)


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

## Other KChat files (read 2026-12-14)

**KChat Settings - Mobile C** (`10EelHzj83JMLpZdEDecCd`): pages Language and Appearance. It holds only four whole-screen components (`ds-mc-settings--language`, `--appearance`, `--wallpaper`, `--bubbles`) and two phone frames. The Settings screens themselves live in the Community file.

**KChat Community - Mobile C** (`d3IVNdmQACIFzdJCxdvIdv`). Pages read, with their phone frames:

| Page | Frames |
|---|---|
| User Profile + Settings (FOR THIS RELEASE) | 1,170 |
| Exploration/Community Homepage | 594 |
| Community Group Creation | 340 |
| Community Detail/Management | 206 |
| Gathering Creation | 614 |
| Gathering Detail | 189 |
| Check-in Gathering | 109 |
| Community Group Chat | 69 |

Skipped: "DON'T WORK ON THIS", UI Mockup, WIP Leeds FC Presentation, Soft Onboarding, Misc, Backup.

The User Profile + Settings page covers transfer and receive chat, T&C, privacy, share feedback, profile settings, backup, sync, device management, restore and appearance. Most sections appear twice. Its screens mostly use built parts: TopNav, StandardNavigation, ItemList, Field, Button, Hint, TextField, keyboards, ListUser. The seed-phrase grid and the Backup card are hand-built in Figma, not components.

### New components to build (most used first)

| Figma name | Library | About | What |
|---|---|---|---|
| test-component/community-card-op1 (sm, md, lg), community-card-op3 (lg) | Mobile Library | 260 | community row and card: picture, name, members, level, category icon (Explore Community) |
| field Type "Input Title" | Mobile Library | 150+ | the large title field with a counter (Create Gathering) |
| field-large (3 states) | Mobile Library | 154 | Profile settings |
| skeleton-display-text (small, medium & large) | Mobile Library | 120 | thicker skeleton bars (add to Skeleton) |
| date-element | Mobile Library | 110 | the date and time chip (Create Gathering start and end) |
| bottom-dock (vertical, 1 or 2 actions) | Mobile Library | 110 | the button dock at the bottom (Save, Continue) |
| sheet/create-event (6) | Mobile Library | 30 | Create Gathering sheets (sport type and others) |
| channel-msg (IsNew) | Mobile Library | 76 | 72 channel tile |
| progress-bar (Brand…, determinate and indeterminate) | Mobile Library | 12 | backup and transfer progress |
| search-box (Type community) | local | 22 | search with a subject pill |
| community-avatar (12 categories), icon-categories (30), tag-icon (2) | local | 600 | category pictures, icons and tiles |
| test-component/anouncemen-*, finish-community-2 | local, test | 260 | announcement cards in community chat (designers' "test" components: confirm before building) |
| Title, wrap, button-animation, item | local | 300 | form pieces of Create Gathering and onboarding |

Proof screens to build with them:
- Explore Community (23747:45811, search with results; 26494:120775, loading)
- Create Gathering, filled (15028:33682)
- Backup (30829:88685)
- Transfer chat (30829:68521)
- Seed phrase (30829:88956)

### Status of the Community file list (2026-12-14)

| Figma name | Now |
|---|---|
| community-card-op1 sm | `CommunityCard` sm, checked on Explore Community |
| community-card-op1 md and lg, op3 | `CommunityCard` md and lg, built from the set, not compared with a screen |
| search-box (community) | `SearchBox` |
| icon-categories | all 15 exported as `ic-cat-*` (outline glyphs; the active filled glyphs not exported) |
| field Input Title | `LabeledField strong` |
| field-large | `FloatingField` |
| skeleton-display-text | `Skeleton type display` |
| date-element | `DateElement` |
| bottom-dock | `BottomDock` |
| progress-bar | `ProgressBar` |
| sheet/create-event | `CheckRow`, `Stepper`, `TimeTabs` inside `Sheet` (it binds old token names; drawn with KChat tokens). Not drawn: the iOS wheel picker, the location search sheet |
| channel-msg | the picture in CommunityCard; not a separate component |
| community-avatar | `CommunityAvatar` (12 category pictures in `images/community/`) |
| tag-icon | `TagIcon` |
| test-component/anouncemen-2, -1.1, -3 | `AnnouncementCard` post, cover, more (built from the test components, decided 2026-12-14) |
| test-component/finish-community-2 | `SetupCard`, checked on Communities/chat 23835:93722 |
| Title | `NameField` |
| item | `DayChip` |
| button-animation | Button `iconRight` |
| wrap | not a component: a card made of rows (ItemList, RawText) |
