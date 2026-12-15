# KinSense

The product layer of KinSense 2.0 on the Headless design system: what the product is, its look, its own component, its values for core components, and a catalogue of every screen built so far.

This replaces the KinSense 1 layer of headless-design-system: the blue KinSense with 18 patterns (MapCanvas, MemberRow, FamilySheetHeader and others) from KinSense-App `o2bnGtVcSTu3zZLfr2hY5t`. Those patterns are retired. Prompts that name them need rewriting with the parts below.

## The product

**KinSense is a family reassurance app. It answers "Is my person okay right now?" in under 30 seconds, then gets out of the way.** It is built on location, places and activity, but it is designed for calm, not for watching. In the app's screens and copy the product is called **Strazee** ("Join my family on Strazee").

- **For the person in the middle:** an adult who cares in both directions, for a child and for an elderly parent. Everyone looked after is also a user, on their own phone. It is not a parental-control product.
- **Families:** create or join several families with a 24-hour invite code. Dependents can join without an account.
- **Places:** saved places such as Home, Work and School, with arrive and leave notifications.
- **Member status:** where each person is, plus activity (walking, driving, at home, using the phone) combined with weather. Free plans see place only; activity is Pro.
- **Risk notifications (Pro):** leaving early or late, or arriving late, compared with the person's usual pattern.
- **Small acts of care:** one-tap reactions (Miss you, Love you) and a pre-written check-in.
- **Plans:** Free and Pro (Care and Protect in the designs). A plan belongs to a family, not to a person.

What it stands for, and what the copy must follow:
- "Protected. Not Profiled." No ads, no data resale, no stored location history.
- "Cared for. Not Watched." A human tone, with no surveillance language.
- Person before data. Lead with faces and one short line; numbers and detail are one tap away.
- Each person controls their own sharing.
- Success means fewer, shorter sessions: no streaks, scores or nudges.
- The phone isn't the person. When the data is stale, the copy says so.

## Files

| What | Where |
|---|---|
| Figma | KinSense 2.0 `9bZr7WmE3EjEGAye9R6ZdU`. Components: Headless DS `HopREkS8bhWTD5FZ9OH0cj` |
| Tokens | `specs/tokens/kinsense-light.json` (Strazee brand, with KinSense's overrides). There is no dark design |
| Pattern | [MapPin](components/MapPin.md), a person's pin on the map. Everything else on KinSense's screens is a core component |
| Values for core components | `overrides.md` here |
| Screens | `screens.md` here: 273 states, grouped by folder (family, home, onboarding, places, pricing, settings). They have no titles yet, so each is listed by its file name |
| Pictures | `assets/`: illustrations, onboarding pictures, plan patterns, sample photos and maps; KinSense's own icons in `assets/icons/` |

## Look

- **Brand:** Strazee lime. `sem.surface.brand` is `#b4e544` (`color.brand.400`), and `color.brand.500` is `#91bf35`. Near-black ink, `#070806`.
- **Fonts:** Brygada 1918 for headings, Hanken Grotesk for everything else. Headings m and s use -1% letter spacing, the others -2%.
- **Screens:** mostly a map with a sheet over it (home, places), or plain white pages with a top bar (NavTop).
- **Cards:** most KinSense cards set radius 16 with a thin edge on the screen itself, not the core Card's 12. See the Card spec's notes.
- **Buttons:** large buttons usually set radius 16 on the screen, and the brand green fill is set by hand on many of them. See the Button spec's notes.
- **Icons:** the Headless library plus KinSense's own (`icon/24/*`, weather, activity). KinSense icons keep their Figma colours.

KinSense's values were the first ones the core specs were measured on, so several core defaults are KinSense's. Each core spec says which. When KinSense and a core spec disagree, KinSense's screens (in `screens.md`) show what KinSense uses.

## Composing a screen

1. Find the screen, or the nearest one, in `screens.md`. Its "Built from" line is the recipe.
2. Read the spec of each part: MapPin here, the rest in `specs/components/`.
3. Use the copy from the catalogue unless the request gives other copy. Follow the copy standard above.
