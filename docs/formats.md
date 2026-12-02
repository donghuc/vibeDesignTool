# vibeDesignTool: file formats

Draft examples of the four file types that form the contract. Component names and props are illustrative; the real schemas are written in task F-1.

## 1. Product file

```json
{
  "product": "kinsense",
  "extends": ["foundation", "headless"],
  "platforms": ["ios"],
  "figma": {
    "designSystem": "HopREkS8bhWTD5FZ9OH0cj",
    "assets": "nZ1yLRrn017WvCj56nrwy4",
    "screens": "9bZr7WmE3EjEGAye9R6ZdU"
  },
  "tokens": [
    "primitive.json",
    "brand/strazee-brand-tokens.json",
    "color-mode.json",
    "component.json"
  ],
  "overrides": [
    "products/kinsense/overrides/strazee-override.json",
    "products/kinsense/overrides/components.json"
  ],
  "icons": ["systems/headless/icons", "products/kinsense/icons"]
}
```

Later files in `tokens` win. Later entries in `icons` win. `tokens` lists design system files, which are locked. `overrides` lists the product's own files, kept in the product's folder and applied on top. `strazee-override.json` is delivered in the token repo but belongs to KinSense, so sync places it here.

Example of a product override (same component, different values):

```json
{
  "component": {
    "button": { "unit": { "l": { "padding-left": "20px", "padding-right": "20px" } } }
  }
}
```

## 2. Component manifest entry

```json
{
  "name": "MemberCard",
  "product": "kinsense",
  "platforms": ["ios"],
  "status": "verified",
  "owner": "designops",
  "figma": { "node": "1234:5678", "name": "ds-member-card" },
  "tokens": "component.member-card",
  "description": "A family member with avatar, name and current status.",
  "props": {
    "name":        { "type": "text", "required": true },
    "status":      { "type": "text" },
    "avatar":      { "type": "image" },
    "badge":       { "type": "enum", "values": ["none", "safe", "alert"], "default": "none" },
    "dismissible": { "type": "boolean", "default": false }
  },
  "slots": { "trailing": { "accepts": ["IconButton"] } },
  "events": ["tap", "dismiss"]
}
```

Prop types: text, number, boolean, enum, icon, image, token.

## 3. Screen file

```json
{
  "schema": 1,
  "screen": "home/map-view",
  "state": "caregiver.location-off",
  "product": "kinsense",
  "platform": "ios",
  "mode": "system",
  "source": { "figma": "27673:113341", "pulledFrom": "library@2026-12-02" },

  "data": {
    "family": "The Samarins",
    "members": [
      { "name": "Mommy", "status": "Using the phone at work", "badge": "safe" },
      { "name": "Yulia Samarin", "status": "Location unavailable" }
    ]
  },

  "body": [
    { "id": "map", "use": "MapCanvas", "src": "map-hcmc" },
    { "id": "sheet", "use": "Sheet", "detent": "medium", "children": [
      { "id": "count", "use": "SectionHeading", "text": "{members.count} members" },
      { "id": "row", "use": "MemberCard", "each": "members",
        "name": "{item.name}", "status": "{item.status}", "badge": "{item.badge}",
        "on": { "tap": { "emit": "openMember" } } }
    ]}
  ]
}
```

- `mode` is `system` or `freestyle`.
- A value such as `"spacing.12"` is a token; a value such as `13` is a literal.
- In-screen actions: `present`, `dismiss`, `set`, `toggle`, `emit`.
- Each state of a screen is a complete file.

## 4. Flow file

```json
{
  "flow": "enable-location",
  "product": "kinsense",
  "start": "home/map-view@caregiver.location-off",
  "links": [
    { "from": "home/map-view@caregiver.location-off", "on": "openMember",
      "to": "home/member-detail@no-location", "transition": "push" }
  ]
}
```

Navigation lives here. A screen only emits named events; the flow decides where they go.
