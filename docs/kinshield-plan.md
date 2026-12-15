# KinShield build plan (started 2026-12-14)

The working plan for building KinShield in the tool. It is written so a new session can pick up from the repo alone. If a session stops mid-step (usage limit, crash), the next one reads this file, then `git log`, and continues with the first step not marked done.

- Figma: "Pyffe" (PBk4F1PFus8LNKwIQgOMdf). Read-only: nothing is written to Figma.
- Product folder: `design-system/products/kinshield/`. Brand in the screens and copy: Pyffe.
- Component system: Headless (`design-system/systems/headless`), like KinSense. KinShield's own components live in the product folder (`products/kinshield/components/`) and are drawn by `player/Player/Player/Spike/KinShield.swift`.
- Tokens: the Headless token repo (`../DS Token repo/headless`) with `brand/pyffe-brand-tokens.json`.
- Earlier survey: `docs/notes/kinshield-survey.md`.
- Hien's brief (2026-12-14): "Go ahead next with KinShield. You decide what to build and what not without asking for my approval. Report back when done."

## Rules for every step

- After each step: quick-test the screens touched, run `node app/test/core.test.js`, validate all screens, update this file and `docs/context.md`, then commit and push (see the push rule in context.md).
- Run `player/smoke-test.sh` when a step changes the Player's shared code (ScreenRenderer, Components, ServeMode). Also run the KChat regression when it does.
- Record anything decided without Hien under "Decided without Hien" below, so it can be reviewed.

## Steps

Status: [ ] not started, [~] in progress, [x] done, [-] dropped (with the reason).

1. [x] Product setup: `product.json`, tokens (light; dark too if the colour-mode file has it), icons list, a product brief (`context.md` in the product folder), and a specimen screen to check that tokens and fonts are right.
2. [x] Survey the finished pages in detail: which flows, which screens, and what is inside the whole-screen components. Pick the screens to build first. Output: `docs/notes/kinshield-screens.md`.
3. [x] Headless components KinShield uses that the Player lacks (survey: EmptyState, Tabs, Link, Callout, Divider, Indicator). Build the ones the chosen screens need.
4. [~] KinShield's own components, most used first (survey: bubble_chat, chatbot-header-mascot, bottom-AI, Pyffe_single_card, KS_single_card, KS-sheet, KS-title, the ".top nav/Default" top bar, illustrations).
5. [~] Screens of the chosen flows, compared against Figma.
6. [x] Report to Hien (2026-12-14, first round).

## Progress log

(Newest last. One line per finished piece, with the commit.)

- Step 1:
  - `products/kinshield/product.json` (Headless, Pyffe brand, Headless icons plus its own).
  - Tokens: `generate.py kinshield` and `--mode dark`. Text, surface and border colours checked against Figma's variables; they match.
  - Font: Zalando Sans (OFL, Google Fonts) bundled in `player/Player/Player/Fonts/`.
  - Product brief `products/kinshield/context.md`, written from Figma only.
  - Pictures: the screen background, the Protected mascot, the subscription badge.
  - `tools/assets/svg-to-png.sh` turns gradient SVGs into transparent PNGs.

- Steps 2 to 5, Home OWNER (both tabs):
  - Headless: `Tabs` (Pills), `Divider`, `Callout`, drawn in `KinShield.swift`; `ListItem`'s lead also takes `IconBox`.
  - Headless `Button` reads product overrides (fill and content per type, `smallSizes`, `whiteEdge`). KinShield sets them in `overrides/components.json`; KinSense is unchanged.
  - KinShield components (`products/kinshield/components/`, `KinShield.swift`): TopBar, MascotBubble, HeaderCard, SingleCard, DeviceAvatar, DeviceAvatars, IconBox, Stat, BarChart, AlertItem, AskBar.
  - Tokens: the generator writes a `palette` group (primitive colours); the Player, the validator and `resolveColor` read it, along with `comp`.
  - Screens `home/home@family` (Figma 8367:150866) and `home/home@device` (10519:202534): every frame checked matches Figma to the point.
  - Mascot pictures: protected, medium-risk. Script `tools/assets/pick-picture.py`.
  - Player fix for every product: the off-screen picture of a screen taller than the phone showed its middle (thumbnails); it now shows the top.
  - Checks: KChat 100 screens unchanged (only the simulator's Dynamic Island differs on one); smoke test 25 of 25; core tests pass; 377 screens validate.

- Scam Check (the AI chat):
  - New components: PageSheet, MascotTitle, ChatBubble (app, user, typing), ScanResult (risk, loading). AskBar gained the idle and focus states and the keyboard.
  - Screens `check/scam-check@ask`, `@typing` (keyboard, 200/200 and Upgrade), `@sent`, `@scanning`, `@high-risk`. The bubbles, header and field match Figma's frames to the point.
  - Mascot pictures: investigating, high-risk. Keyboard picture: `images/system/keyboard-alphabetic.png`, the 336-high one from KinSense.

- Verdicts in the chat: ScanResult states medium, safe and unknown (colours from the scan_result variants 3769:130436, 130528, 130595). Screens `scam-check@medium`, `@safe` and `@unverified` share the High risk layout through `layoutFrom`. Their findings and advice are written here; Figma repeats the High-risk copy in every variant. Mascots: all-clear, question.

- Result detail screen (Pyffe-check-result-screen):
  - New components: RiskGauge (the score ring) and StatusGlow (the tinted glow at the top). TopBar's lead slot also takes a back button.
  - Screens `check/result@high-risk` (4545:113293), `@medium` and `@safe` (the gauge variants 1989:227332, 1989:227315), sharing one layout. Every frame checked matches Figma to the point.
  - The pointer on the ring is placed by a straight mapping of the score (0 at the start, 100 at the end). Figma's three variants place it by hand and do not follow one mapping exactly.

- Alerts (Alert OWNER, 4147:52291):
  - FilterChip (the device chips). TopBar takes a title. AlertItem can leave out the chevron and the device. DeviceAvatar has a 24 size.
  - Screens `alerts/alerts@all` (4147:56305) and `@device` (4147:56400, one device chosen). The chips, titles and cards match Figma to the point.
  - Not built: the Upgrade section of that page (7493:148672 and others), the alert detail.

- Home MEMBER (4147:198640):
  - `home/home@member-expired` (4147:198734): the logo in the top bar, HeaderCard tone critical, the unpaid badge, the Not protected mascot. Every frame checked matches Figma to the point.
  - Pictures: `brand/lockup` (the KinShield logo), `badge/subscription-unpaid`, `mascot/not-protected`.

- Paywall (Paywall OWNER, General paywall):
  - The chat's sheet is now `PageSheet` (renamed from ChatSheet), with `top` and an optional `mascot` above it.
  - Headless Tabs size S and a Headless `Link` (XS). New KinShield component PlanPrice.
  - Screens `subscription/paywall@monthly` (7863:155851) and `@annual` (7863:159287). Every frame checked matches Figma to the point.
  - Not drawn: the underline under the legal links. Not built: the Targeted paywalls (7493:74521 and others, with a hero picture) and the two-plan state (Premium, 7863:157794).

- Settings (owner):
  - New: PromoCard (sub_banner_card), SingleCard `paddingTop`, Headless SectionTitle size S.
  - ListItem product overrides `trailGap` 16 and `trailSpacing` 8 (KinShield only; KinSense unchanged). The trail also takes a Shape (the red dot).
  - Screen `settings/settings@owner` (4562:123924). Every frame matches Figma to the point except the last card: Figma's four one-line rows there are 24, 32, 32 and 24 high, which looks like a slip in the file, so the Player draws them all alike, 16 shorter in total.

- Onboarding (page 0:1), 2026-12-15: 20 screens in `onboarding/`:
  - splash, hello;
  - the chat: greeting, intro, first message, and the demo (question, scanning, result, done);
  - setup: who, login, signed-in, family-ready;
  - login: methods, email;
  - verify: empty, typing;
  - family: empty, typing, filled.

  New components and changes:
  - QuoteBox, BulletList, TextField, Rings, ChatColumn.
  - MascotTitle XL; ChatBubble `textColor` and `full`, and content in user bubbles.
  - PageSheet: `bottomInset`, `backdrop`, the mascot 93 above the sheet, the bottom slot takes buttons.
  - KinShield icon pack: icc-brand-apple, icc-brand-google, icc-flag-vietnam.
  - Button: `stroke<Type>` overrides (Outline-Primary in brand cyan).
  - Headless InputVerify: a focused boxed cell gets a 1.5 sem.border.active edge.

  Device setup and the end of onboarding (10 more):
  - device: name-empty, name-filled, plan, plan-selected;
  - protection: call, call-enabled, web-enabled;
  - setup: device-added, protected;
  - permission: notifications.

  New components: StepDots, SelectCard, PermissionRow, BulletList with check markers. Pictures: illustration/call-protection, web-protection, notifications-preview (cropped from a 3x export), mascot/notifications.

  Not built: the dimmed transition frames, the simulated-call demo (7582:44043 and others, all dimmed in Figma), resend email, the error and code-expired states, Apple/Google sign-in sheets, the T&C sheets, and the device-setup sheets (7908:*).

- Family management (Statistic 1709:52508, Device 1709:134346), 2026-12-15: 14 screens in `family/`:
  - statistic: all, device, upgrade, error;
  - view-by: all, device;
  - how-we-count;
  - devices: list, this-device, empty-left, not-protected, limit;
  - add-device: start, added.

  New components and changes:
  - DeviceRow, MiniStat, Toast, Dialog, ChoiceCard.
  - TopBar center slot; Stat layout start; DeviceAvatar 56 and the critical / warning tones; DeviceAvatars 56 (16 overlap).
  - Headless Tabs Underline and Callout Warning.
  - Fixed: a DeviceAvatar `size` given as the enum string ("56") was ignored, and every avatar drew at its default size.
  - pick-picture.py keeps proportions (no-devices is 3:2).

  Pictures: mascot fail, no-devices, check, upgrade; illustration statistics-upgrade and how-we-count (both cropped from 3x exports).

  Every frame checked on statistic@all matches Figma (centring within 1).

- Settings sub-pages, 2026-12-15: 15 more screens in `settings/`:
  - settings: guest, sms;
  - notifications@off, scam-detection@default, sms@off, language@sheet, about@faq, leave-family@left;
  - feedback: start, typing;
  - rate@stars;
  - account: info, delete;
  - subscription: canceled, benefits.

  New components and changes:
  - Stars, TagChip.
  - ChoiceCard: icon, subtitle, card false.
  - IconBox tone critical.
  - Button fillCritical / contentCritical overrides.
  - Flags in the icon pack: icc-flag-united-states, france, spain, portugal, philippines.
  - DeviceAvatars 24.

  Not built: FAQ answers open, the About and T&C pages, account sub-flows (verify email to delete, deleted), rate after a star, Sub management's other states, the family Settings tab and its blocklist flow (7102:129278, 33 frames).

- Web and Call Protection, 2026-12-15: 6 more screens:
  - web: safari@finish, browser@proceed, protection@enable;
  - call: identify@spam, report@form;
  - home@all-clear (the alerts card with no alerts).

  New components and changes:
  - CallAlert (the orange card over an incoming call).
  - Dialog `center`.
  - TopBar's center slot also takes RawText.
  - Icon ic-kinshield-mark (the brandmark, for the app tile).
  - Fixed: HeaderCard and PageSheet clipped their blurred ellipse to the ellipse's 509 width, not their own. The family card's blue spilled past its right edge to the screen edge, and every sheet's top-right corner was off screen. The cause: a frame with only `maxWidth: .infinity` still grows to a wider child, so it needs `minWidth: 0`.

  Not built: the VPN page's other 30 frames, the Safari steps in Safari's settings, Default browser's other states, the call log and the reported state. Those are mostly OS or third-party mock-ups: the Vietjet site, Android SMS and the share sheet.

- Alert MEMBER, 2026-12-15: 5 screens:
  - alerts: member, member-empty, member-expired, member-basic;
  - home@member (This device with every protection on).

  Change: Headless Callout style Critical (sem.surface.critical, the triangle in sem.icon.critical).

  The page's other 2 frames repeat these.

- Subscription OWNER, 2026-12-15: 13 screens:
  - home: expired, plan-ending, upgraded, restored;
  - subscription: paywall active-elsewhere, subscription-found, restoring, restore-failed; welcome@pro; compare@features;
  - settings: expired, plan-ending;
  - legal/privacy@policy.

  New component options:
  - MascotBubble: `eyebrow`, `chevron`, and the tap event.
  - Toast: `tone` critical.
  - DeviceAvatars: `state` critical.

  Pictures:
  - mascot/upgrade-done and mascot/sand-clock;
  - illustration/confetti (Figma's own images).

  Not built:
  - the App Store purchase sheet (an OS mock-up);
  - the deeplink splash;
  - repeats of the paywall, and the targeted paywalls.

  Known differences:
  - On the expired card, the red badges sit at each avatar's bottom right; Figma centres smaller ones under the avatar.
  - Compare features leaves out its last row (see the screen's note).

- Update App + AI version, 2026-12-15: 13 screens:
  - update/app: required, offline;
  - update/maintenance@default;
  - update/model: required, downloading, verifying, done, failed;
  - home@model: available, downloading, verifying, done, failed (the This device bubble during a model update).

  New component: ProgressRing.

  MascotBubble changes:
  - `icon` and `iconColor` before the text;
  - its action slot also takes a Stack (Try again + Later).

  Pictures: mascot update, no-internet, maintenance.

  Not built: the three splash repeats.

  The offline screen keeps Figma's Vietnamese copy ("Vui lòng kết nối internet của bạn và thử lại" / "Thử lại").

- Mode and Permission, 2026-12-15: 5 screens:
  - permission/guide: caller-id, call-blocking, safari, notifications (iOS "How to enable ... permission");
  - onboarding/protection@call-incomplete.

  New component: Step (a numbered guide step; [[blue words]] and <app/name> icons in its text).

  Other changes:
  - PageSheet `align: top` (a guide shows its start when it is taller than the sheet).
  - Callout's text takes the whole row (a Spacer had been taking half, so text wrapped early).

  Pictures, cropped from Figma's 3x exports:
  - images/permission/* (8 screenshot cards);
  - images/app/* (6 iOS app icons).

  Not built:
  - the Eng/VN component variants on the left of the page;
  - the iOS DNS profile steps;
  - the Android guides: the same Step pattern with Android screenshots, 20+ frames;
  - the system permission screens.

- Family Settings tab and blocklist, 2026-12-15: 16 screens:
  - family/settings@tab;
  - family/blocklist: list, empty, offline, added, deleted, delete-failed, delete-confirm;
  - family/blocklist-settings: off, scam-on;
  - family/block-number: empty, recent, typing, invalid, other, call-log.

  Changes:
  - TextField: `prefix` (+84) and `error`.
  - TagChip: size XS.

  Picture: mascot/empty.

  Not built:
  - the iOS call-log permission dialog;
  - the "already added" and "invalid" toasts over the sheet.

  Figma draws the Switch and Radio in blue; the Headless controls use the product accent (KinShield cyan). Left as is.

- Scam Check, other sections, 2026-12-15: 7 screens in check/scam-check:
  - limit, limit-member;
  - suspended;
  - unsupported-language, unsupported-language-member;
  - language-not-supported;
  - no-connection.

  Change: ChatBubble `failed`, `failIcon`, `retry` (the red user message and the note under it).

  Not built:
  - the character-limit typing states;
  - the T&C sheet (same as legal/privacy@policy).

- Targeted paywalls, 2026-12-15: 3 screens:
  - subscription/paywall: check-more, check-languages, check-longer (opened from Scam Check's limits).

  Pictures: illustration check-more, check-languages, check-longer (Figma's images).

- Alert OWNER plan states, 2026-12-15: 8 screens:
  - alerts: locked, locked-device, expired, basic, plan-ending, device-empty, upgraded;
  - subscription/paywall@family-alerts.

  Changes:
  - AlertItem `dim` (the faded sample behind the locked card; Figma blurs it).
  - Picture illustration/family-alerts (cropped from the 3x export).

  Fixed (shared): snapshots drew rows that scroll sideways (`"scroll": true`) blank, because ImageRenderer draws no ScrollView. This hid KinShield's alert chips and some KChat rows. A new `isSnapshot` environment value, set by SnapshotScreen, makes the Stack draw the row at rest, clipped. Live rendering is unchanged (KChat live regression: 100 of 100 unchanged).

  There is no separate alert detail page in Figma; View details goes to the check result.

- Onboarding, the rest, 2026-12-15: 9 screens:
  - verify: incorrect, too-many, resent, limit, checking;
  - login: email-invalid, email-short;
  - connection-code: expired, refreshed.

  Changes:
  - Toast wraps to two lines.
  - Headless InputVerify's hint wraps, centred (a long hint had widened the field). KChat regression: 100 of 100 unchanged.

  Not built:
  - the Apple and Google sign-in sheets (OS and third-party);
  - the email template;
  - the T&C page (same as legal/privacy@policy).

- Last two, 2026-12-15:
  - subscription/paywall@two-plans (Standard and Premium side by side; Figma's Premium button says "Get Standard", written Get Premium);
  - home@member-device (a member's home with the lockup and the mini stats).
  - Fixed: MiniStat's label was cut by a Spacer taking half the row.

- Device page and Paywall OWNER, 2026-12-15: 13 screens:
  - family/devices: remove-confirm, removed, remove-failed, leave-confirm, reactivated, upgraded;
  - home: removed, no-family;
  - family/statistic@family-picker;
  - subscription/paywall: data-local, more-insight, more-devices.

  Change: Dialog `icon` (a red alert tile) and `bullets` (check lines).

  Pictures: illustration data-local, more-insight, more-devices.

  Not built: the four dimmed targeted paywalls on the Paywall page (unsafe sites, auto-block, kids, chat apps); Figma greys them out, taken as not in scope yet.

- Settings, the rest, 2026-12-15: 20 screens:
  - settings/about@us;
  - legal/privacy: second-page, terms-update;
  - home: terms-update, terms-failed, signed-out;
  - settings/settings@terms-pending;
  - settings/account: delete-email, delete-email-wrong, delete-ready, remove-devices, remove-devices-confirm, delete-blocked, deleted, sign-out-confirm;
  - settings/rate: thanks, failed, feedback;
  - settings/subscription: plan, upcoming.

  No new components.

  Not built:
  - the lock-screen notification (OS);
  - the deletion code-verify states (the same InputVerify sheet as onboarding);
  - the signed-out Settings (as settings@guest);
  - repeats of built screens.

- VPN page, 2026-12-15: 6 screens:
  - home: web-on, web-pause, web-paused, web-connecting;
  - web/protection: connecting, before-vpn.

  Change: Toast tone neutral (white: "Connecting your DNS...").

  Not built:
  - the iOS lock-screen and Android notifications;
  - the "other VPN" OS flow;
  - the Vietjet site;
  - repeats of the enable sheet and of home.

- Scam Check character limits, 2026-12-15: 3 screens:
  - check/scam-check: typing-long (200/200 and Upgrade, Basic), typing-standard (180/1000), too-long (2000/200, red).

  AskBar changes:
  - a long value wraps and shows its last five lines, with the caret after the text;
  - `error`;
  - the send button turns on when there is text to send.

- Android, 2026-12-15: 7 screens with "platform": "android":
  - permission/guide: android-manage-calls, android-caller-id, android-browser, android-contacts, android-call-logs;
  - onboarding/protection@call-android;
  - web/protection@enable-android.

  Platform support:
  - KinShield lists "android" in product.json.
  - The Player reads `platform`. On Android it hides the iOS status bar and draws Android's (AndroidStatusBar in ScreenRenderer.swift: 9:30, wifi, signal, battery, as Figma's u-status-bar Platform=Android). The bottom bar stays the iOS-style indicator, as in Figma.
  - Android added to the platforms of only the components these screens use:
    - primitives Stack, RawText, Image, Icon, Shape, Spacer, Scroll;
    - Headless Button and Divider;
    - KinShield PageSheet, PermissionRow, SingleCard, Step, StepDots.
  - A component used on an Android screen later must have "android" added to its manifest (the validator says which).

  Not built: the DNS profile guides and Call Redirection, which Figma greys out.

  Fixed: an empty divider was left in Web Protection's connecting sheet.

  KChat regression: 100 of 100 unchanged.

- Greyed-out designs, built on Hien's request, 2026-12-15: 11 screens:
  - subscription/paywall: unsafe-sites, auto-block, kids-safe, chat-apps;
  - permission/guide (Android): android-dns-step1, android-dns-downloaded, android-dns-step2, android-dns-step2-unfinished, android-dns-step3, android-dns-copied, android-call-redirection.

  Figma exports these frames under a black overlay (80% on the paywalls, 90% on the guides). The single-picture heroes come from Figma's raw images. The composite heroes (kids, chat apps) and the guide screenshots were recovered by dividing the overlay out, then making the sheet background transparent.

  Android added to Headless Tabs and KinShield Toast.

  Figma's "automanically" is written "automatically".

## Next (for a resumed session)

Built (2026-12-15): 224 KinShield screens (14 of them Android). Every R2d page in the Figma file is covered.

Left out on purpose:
- dark mode (Hien, 2026-12-15: skip);
- OS and third-party mock-ups (notifications, Apple/Google sign-in, App Store sheet, call-log dialog, the Vietjet site, splash repeats).

## Decided by Hien

- 2026-12-15: skip dark mode.
- 2026-12-15: add Android to KinShield for the Android permission guides.
- 2026-12-15: Switch and Radio stay in KinShield's cyan (the Headless controls with the product accent), although Figma draws them blue.

## Decided without Hien

- **First scope:**
  - Home OWNER, both tabs, built from KinShield components.
  - Then Scam Check, the AI chat, which is the most used component in the file (bubble_chat 541).
  - Then Alerts.
  - Other pages follow only if there is time. Reason: home and the AI chat carry most of the product's own components; the settings pages mostly reuse Headless parts that are already built.
- **KinShield's own components** live in `products/kinshield/components/` and are drawn by `KinShield.swift`. They are not a separate component system: KinShield extends Headless, as the Figma file does.
- **Pictures instead of drawing:**
  - The soft background glows (blur 100 to 244) are one picture behind the screen.
  - The mascot is a picture: in Figma it is too.
  - The subscription badge has gradients, so it is a picture too.

## Open

- A wrapped line sometimes breaks one word earlier than in Figma. Seen on "This device is no longer protected" and "KinShield detected a possible scam message". Single-line widths match Figma exactly, so iOS sets wrapped Zalando Sans a hair wider; not chased.

- Figma shows placeholders on home (`%s`, `{device_name}`, "Demo content for alert"). The screen files fill them with made-up sample data (Tien Tran, 6 devices, 7 days). Replace it with real copy if the product team has it.
- The mascot's picture box: Figma places Protected at 90 × 90 (5, 8) and Medium risk at 93 × 93 (4, 6) inside the 100 box. The Player uses 90 at (5, 8) for every pose.
- `bottom-AI` has a background blur of 20 in Figma; the Player draws only its gradients.
- Scam Check frames in Figma are scrolled part-way through a longer chat (a second check under the first). The screen files show one check from the start; PageSheet shows the end of a conversation that does not fit, as a chat does.
- chatbot-header-mascot: Figma's gap says the pill overlaps the mascot by 24, but the frames measure 19; the Player uses 19.
