# Settings page survey (Figma page 24530:24178, read 2026-12-07)

69 phone frames. Section names are copied ("Permissions" six times) and many layer names are the
generic "Map view - caregiver" / "Welcome screen", so each frame has to be looked at.

Built already: settings/settings@registered (24974:77160), settings/language@english|spanish
(24777:92996, 24777:93169…), settings/feedback (6 states), settings/permissions@live-location-off.

## Settings (24639:112107) — 14
Registered default 24974:77160, scrolled 24974:77238, profile actions 24993:80847; Edit name:
current 24974:78517, empty 24974:78826, edited 24974:79135; name updated 24974:78200, 25270:157105;
Change avatar: system photo permission 24993:81311, access denied 24993:81646, photo picker
24639:113889, picker access notice 24777:101552, crop photo 24751:182827; avatar updated 25270:157614.

## Non-registered account (24777:77293) — 20
Guest default 24993:82208 (1033 tall), create account options 24777:80832, account created
25270:160600, email already in use 24777:85718, replace data confirmation 24777:101580, existing
data restored 25270:160920, welcome / other device / data replaced 24897:71093, guest profile
actions 25270:158440, change avatar account required 25270:158982, edit name account required
25270:159523, device transfer limit 24777:85908, transfer limit dismissed 25270:160136, account /
guest / overview 24777:81530; Delete account (24936:72428): default 24936:72256, reason selected
24777:84282, confirmation 25011:84736, deleting 25011:84899; welcome / guest account deleted 24777:85379.

## "Permissions" 24777:86657 — the permissions list, 8
Settings with 0/5 enabled 25270:161494; permissions list 24562:92494 (984), 24777:90161 (1122),
24625:100048 (1122), 24777:90577, 25011:85471, 25011:85997, 25011:86522.

## "Permissions" 24777:91021 — language, 4
24777:92996, 24777:93169, settings in Spanish 24936:73286, language list in Spanish 24777:100296.

## "Permissions" 24777:93655 — sign out, 4
25270:162366, 25270:162684 (settings; probably the sign-out row and its confirmation), welcome
24777:95009, welcome with "signed in on another device" 24777:95431.

## "Permissions" 24777:95575 — feedback, 13
24562:84844, 24562:84479, 25176:97097, 25159:92916, 24777:96500, 24993:84133, settings 24993:84364,
map 25011:88647, 25011:87108, 25011:87372, 25011:87632, 25011:87894, 27259:160029.

## "Permissions" 24777:96983 — account (registered), 3
Google 24777:99586, Apple 24777:98994, email 24777:98559.

## "Permissions" 24777:100476 — about, 5
About 24777:101203, FAQs 24777:101265, Terms 24777:101258, Privacy 24777:101272, 24777:101279.
The last four are long texts (Hien: skip content-heavy screens).

Two "Reminder" sections (25215:103403, 25557:94509) hold no phone frames.

## Order to build
1. Account (registered ×3, guest overview) and About — small, new layouts.
2. Settings states (scrolled, profile actions, edit name ×3, name/avatar updated, guest default,
   0/5 enabled, Spanish, sign out) on the existing settings layout.
3. Permissions list (7).
4. Delete account (4), create-account errors (4), welcome variants (3).
5. Change avatar (5): system photo UI, likely pictures.
6. Feedback leftovers.
