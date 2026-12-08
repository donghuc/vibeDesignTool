# Home page survey (Figma page 24639:116219, read 2026-12-08)

26 phone frames in six sections, every one named "Map view - caregiver". Built already:
`home/map-view@caregiver.default` (27673:113341) and `@caregiver.preview-tip` (25409:62742).

The main new thing is the **family map**: the sheet lists all members in one card (badge row,
avatar, name, status per member, then "Invite members"), then Places. Our map layouts so far show
one member, a second card and the invite code. Most frames below are states of the family map.

## Home / View (24718:149982) — 4
Default 27673:113341 (have); map zoomed out, with grouped pins and "No location" 24664:120625;
three members 24718:152029; three members, names loading 25243:109371.

## Home / Interactions (24718:152922) — 3
One member with "See how your family will appear here" and "Code copied" 24718:154406; the system
share sheet 24724:157051 (a screenshot); sheet scrolled to the code and Places 24718:156126.

## Home / Tooltips (24639:116220) — 4
Preview tip 25409:62742 (have); 24680:146254, 24718:149333, 24680:147003 (the three steps of the
tip tour: preview, invite your family, save a place).

## Home / Preview (24777:46033) — 3
Two cards with badges; the first member's pin shows phone, walking, 55 km/h: 24777:46036,
24777:46399, 24777:46808.

## Permission reminders + No Internet (24751:169743) — 7
Offline banner 24751:169105; reminder cards: notifications 24751:166775, activity 24751:172994,
location 24751:174232, live location 24751:174851, phone activity 25017:89135; "Phone activity
enabled" message 25017:89754.

## Home / Activity demos (24724:157056) — 5
Two members; the first member's pin and status change: at home using phone 24724:158621, cycling
24724:159233, walking 24724:159846, running 24724:160433, in a vehicle 24724:161014.

## Order to build
1. The family-map layout (members from the data), with the three-member default.
2. On it: the five reminder cards, the offline banner, the "enabled" message, names loading.
3. The four map states left over from the Family page (switched family, family left, removed
   from family, family joined).
4. Activity demos and Preview (pin and status variants).
5. Tooltips tour (3), interactions (code copied, scrolled); zoomed-out map.
Not to build as components: the system share sheet (a picture, like the photo picker).
