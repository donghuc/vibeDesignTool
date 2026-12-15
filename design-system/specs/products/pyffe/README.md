# Pyffe

The product layer of Pyffe on the Headless design system: what the product is, its look, its own components (patterns), its values for core components, and a catalogue of every screen built so far. In vibeDesignTool, where these specs are written, the product's folder is still called **KinShield**. In the app and in Figma it is Pyffe.

This layer replaces the earlier Pyffe layer of headless-design-system (`Py*` components, patterns, templates and UI kit, from October 2026). Prompts that name `PyButton`, `PySheet` and so on need rewriting with the names below.

## The product

Written from the Figma file only. No product document was available; replace this section with the product team's brief when there is one.

- **A family scam and fraud shield.** An owner protects the devices of their family. Home shows how many devices are protected, how many times Pyffe protected them lately, and the latest alerts per device.
- **Two homes.** The owner's home has two tabs, "Your family" and "This device". A member has a home of their own.
- **An AI helper with a mascot.** A round white mascot with a shield speaks in chat bubbles. At the bottom of home, a field invites "Paste a link or message to check" (Scam Check).
- **Protection areas:** Scam Check and its result; Web Protection (Safari extension, default browser, VPN); Call Protection (call identification and reports); alerts for the owner and for members.
- **Family management:** statistics, devices, a blocklist, settings, leaving a family.
- **Subscription:** a paywall, targeted paywalls opened from limits, and plan management for the owner.
- **Settings:** account, notifications, scam detection, language, SMS, about and terms, feedback, rating.
- **Platforms:** iOS. Android only for the permission guides and enable sheets, which differ by platform.

## Files

| What | Where |
|---|---|
| Figma | "Pyffe" `PBk4F1PFus8LNKwIQgOMdf` (pages "R2d – …"). Components: Headless DS `HopREkS8bhWTD5FZ9OH0cj` |
| Tokens | `specs/tokens/pyffe-light.json` (and `pyffe-dark.json`, unused: Pyffe has no dark design) |
| Patterns | `components/` here, one spec each |
| Values for core components | `overrides.md` here, and "Pyffe's choices" below |
| Screens | `screens.md` here: 224 states in 20 flows, each with its Figma frame, the parts it is built from and its copy |
| Pictures | `assets/`: mascot poses, illustrations, permission screenshots, app icons, the screen background, badges, the logo lockup. Kept from the earlier layer: the vector logos in `assets/logo/` (brandmark, mono, app icons) and its 45 mascot and hero pictures in `assets/extra/illus/`. No screen here uses the extras; some are other renders of the poses in `assets/mascot/` |

## Patterns

Pyffe's own components, 38 in all. Each spec says which core components it is built on.

| Pattern | What it is |
|---|---|
| [AlertItem](components/AlertItem.md) | One alert about a device. |
| [AskBar](components/AskBar.md) | The field for asking Pyffe's AI, docked at the bottom of the screen on a fade to white. |
| [BarChart](components/BarChart.md) | The week's protections as one stacked bar per day. |
| [BulletList](components/BulletList.md) | A short list inside a chat bubble, one item per line, with a bullet or a blue check before each item. |
| [CallAlert](components/CallAlert.md) | The orange card Pyffe lays over an incoming call. |
| [ChatBubble](components/ChatBubble.md) | One message in Pyffe's chat. |
| [ChatColumn](components/ChatColumn.md) | The column of chat bubbles on an onboarding screen whose conversation is longer than the room it has. |
| [ChoiceCard](components/ChoiceCard.md) | One choice in a list where only one can be picked. |
| [DeviceAvatar](components/DeviceAvatar.md) | A device shown as its initials in a circle, with an optional status badge at the bottom right. |
| [DeviceAvatars](components/DeviceAvatars.md) | A family's devices as a row of overlapping DeviceAvatars, then a "+N" count for the ones not shown. |
| [DeviceRow](components/DeviceRow.md) | One device in a family's device list. |
| [Dialog](components/Dialog.md) | A white card at the bottom of the screen, over a scrim, that asks for a decision or tells the person something they must acknowledge. |
| [FilterChip](components/FilterChip.md) | A chip that filters the Alerts page by device. |
| [HeaderCard](components/HeaderCard.md) | The big card at the top of home, under the mascot's bubble. |
| [IconBox](components/IconBox.md) | A 48 rounded square holding a 24 icon. |
| [MascotBubble](components/MascotBubble.md) | Pyffe's mascot speaking at the top of home. |
| [MascotTitle](components/MascotTitle.md) | The header of a chat with Pyffe's mascot. |
| [MiniStat](components/MiniStat.md) | A small count under the protection chart. |
| [PageSheet](components/PageSheet.md) | A sheet that rises over the whole screen and holds a page of its own. |
| [PermissionRow](components/PermissionRow.md) | One permission that a protection needs. |
| [PlanPrice](components/PlanPrice.md) | The price block on a plan card on the paywall. |
| [ProgressRing](components/ProgressRing.md) | The ring that fills while Pyffe downloads and checks a new scam check model, with the percentage in its middle. |
| [PromoCard](components/PromoCard.md) | A small upgrade banner. |
| [QuoteBox](components/QuoteBox.md) | A white box inside a chat bubble that quotes something. |
| [Rings](components/Rings.md) | The soft rings behind the big Hello! mascot at the start of onboarding. |
| [RiskGauge](components/RiskGauge.md) | The score of a scam check on a coloured ring, cyan at the low end to red at the high end, with a pointer at the score and the verdict under the ring. |
| [ScanResult](components/ScanResult.md) | The result card of a Scam Check, inside the assistant's chat bubble. |
| [SelectCard](components/SelectCard.md) | A card for a protection the user can turn on while setting up a device. |
| [SingleCard](components/SingleCard.md) | Pyffe's card. |
| [Stars](components/Stars.md) | A row of five stars for rating the app. |
| [Stat](components/Stat.md) | A protection count. |
| [StatusGlow](components/StatusGlow.md) | The tinted glow and the big faint icon at the top of a result screen, coloured by the verdict. |
| [Step](components/Step.md) | One numbered step of a permission guide ("How to enable … permission"). |
| [StepDots](components/StepDots.md) | The progress of a short setup sheet. |
| [TagChip](components/TagChip.md) | A small square-cornered chip with a label. |
| [TextField](components/TextField.md) | A filled text field. |
| [Toast](components/Toast.md) | A short message in a pill near the top of the screen, with Pyffe's mascot hanging off its left end. |
| [TopBar](components/TopBar.md) | The top of a Pyffe screen. |

## Look

- **Brand:** cyan, `color.brand.500` `#00B8DB`. Primary buttons use `comp.button.primary.fill` with a white label (`comp.button.content`).
- **Font:** Zalando Sans for everything.
- **Background:** most screens sit on a pale cyan-white picture with soft mint and pink glows (`assets/background/screen.png`), not on a flat colour.
- **Cards** (SingleCard) are 80% white with a faint edge and soft shadows, radius 20 to 24. They do not use the core Card.
- **The mascot** carries the mood of a state: protected, all clear, high risk, investigating, no internet and others (`assets/mascot/`). Use the pose the state calls for. Never draw a mascot.
- **Navigation:** no tab bar. The top bar (TopBar) and the Scam Check field docked at the bottom (AskBar) do the work.
- **No dark mode.** The cards are white in the design. The dark token file exists, but no screen uses it.

## Pyffe's choices for core components

Besides `overrides.md`:
- **Checkbox:** checked is `sem.icon.info` (blue) with a white check. It is drawn inside SelectCard. This is Pyffe's choice, not the library's.
- **Switch and Radio** use the product's accent (cyan), although Pyffe's Figma draws them blue. Hien decided this on 2026-12-15. Pyffe's own ChoiceCard radio is drawn as Figma has it.
- **Sheets and dialogs:** Pyffe uses its own PageSheet, Dialog and Toast, not the core Sheet, Modal and Snackbar.

## Composing a screen

1. Find the screen, or the nearest one, in `screens.md` by its flow and title. Its "Built from" line is the recipe.
2. Read the spec of each part named there: the patterns in `components/`, the core ones in `specs/components/`.
3. Use the copy from the catalogue unless the request gives other copy. Pyffe's voice is calm, plain and protective; it addresses the user as "you".
