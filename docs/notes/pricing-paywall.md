# Pricing / Paywall: what was read from Figma (2026-12-07)

Page "✅ Pricing" id 27040:117810 (setCurrentPageAsync first). 40 frames.

## Frames
Paywall, tall (1130, whole content, dock after the table): 27641:92904 Care monthly; 27641:93002 Protect yearly.
Paywall, 852 (dock fixed at the bottom, y 576, 276 high; content scrolls under it):
- 27573:120826 Protect yearly selected (clean; terms "14 days free, then ₫1,399,000/year. Cancel any time.")
- 27565:119847 Purchaser / Protect current plan (Protect + monthly selected, terms "This is your current plan.", button disabled)
- 27641:94521 Care monthly selected — Scrolled (content up; nav becomes a plain bar with a bare x; terms "Billed monthly. Cancel anytime.")
- 27725:73638 Protect yearly + "Redeem code" button in the nav trail + dialog "Create an account to continue your purchase." (Create an account / Cancel); terms "Billed yearly. Cancel anytime."
- 27607:166959 Account required: Care monthly + same dialog
- 27648:99111 Server error: dialog "We’re having trouble right now. Try again in a moment." (Retry black / Back grey); Android status bar
- 27607:166066 / 27607:166347 Continue on Android / iOS: dialog with serif title "Continue on your Android device" + text + one dark button "I understand"
- 27607:166627 Other member / Purchaser required: title "Only the original payer can make this change", text with {alias_name}/{name}/{email} semibold, "I understand"

Other groups (not read yet): Plan details x4 (27599:162155, 27641:74471, 27599:155323, 27641:74479), Plan renewal x4 (27040:117814, 27648:94940, 27040:117874, 27648:97486), Plan activation x2 (27641:94074, 27641:94258), Family switcher x4 (27618:10178, 27648:98227, 27659:107159, 27659:107607), Family map x3 (27091:83910, 27725:72864, 27228:152857), Family details x5 (27228:152746, 27599:154555, 27599:165698 [972 high], 27091:97439, 27725:72358), Leave family x2 (27641:76454, 27641:77036), Sign in x2 (27137:126575, 27648:97994), Redeem x2 (27648:97632, 27040:117934), Purchase / System confirmation 27040:118704.

## Layout (x,y in the frame; 393 wide)
- Background: white + linear gradient top #f7fee7 to clear at the bottom (whole height).
- Nav top 94: lead button White-Secondary M icon-only x-mark at 12,44. No title. Optional trail button "Redeem code".
- Title 20,114 351x72: heading-l (Brygada 30/36 semibold, -2%), centred, #191a16: "Protect your family without limits".
- Line 36,198 321x24: body-l 16/24 centred, "Choose the best plan for " #40423c regular + "{family name}" #191a16 semibold.
- Plan cards row 20,242 353x112, gap 12, each 170.5x112, radius 12, padding 16, inner gap 8:
  name heading-m (Brygada 24/32 semibold), then caption-l 14/20.
  - Not selected: Card Border (stroke #070806 10%, 1), no fill. Name #191a16; Care's line "Most popular" #40423c, Protect's "Great for busy families" #73766e.
  - Care selected: fill #effbcd + pattern, stroke #b4e544 2, shadow. Texts as unselected (dark).
  - Protect selected: fill #191a16 + pattern at 10%, stroke #b4e544 2, shadow; name and line #b4e544.
  - Pattern: a PATTERN fill, source node 27477:61853, tile rectangular, scale 2.5 (to fetch as a picture).
- Table 20,374 353 wide. Header row 48 high with a bottom line (#070806 10%, 1): label column 198, then two columns 77.5 each. Header labels caption-l 14/20 centred.
  - Care column selected: fill #effbcd (header and body), label #191a16 regular; value "10 places" semibold #191a16.
  - Protect column selected: fill #191a16, header radius 8,8,0,0 and a bottom line #719d2c, label #91bf35 semibold; value "Unlimited" semibold #f9faf8.
  - Unselected column: no fill, label/value #73766e regular.
  - Body rows: first 72 high (two-line title), the other seven 48. Titles body-l 16/24 #191a16, padding 12 above and below. Rows: Arrival & departure notifications (10 places / Unlimited); Advanced activity status; “Safe” badge by AI; Routine safety by AI; Weather information; Encrypted data; No location stored; Ad-free.
  - Check icon 16 (Streamline "check-thick"): same path, stroke #21231e; fill #edefe9 in an unselected column, #b4e544 in the selected Protect column (and in the selected Care column, to confirm from the picture: green).
  - Table ends at y 830 in the tall frame (374 + 48 + 408).
- Dock (ds-buttom-dock, Button Vertical=True): white, shadows (0,-2 blur 4 and blur 2, #070806 5%), padding 20, gap 20:
  - Price cards row 353x100, gap 12, each 170.5x100: Card Shadow style but drawn without shadow, fill white, radius 12, padding 12; stroke #070806 10% 1 or, selected, #b4e544 1. Inside, gap 8: radio 24; then the price line (gap 2: "₫" caption-m 12/16 #73766e + amount body-l 16/24 #191a16, semibold when selected) and the period caption-l 14/20 #73766e.
  - Radio M 24: white, ring 1.5 inside: #070806 30% off, #91bf35 on with a 14 dot #91bf35.
  - Terms caption-l 14/20 #73766e.
  - Button Primary XL 56 high, radius 16, fill #b4e544: "Purchase Care" / "Purchase Protect". Disabled on "current plan".
  - Home indicator 20.
- Prices: Care 89,000 monthly / 899,000 yearly. Protect 139,000 / 1,399,000.

## Correction and build notes (same day)
- Text style names above are wrong by one step: KinSense body-m is 16/24 and caption-s is 12/16.
- Dialog-Simple text is body-l (18/26). Dialog with title: heading-m semibold + body-m, gap 8, 24 around; one Primary-Alt XL button.
- Care pattern: source frame 27465:61797 (199 x 200), scale 1.2, centred in the card: tile 240, offset 34.75, 64. Protect: 27477:61853, scale 2.5, 10% opacity.
- Care's selected column has green ticks (#b4e544), the other column pale ones (#edefe9).
- Screen files were generated by a script (kept only in the session); to change the layout, edit `paywall@protect-yearly.json` and run `node tools/vdt/vdt.mjs sync design-system/products/kinsense/screens/pricing`.
