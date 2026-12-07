# Onboarding page: survey (2026-12-07, corrected the same day)

Page "✅ Onboarding" id 24030:56305, 111 frames of 393 x 852. Every frame sits in a section.
(The first survey dropped the top-level section's name and wrongly reported about 57 frames as
loose. Hien checked in Figma and pointed it out.)

## Caregiver onboarding (40)
- Permissions (13): Notifications (SOS preview 24044:79354, introduction 24044:79394, system prompt 24044:79438), Location (introduction 24044:79484, system prompt 24044:79516, map preview 24044:79550), Motion & fitness (24044:79573, prompt 24091:33139), Background location (24075:18030, prompt 24044:79655), App tracking (24053:88356, prompt 24053:88485), Phone activity sharing 25322:60165.
- Directly in the section (10): Phone activity alternate copy 25322:65039, Terms of Service 24099:59162, Privacy policy 24099:59392 and scrolled 24112:64185, Language selection 24112:65514, Onboarding / Welcome 24303:85606, Family setup / Create or join 26419:105157 and 26633:106428, Onboarding preview / Family location 26438:175019 and Family activity 26438:175067.
- Set name (5): empty 24052:83721, name entered 24052:83729, offline 24053:85556, server error 24091:33422, saving 24052:85375.
- Onboarding animations (2): 24076:100736, 24086:18874.
- Family setup (10): Join family: code empty 24053:86468 (built), partial 24053:87376 (built), paste available 24053:86921, joining after paste 24053:87133, code complete 24053:86364, joining 24073:97749, partial keyboard hidden 24049:82341, invalid or expired 24099:40666, success 25988:82454; Create family success 26396:131918.

## Onboarding Dependant (24)
Layer names are mostly the generic "Welcome screen" (9) and "Map view - caregiver" (8), plus Live location / Expanding pulse prototype (24151:70394, 24151:71002), Create family / Success 26396:131992, Onboarding preview / Family location 26445:21194 and Family activity 26445:21242.
Welcome: 24211:74714, 25988:82534, 24151:71348, 24151:70310, 24151:70920, 26419:105014, 26633:107419, 26633:107823, 26633:107674, 26633:107500. Map: 24112:66197, 24151:70201, 24151:70817, 24151:70247, 24151:70861, 24151:70276, 24151:70888, 25322:63017, 25322:63382.

## Sign in (35)
- Directly in the section (21): Welcome 26417:103141, 24112:62743, 24191:73829, 24151:69298, 24151:71490, 26417:103283, 26417:103441; Map 24191:74624, 24151:69189, 24151:71387, 24151:69235, 24151:71431, 24151:69264, 24151:71458, 24303:85725, 25322:64356, 25322:64581; pulse prototype 24151:69382, 24151:71572; previews 26445:21669, 26445:21717.
- Email address (6): 26755:74311, 74318, 74329, 74339, 74346, 74354.
- Email address verification (8): 26755:74362, 74372, 74382, 74392, 74404, 74422, 74432, 74442.

## Reminder (6)
Map 24109:61810, 24109:62411, 24109:62457, 25322:64805; pulse prototype 24109:62486; Phone activity alternate copy 26670:108118.

## Migrate from KinSense 1.0 (6)
Family switcher upgrade reminder 27799:150106, 27820:185698; Map 27799:155078, 27799:155277, 27799:155476, 27827:98650.

Many frames in the last four sections carry a copied layer name ("Welcome screen", "Map view - caregiver"), so the name does not say what the frame shows; each has to be looked at.

## Permissions: what the frames show (looked at 2026-12-07)
Hien: "look at them to determine their state. Build all."
Two kinds of screen.
1. Permission on a map (notifications, location, motion & fitness, background location): a full-screen map with a pin, a white panel fading in from about y 520 with a left-aligned heading-l title (two lines, top about 600), a body-m text, and a Primary XL "Continue" (20, 756, 353 x 56). Top bar: back button, on motion and background location also a "Skip" button.
   - Notifications: world map, a "Sister" pin with a "Sending SOS" label and red rings. Title "Be there when your family needs you". The SOS preview frame (24044:79354) is the same map and pin with no panel and no top bar.
   - Location: city map A, a "You" pin (red pin picture) in a grey ring. Title "Your location looks a little off".
   - Motion & fitness: city map B, a car with an "In a vehicle" label. Title "Share how you’re getting around".
   - Background location: city map B with the "You" pin. Title "Stay connected, even when the app is closed". Location / Map preview (24044:79550) is this map and pin alone.
   - The "System permission prompt" frames are the same screens dimmed, with an iOS alert: title, message, and two buttons side by side (Don't Allow / Allow) or three stacked (Allow While Using App / Allow Once / Don't Allow). Needs a system-alert component.
   - Exports of a child node come with whatever lies behind it, and the frames' own status bar is in every full export, so the maps must be built from the raw map picture plus separately made pins, not from frame exports.
2. Plain screens: App tracking ("Help more families find KinSense", centred title and text, a picture, Continue) and Phone activity ("Share that you’re up and about" with a switch beside the title, text, a picture above, Continue).
