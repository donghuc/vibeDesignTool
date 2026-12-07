# Pricing: the frames after the paywall (survey 2026-12-07)

Done: paywall (9 states), plan notices (6 states; second run 6.4 to 9.5% off, mostly iOS line
breaks; the screen background's fade now ends at 0.7, which is where Figma's reaches white).
Hien: "You can do them all if nothing block you". Generators are in the session only
(~/scratch in the Mac's Linux VM: paywall.py, notice.py); layouts can be edited by hand + `vdt sync`.

To build, by base screen:
1. Family details with a plan (top: title 114, nav, a frame at 170):
   - 27228:152746 Care active: "The farmers family", CARE badge, 3 members (Daddy, Mommy ❤️, Tín khò khò), "Routine safety" "Activated" card.
   - 27599:154555 Care actions menu (sheet: Invite members / Edit family name / View your plan / Leave this family).
   - 27599:165698 Protect active, notifications disabled (972 high; "Turn on notifications to receive alerts" + "Turn on").
   - 27091:97439 Free plan: "Farmers family", Upgrade, 6 members (4 shown + Show all), Routine safety. 27725:72358 same + dialog "You can't purchase another plan right now" / "You already have the maximum number of active family plans." / I understand.
   - Leave family: 27641:76454 sheet "You’re paying for {family_name}" + text + "Leave family"; 27641:77036 dialog "Are you sure you want to leave {family_name}?" Cancel / Leave.
   - Plan details (sheet over it): 27599:162155 purchaser Care, 27641:74471 purchaser Protect ("Manage plan", "Only you can change or cancel this plan.", subtitle "KinSense Care Monthly 1 • Renews on 25 Dec 2027"), 27599:155323 / 27641:74479 other member ("Done" dark, "This plan is managed by <email>. Contact them if you need to make changes.", subtitle "Renews on 25 Dec 2027"). Sheet title "Care plan for {family name}" serif; picture 240; benefits card as on the notices.
2. Family switcher (nav, frame at 114): 27618:10178 Care family selected, 27648:98227 Protect selected, 27659:107159 / 27659:107607 upgrade reminder sheet ("Unlock more protection for {family_name}", "View plans"), trial / no trial. Rows: CARE The Samarins ❤️ "3 members • 12 places"; PROTECT Farmers family "4 members"; The Medicis; Create a family; Join a family.
3. Family map (home map, 3 members, sheet at 108): 27091:83910 free plan (Upgrade button), 27725:72864 + the "can't purchase" dialog, 27228:152857 Care active (CARE badge instead of Upgrade).
4. Sign in: 27137:126575 purchase flow, 27648:97994 redeem flow: "Create an account", picture at 245 (240), three buttons at 644/704/764 (Apple, Google, email).
5. Redeem: 27648:97632 code entered ("Redeem Code for KinSense", app icon at 140 (260), inline input "HTNTXO"); 27040:117934 confirmation ("KinSense Care", "1 month free, then $5.99/month", dock with "Redeem offer" and "Terms and Conditions").
6. 27040:118704 Purchase / System confirmation: a placeholder for the OS purchase sheet ("Purchase confirm OS") over the paywall.
