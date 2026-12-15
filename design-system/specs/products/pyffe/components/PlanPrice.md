# PlanPrice

Figma: `price (plan card .header)` in Pyffe `PBk4F1PFus8LNKwIQgOMdf` (component key not in the manifest)
Status: draft
Measured on: Pyffe only, the paywall's plan card. Monthly (`subscription/paywall@monthly`, `7863:155851`, 2026-12-14) and Annual (`subscription/paywall@annual`, `7863:159287`, 2026-12-14), with the price a month, the old price and the save chip on Annual only. All on iOS screens.

## What it is

The price block on a plan card on the paywall: the price, under it the price a month and the old price struck through, and a "SAVE" chip at the top right. vibeDesignTool calls the product KinShield; it is Pyffe here.

Use it inside the plan card (a SingleCard), under the plan's name and note. For a price shown as plain text elsewhere, use a text style and no component.

## Props

| Prop | Type | Values | Default | Figma property |
|---|---|---|---|---|
| price | text | | empty | not read |
| perMonth | text | | none | not read |
| was | text | | none | not read |
| save | text | | none | not read |

`was` is the old price, drawn struck through. `save` is the chip's text, such as "SAVE 40%". An empty value draws nothing.

Emits: none.

Products may change: None (the manifest lists no overridable keys).

Placement: in the plan card, after the plan's name and note, full width of the card.

## Anatomy and values

Two parts side by side, aligned to the top, at least 16 apart: the price column at the start, the chip at the end.

- **Price**: `subheading-m` medium, `sem.text.primary`, one line, cut with "…" when too long.
- **Second row**: 4 under the price, only when `perMonth` or `was` is given. Its parts are 4 apart, each on one line and never cut:
  - `perMonth` in `caption-m` regular, `sem.text.tertiary`.
  - `was` in `caption-m` regular, `sem.text.tertiary`, struck through.
- **Save chip**: only when `save` is given. At the top right.
  - Fill `sem.surface.brand`, corners `radius.6`.
  - 4 above and below, 8 at the sides.
  - The text in `hint-l` semibold, `sem.text.primary-ist`, one line. The chip is 22 high.

No fill, edge or padding of its own: the plan card gives those.

## States

- **Price only**: the monthly plan. One line, no chip.
- **Price, price a month, old price and chip**: the annual plan.

The paywall's plan tabs (Monthly, Annual) switch between the two by changing the data, not the component.

## Not measured yet

Do not draw these from a guess. Say they are missing.

- Figma's property names (the manifest names only the layer, `price (plan card .header)`) and the component key.
- A price too long for the row next to the chip (the Player cuts the price with "…").
- A chip without the second row, or the second row without a chip.
- The colour of the strike-through line (the Player draws it in the text's colour).
- Android. Every PlanPrice is on an iOS paywall.
- Dark mode. Pyffe has no dark design; the tokens' dark values were not compared with anything.

## Examples

The annual plan. Pyffe `subscription/paywall@annual`, Figma `7863:159287`:

```
SingleCard
  column 4 apart:
    text body-l medium sem.text.primary "Standard plan"
    text caption-m sem.text.tertiary "Complete protection for one family, with more devices and advanced features."
  PlanPrice price="$57.99/year" perMonth="~$4.99/month" was="$95.99/year" save="SAVE 40%"
  action: column 16 apart, full width
    Button type=Primary size=L "Get Standard" fullWidth
    Button type=Secondary size=L "Compare features" fullWidth
```

The monthly plan. Pyffe `subscription/paywall@monthly`, Figma `7863:155851`: the same card with `PlanPrice price="$7.99/month"` and nothing else.

## Source

- **Code:** `player/Player/Player/Spike/KinShield.swift`: `KSPlanPrice`. How the props reach it: `KinShieldNode`, case `"PlanPrice"`.
- **Manifest:** `design-system/products/kinshield/components/PlanPrice.json`.
- **Screens:** 18 PlanPrices on 18 paywall screens in `subscription/`. 3 show all four parts (annual, restoring, restore-failed); 15 show the price only.
- **Platforms:** the manifest lists iOS only. All 18 uses are on iOS screens; none of Pyffe's 14 Android screens has a paywall.

Where these disagree with this spec:
- The two-plan paywall (`subscription/paywall@two-plans`, `7863:157794`) writes empty `perMonth`, `was` and `save`. Empty text draws nothing, so it is the price-only state.
- `docs/kinshield-plan.md` says the two-plan state is not built. It is now (built 2026-12-15); the note is stale.
