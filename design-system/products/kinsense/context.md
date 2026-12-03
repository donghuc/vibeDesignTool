# KinSense — what it is

A one-page brief. Sources: `KINSENSE-DESIGN-MASTER.md` (v1.17), `Family-Care-Product-Brief.md`, `product-x-review.md`, `ux_strategy.md`. Written 3 Dec 2026.

---

## In one line

**KinSense is a family reassurance app. It answers "Is my person okay right now?" in under 30 seconds, then gets out of the way.**

It is a family safety product built on location, places and activity, but it is designed for calm, not for watching. Emergency features exist to make the calm believable. They are not the product's identity.

## Names

The same product appears under several names in our files:

| Name | Where it's used |
|---|---|
| **KinSense** | The original app and company docs. Apple removed it after banning the developer account. |
| **Product X** | Working name for the rebuild (Confluence KUD 1574469637). |
| **Strazee** | Brand used in the current Figma file ("Strazee app 1.0") and in prototype copy ("Join my family on Strazee"). |
| **Kudo** | Xcode project, target and display name of the iOS prototype. |

**Open:** which name ships. This brief says "KinSense" for the product as a whole.

## Who it's for

- **Primary user: the person in the middle.** An adult who cares in both directions: for a child and for an elderly parent, often at the same time.
- **Reference journey: John, 40.** He has a wife (Sami), an 18-year-old daughter (Daisy) and a mother who lives in another city. He belongs to two families, "Our home" and "Mom's".
- **Everyone looked after is also a user.** Each person installs the app on their own phone and sees what they share. Minors are in scope, but KinSense is **not a parental-control product**.

## What it does (November rebuild scope)

| Area | What the user gets |
|---|---|
| **Families** | Create or join several families with a 24-hour invite code. Dependents can join without an account. |
| **Places** | Saved places such as Home, Work and School, with arrive and leave notifications. |
| **Member status** | Where each person is, plus activity (walking, driving, at home, using phone) combined with weather. Free users see place only. Activity is Pro. |
| **Risk notifications (Pro)** | Routine safety: leaving early, leaving late or arriving late, compared with the person's usual pattern. |
| **Small acts of care** | One-tap reactions (Miss you, Love you) and a pre-written check-in when something is worth a look. |

**Not in v1:** Fall & Crash detection, SOS, Pause sharing, Health, air quality. Fall detection needs a watch (Apple Watch or Garmin), and not every user has one.

**Business model:** freemium. Free costs $0 and Pro costs $2.99 a month (company doc, Mar 2026). A plan belongs to a family, not to a person.

## What it stands for

- **"Protected. Not Profiled."** The four pillars are Protected, Private, Secured and Controlled. There are no ads, no data resale and no stored location history.
- **"Cared for. Not Watched."** This is the copy standard: a human tone, with no surveillance language.
- **Person before data.** Lead with faces and one short line. Numbers and detail are one tap away, but freshness and source must always be reachable.
- **Each person controls their own sharing.** No adult has authority over another adult's data.
- **Success means fewer, shorter sessions.** There are no streaks, scores or "you haven't checked on Mom" nudges.

## Known tensions

- **Scope vs. principles.** The November scope keeps three things that conflict with the locked principles: the "Are they safe?" label, an alert when someone changes their location permission, and removing Pause sharing. These are described in `product-x-review.md`.
- **Routine safety** runs under a stated exception to "no behavioural profiling". Members can't turn it off.
- **The phone isn't the person.** The app knows where the phone is, not where the person is. Copy has to say so when data is stale.

## Status

- **Timeline in the Product X plan:** iOS was planned to ship on 13 Nov 2026. Android comes later, with migration for current KinSense users. I haven't checked whether iOS actually shipped on that date.
- **Prototype:** native iOS (`AIxXCode/`, SwiftUI with Mapbox) and Android (`android/`).
