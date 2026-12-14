# KinShield screens: what is being built, with Figma measurements

Figma "Pyffe" (PBk4F1PFus8LNKwIQgOMdf). Read 2026-12-14 with read-only scripts. Positions are in points from the screen's top-left corner. Colour names are the variables the layers are bound to. All of them resolve in `products/kinshield/generated/tokens-light.json` to the colour Figma shows (checked: text primary, secondary and link-active; surface alpha, cont, base, brand, primary; border base).

## Pages (28 finished, ticked "R2d")

| Page | Id |
|---|---|
| Onboarding | 0:1 |
| Mode and Permission | 1399:87104 |
| Update App + AI version | 10092:169879 |
| Home OWNER | 1399:87103 |
| Home MEMBER | 4147:198640 |
| Subscription OWNER | 7493:132103 |
| Paywall OWNER | 7493:71007 |
| Alert OWNER | 4147:52291 |
| Alert MEMBER | 4458:71158 |
| Statistic | 1709:52508 |
| Device | 1709:134346 |
| Settings (family) | 7102:129278 |
| Scam Check | 1399:88262 |
| Check result | 4545:93761 |
| Safari extension | 4974:46257 |
| Default browser | 4974:50349 |
| VPN | 9602:211098 |
| Call identify | 7567:125822 |
| Call report | 7567:128002 |
| Account | 1490:91980 |
| Sub management | 7567:57479 |
| Notification | 1709:149049 |
| Scam detection | 1709:163659 |
| Language | 1709:53504 |
| SMS | 8077:152555 |
| About Us + T&C | 1709:179266 |
| Update T&C | 4633:134033 |
| Leave family | 4147:156329 |
| App feedback | 7567:96045 |
| Rate our app | 7567:98839 |

Plus "Foundation rules" (6159:191202), "Component" (1465:17395) and "Screen component" (1399:84284).

## Home OWNER (page 1399:87103)

Every phone frame on the page is an instance of `Pyffe-home-owner`, with Property 1 = Family or Device. Frames:
- Family: 8367:150866 (1268 high), 5081:140638, 7493:146066, 1943:170741, 1943:171744, 7198:275663, 7198:276650.
- Device: 1943:172026, 10519:202534, 10519:202596, 10721:218693, 10519:202444 (852), 10519:202461, 10519:202478.

### Family tab, 8367:150866

- **KS_screen.**
  - Background frame: fill `#f8ffff`, with two blurred ellipses: mint `#b6f7ee` at 40%, blur 100; pink `#ff006f` at 7%, blur 244.
  - Exported as `images/background/screen.png` (393 × 852, from the main component's Background 1187:90607).
- **Status bar** 40. Then `.top nav/Default` 393 × 76, padding 24 / 20 / 12 / 20:
  - At the start, `ds-tabs` Type=Pills, 248 × 40: fill `sem/surface/alpha`, radius 9999, padding 4.
    - Two `ds-pill-item`s, 120 × 32, padding 4 / 12. The active one is `sem/surface/cont` with shadows 4 (0,2) and 2 (0,0), black at 5%.
    - Text caption-l, 14: semibold `sem/text/primary` when active, regular `sem/text/secondary` otherwise.
  - At the end, `ds-button` White-Secondary M with icon `ic-solid-settings-02`.
- **Content** from y 116: padding 20, gap 40.
  1. **Mascot-header-card** 353 × 464, vertical, gap −20 (the family card overlaps the bubble row by 20).
     - **Bubble row**, 104 high, gap 8. Shadows 8 (0,6) and 2, black at 5%.
       - `bubble_chat` 245 × 72: `sem/surface/primary`, 1 stroke `blue/blue-300`, padding 16 / 20, radius not read. Shadows: mint `#b6f7ee` 16 at 10% and 8 at 20%, black 8 at 5%.
       - Text 14 / 20: "Hi there! Everything is " regular + "running well." semibold, `sem/text/primary`.
       - The row has 32 padding below the bubble.
     - **Pyffe-illus** Protected, 100 × 100: the picture is 90 × 90 at (5, 8). File: `images/mascot/protected.png`.
     - **Pyffe_family_card** 353 × 380, from y 220.
       - Card: `color/white/a80` (white 80%), 1 `sem/border/base`, radius 24, padding 24, gap 32. Shadows 16 and 8, black at 5%.
       - Decoration: an ellipse 509 × 367 at (−82, −184) relative to the card, linear `#dbe9fe` 90% → 50%, blur 48. An `ic-solid-shield-check` 168 at (192, −10), `sem/icon/primary-ist` (white).
       - Header row:
         - Name "Tien Tran", body-l semibold 18.
         - The subscription badge, 18 at 8 after the name: `images/badge/subscription-paid.png`.
         - Button White-Secondary S "Manage" at the end.
       - From y 308, padding top 16, gap 32:
         - `KS-device_perview`: avatars 72, overlap −24. Each avatar is `color/info/100` with a 2 `sem/border/white` ring; its initials are body-l semibold 18 in `sem/text/link-active`. The last one, "+2", is `sem/surface/base` with no ring, bold 16, `sem/text/secondary`.
         - Title "%s devices protected": heading-s semibold 22, `sem/text/link-active`.
         - Statistic `KS_single_card` 313 × 86:
           - Card: white 80%, 1 border, radius 20, padding 20 / 24, shadows 16 and 8.
           - Row: "Protected last %s days" 12 secondary, then an info icon 12. Under it, "220" subheading-m medium 20 primary and "times" hint-m 10 tertiary, 4 apart. A chevron 16 at the end.
  2. **Alerts**: "Alerts" (ds-text, 51 × 26, body-l semibold, the screenshot shows it), then gap 16, then `Pyffe-home-alert-card`.
     - The card is a `KS_single_card` 353 × 432: radius 20, padding 24, shadows 8 (0,6) and 2.
     - Inside, gap 16: three alerts with a `ds-divider` (0.5 `sem/border/base`) between them, then a button Secondary L "See all", full width.
     - Each alert is 80 high, gap 8:
       - A `ds-list-item` 48 high: lead `KS-device-ava` 48 (`sem/surface/info`, initials caption-l medium 14 link-active, 1 white ring). It has a `KS-status-badge` 24 at the bottom right: `sem/surface/info-alt` with a 2 white ring and `ic-solid-call` 12 in `sem/icon/primary-inv`.
       - Title body-m 16. Under it, caption-s 12 tertiary: "%s ago", "•", "This device", 8 apart. A chevron 16 at the end.
       - Under the row, the message, body-m 16 secondary.
- **bottom-AI** 393 × 108, pinned at the bottom. Fill: two linear gradients (brand 0 → 100% and white 0 → 100%), background blur 20.
  - In a ds-buttom-dock, padding 12 / 20 / 20: `Pyffe-input-inline` 353 × 56.
  - Field: `sem/surface/primary`, 2 `sem/border/brand`, radius 16, padding 12 / 16, shadows 16 and 8. Placeholder "Paste a link or message to check", body-s 15, tertiary.
  - Home indicator 20 under it.

### Mascot pictures (Pyffe-illus, set 1573:107213)

Variants, by component id: Protected 1573:107206, Success 1573:107214, Idea 1573:107230, Computer 1573:107234, Medium risk 1573:107246, High risk 4894:145667, On Device 1573:107250, Listening 1573:107256, Protection Info 1573:107262, Thinking 1573:107268, Question 1573:107272, Welcome 1573:107276, Web Safe 1573:107286, Investigating 1573:107290, Notifications 1573:107298, Call Protection 1573:107312, Web Protection 1573:107316, SMS Protection 1573:107320, All Clear 1573:107324, No Internet 1573:107328, Empty 1709:106104, Check 1573:107332, Check sad 1709:124468, No Devices 1573:107340, Upgrade done 1573:116110, Upgrade 1573:116131, Contact 1709:149042, Not protected 1709:163515, Unsuccessful 1709:173778, sheet 1919:145964, Sand clock 1989:261761, Fail 1989:273961, The end 6114:190945, Default 6177:192304.

How to fetch one: `download_assets` on the variant id. Of its raw images, use the 1254 px RGBA one: the others are the same picture on black, or smaller. Scale it to 300 px into `images/mascot/<name>.png`.

### Subscription badge (Pyffe-sub-bade 6058:190478 paid=YES, 6058:190464 paid=NO)

18 × 18 with gradients. Exported as SVG and drawn with `tools/assets/svg-to-png.sh` into `images/badge/subscription-paid.png`. Figma's PNG export bakes in a black background.

## Scam Check (page 1399:88262)

67 phone frames, nearly all `KS-sheet` (Property 1=Fill) instances, in sections: Scam check, upgrade, no internet, T&C.

Built:
- 8131:28738 (ask)
- 8131:28775 (typing with the keyboard)
- 1989:237344 (sent and typing)
- 1989:240498 (scanning)
- 1989:239741 (high risk)

### KS-sheet, Fill (1989:237344)

- The whole frame is `sem/surface/scrim` (black 55%) over black.
- The sheet's container starts at y 80: `sem/surface/base`, radius 32 at the top, shadows 6 (0, −4) and 2.
- A mint ellipse (`#b6f7ee` at 20%, blur 100), 509 × 367 at (−58, −154) on the screen.
- Handle: 20 high, a bar 52 × 4 in `sem/surface/alpha-bolder`.
- Slot Content: padding 20 / 20 / 32, gap 24. bottom-AI at y 744, 108 high.

### Header and bubbles

- **chatbot-header-mascot** (M, Horizontal), 148 × 119 at (122, 120).
  - The mascot is 96 (Investigating).
  - The pill: 42 high, from y 197; `sem/surface/info`, 1 `sem/border/info`, padding 8 / 20, "Scam Check" in body-l medium `sem/text/info`.
- **bubble_chat App**:
  - `color/white/a90`. Strokes white and black 10%, 1.5. Radius 24/24/24/2, shadows 16 and 8, padding 16 / 24.
  - Text body-m secondary ("What do you want to check?", 259 × 56 at y 263).
- **bubble_chat User**:
  - `sem/surface/info`, radius 24/24/4/24, shadows 12 and 6, padding 16 / 24.
  - Text body-m primary; 353 × 104 at y 343 for three lines.
- **bubble_chat typing**:
  - `color/black/a5`, padding 20 / 24, 99 × 49.
  - Three 9 dots, 12 apart: the first `sem/surface/brand`, the others `sem/surface/alpha-bold`.

### Result in an App bubble (scan_result_chat, gap −8)

- **Text row**: text 218 wide, 20 below it. The mascot 72 beside it (High risk or Investigating).
- **scan_result**: 0.5 `sem/border/base` edge, radius 12.
  - **Header**, 60 high, padding 12 / 16:
    - Risk: `sem/surface/critical`, with report_status 32 (`sem/surface/critical-alt`, 2 white ring, ic-solid-alert-circle 16). Title "High-Risk" caption-l semibold `sem/text/critical`.
    - Loading: `sem/surface/tertiary`, title tertiary.
    - Score in caption-s secondary. Button White-Secondary XS "Details".
  - **Body**, `sem/surface/primary`, padding 16, gap 16:
    - Findings: the title in caption-s secondary, 16 above three bullet lines of body-s, 28 apart.
    - Or loading steps: ds-spinner 16, then body-s tertiary, 22 high, 8 apart.
    - The next-steps box: `sem/surface/base`, radius 8, padding 20 / 16, gap 12. ic-solid-stars 16 with caption-s secondary; the advice in body-s medium, or two bars 241 and 171 × 12.

### The field (Pyffe-input-inline)

- **Home**: 2 `sem/border/brand` edge.
- **Disable** (the chat at rest): no edge, a send button in a 56 box at the end (Secondary M, ic-line-arrow-up at 30%).
- **Focus**: 70 high. The brand edge, the caret, then "200/200" (caption-s) and "Upgrade" (caption-s semibold `sem/text/brand`) 8 under the text. The keyboard is 336 high, from y 516.
