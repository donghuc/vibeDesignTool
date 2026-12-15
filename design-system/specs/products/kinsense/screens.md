# KinSense: screens

Every screen state built in vibeDesignTool for KinSense, 273 in all, grouped by flow. Generated from the screen files by `tools/specs/screens-catalogue.py kinsense`; do not edit by hand.

Each entry gives the screen's name in vibeDesignTool, its Figma frame (in file `9bZr7WmE3EjEGAye9R6ZdU` unless noted), what it is, the components it is built from (outermost first, `[…]` holds what is inside, `×n` repeats), and the copy on it. Use it to find the screen a request means and the parts to build it from. Component specs: `components/` here and the core `specs/components/`.

## Family

### family / create-family · creating

`family/create-family@creating` · Figma `25917:117714`

After Continue: the loading box. The ring is drawn still.

Built from: NavTop, InputInline, Button, Modal

Copy: "Name your family" · "e.g. Smith family" · "The Hemingways" · "Continue"

### family / create-family · invite-members

`family/create-family@invite-members` · Figma `25917:117731`

The family exists: its code to share. Own layout.

Built from: Button, NavTop, InputInline, Button, Snackbar

Copy: "Continue" · "Invite people to The Hemingways" · "Share this code so others can join your family. This code is valid for 24 hours." · "L H T 1 2 8" · "Share code" · "Family created"

### family / create-family · name-empty

`family/create-family@name-empty` · Figma `25917:117694`

Create a family from the switcher: name it. The layout of three states lives here; it is the layout of onboarding/set-name. Built 2026-12-08.

Built from: Image system/keyboard-alphabetic-light, NavTop, InputInline, Button

Copy: "Name your family" · "e.g. Smith family" · "Continue"

### family / create-family · name-entered

`family/create-family@name-entered` · Figma `25917:117704`

A name typed.

Built from: Image system/keyboard-alphabetic-light, NavTop, InputInline, Button

Copy: "Name your family" · "e.g. Smith family" · "The Hemingways" · "Continue"

### family / family-details · 2-members

`family/family-details@2-members` · Figma `25944:138606`

Two members, seen by a member who is not the owner. The layout lives here. Built 2026-12-08.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar], ListItem [Avatar, Icon]], Card [SectionTitle, Image illustration/rollerblading, Button]

Copy: "Upgrade" · "Farmers family" · "2 members" · "Tenacious horsey" · "Nonchalant bear" · "Owner" · "Routine safety" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know."

### family / family-details · 3-members

`family/family-details@3-members` · Figma `25944:139075`

Three members, seen by a member who is not the owner. The layout lives here.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon], ListItem [Avatar], ListItem [Avatar, Icon]], Card [SectionTitle, Image illustration/rollerblading, Button]

Copy: "Upgrade" · "Farmers family" · "3 members" · "Funny coyote" · "Tenacious horsey" · "Nonchalant bear" · "Owner" · "Routine safety" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know."

### family / family-details · 4-members

`family/family-details@4-members` · Figma `25835:25909`

Family details / 4 members, rebuilt whole on 2026-12-04. The first card has radius 12 (the library value) and the second 16 in Figma; both carry shadow/center/400.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon] ×2, ListItem [Avatar], ListItem [Avatar, Icon]], Card [SectionTitle, Image illustration/rollerblading, Button]

Copy: "Upgrade" · "Farmers family" · "4 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Nonchalant bear" · "Owner" · "Routine safety" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know."

### family / family-details · 6-members

`family/family-details@6-members` · Figma `25938:134850`

The 6-member Family details that sits under Figma's Nickname updated, Edit nickname and Remove member frames: two icons at the end of each row, a name on two lines, and Show less. Built 2026-12-04.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×5, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button]

Copy: "Upgrade" · "Farmers family" · "6 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Angry hawk" · "Joyful reindeer der Valhalla" · "Nonchalant bear" · "Owner" · "Show less" · "Routine safety" …

### family / family-details · actions-menu

`family/family-details@actions-menu` · Figma `25935:128486`

Family details / Actions menu: a Modal sheet with two tiles and a row. In Figma the tiles are frames named ds-grid-item and the row a frame named ds-list-item, detached from the library; here they are built from basic elements with the same measurements. The screen underneath is the 6-member Family details. Built 2026-12-04.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×5, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button], Sheet [Icon, Icon, Icon]

Copy: "Upgrade" · "Farmers family" · "6 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Angry hawk" · "Joyful reindeer der Valhalla" · "Nonchalant bear" · "Owner" · "Show less" · "Routine safety" …

### family / family-details · care-actions-menu

`family/family-details@care-actions-menu` · Figma `27599:154555`

The actions menu of a family with a plan: it has a row to view the plan.

Built from: Image pattern/family-care, NavTop [Badge, Button], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×3], Card [SectionTitle, Image illustration/rollerblading], Sheet [Icon, Icon, Icon, Icon]

Copy: "CARE" · "The farmers family" · "3 members" · "Daddy" · "Routine safety" · "Activated" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know." · "Invite members" · "Edit family name" · "View your plan" · "Leave this family"

### family / family-details · care-active

`family/family-details@care-active` · Figma `27228:152746`

A family with the Care plan: the plan's badge in the top bar, a pattern behind the content, routine safety activated. The layout of Family details with a plan lives here (from the Pricing page). Built 2026-12-07. The pattern is a picture made from Figma's pattern frame, laid out centred; its exact place in Figma was not matched.

Built from: Image pattern/family-care, NavTop [Badge, Button], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×3], Card [SectionTitle, Image illustration/rollerblading]

Copy: "CARE" · "The farmers family" · "3 members" · "Daddy" · "Routine safety" · "Activated" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know."

### family / family-details · edit-family-name-edited

`family/family-details@edit-family-name-edited` · Figma `25935:130613`

Edit family name: a new name typed.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×5, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button], Modal [InputInline, Button ×2]

Copy: "Upgrade" · "Farmers family" · "6 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Grumpy hawk" · "Joyful reindeer der Valhalla" · "Nonchalant bear" · "Owner" · "Show less" · "Routine safety" …

### family / family-details · edit-family-name-empty

`family/family-details@edit-family-name-empty` · Figma `25935:129954`

Edit family name: cleared. Save is off.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×5, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button], Modal [InputInline, Button ×2]

Copy: "Upgrade" · "Farmers family" · "6 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Grumpy hawk" · "Joyful reindeer der Valhalla" · "Nonchalant bear" · "Owner" · "Show less" · "Routine safety" …

### family / family-details · edit-family-name

`family/family-details@edit-family-name` · Figma `25935:129129`

Edit family name: the name as it is.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×5, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button], Modal [InputInline, Button ×2]

Copy: "Upgrade" · "Farmers family" · "6 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Grumpy hawk" · "Joyful reindeer der Valhalla" · "Nonchalant bear" · "Owner" · "Show less" · "Routine safety" …

### family / family-details · edit-nickname-edited

`family/family-details@edit-nickname-edited` · Figma `25938:134249`

Edit nickname: a new nickname typed.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×5, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button], Modal [InputInline, Button ×2]

Copy: "Upgrade" · "Farmers family" · "6 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Grumpy hawk" · "Joyful reindeer der Valhalla" · "Nonchalant bear" · "Owner" · "Show less" · "Routine safety" …

### family / family-details · edit-nickname-empty

`family/family-details@edit-nickname-empty` · Figma `25938:133658`

Edit nickname: cleared. Save is off.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×5, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button], Modal [InputInline, Button ×2]

Copy: "Upgrade" · "Farmers family" · "6 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Grumpy hawk" · "Joyful reindeer der Valhalla" · "Nonchalant bear" · "Owner" · "Show less" · "Routine safety" …

### family / family-details · edit-nickname

`family/family-details@edit-nickname` · Figma `25938:133119`

Edit nickname / Current value: a Dialog modal holding an inline input, over the keyboard. The screen underneath is the 6-member Family details.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×5, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button], Modal [InputInline, Button ×2]

Copy: "Upgrade" · "Farmers family" · "6 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Grumpy hawk" · "Joyful reindeer der Valhalla" · "Nonchalant bear" · "Owner" · "Show less" · "Routine safety" …

### family / family-details · leave-confirm

`family/family-details@leave-confirm` · Figma `27641:77036`

Leaving a family, last confirmation.

Built from: Image pattern/family-care, NavTop [Badge, Button], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×3], Card [SectionTitle, Image illustration/rollerblading], Modal [Button ×2]

Copy: "CARE" · "The farmers family" · "3 members" · "Daddy" · "Routine safety" · "Activated" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know." · "Are you sure you want to leave The farmers family?" · "Cancel" · "Leave"

### family / family-details · leave-paying

`family/family-details@leave-paying` · Figma `27641:76454`

The purchaser is leaving: a sheet says the subscription goes on. Figma shows {family_name}; filled with sample content.

Built from: Image pattern/family-care, NavTop [Badge, Button], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×3], Card [SectionTitle, Image illustration/rollerblading], Sheet [Button]

Copy: "CARE" · "The farmers family" · "3 members" · "Daddy" · "Routine safety" · "Activated" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know." · "You’re paying for The Farmers" · "You’re about to leave The farmers family. Leaving won’t cancel your subscription. If you no longer need this plan, you can cancel it anytime from Settings." · "Leave family"

### family / family-details · member-actions

`family/family-details@member-actions` · Figma `25944:135500`

The actions for one member, after a tap on the dots in their row.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×5, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button], Sheet [Icon]

Copy: "Upgrade" · "Farmers family" · "6 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Grumpy hawk" · "Joyful reindeer der Valhalla" · "Nonchalant bear" · "Owner" · "Show less" · "Routine safety" …

### family / family-details · member-removed

`family/family-details@member-removed` · Figma `25944:137162`

After a member was removed: five members and a message. The layout lives here.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×4, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button], Snackbar

Copy: "Upgrade" · "Farmers family" · "5 members" · "Funny coyote" · "Tenacious horsey" · "Grumpy hawk" · "Joyful reindeer der Valhalla" · "Nonchalant bear" · "Owner" · "Show less" · "Routine safety" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know." …

### family / family-details · members-collapsed

`family/family-details@members-collapsed` · Figma `25824:7484`

Six members with the list folded: the first four and Show all. The layout lives here. Figma also has this scrolled (25944:139914).

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×4, Button], Card [SectionTitle, Image illustration/rollerblading, Button]

Copy: "Upgrade" · "Farmers family" · "6 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Grumpy hawk" · "Show all" · "Routine safety" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know."

### family / family-details · name-updated

`family/family-details@name-updated` · Figma `25935:128000`

After the family name was saved.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×5, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button], Snackbar

Copy: "Upgrade" · "Farmers family" · "6 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Grumpy hawk" · "Joyful reindeer der Valhalla" · "Nonchalant bear" · "Owner" · "Show less" · "Routine safety" …

### family / family-details · nickname-updated

`family/family-details@nickname-updated` · Figma `25938:134850`

Family details / Nickname updated: a snackbar. The screen underneath is the 6-member Family details.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×5, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button], Snackbar

Copy: "Upgrade" · "Farmers family" · "6 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Angry hawk" · "Joyful reindeer der Valhalla" · "Nonchalant bear" · "Owner" · "Show less" · "Routine safety" …

### family / family-details · owner-only-invite

`family/family-details@owner-only-invite` · Figma `25988:86445`

Family details / Owner only with the invite sheet open: a Modal sheet with a header, the invite code, a note and a Share code button. Built 2026-12-04.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button], Sheet [InputInline, Button]

Copy: "Upgrade" · "Farmers family" · "1 member" · "Nonchalant bear" · "Owner" · "Invite members" · "Routine safety" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know." · "Invite people to Farmers family" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code"

### family / family-details · owner-only

`family/family-details@owner-only` · Figma `25988:86445`

The screen under Figma's Family details / Owner only: one member and an Invite members button. Built 2026-12-04. The member's name was not read; the owner from the other states is used.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button]

Copy: "Upgrade" · "Farmers family" · "1 member" · "Nonchalant bear" · "Owner" · "Invite members" · "Routine safety" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know."

### family / family-details · plan-limit

`family/family-details@plan-limit` · Figma `27725:72358`

Upgrade tapped while the account already has the most plans it can have. Over the family on the Free plan (the 4-members layout).

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon] ×2, ListItem [Avatar], ListItem [Avatar, Icon]], Card [SectionTitle, Image illustration/rollerblading, Button], Modal [Button]

Copy: "Upgrade" · "Farmers family" · "4 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Nonchalant bear" · "Owner" · "Routine safety" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know." · "You can't purchase another plan right now" · "You already have the maximum number of active family plans. We're working to support more plans in the future." …

### family / family-details · plan-member-care

`family/family-details@plan-member-care` · Figma `27599:155323`

Plan details as another member sees them.

Built from: Image pattern/family-care, NavTop [Badge, Button], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×3], Card [SectionTitle, Image illustration/rollerblading], Sheet [Image illustration/plan-care-clear, Card [Icon, Icon, Icon], Button]

Copy: "CARE" · "The farmers family" · "3 members" · "Daddy" · "Routine safety" · "Activated" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know." · "Care plan for The Farmers" · "Renews on 25 Dec 2027" · "Smart arrival & departure notifications for up to 5 saved places" · "Routine safety alerts for off-routine events" · "Advanced activity status for family members" …

### family / family-details · plan-member-protect

`family/family-details@plan-member-protect` · Figma `27641:74479`

Plan details, other member, Protect.

Built from: Image pattern/family-protect, NavTop [Badge, Button], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×3], Card [SectionTitle, Image illustration/rollerblading], Sheet [Image illustration/plan-protect-clear, Card [Icon, Icon, Icon], Button]

Copy: "PROTECT" · "The farmers family" · "3 members" · "Daddy" · "Routine safety" · "Activated" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know." · "Protect plan for The Farmers" · "Renews on 25 Dec 2027" · "Smart arrival & departure notifications for unlimited saved places" · "Routine safety alerts for off-routine events" · "Advanced activity status for family members" …

### family / family-details · plan-purchaser-care

`family/family-details@plan-purchaser-care` · Figma `27599:162155`

Plan details as the purchaser sees them. The subtitle is Figma's text.

Built from: Image pattern/family-care, NavTop [Badge, Button], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×3], Card [SectionTitle, Image illustration/rollerblading], Sheet [Image illustration/plan-care-clear, Card [Icon, Icon, Icon], Button]

Copy: "CARE" · "The farmers family" · "3 members" · "Daddy" · "Routine safety" · "Activated" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know." · "Care plan for The Farmers" · "KinSense Care Monthly 1 • Renews on 25 Dec 2027" · "Smart arrival & departure notifications for up to 5 saved places" · "Routine safety alerts for off-routine events" · "Advanced activity status for family members" …

### family / family-details · plan-purchaser-protect

`family/family-details@plan-purchaser-protect` · Figma `27641:74471`

Plan details, purchaser, Protect. Figma's subtitle reads "KinSense Care Monthly 1" here too, which looks like a slip; written with Protect.

Built from: Image pattern/family-protect, NavTop [Badge, Button], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×3], Card [SectionTitle, Image illustration/rollerblading], Sheet [Image illustration/plan-protect-clear, Card [Icon, Icon, Icon], Button]

Copy: "PROTECT" · "The farmers family" · "3 members" · "Daddy" · "Routine safety" · "Activated" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know." · "Protect plan for The Farmers" · "KinSense Protect Monthly 1 • Renews on 25 Dec 2027" · "Smart arrival & departure notifications for unlimited saved places" · "Routine safety alerts for off-routine events" · "Advanced activity status for family members" …

### family / family-details · protect-active-notifications-off

`family/family-details@protect-active-notifications-off` · Figma `27599:165698`

A family with the Protect plan while notifications are off: a prompt under the routine safety text. Figma's frame is 972 high; the screen scrolls.

Built from: Image pattern/family-protect, NavTop [Badge, Button], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×3], Card [SectionTitle, Image illustration/rollerblading, Card [Button]]

Copy: "PROTECT" · "The farmers family" · "3 members" · "Daddy" · "Routine safety" · "Activated" · "When a family member arrives at or leaves a saved place at an unusual time, we’ll let everyone know." · "Turn on notifications to receive alerts" · "Turn on"

### family / family-details · remove-member

`family/family-details@remove-member` · Figma `25944:136168`

Remove member / Confirmation: a Dialog-Simple modal. The screen underneath is the 6-member Family details.

Built from: NavTop [Button ×2], Card [SectionTitle, ListItem [Avatar, Icon ×2] ×5, ListItem [Avatar], Button], Card [SectionTitle, Image illustration/rollerblading, Button], Modal [Button ×2]

Copy: "Upgrade" · "Farmers family" · "6 members" · "Leisure hen" · "Funny coyote" · "Tenacious horsey" · "Grumpy hawk" · "Joyful reindeer der Valhalla" · "Nonchalant bear" · "Owner" · "Show less" · "Routine safety" …

### family / family-ready · left-previous

`family/family-ready@left-previous` · Figma `26549:106307`

After leaving the last family: a new, empty one. Built 2026-12-08.

Built from: Button, Image illustration/family-new-home, NavTop

Copy: "Continue" · "Your family is ready" · "You’ve left your previous family." · "This one is ready for you—invite people or join another family."

### family / family-ready · removed-from-previous

`family/family-ready@removed-from-previous` · Figma `26549:106204`

After being removed from the last family: a new, empty one.

Built from: Button, Image illustration/family-new-home, NavTop

Copy: "Continue" · "Your family is ready" · "You’re no longer in your previous family." · "This one is ready for you—invite people or join another family."

### family / family-switcher · actions-menu

`family/family-switcher@actions-menu` · Figma `25917:117420`

The menu of the switcher: create a family or join one.

Built from: NavTop [Button], Card [Icon, Avatar ×3], Card [Avatar ×4] ×3, Card [Avatar], Sheet [Icon, Icon]

Copy: "The Samarins ❤️" · "3 members • 12 places" · "Farmers family" · "4 members" · "5 members" · "1 member" · "Create a family" · "Join a family"

### family / family-switcher · care-selected

`family/family-switcher@care-selected` · Figma `27618:10178`

The family switcher with the Care family chosen. The layout lives here. Built 2026-12-07. The chosen card carries a pattern picture; the avatars overlap by 8. The Medicis' avatars are cut from Figma's picture.

Built from: NavTop, Card [Badge, Icon, Avatar ×3], Card [Badge, Avatar ×4], Card [Avatar ×4], Card [Icon] ×2

Copy: "CARE" · "The Samarins ❤️" · "3 members • 12 places" · "PROTECT" · "Farmers family" · "4 members" · "The Medicis" · "Create a family" · "Join a family"

### family / family-switcher · content-variations

`family/family-switcher@content-variations` · Figma `25873:110808`

Long name, one member, more members than fit. Figma shows it scrolled. Own layout.

Built from: NavTop [Button], Card [Icon, Avatar ×3], Card [Avatar ×4], Card [Avatar], Card [Avatar ×4]

Copy: "The Samarins ❤️" · "3 members • 12 places" · "The Medicis ft. the Auditores <3" · "4 members" · "Farmers family" · "1 member" · "6 members"

### family / family-switcher · default

`family/family-switcher@default` · Figma `25525:91293`

The family switcher without plans: two families and the two tiles. The layout lives here. Built 2026-12-08.

Built from: NavTop, Card [Icon, Avatar ×3], Card [Avatar ×4], Card [Icon] ×2

Copy: "The Samarins ❤️" · "3 members • 12 places" · "Farmers family" · "4 members" · "Create a family" · "Join a family"

### family / family-switcher · many-families

`family/family-switcher@many-families` · Figma `26270:242711`

Five families, with create and join moved into the menu at the top. Figma shows it scrolled. The layout lives here.

Built from: NavTop [Button], Card [Icon, Avatar ×3], Card [Avatar ×4] ×3, Card [Avatar]

Copy: "The Samarins ❤️" · "3 members • 12 places" · "Farmers family" · "4 members" · "5 members" · "1 member"

### family / family-switcher · protect-selected

`family/family-switcher@protect-selected` · Figma `27648:98227`

The Protect family chosen: it comes first.

Built from: NavTop, Card [Badge, Icon, Avatar ×4], Card [Badge, Avatar ×3], Card [Avatar ×4], Card [Icon] ×2

Copy: "PROTECT" · "Farmers family" · "4 members" · "CARE" · "The Samarins ❤️" · "3 members • 12 places" · "The Medicis" · "Create a family" · "Join a family"

### family / family-switcher · switching

`family/family-switcher@switching` · Figma `25938:132172`

After a tap on another family: the loading box. The ring is drawn still.

Built from: NavTop, Card [Icon, Avatar ×3], Card [Avatar ×4], Card [Icon] ×2, Modal

Copy: "The Samarins ❤️" · "3 members • 12 places" · "Farmers family" · "4 members" · "Create a family" · "Join a family"

### family / family-switcher · upgrade-reminder-no-trial

`family/family-switcher@upgrade-reminder-no-trial` · Figma `27659:107607`

The same reminder without a trial.

Built from: NavTop, Card [Badge, Icon, Avatar ×4], Card [Badge, Avatar ×3], Card [Avatar ×4], Card [Icon] ×2, Sheet [Image illustration/upgrade-shield, Button]

Copy: "PROTECT" · "Farmers family" · "4 members" · "CARE" · "The Samarins ❤️" · "3 members • 12 places" · "The Medicis" · "Create a family" · "Join a family" · "Unlock more protection for The Medicis" · "Upgrade to KinSense Care or Protect for smarter safety features and greater peace of mind." · "Upgrade now. Cancel anytime." …

### family / family-switcher · upgrade-reminder-trial

`family/family-switcher@upgrade-reminder-trial` · Figma `27659:107159`

A reminder to upgrade a family on the Free plan, with a free trial on offer. Figma shows {family_name}; filled with sample content.

Built from: NavTop, Card [Badge, Icon, Avatar ×4], Card [Badge, Avatar ×3], Card [Avatar ×4], Card [Icon] ×2, Sheet [Image illustration/upgrade-shield, Button]

Copy: "PROTECT" · "Farmers family" · "4 members" · "CARE" · "The Samarins ❤️" · "3 members • 12 places" · "The Medicis" · "Create a family" · "Join a family" · "Unlock more protection for The Medicis" · "Upgrade to KinSense Care or Protect for smarter safety features and greater peace of mind." · "Up to 30 days free. Cancel anytime." …

## Home

### home / map-view · activity.cycling

`home/map-view@activity.cycling` · Figma `24724:159233`

Cycling.

Built from: Image sample/map-river, MapPin ×2, AvatarLocation, Button ×3, Sheet [Button ×3, Card [Badge, Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "The Samarins" · "Upgrade" · "2 members" · "Safe" · "35° Partly cloudy" · "Mommy ❤️" · "Cycling at Home" · "Invite members" · "Places" · "Add home address"

### home / map-view · activity.phone

`home/map-view@activity.phone` · Figma `24724:158621`

Activity demos: the map with the sheet low and two members in one card; the first member's pin shows what she is doing. The layout of the five states lives here: the map layer of the caregiver map with this page's map picture, and the sheet of plan.free. Built 2026-12-08.

Built from: Image sample/map-river, MapPin ×2, AvatarLocation, Button ×3, Sheet [Button ×3, Card [Badge, Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "The Samarins" · "Upgrade" · "2 members" · "Safe" · "33° Clear sky" · "Mommy ❤️" · "At Home, using phone" · "Invite members" · "Places" · "Add home address"

### home / map-view · activity.running

`home/map-view@activity.running` · Figma `24724:160433`

Running.

Built from: Image sample/map-river, MapPin ×2, AvatarLocation, Button ×3, Sheet [Button ×3, Card [Badge, Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "The Samarins" · "Upgrade" · "2 members" · "Safe" · "35° Partly cloudy" · "Mommy ❤️" · "Running at Home" · "Invite members" · "Places" · "Add home address"

### home / map-view · activity.vehicle

`home/map-view@activity.vehicle` · Figma `24724:161014`

In a vehicle: the pin shows the speed instead of a picture.

Built from: Image sample/map-river, MapPin, Icon, MapPin, AvatarLocation, Button ×3, Sheet [Button ×3, Card [Badge, Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "25 km/h" · "The Samarins" · "Upgrade" · "2 members" · "Safe" · "35° Partly cloudy" · "Mommy ❤️" · "In a vehicle near Bason" · "Invite members" · "Places" · "Add home address"

### home / map-view · activity.walking

`home/map-view@activity.walking` · Figma `24724:159846`

Walking.

Built from: Image sample/map-river, MapPin ×2, AvatarLocation, Button ×3, Sheet [Button ×3, Card [Badge, Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "The Samarins" · "Upgrade" · "2 members" · "Safe" · "35° Partly cloudy" · "Mommy ❤️" · "Walking at Home" · "Invite members" · "Places" · "Add home address"

### home / map-view · caregiver.code-copied

`home/map-view@caregiver.code-copied` · Figma `24718:154406`

One member, no preview yet: a prompt to see one in place of the first card, and the message after the code was copied. Own layout, made from the Places one. Built 2026-12-08.

Built from: Image sample/map, Button ×3, Sheet [Card [Icon, Button], Card [ListItem [Avatar]], Card [InputInline], Card [Icon] ×3, Button ×3], Snackbar

Copy: "The Samarins" · "1 member" · "See how your family will appear here" · "See preview" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code" · "Places" · "Add home address" · "Upgrade" …

### home / map-view · caregiver.default

`home/map-view@caregiver.default` · Figma `27673:113341`

The whole screen. The status bar and the home indicator are drawn by iOS, not by the screen file.

Built from: Image sample/map, MapPin ×2, AvatarLocation, Button ×4, Sheet [Button ×3, Card [Badge, Icon, Button, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline]]

Copy: "The Samarins" · "Upgrade" · "1 member" · "Safe" · "35° Partly cloudy" · "Mommy ❤️" · "Using the phone at work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Invite members"

### home / map-view · caregiver.family-created

`home/map-view@caregiver.family-created` · Figma `25970:65505`

The map of a family that was just created: one member and the code to invite. Figma's name reads "The The Hemingways"; here without the slip.

Built from: Image sample/map, MapPin ×2, AvatarLocation, Button ×4, Sheet [Button ×3, Card [Badge, Icon, Button, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline]]

Copy: "The Hemingways" · "Upgrade" · "1 member" · "Safe" · "35° Partly cloudy" · "Mommy ❤️" · "Using the phone at work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Invite members"

### home / map-view · caregiver.feedback-sent

`home/map-view@caregiver.feedback-sent` · Figma `25011:88647`

Back on the map after feedback was sent from there.

Built from: Image sample/map, MapPin ×2, AvatarLocation, Button ×4, Sheet [Button ×3, Card [Badge, Icon, Button, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline]], Snackbar

Copy: "The Samarins" · "Upgrade" · "1 member" · "Safe" · "35° Partly cloudy" · "Mommy ❤️" · "Using the phone at work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Invite members" …

### home / map-view · caregiver.preview-tip

`home/map-view@caregiver.preview-tip` · Figma `25409:62742`

The map view with a preview tip pointing at the first member's card, over a scrim. The tooltip is as measured in Figma; the sheet underneath is the default state's, not the pulled-up one in Figma's frame, so the tip and the lit card sit where this state's card is (y 556), not at Figma's y 465. Built 2026-12-04.

Built from: Image sample/map, MapPin ×2, AvatarLocation, Button ×4, Sheet [Button ×3, Card [Badge, Icon, Button, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline]], Scrim, Card [Badge, Icon, Button, ListItem [Avatar]], Tooltip [Button]

Copy: "The Samarins" · "Upgrade" · "1 member" · "Safe" · "35° Partly cloudy" · "Mommy ❤️" · "Using the phone at work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Invite members" …

### home / map-view · family.joined

`home/map-view@family.joined` · Figma `25944:140684`

The map of a family that was just joined, with the notifications reminder.

Built from: Image sample/map, Button ×3, Sheet [Button ×3, Card [Icon, Button], Card [Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "The Samarins" · "Upgrade" · "Don’t miss what matters" · "Stay informed when your family needs you. Allow notifications to stay connected." · "Turn on notifications" · "3 members" · "Low" · "Daddy" · "In a vehicle" · "Invite members" · "Places" · "Add home address"

### home / map-view · family.left

`home/map-view@family.left` · Figma `25935:131462`

Back on the map of another family after leaving one.

Built from: Image sample/map, Button ×3, Sheet [Button ×3, Card [Icon, ListItem [Avatar], Button], Card [Icon] ×3], Snackbar

Copy: "The Samarins" · "Upgrade" · "3 members" · "Low" · "Daddy" · "In a vehicle" · "Invite members" · "Places" · "Add home address" · "You’ve left Farmers family"

### home / map-view · family.offline

`home/map-view@family.offline` · Figma `24751:169105`

No internet: a banner above the members.

Built from: Image sample/map, Button ×3, Sheet [Button ×3, Card, Card [Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "The Samarins" · "Upgrade" · "You're offline. We’ll update everyone’s safety once you’re back online." · "3 members" · "Low" · "Daddy" · "In a vehicle" · "Invite members" · "Places" · "Add home address"

### home / map-view · family.phone-activity-enabled

`home/map-view@family.phone-activity-enabled` · Figma `25017:89754`

After phone activity was turned on from the reminder.

Built from: Image sample/map, Button ×3, Sheet [Button ×3, Card [Icon, ListItem [Avatar], Button], Card [Icon] ×3], Snackbar

Copy: "The Samarins" · "Upgrade" · "3 members" · "Low" · "Daddy" · "In a vehicle" · "Invite members" · "Places" · "Add home address" · "Phone activity enabled"

### home / map-view · family.reminder-activity

`home/map-view@family.reminder-activity` · Figma `24751:172994`

Reminder: activity access is off.

Built from: Image sample/map, Button ×3, Sheet [Button ×3, Card [Icon, Button], Card [Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "The Samarins" · "Upgrade" · "Activity updates are off" · "Your family may miss important updates about what you’re doing. Turn it on to stay connected." · "Turn on activity access" · "3 members" · "Low" · "Daddy" · "In a vehicle" · "Invite members" · "Places" · "Add home address"

### home / map-view · family.reminder-live-location

`home/map-view@family.reminder-live-location` · Figma `24751:174851`

Reminder: live location is off.

Built from: Image sample/map, Button ×3, Sheet [Button ×3, Card [Icon, Button], Card [Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "The Samarins" · "Upgrade" · "Live location is off" · "Your family can’t follow your journey in real time. Turn it on to keep them reassured." · "Turn on live location" · "3 members" · "Low" · "Daddy" · "In a vehicle" · "Invite members" · "Places" · "Add home address"

### home / map-view · family.reminder-location

`home/map-view@family.reminder-location` · Figma `24751:174232`

Reminder: location is off.

Built from: Image sample/map, Button ×3, Sheet [Button ×3, Card [Icon, Button], Card [Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "The Samarins" · "Upgrade" · "Location is off" · "Your family won’t know if you’re okay right now. Turn it on to keep them reassured." · "Turn on location" · "3 members" · "Low" · "Daddy" · "In a vehicle" · "Invite members" · "Places" · "Add home address"

### home / map-view · family.reminder-notifications

`home/map-view@family.reminder-notifications` · Figma `24751:166775`

The family map with a reminder that notifications are off. Built 2026-12-08.

Built from: Image sample/map, Button ×3, Sheet [Button ×3, Card [Icon, Button], Card [Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "The Samarins" · "Upgrade" · "Don’t miss what matters" · "Stay informed when your family needs you. Allow notifications to stay connected." · "Turn on notifications" · "3 members" · "Low" · "Daddy" · "In a vehicle" · "Invite members" · "Places" · "Add home address"

### home / map-view · family.reminder-phone-activity

`home/map-view@family.reminder-phone-activity` · Figma `25017:89135`

Reminder: phone activity is off.

Built from: Image sample/map, Button ×3, Sheet [Button ×3, Card [Icon, Button], Card [Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "The Samarins" · "Upgrade" · "Phone activity is off" · "Turn on to let them know you’re up and about." · "Turn on phone activity" · "3 members" · "Low" · "Daddy" · "In a vehicle" · "Invite members" · "Places" · "Add home address"

### home / map-view · family.removed

`home/map-view@family.removed` · Figma `25944:137757`

Back on the map of another family after being removed from one.

Built from: Image sample/map, Button ×3, Sheet [Button ×3, Card [Icon, ListItem [Avatar], Button], Card [Icon] ×3], Snackbar

Copy: "The Samarins" · "Upgrade" · "3 members" · "Low" · "Daddy" · "In a vehicle" · "Invite members" · "Places" · "Add home address" · "You’re no longer in Farmers family"

### home / map-view · family.switched

`home/map-view@family.switched` · Figma `25542:92885`

After switching to another family in the switcher.

Built from: Image sample/map, Button ×3, Sheet [Button ×3, Card [Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "Farmers family" · "Upgrade" · "4 members" · "Low" · "Funny coyote" · "In a vehicle" · "Invite members" · "Places" · "Add home address"

### home / map-view · places.empty

`home/map-view@places.empty` · Figma `26328:84319`

The home map with its sheet pulled up and scrolled to the Places part. No places yet: three suggested addresses. Takes its layout from places.three.

Built from: Image sample/map, Button ×3, Sheet [Card [Badge, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline], Card [Icon] ×3, Button ×3]

Copy: "The Samarins" · "1 member" · "Preview" · "Ekaterina Samarin" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code" · "Places" · "Add home address" …

### home / map-view · places.first-place-from-map

`home/map-view@places.first-place-from-map` · Figma `28370:133501`

The home map with its sheet pulled up and scrolled to the Places part. The first place, added from a member's location: three suggested addresses under it. Takes its layout from places.three.

Built from: Image sample/map, Button ×3, Sheet [Card [Badge, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline], Card [Button ×2, Card [Icon] ×3], Card [Icon], Button ×3]

Copy: "The Samarins" · "1 member" · "Preview" · "Ekaterina Samarin" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code" · "1 place" · "Casa dolce casa" …

### home / map-view · places.long-list

`home/map-view@places.long-list` · Figma `26296:274579`

The home map with its sheet pulled up and scrolled to the Places part. A long list, scrolled far down. The title says 10 places and the frame draws eight. Takes its layout from places.three.

Built from: Image sample/map, Button ×3, Sheet [Card [Badge, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline], Card [Button ×2, Card [Icon], Button], Card [Icon], Button ×3]

Copy: "The Samarins" · "1 member" · "Preview" · "Ekaterina Samarin" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code" · "10 places" · "Office" …

### home / map-view · places.map-pin-added

`home/map-view@places.map-pin-added` · Figma `26376:71634`

The home map with its sheet pulled up and scrolled to the Places part. After a place was added from a map pin: its address is a pair of coordinates. Takes its layout from places.three.

Built from: Image sample/map, Button ×3, Sheet [Card [Badge, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline], Card [Button ×2, Card [Icon]], Card [Icon], Button ×3], Snackbar

Copy: "The Samarins" · "1 member" · "Preview" · "Ekaterina Samarin" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code" · "2 places" · "Office" …

### home / map-view · places.name-updated

`home/map-view@places.name-updated` · Figma `26363:69027`

The home map with its sheet pulled up and scrolled to the Places part. After a place was renamed to a long name, which wraps onto two lines here. Takes its layout from places.three.

Built from: Image sample/map, Button ×3, Sheet [Card [Badge, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline], Card [Button ×2, Card [Icon]], Card [Icon], Button ×3]

Copy: "The Samarins" · "1 member" · "Preview" · "Ekaterina Samarin" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code" · "2 places" · "Office" …

### home / map-view · places.new-place-highlighted

`home/map-view@places.new-place-highlighted` · Figma `26391:109609`

The home map with its sheet pulled up and scrolled to the Places part. Just after a place was added from a member's location: the new row is tinted. Takes its layout from places.three.

Built from: Image sample/map, Button ×3, Sheet [Card [Badge, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline], Card [Button ×2, Card [Icon], Button], Card [Icon], Button ×3]

Copy: "The Samarins" · "1 member" · "Preview" · "Ekaterina Samarin" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code" · "10 places" · "Mom’s office" …

### home / map-view · places.new-place

`home/map-view@places.new-place` · Figma `26391:110348`

The home map with its sheet pulled up and scrolled to the Places part. After a place was added from a member's location, once the highlight has gone. The title says 10 places and the frame draws eight. Takes its layout from places.three.

Built from: Image sample/map, Button ×3, Sheet [Card [Badge, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline], Card [Button ×2, Card [Icon], Button], Card [Icon], Button ×3]

Copy: "The Samarins" · "1 member" · "Preview" · "Ekaterina Samarin" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code" · "10 places" · "Mom’s office" …

### home / map-view · places.notifications-disabled

`home/map-view@places.notifications-disabled` · Figma `26313:279088`

The home map with its sheet pulled up and scrolled to the Places part. After alerts for a place were turned off: its bell has a plus. The button under the list says Cancel in Figma. Takes its layout from places.three.

Built from: Image sample/map, Button ×3, Sheet [Card [Badge, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline], Card [Button ×2, Card [Icon], Button], Card [Icon], Button ×3], Snackbar

Copy: "The Samarins" · "1 member" · "Preview" · "Ekaterina Samarin" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code" · "2 places" · "Office" …

### home / map-view · places.notifications-enabled

`home/map-view@places.notifications-enabled` · Figma `26296:274166`

The home map with its sheet pulled up and scrolled to the Places part. After alerts for a place were turned on. The button under the list says Cancel in Figma. Takes its layout from places.three.

Built from: Image sample/map, Button ×3, Sheet [Card [Badge, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline], Card [Button ×2, Card [Icon], Button], Card [Icon], Button ×3], Snackbar

Copy: "The Samarins" · "1 member" · "Preview" · "Ekaterina Samarin" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code" · "2 places" · "Office" …

### home / map-view · places.place-added

`home/map-view@places.place-added` · Figma `26280:259805`

The home map with its sheet pulled up and scrolled to the Places part. The first place was just added: one place, two suggested addresses left, and a message. Takes its layout from places.three.

Built from: Image sample/map, Button ×3, Sheet [Card [Badge, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline], Card [Button ×2, Card [Icon] ×2], Card [Icon], Button ×3], Snackbar

Copy: "The Samarins" · "1 member" · "Preview" · "Ekaterina Samarin" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code" · "1 place" · "Casa dolce casa" …

### home / map-view · places.place-deleted

`home/map-view@places.place-deleted` · Figma `26357:64958`

The home map with its sheet pulled up and scrolled to the Places part. After a place was deleted: one place left and a message. Takes its layout from places.three.

Built from: Image sample/map, Button ×3, Sheet [Card [Badge, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline], Card [Button ×2, Card [Icon], Button], Card [Icon], Button ×3], Snackbar

Copy: "The Samarins" · "1 member" · "Preview" · "Ekaterina Samarin" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code" · "1 place" · "Office" …

### home / map-view · places.three

`home/map-view@places.three` · Figma `26296:278538`

The home map with its sheet pulled up to y 106 and scrolled to the Places part. The layout of every Places-list state lives here; the others take it with layoutFrom and differ in data (scroll position, places, suggested addresses, the Add place button). Built 2026-12-04. The map picture and the three top buttons are the default map state's; in Figma the member pins are hidden here and the dim layer sits between the map and the buttons. In Figma the content is a frame placed by hand above the header; "scroll" is 198 minus its y (checked against the pictures). Each place carries its bell icon and the bell button's fill, how many lines its name may take (Figma cuts some names after one line and lets others wrap), and a highlight colour (clear, or the brand green at 15% on a place that was just added).

Built from: Image sample/map, Button ×3, Sheet [Card [Badge, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline], Card [Button ×2, Card [Icon], Button], Card [Icon], Button ×3]

Copy: "The Samarins" · "1 member" · "Preview" · "Ekaterina Samarin" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code" · "3 places" · "Maverick Highschool" …

### home / map-view · places.two

`home/map-view@places.two` · Figma `26339:93682`

The home map with its sheet pulled up and scrolled to the Places part. Two places. Takes its layout from places.three.

Built from: Image sample/map, Button ×3, Sheet [Card [Badge, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline], Card [Button ×2, Card [Icon], Button], Card [Icon], Button ×3]

Copy: "The Samarins" · "1 member" · "Preview" · "Ekaterina Samarin" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Share code" · "2 places" · "Office" …

### home / map-view · plan.care-active

`home/map-view@plan.care-active` · Figma `27228:152857`

The same family with the Care plan: the plan's badge instead of the Upgrade button. Figma also lays a pattern over the sheet's content; not drawn.

Built from: Image sample/map, Button ×3, Sheet [Button ×2, Badge, Card [Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "The Samarins" · "CARE" · "3 members" · "Low" · "Daddy" · "In a vehicle" · "Invite members" · "Places" · "Add home address"

### home / map-view · plan.free-limit

`home/map-view@plan.free-limit` · Figma `27725:72864`

Upgrade tapped while the account already has the most plans it can have.

Built from: Image sample/map, Button ×3, Sheet [Button ×3, Card [Icon, ListItem [Avatar], Button], Card [Icon] ×3], Modal [Button]

Copy: "The Samarins" · "Upgrade" · "3 members" · "Low" · "Daddy" · "In a vehicle" · "Invite members" · "Places" · "Add home address" · "You can't purchase another plan right now" · "You already have the maximum number of active family plans. We're working to support more plans in the future." · "I understand"

### home / map-view · plan.free

`home/map-view@plan.free` · Figma `27091:83910`

The home map of a family on the Free plan, as on the Pricing page: three members in one card with their badges, an Upgrade button in the sheet. The layout of this newer home sheet lives here. Built 2026-12-07. The sheet is the plain one that sits on the screen (it does not scroll by touch in a played flow); the map layer is the one of the Places states. The layout also holds a reminder card and an offline banner, shown when the data says so (added 2026-12-08 for the Home page).

Built from: Image sample/map, Button ×3, Sheet [Button ×3, Card [Icon, ListItem [Avatar], Button], Card [Icon] ×3]

Copy: "The Samarins" · "Upgrade" · "3 members" · "Low" · "Daddy" · "In a vehicle" · "Invite members" · "Places" · "Add home address"

### home / map-view · tour.family

`home/map-view@tour.family` · Figma `27799:155078`

Migrate tour, step 1 of 4: the family button on the sheet, lit over a scrim. The layout under the scrim is the caregiver map's default state, whose sheet sits 18 lower than in Figma's frame, so the lit button and the tip are 18 lower too. Figma's white glow around the lit button is not drawn. Built 2026-12-07.

Built from: Image sample/map, MapPin ×2, AvatarLocation, Button ×4, Sheet [Button ×3, Card [Badge, Icon, Button, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline]], Scrim, Button, Tooltip [Button]

Copy: "The Samarins" · "Upgrade" · "1 member" · "Safe" · "35° Partly cloudy" · "Mommy ❤️" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Invite members" …

### home / map-view · tour.places

`home/map-view@tour.places` · Figma `27827:98650`

Step 2: the places button. Figma's frame has the sheet scrolled to the Places section; here the lit Places block and the hand-drawn arrow float over the default sheet, 30 lower and 4 further left than in Figma, to sit on this state's button.

Built from: Image sample/map, MapPin ×2, AvatarLocation, Button ×4, Sheet [Button ×3, Card [Badge, Icon, Button, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline]], Scrim, Button, Image illustration/tour-arrow, Card [Icon], Tooltip [Button]

Copy: "The Samarins" · "Upgrade" · "1 member" · "Safe" · "35° Partly cloudy" · "Mommy ❤️" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Invite members" …

### home / map-view · tour.profile

`home/map-view@tour.profile` · Figma `27799:155277`

Step 4: the profile button; the tip points left at it.

Built from: Image sample/map, MapPin ×2, AvatarLocation, Button ×4, Sheet [Button ×3, Card [Badge, Icon, Button, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline]], Scrim, Button, Tooltip [Button]

Copy: "The Samarins" · "Upgrade" · "1 member" · "Safe" · "35° Partly cloudy" · "Mommy ❤️" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Invite members" …

### home / map-view · tour.switcher

`home/map-view@tour.switcher` · Figma `27799:155476`

Step 3: the family switcher at the top.

Built from: Image sample/map, MapPin ×2, AvatarLocation, Button ×4, Sheet [Button ×3, Card [Badge, Icon, Button, ListItem [Avatar]], Card [ListItem [Avatar]], Card [InputInline]], Scrim, Button, Tooltip [Button]

Copy: "The Samarins" · "Upgrade" · "1 member" · "Safe" · "35° Partly cloudy" · "Mommy ❤️" · "At work" · "Yulia Samarin" · "Location unavailable" · "L H T 1 2 8" · "Share this code so others can join your family. This code is valid for 24 hours." · "Invite members" …

### home / member-location · add-place-prompt

`home/member-location@add-place-prompt` · Figma `26387:108494`

A member's location on the map with her card, offering to save the place she is near. The layout of the member-location states lives here. Built 2026-12-07 from the Places page only; the member-location screen has not been read from its own page, so the neighbouring members' cards are drawn as plain white edges at both sides. The card's paddings are in data because Figma's two frames set them differently.

Built from: Image sample/map-places, Icon, MapPin, Button ×2, Card [Avatar, Image sample/place-new, Button]

Copy: "Clear sky" · "Mommy ❤️" · "Near 669 Las Vegas Blvd" · "Add this place to know when family comes and goes" · "Add"

### home / member-location · at-home-low-battery

`home/member-location@at-home-low-battery` · Figma `25765:154371`

At home, phone battery low.

Built from: Image sample/map-places, Icon, MapPin, Button ×2, Card [Avatar, Icon, Icon, Image sample/place-living-room]

Copy: "Clear sky" · "Low" · "Safe" · "Mommy ❤️" · "At home"

### home / member-location · at-school-low-battery

`home/member-location@at-school-low-battery` · Figma `25765:154674`

At school, battery low, no Safe badge.

Built from: Image sample/map-places, Icon, MapPin, Button ×2, Card [Avatar, Icon, Image sample/place-school]

Copy: "Clear sky" · "Low" · "Mommy ❤️" · "At school"

### home / member-location · at-work

`home/member-location@at-work` · Figma `25765:153643`

A member's place on the map: safe, at work. Profile page. Built 2026-12-08.

Built from: Image sample/map-places, Icon, MapPin, Button ×2, Card [Avatar, Icon, Image sample/place-office]

Copy: "Clear sky" · "Safe" · "Mommy ❤️" · "Using the phone at work"

### home / member-location · location-unavailable

`home/member-location@location-unavailable` · Figma `25793:156004`

No location at all: the map is blurred and dimmed (a picture) and says so.

Built from: Image sample/map-places, Image sample/map-unavailable, Button, Card [Avatar, Image sample/place-new]

Copy: "Location unavailable" · "Sir Lorenzo De Silvestri" · "Can't get location"

### home / member-location · no-location-last-seen

`home/member-location@no-location-last-seen` · Figma `25765:154524`

No location for this member; where he was last seen, with the prompt to add that place. The pin carries a "No location" label. Figma's photo is replaced by a sample one.

Built from: Image sample/map-places, MapPin, Button ×2, Card [Avatar, Image sample/place-new, Button]

Copy: "No location" · "Sir Lorenzo De Silvestri von Mer" · "Can't get location, last seen near 33 Le Van Huu" · "Add this place to know when family comes and goes" · "Add"

### home / member-location · own-location-off-unavailable

`home/member-location@own-location-off-unavailable` · Figma `25793:156136`

The same on the blurred map.

Built from: Image sample/map-places, Image sample/map-unavailable, Button, Card [Avatar, Icon, Button]

Copy: "Location unavailable" · "Safe" · "Gentleman duck" · "Your location is off. Your family won’t know if you’re okay right now. Turn it on to keep them reassured." · "Enable location"

### home / member-location · own-location-off

`home/member-location@own-location-off` · Figma `25743:148509`

Your own card when your location is off: what it means and a button to turn it on.

Built from: Image sample/map-places, MapPin, Button, Card [Avatar, Icon, Button]

Copy: "No location" · "Safe" · "Gentleman duck" · "Your location is off. Your family won’t know if you’re okay right now. Turn it on to keep them reassured." · "Enable location"

### home / member-location · place-added

`home/member-location@place-added` · Figma `26391:109293`

After the place was added from her location: a Safe badge, the place's picture, and a message with a View button. Figma has this frame twice (26391:109293 and 28375:133957) with the same content. Takes its layout from add-place-prompt.

Built from: Image sample/map-places, Icon, MapPin, Button ×2, Card [Avatar, Icon, Image sample/place-office], Snackbar

Copy: "Clear sky" · "Safe" · "Mommy ❤️" · "Using the phone at work" · "Place added"

## Onboarding

### onboarding / app-tracking · introduction

`onboarding/app-tracking@introduction` · Figma `24053:88356`

Before the system asks about tracking. Built 2026-12-07. The system prompt frame (24053:88485) is this screen dimmed with an iOS alert; not built yet (no system alert component).

Built from: Button, NavTop, Image illustration/app-tracking

Copy: "Continue" · "Help more families find KinSense" · "Sharing helps us learn how people discover KinSense. The app works the same either way."

### onboarding / app-tracking · system-prompt

`onboarding/app-tracking@system-prompt` · Figma `24053:88485`

The system's tracking prompt. Figma draws the newer, wider alert with left-aligned text here; drawn with the same alert as the other prompts.

Built from: Button, NavTop, Image illustration/app-tracking, SystemAlert

Copy: "Continue" · "Help more families find KinSense" · "Sharing helps us learn how people discover KinSense. The app works the same either way." · "Allow “KinSense” to track your activity across other companies' apps and websites?" · "KinSense uses this only to learn how people discover the app."

### onboarding / create-account · purchase

`onboarding/create-account@purchase` · Figma `27137:126575`

Create an account, reached from the paywall. The layout lives here. Built 2026-12-07. The picture is exported from Figma with the screen's pale background in it.

Built from: Button ×3, NavTop, Image illustration/create-account

Copy: "Continue with Apple" · "Continue with Google" · "Continue with email" · "Create an account"

### onboarding / create-account · redeem

`onboarding/create-account@redeem` · Figma `27648:97994`

Create an account, reached from redeeming an offer. The same screen as the purchase one in Figma.

Built from: Button ×3, NavTop, Image illustration/create-account

Copy: "Continue with Apple" · "Continue with Google" · "Continue with email" · "Create an account"

### onboarding / email-verify · complete

`onboarding/email-verify@complete` · Figma `26755:74382`

All six digits; the keyboard is gone.

Built from: NavTop, InputVerify, Button

Copy: "Verify your email address" · "Enter the code sent to rom.samarin@gmail.com" · "604128" · "Continue"

### onboarding / email-verify · empty

`onboarding/email-verify@empty` · Figma `26755:74362`

The code sent by email: nothing typed. A complete file of its own, like the join-family states: the code input's state is not data. The resend line and the button sit at fixed places (y 336 and 384), as in Figma, whatever is shown under the code. Built 2026-12-07. Figma shows %d for the address in this frame; filled with sample content.

Built from: Image system/keyboard-numeric-light, NavTop, InputVerify, Button

Copy: "Verify your email address" · "Enter the code sent to rom.samarin@gmail.com" · "Continue"

### onboarding / email-verify · invalid

`onboarding/email-verify@invalid` · Figma `26755:74432`

A wrong or expired code; a new one can be asked for after the countdown.

Built from: NavTop, InputVerify, Button

Copy: "Verify your email address" · "Enter the code sent to rom.samarin@gmail.com" · "604128" · "Resend in 00:25" · "Continue"

### onboarding / email-verify · resend-ready

`onboarding/email-verify@resend-ready` · Figma `26755:74422`

The code can be sent again.

Built from: NavTop, InputVerify, Button

Copy: "Verify your email address" · "Enter the code sent to rom.samarin@gmail.com" · "604128" · "Resend code" · "Continue"

### onboarding / email-verify · resend-wait

`onboarding/email-verify@resend-wait` · Figma `26755:74442`

Waiting to resend.

Built from: NavTop, InputVerify, Button

Copy: "Verify your email address" · "Enter the code sent to rom.samarin@gmail.com" · "604128" · "Resend in 00:25" · "Continue"

### onboarding / email-verify · too-many-attempts

`onboarding/email-verify@too-many-attempts` · Figma `26755:74392`

Too many tries.

Built from: NavTop, InputVerify, Button, Modal [Button]

Copy: "Verify your email address" · "Enter the code sent to rom.samarin@gmail.com" · "604128" · "Continue" · "You’ve tried too many times. Please try again later." · "I understand"

### onboarding / email-verify · typing

`onboarding/email-verify@typing` · Figma `26755:74372`

Three digits typed.

Built from: Image system/keyboard-numeric-light, NavTop, InputVerify, Button

Copy: "Verify your email address" · "Enter the code sent to rom.samarin@gmail.com" · "212" · "Continue"

### onboarding / email-verify · verifying

`onboarding/email-verify@verifying` · Figma `26755:74404`

After Continue: the loading box.

Built from: NavTop, InputVerify, Button, Modal

Copy: "Verify your email address" · "Enter the code sent to rom.samarin@gmail.com" · "604128" · "Continue"

### onboarding / email · empty

`onboarding/email@empty` · Figma `26755:74311`

Sign in with email: nothing typed. The layout of the six states lives here. Built 2026-12-07. No back button, as in Figma. Figma's keyboard has a blue Go key; the keyboard picture here is the one the other screens use.

Built from: Image system/keyboard-alphabetic-light, NavTop, InputInline, Button

Copy: "What's your email address?" · "Enter email" · "Continue"

### onboarding / email · entered

`onboarding/email@entered` · Figma `26755:74339`

An address typed.

Built from: Image system/keyboard-alphabetic-light, NavTop, InputInline, Button

Copy: "What's your email address?" · "Enter email" · "rom.samarin@gmail.com" · "Continue"

### onboarding / email · link-expired

`onboarding/email@link-expired` · Figma `26755:74329`

The dialog for an expired link.

Built from: NavTop, InputInline, Button, Modal [Button]

Copy: "What's your email address?" · "Enter email" · "rom.samarin@gmail.com" · "Continue" · "The link has expired. Try asking for a new one." · "I understand"

### onboarding / email · offline

`onboarding/email@offline` · Figma `26755:74354`

No internet connection.

Built from: NavTop, InputInline, Button, Snackbar

Copy: "What's your email address?" · "Enter email" · "rom.samarin@gmail.com" · "Continue" · "No internet connection"

### onboarding / email · sending

`onboarding/email@sending` · Figma `26755:74346`

After Continue: the loading box. The ring is drawn still.

Built from: NavTop, InputInline, Button, Modal

Copy: "What's your email address?" · "Enter email" · "rom.samarin@gmail.com" · "Continue"

### onboarding / email · server-error

`onboarding/email@server-error` · Figma `26755:74318`

The server could not be reached.

Built from: NavTop, InputInline, Button, Modal [Button ×2]

Copy: "What's your email address?" · "Enter email" · "rom.samarin@gmail.com" · "Continue" · "We’re having trouble right now. Try again in a moment." · "Retry" · "Back"

### onboarding / family-ready · created-all-set

`onboarding/family-ready@created-all-set` · Figma `26396:131992`

Onboarding Dependant's copy of the created screen, with this title.

Built from: Image illustration/family-created, NavTop

Copy: "All set. Welcome to KinSense"

### onboarding / family-ready · created

`onboarding/family-ready@created` · Figma `26396:131918`

After creating a family. The same frame is also in the Onboarding Dependant section (26396:131992).

Built from: Image illustration/family-created, NavTop

Copy: "Roman's family is ready. Welcome to KinSense"

### onboarding / family-ready · joined

`onboarding/family-ready@joined` · Figma `25988:82454`

After joining a family. The layout of the two success screens lives here. Built 2026-12-07. Figma shows {familyName}; filled with sample content. The picture comes from Figma with the screen's pale background in it.

Built from: Image illustration/family-joined, NavTop

Copy: "All set. Welcome to The Samarins"

### onboarding / family-ready · welcome

`onboarding/family-ready@welcome` · Figma `25988:82534`

Onboarding Dependant: after joining through an invite link. Figma shows {familyName}; filled with sample content.

Built from: Image illustration/family-joined, NavTop

Copy: "Welcome to The Samarins"

### onboarding / family-setup · choose

`onboarding/family-setup@choose` · Figma `26419:105157`

Create a family or join one. The layout of the two states lives here. Built 2026-12-07. Figma shows {name}; filled with sample content. The two pictures are Figma's vector drawings made into pictures.

Built from: NavTop, Card [Image illustration/family-setup-create, Button], Card [Image illustration/family-setup-join, Button]

Copy: "Hi, Roman. Let’s get started" · "Set up your family and invite your loved ones." · "Create a family" · "Have a 6-letter code from your family? Use it to join them." · "Join a family"

### onboarding / family-setup · creating

`onboarding/family-setup@creating` · Figma `26633:106428`

After a tap on one of the two buttons: the loading box over the screen. The ring is drawn still.

Built from: NavTop, Card [Image illustration/family-setup-create, Button], Card [Image illustration/family-setup-join, Button], Modal

Copy: "Hi, Roman. Let’s get started" · "Set up your family and invite your loved ones." · "Create a family" · "Have a 6-letter code from your family? Use it to join them." · "Join a family"

### onboarding / invite-invalid · default

`onboarding/invite-invalid@default` · Figma `26419:105014`

The invite link no longer works. Built 2026-12-07.

Built from: Image illustration/invite-invalid, NavTop, Button

Copy: "This invite link no longer works" · "It may have expired or been removed. Try asking for a new one." · "I understand"

### onboarding / invite · invited

`onboarding/invite@invited` · Figma `26633:107419`

Opened from an invite link. The layout of the four states lives here. Built 2026-12-07. The picture is Figma's drawing with the screen's pale background in it. No back button, as in Figma.

Built from: Image illustration/invite-join, NavTop, Button ×2

Copy: "You've been invited to Samarin’s family" · "Join to stay connected and let them know you’re safe. By continuing, you agree to KinSense's Terms of Service and Privacy Policy." · "Join family" · "Decide later"

### onboarding / invite · joining

`onboarding/invite@joining` · Figma `26633:107500`

After Join family: the loading box. The ring is drawn still.

Built from: Image illustration/invite-join, NavTop, Button ×2, Modal

Copy: "You've been invited to Samarin’s family" · "Join to stay connected and let them know you’re safe. By continuing, you agree to KinSense's Terms of Service and Privacy Policy." · "Join family" · "Decide later"

### onboarding / invite · link-expired

`onboarding/invite@link-expired` · Figma `26633:107674`

The link has expired, found on Join family.

Built from: Image illustration/invite-join, NavTop, Button ×2, Modal [Button]

Copy: "You've been invited to Samarin’s family" · "Join to stay connected and let them know you’re safe. By continuing, you agree to KinSense's Terms of Service and Privacy Policy." · "Join family" · "Decide later" · "The link has expired. Try asking for a new one." · "I understand"

### onboarding / invite · loading

`onboarding/invite@loading` · Figma `24211:74714`

While the invite is being read: grey placeholder blocks (Figma's skeleton components, drawn as plain boxes). A complete file of its own, not the shared layout.

Built from: NavTop

### onboarding / invite · server-error

`onboarding/invite@server-error` · Figma `26633:107823`

The server could not be reached on Join family.

Built from: Image illustration/invite-join, NavTop, Button ×2, Modal [Button ×2]

Copy: "You've been invited to Samarin’s family" · "Join to stay connected and let them know you’re safe. By continuing, you agree to KinSense's Terms of Service and Privacy Policy." · "Join family" · "Decide later" · "We’re having trouble right now. Try again in a moment." · "Retry" · "Back"

### onboarding / join-family · code-complete

`onboarding/join-family@code-complete` · Figma `24053:86364`

All six characters typed; the keyboard is gone and Continue is ready.

Built from: NavTop, InputVerify, Button

Copy: "Your family is waiting" · "Enter the 6-letter code your family sent you." · "LHT128" · "Continue"

### onboarding / join-family · code-empty

`onboarding/join-family@code-empty` · Figma `25944:141307`

Join family, rebuilt on 2026-12-04. The keyboard is Figma's picture of it, placed where Figma has it. The Continue button is faded to 0.3 on the instance in Figma, not set to Disabled.

Built from: Image system/keyboard-alphabetic-light, NavTop, InputVerify, Button

Copy: "Your family is waiting" · "Enter the 6-letter code your family sent you." · "Continue"

### onboarding / join-family · code-partial

`onboarding/join-family@code-partial` · Figma `25944:141315`

Join family, rebuilt on 2026-12-04. The keyboard is Figma's picture of it, placed where Figma has it. The Continue button is faded to 0.3 on the instance in Figma, not set to Disabled.

Built from: Image system/keyboard-alphabetic-light, NavTop, InputVerify, Button

Copy: "Your family is waiting" · "Enter the 6-letter code your family sent you." · "LH" · "Continue"

### onboarding / join-family · invalid-code

`onboarding/join-family@invalid-code` · Figma `24099:40666`

The code was refused. The hint under the code takes room from the gap above the button, as in Figma, so the button stays where it is on the other states.

Built from: NavTop, InputVerify, Button

Copy: "Your family is waiting" · "Enter the 6-letter code your family sent you." · "604128" · "Continue"

### onboarding / join-family · joining-after-paste

`onboarding/join-family@joining-after-paste` · Figma `24053:87133`

The pasted code is being checked.

Built from: Image system/keyboard-alphabetic-light, NavTop, InputVerify, Button, Modal

Copy: "Your family is waiting" · "Enter the 6-letter code your family sent you." · "LHT128" · "Paste"

### onboarding / join-family · joining

`onboarding/join-family@joining` · Figma `24073:97749`

The typed code is being checked.

Built from: NavTop, InputVerify, Button, Modal

Copy: "Your family is waiting" · "Enter the 6-letter code your family sent you." · "LHT128" · "Continue"

### onboarding / join-family · paste-available

`onboarding/join-family@paste-available` · Figma `24053:86921`

A code is on the clipboard: the button offers to paste it. Built 2026-12-07 from the code-empty file (the Join family states are separate files, not one shared layout).

Built from: Image system/keyboard-alphabetic-light, NavTop, InputVerify, Button

Copy: "Your family is waiting" · "Enter the 6-letter code your family sent you." · "Paste"

### onboarding / language · english

`onboarding/language@english` · Figma `24112:65514`

The language list reached from the Welcome screen; the same list as settings/language, built from that file 2026-12-07.

Built from: NavTop, ListItem ×4

Copy: "Language" · "English" · "Español (Latinoamérica)" · "Filipino" · "Tiếng Việt"

### onboarding / migrate-welcome · android

`onboarding/migrate-welcome@android` · Figma `27820:185698`

The Android frame: one more feature in the list. Figma draws Android's status bar; here the phone's own is shown.

Built from: Button, NavTop, Image illustration/migrate-welcome

Copy: "Explore KinSense 2.0" · "Welcome to KinSense 2.0" · "KinSense has a fresh new look, designed to make staying connected even easier." · "These features will be available again soon:" · "• Health insights"

### onboarding / migrate-welcome · ios

`onboarding/migrate-welcome@ios` · Figma `27799:150106`

Shown once to people coming from KinSense 1.0. The layout of the two states lives here. Built 2026-12-07. The picture is Figma's, with the screen's pale background in it. Figma's bullets are 20/28; drawn with heading-s (22/30), the nearest text style. Figma's frame is named 'Family switcher / Upgrade reminder'.

Built from: Button, NavTop, Image illustration/migrate-welcome

Copy: "Explore KinSense 2.0" · "Welcome to KinSense 2.0" · "KinSense has a fresh new look, designed to make staying connected even easier." · "These features will be available again soon:" · "• Health insights"

### onboarding / permission-preview · location

`onboarding/permission-preview@location` · Figma `24044:79550`

The background-location map and pin alone.

Built from: Image onboarding/map-city-moving, Image onboarding/pin-you

### onboarding / permission-preview · sos

`onboarding/permission-preview@sos` · Figma `24044:79354`

The notification map and pin alone, with no panel and no top bar. The layout of the two previews lives here.

Built from: Image onboarding/map-world, Icon, Image onboarding/pin-sister

Copy: "Sending SOS"

### onboarding / permission · background-location-prompt

`onboarding/permission@background-location-prompt` · Figma `24044:79655`

The system's prompt to always allow the location.

Built from: Image onboarding/map-city-moving, Image onboarding/pin-you, Image system/fade-white, Button, NavTop [Button], SystemAlert

Copy: "Stay connected, even when the app is closed" · "Let your family know where you are anytime. Tap “Change to Always Allow” next." · "Continue" · "Skip" · "Allow “KinSense” to also access your location even when you are not using the app?" · "KinSense uses your location in the background to keep your family updated, even when the app is closed."

### onboarding / permission · background-location

`onboarding/permission@background-location` · Figma `24075:18030`

Before the system asks for the location in the background.

Built from: Image onboarding/map-city-moving, Image onboarding/pin-you, Image system/fade-white, Button, NavTop [Button]

Copy: "Stay connected, even when the app is closed" · "Let your family know where you are anytime. Tap “Change to Always Allow” next." · "Continue" · "Skip"

### onboarding / permission · location-prompt

`onboarding/permission@location-prompt` · Figma `24044:79516`

The system's location prompt.

Built from: Image onboarding/map-city-location, Image onboarding/pin-you, Image system/fade-white, Button, NavTop, SystemAlert

Copy: "Your location looks a little off" · "Let your family know exactly where you are. Tap “Allow While Using App” next." · "Continue" · "Allow “KinSense” to access your location while you are using the app?" · "Share your location so your family knows you’re safe."

### onboarding / permission · location

`onboarding/permission@location` · Figma `24044:79484`

Before the system asks for the location.

Built from: Image onboarding/map-city-location, Image onboarding/pin-you, Image system/fade-white, Button, NavTop

Copy: "Your location looks a little off" · "Let your family know exactly where you are. Tap “Allow While Using App” next." · "Continue"

### onboarding / permission · motion-prompt

`onboarding/permission@motion-prompt` · Figma `24091:33139`

Figma's frame for the motion prompt only dims the screen; the alert itself is not drawn there.

Built from: Image onboarding/map-city-moving, Image onboarding/cybertruck, Image system/fade-white, Button, NavTop [Button], Scrim

Copy: "In a vehicle" · "Share how you’re getting around" · "Let your family know if you’re walking, running, or driving. Tap “Allow” next." · "Continue" · "Skip"

### onboarding / permission · motion

`onboarding/permission@motion` · Figma `24044:79573`

Before the system asks for motion and fitness.

Built from: Image onboarding/map-city-moving, Image onboarding/cybertruck, Image system/fade-white, Button, NavTop [Button]

Copy: "In a vehicle" · "Share how you’re getting around" · "Let your family know if you’re walking, running, or driving. Tap “Allow” next." · "Continue" · "Skip"

### onboarding / permission · notifications-prompt

`onboarding/permission@notifications-prompt` · Figma `24044:79438`

The system's notification prompt over it.

Built from: Image onboarding/map-world, Icon, Image onboarding/pin-sister, Image system/fade-white, Button, NavTop, SystemAlert

Copy: "Sending SOS" · "Be there when your family needs you" · "Get notified when someone in your family needs help. Tap “Allow” next." · "Continue" · "“KinSense” Would Like to Send You Notifications" · "Notifications may include alerts, sounds, and icon badges. These can be configured in Settings."

### onboarding / permission · notifications

`onboarding/permission@notifications` · Figma `24044:79394`

Before the system asks about notifications. The layout of the four permissions on a map lives here. Built 2026-12-07. The map is a picture cut to the screen; the pins are pictures made from Figma's groups (their shadows are lost); what shows on the map is chosen by the data. The title and text sit at fixed places over a white fade, as in Figma.

Built from: Image onboarding/map-world, Icon, Image onboarding/pin-sister, Image system/fade-white, Button, NavTop

Copy: "Sending SOS" · "Be there when your family needs you" · "Get notified when someone in your family needs help. Tap “Allow” next." · "Continue"

### onboarding / permission · reminder-background-location

`onboarding/permission@reminder-background-location` · Figma `24109:62486`

Reminder: background location. The pin with the member's photo is part of the map picture.

Built from: Image onboarding/reminder-map-moving, Image system/fade-white, Button, NavTop [Button]

Copy: "Stay connected, even when the app is closed" · "Let your family know where you are anytime. Tap “Change to Always Allow” next." · "Continue" · "Skip"

### onboarding / permission · reminder-location

`onboarding/permission@reminder-location` · Figma `24109:61810`

Reminder section: asked again later, with Skip and no back button. The map here is cut differently and the pin is the member's own (no photo yet); map, ring and pin are one picture.

Built from: Image onboarding/reminder-map-location, Image system/fade-white, Button, NavTop [Button]

Copy: "Your location looks a little off" · "Let your family know exactly where you are. Tap “Allow While Using App” next." · "Continue" · "Skip"

### onboarding / permission · reminder-motion

`onboarding/permission@reminder-motion` · Figma `24109:62457`

Reminder: motion and fitness.

Built from: Image onboarding/map-city-moving, Image onboarding/cybertruck, Image system/fade-white, Button, NavTop [Button]

Copy: "In a vehicle" · "Share how you’re getting around" · "Let your family know if you’re walking, running, or driving. Tap “Allow” next." · "Continue" · "Skip"

### onboarding / permission · reminder-notifications

`onboarding/permission@reminder-notifications` · Figma `24109:62411`

Reminder: notifications.

Built from: Image onboarding/map-world, Icon, Image onboarding/pin-sister, Image system/fade-white, Button, NavTop [Button]

Copy: "Sending SOS" · "Be there when your family needs you" · "Get notified when someone in your family needs help. Tap “Allow” next." · "Continue" · "Skip"

### onboarding / phone-activity · reminder-off

`onboarding/phone-activity@reminder-off` · Figma `26670:108118`

Reminder section: with Skip and no back button.

Built from: Button, NavTop [Button], Image illustration/phone-activity, Switch

Copy: "Continue without sharing" · "Skip" · "Share that you’re up and about" · "False" · "Turn this on so your family can see you’re on your phone, and won’t need to call just to check you’re okay."

### onboarding / phone-activity · reminder-on

`onboarding/phone-activity@reminder-on` · Figma `25322:64805`

Reminder section: with Skip and no back button.

Built from: Button, NavTop [Button], Image illustration/phone-activity, Switch

Copy: "Continue" · "Skip" · "Share that you’re up and about" · "True" · "Your family can see when you’re on your phone, so they won’t need to call just to check in. You can turn this off anytime in Settings."

### onboarding / phone-activity · sharing-off

`onboarding/phone-activity@sharing-off` · Figma `25322:65039`

The alternate copy: sharing off, and the button says so. The same frame is also in the Reminder section (26670:108118).

Built from: Button, NavTop, Image illustration/phone-activity, Switch

Copy: "Continue without sharing" · "Share that you’re up and about" · "False" · "Turn this on so your family can see you’re on your phone, and won’t need to call just to check you’re okay."

### onboarding / phone-activity · sharing-on

`onboarding/phone-activity@sharing-on` · Figma `25322:60165`

Phone activity sharing, turned on. The layout lives here. Built 2026-12-07. Figma has a very faint map behind the top of this screen; not drawn.

Built from: Button, NavTop, Image illustration/phone-activity, Switch

Copy: "Continue" · "Share that you’re up and about" · "True" · "Your family can see when you’re on your phone, so they won’t need to call just to check in. You can turn this off anytime in Settings."

### onboarding / preview · family-activity

`onboarding/preview@family-activity` · Figma `26438:175067`

The second picture: what a family member is doing.

Built from: Image onboarding/preview-family-activity, Image system/fade-white-60, Image system/fade-white

Copy: "See your family at a glance" · "... and what they're up to."

### onboarding / preview · family-location

`onboarding/preview@family-location` · Figma `26438:175019`

The first of the two pictures shown before Welcome: a family member on the map. The layout of the two lives here. Built 2026-12-07. The map, the pin, the activity label and the name are one picture cut from Figma's frame (so those two labels are not live text); the title and text are live, at fixed places over a white fade.

Built from: Image onboarding/preview-family-location, Image system/fade-white-60, Image system/fade-white

Copy: "See your family at a glance" · "Know where your loved ones are..."

### onboarding / set-name · empty

`onboarding/set-name@empty` · Figma `24052:83721`

Set name with nothing typed: the field is being typed in, the button waits. The layout of the Set name screens lives here. Built 2026-12-07. The keyboard is a picture, left out while a flow is played.

Built from: Image system/keyboard-alphabetic-light, NavTop, InputInline, Button

Copy: "Now, let’s get to know you" · "What's your name?" · "Continue"

### onboarding / set-name · name-entered

`onboarding/set-name@name-entered` · Figma `24052:83729`

A name typed.

Built from: Image system/keyboard-alphabetic-light, NavTop, InputInline, Button

Copy: "Now, let’s get to know you" · "What's your name?" · "Roman" · "Continue"

### onboarding / set-name · offline

`onboarding/set-name@offline` · Figma `24053:85556`

Continue tapped without a connection: a message at the bottom.

Built from: NavTop, InputInline, Button, Snackbar

Copy: "Now, let’s get to know you" · "What's your name?" · "Roman" · "Continue" · "No internet connection"

### onboarding / set-name · saving

`onboarding/set-name@saving` · Figma `24052:85375`

The name is being saved. The ring is drawn still.

Built from: NavTop, InputInline, Button, Modal

Copy: "Now, let’s get to know you" · "What's your name?" · "Roman" · "Continue"

### onboarding / set-name · server-error

`onboarding/set-name@server-error` · Figma `24091:33422`

The name could not be saved.

Built from: NavTop, InputInline, Button, Modal [Button ×2]

Copy: "Now, let’s get to know you" · "What's your name?" · "Roman" · "Continue" · "We’re having trouble right now. Try again in a moment." · "Retry" · "Back"

### onboarding / sign-in · android

`onboarding/sign-in@android` · Figma `26417:103441`

Figma's stand-in for the system's own sign-in sheet: a dialog that only says "Android sign-in". Figma's title is 20/28; drawn with the dialog's own title style (24/32).

Built from: Button ×3, NavTop, Image illustration/create-account, Modal

Copy: "Continue with Apple" · "Continue with Google" · "Continue with email" · "Sign in to KinSense" · "Android sign-in"

### onboarding / sign-in · apple

`onboarding/sign-in@apple` · Figma `26417:103283`

Figma's stand-in for the system's own sign-in sheet: a dialog that only says "Apple sign-in". Figma's title is 20/28; drawn with the dialog's own title style (24/32).

Built from: Button ×3, NavTop, Image illustration/create-account, Modal

Copy: "Continue with Apple" · "Continue with Google" · "Continue with email" · "Sign in to KinSense" · "Apple sign-in"

### onboarding / sign-in · default

`onboarding/sign-in@default` · Figma `26417:103141`

Sign in with Apple, Google or email. The layout of the three states lives here; it is the create-account layout with another title and the same picture. Built 2026-12-07.

Built from: Button ×3, NavTop, Image illustration/create-account

Copy: "Continue with Apple" · "Continue with Google" · "Continue with email" · "Sign in to KinSense"

### onboarding / welcome · data-replaced

`onboarding/welcome@data-replaced` · Figma `24897:71093`

Back at Welcome because another device replaced the data linked to the email (Settings page).

Built from: Image onboarding/welcome-globe, NavTop [Button], Button ×2, Modal [Button ×2]

Copy: "English" · "Get started" · "Sign in" · "By continuing, you agree to KinSense's Terms of Service and Privacy Policy" · "You have been logged out" · "The data linked to casanova@gmail.com has been replaced by another device using the same email address. If you need help, please contact us at support@getkinsense.com." · "Contact KinSense" · "Close"

### onboarding / welcome · default

`onboarding/welcome@default` · Figma `24303:85606`

The first screen. Built 2026-12-07. The globe with its pins is one picture cut from Figma's frame. A dark screen: systemBars light gives the white status bar and home indicator. The language button sits in the top bar's trail slot (Figma's bar is 390 wide and 1.5 in from the left, so the button is 1.5 further right here).

Built from: Image onboarding/welcome-globe, NavTop [Button], Button ×2

Copy: "English" · "Get started" · "Sign in" · "By continuing, you agree to KinSense's Terms of Service and Privacy Policy"

### onboarding / welcome · globe-only

`onboarding/welcome@globe-only` · Figma `24112:66197`

The globe before the buttons come in (Onboarding Dependant, and the start of the Welcome motion).

Built from: Image onboarding/welcome-globe

### onboarding / welcome · signed-out-elsewhere

`onboarding/welcome@signed-out-elsewhere` · Figma `24777:95431`

Back at Welcome because the account was signed in on another device (Settings page).

Built from: Image onboarding/welcome-globe, NavTop [Button], Button ×2, Modal [Button]

Copy: "English" · "Get started" · "Sign in" · "By continuing, you agree to KinSense's Terms of Service and Privacy Policy" · "Your account was signed in on another device, so you’ve been logged out here." · "I understand"

## Places

### places / add-place · address-without-name

`places/add-place@address-without-name` · Figma `26370:70172`

An address with no name yet. Figma shows the clear button here although the field is empty. Takes its layout from home-default.

Built from: NavTop, Sheet [InputInline, InputInline, Button]

Copy: "Add home address" · "Add a place" · "Place name" · "e.g home, work, school" · "Address" · "Lô 33 – Dãy NO1A, Khu đô thị mới Sài Đồng, phường Phúc Đồng, quận Long Biên, thành phố Hà Nội." · "Add"

### places / add-place · home-default

`places/add-place@home-default` · Figma `26296:271542`

The add-place form: a full-screen sheet over the search screen, with the suggested name Home. The layout of every add-place state lives here. Built 2026-12-07. The Add button is the current brand green (P-11) and is faded to 0.3 while the name is empty (Disabled in Figma). Every frame keeps the heading "Add home address" under the sheet, also the ones titled "Add a place".

Built from: NavTop, Sheet [InputInline, InputInline, Button]

Copy: "Add home address" · "Place name" · "e.g home, work, school" · "Home" · "Address" · "456 Elm Street, Vehicle Bay" · "Add"

### places / add-place · home-name-empty

`places/add-place@home-name-empty` · Figma `26296:273549`

Name cleared. The placeholder on this frame is written "e.g. home, work, school", with a full stop the other frames do not have. Takes its layout from home-default.

Built from: NavTop, Sheet [InputInline, InputInline, Button]

Copy: "Add home address" · "Place name" · "e.g. home, work, school" · "Address" · "456 Elm Street, Vehicle Bay" · "Add"

### places / add-place · home-name-entered

`places/add-place@home-name-entered` · Figma `26296:273873`

A name typed in. Takes its layout from home-default.

Built from: NavTop, Sheet [InputInline, InputInline, Button]

Copy: "Add home address" · "Place name" · "e.g home, work, school" · "Casa dolce casa" · "Address" · "456 Elm Street, Vehicle Bay" · "Add"

### places / add-place · map-pin-named

`places/add-place@map-pin-named` · Figma `26376:72054`

A map pin, named. Takes its layout from home-default.

Built from: NavTop, Sheet [InputInline, InputInline, Button]

Copy: "Add home address" · "Add a place" · "Place name" · "e.g home, work, school" · "Office" · "Address" · "(1.290270, 103.851959)" · "Add"

### places / add-place · map-pin-without-name

`places/add-place@map-pin-without-name` · Figma `26370:70585`

A map pin with no address: coordinates, no name yet. Takes its layout from home-default.

Built from: NavTop, Sheet [InputInline, InputInline, Button]

Copy: "Add home address" · "Add a place" · "Place name" · "e.g home, work, school" · "Address" · "(1.290270, 103.851959)" · "Add"

### places / add-place · member-location-empty

`places/add-place@member-location-empty` · Figma `26387:108714`

Opened from a member's location, no name yet. Takes its layout from home-default.

Built from: NavTop, Sheet [InputInline, InputInline, Button]

Copy: "Add home address" · "Add a place" · "Place name" · "e.g home, work, school" · "Address" · "669 Las Vegas Blvd" · "Add"

### places / add-place · member-location-first-place

`places/add-place@member-location-first-place` · Figma `28375:134010`

Opened from a member's location for the family's first place. Takes its layout from home-default.

Built from: NavTop, Sheet [InputInline, InputInline, Button]

Copy: "Add home address" · "Add a place" · "Place name" · "e.g home, work, school" · "Casa dolce casa" · "Address" · "669 Las Vegas Blvd" · "Add"

### places / add-place · member-location-named

`places/add-place@member-location-named` · Figma `26391:108999`

Opened from a member's location, named. Takes its layout from home-default.

Built from: NavTop, Sheet [InputInline, InputInline, Button]

Copy: "Add home address" · "Add a place" · "Place name" · "e.g home, work, school" · "Mom’s office" · "Address" · "669 Las Vegas Blvd" · "Add"

### places / add-place · suggested-name

`places/add-place@suggested-name` · Figma `26370:69878`

Opened from a point chosen on the map: the name is suggested from the address, and the long address is cut at the end of the line. Takes its layout from home-default.

Built from: NavTop, Sheet [InputInline, InputInline, Button]

Copy: "Add home address" · "Add a place" · "Place name" · "e.g home, work, school" · "560/33 Truong Chinh street" · "Address" · "Lô 33 – Dãy NO1A, Khu đô thị mới Sài Đồng, phường Phúc Đồng, quận Long Biên, thành phố Hà Nội." · "Add"

### places / address-search · add-place-empty

`places/address-search@add-place-empty` · Figma `26363:69537`

The same search opened from the map to add any place. Takes its layout from results.

Built from: NavTop [Button], SearchBar, ListItem [Icon]

Copy: "Choose on map" · "Add a place" · "Search for a place or address"

### places / address-search · change-address-current

`places/address-search@change-address-current` · Figma `26296:277483`

Change address, opened with the current address in the field and one result. In Figma the field on this frame is a detached copy of the search bar. Takes its layout from results.

Built from: NavTop [Button], SearchBar, ListItem [Icon]

Copy: "Choose on map" · "Change address" · "Search for a place or address" · "456 Elm Street, Vehicle Bay" · "Maplewood Heights Dr."

### places / address-search · change-address-empty

`places/address-search@change-address-empty` · Figma `26411:84728`

The same search opened to change a place's address, nothing typed. Takes its layout from results.

Built from: NavTop [Button], SearchBar, ListItem [Icon]

Copy: "Choose on map" · "Change address" · "Search for a place or address"

### places / address-search · change-address-new

`places/address-search@change-address-new` · Figma `26363:65406`

Change address with a new address typed and one result. Takes its layout from results.

Built from: NavTop [Button], SearchBar, ListItem [Icon]

Copy: "Choose on map" · "Change address" · "Search for a place or address" · "321 Motorway, Unit 7" · "Maplewood Creek Apartment"

### places / address-search · empty

`places/address-search@empty` · Figma `26278:256085`

Search not started: placeholder and keyboard. Takes its layout from results.

Built from: NavTop [Button], SearchBar, ListItem [Icon]

Copy: "Choose on map" · "Add home address" · "Search for a place or address"

### places / address-search · no-results-keyboard-hidden

`places/address-search@no-results-keyboard-hidden` · Figma `26522:104932`

A search with no results after the keyboard was put away: the field is not focused. Takes its layout from results.

Built from: NavTop [Button], SearchBar, ListItem [Icon]

Copy: "Choose on map" · "Add home address" · "Search for a place or address" · "The Area 51 Cappaliendocia" · "No results found"

### places / address-search · no-results

`places/address-search@no-results` · Figma `26370:70919`

A search with no results, keyboard up. Takes its layout from results.

Built from: NavTop [Button], SearchBar, ListItem [Icon]

Copy: "Choose on map" · "Add home address" · "Search for a place or address" · "The Area 51 Cappaliendocia" · "No results found"

### places / address-search · results

`places/address-search@results` · Figma `26296:270602`

Address search with results, the keyboard up. The layout of every address-search state lives here. Built 2026-12-04. The Choose on map button is a detached frame in Figma. In Figma the last two results have their address in the tertiary colour and the others in the secondary; secondary is used for all.

Built from: NavTop [Button], SearchBar, ListItem [Icon] ×6

Copy: "Choose on map" · "Add home address" · "Search for a place or address" · "Maple" · "Maplewood Heights Dr." · "456 Elm Street, Vehicle Bay"

### places / choose-on-map · address-only

`places/choose-on-map@address-only` · Figma `26321:286053`

An address was found but no place name. Takes its layout from place-and-address.

Built from: Image sample/map-places, MapPin, Button, Card [Button]

Copy: "Lô 33 – Dãy NO1A, Khu đô thị mới Sài Đồng, phường Phúc Đồng, quận Long Biên, thành phố Hà Nội." · "Choose this address"

### places / choose-on-map · change-map-selection

`places/choose-on-map@change-map-selection` · Figma `26522:105355`

Changing a place's address on the map: the pin carries the place's own picture. Takes its layout from place-and-address.

Built from: Image sample/map-places, MapPin, Button, Card [Button]

Copy: "123 Maplewood Heights Dr." · "Choose this address"

### places / choose-on-map · change-move-pin

`places/choose-on-map@change-move-pin` · Figma `26411:84588`

Changing the address of a place saved from a map pin: the same content as coordinates-only. Takes its layout from place-and-address.

Built from: Image sample/map-places, MapPin, Button, Card [Button]

Copy: "(1.290270, 103.851959)" · "Choose this address"

### places / choose-on-map · change-new-map-address

`places/choose-on-map@change-new-map-address` · Figma `26522:105594`

A new address picked on the map, with a second round button at the right of the close button. Figma moves the map picture 230 to the right on this frame; the layout keeps the shared position. Takes its layout from place-and-address.

Built from: Image sample/map-places, MapPin, Button ×2, Card [Button]

Copy: "Maplewood Creek Apartment" · "321 Motorway, Unit 7" · "Choose this address"

### places / choose-on-map · coordinates-only

`places/choose-on-map@coordinates-only` · Figma `26328:31956`

No address at this point: coordinates. Takes its layout from place-and-address.

Built from: Image sample/map-places, MapPin, Button, Card [Button]

Copy: "(1.290270, 103.851959)" · "Choose this address"

### places / choose-on-map · loading

`places/choose-on-map@loading` · Figma `26370:69771`

While the address is being looked up: three grey bars. Figma's bars are a faint gradient; a flat 5% tint is used. Takes its layout from place-and-address.

Built from: Image sample/map-places, MapPin, Button, Card

### places / choose-on-map · place-and-address

`places/choose-on-map@place-and-address` · Figma `26313:285084`

Choose on map: a pin at the centre and a card with the place found there. The layout of every choose-on-map state lives here. Built 2026-12-07. The panel is placed from the bottom of the screen and grows upwards. The paddings in data reproduce Figma's hand-set spacing: the address sits in a 50 pt list row on some frames (1 above and below), in a 24 pt text with 12 above and below the whole content on the coordinates frames, and plain on the change-address frames.

Built from: Image sample/map-places, MapPin, Button, Card [Button]

Copy: "560/33 Truong Chinh street" · "Lô 33 – Dãy NO1A, Khu đô thị mới Sài Đồng, phường Phúc Đồng, quận Long Biên, thành phố Hà Nội." · "Choose this address"

### places / notification-limit · after-adding

`places/notification-limit@after-adding` · Figma `26313:285519`

Shown after a place was added when the family's plan allows no more place notifications. The layout lives here. Built 2026-12-07. The picture and the Upgrade button sit at fixed places, as in Figma; the picture is exported from Figma as one image.

Built from: Image illustration/place-limit, Button, NavTop

Copy: "Upgrade" · "You’ve reached your place notification limit" · "Your place was added successfully. To enable arrival & departure notifications for this place, upgrade your family plan or disable notifications for another place."

### places / notification-limit · turning-on

`places/notification-limit@turning-on` · Figma `26408:75396`

The same screen when notifications are turned on for a place that already exists. Takes its layout from after-adding.

Built from: Image illustration/place-limit, Button, NavTop

Copy: "Upgrade" · "You’ve reached your place notification limit" · "To enable arrival & departure notifications for this place, upgrade your family plan or disable notifications for another place."

### places / place-details · actions-menu

`places/place-details@actions-menu` · Figma `26296:276836`

The actions sheet over Place details (Edit name, Change address, Remove place). Figma has this frame twice (26296:276836 and 26408:78302) with the same content. The tiles and the row are detached frames in Figma, as on Family details (P-19). Takes its layout from alerts-on.

Built from: Image sample/map-places, Icon, MapPin, Button, Card [Image sample/place-living-room, Button, Switch], Sheet [Icon, Icon, Icon]

Copy: "Clear sky" · "Edit" · "Home sweet Home" · "123 Maplewood Heights Dr." · "Get alerts if someone leaves or arrives" · "True" · "Edit name" · "Change address" · "Remove place"

### places / place-details · address-updated

`places/place-details@address-updated` · Figma `26363:65669`

After the address was changed, with a message. Takes its layout from alerts-on.

Built from: Image sample/map-places, Icon, MapPin, Button, Card [Image sample/place-living-room, Button, Switch], Snackbar

Copy: "Clear sky" · "Edit" · "Casa dolce casa" · "321 Motorway, Unit 7" · "Get alerts if someone leaves or arrives" · "True" · "Address updated"

### places / place-details · alerts-off

`places/place-details@alerts-off` · Figma `26408:75273`

Alerts off. Takes its layout from alerts-on.

Built from: Image sample/map-places, Icon, MapPin, Button, Card [Image sample/place-living-room, Button, Switch]

Copy: "Clear sky" · "Edit" · "Casa dolce casa" · "456 Elm Street, Vehicle Bay" · "Get notified when a family member arrives or leaves" · "False"

### places / place-details · alerts-on

`places/place-details@alerts-on` · Figma `26289:270466`

Place details over the map, alerts on. The layout of the Place details states lives here; the others take it with layoutFrom. Built 2026-12-04. The close button and the card are placed from the bottom of the screen (40 above it), so the card grows upwards when the name takes two lines, as in Figma. The weather pill is a detached frame in Figma, drawn here without its shadow. The card's shadow is the library's, not the smaller one Figma has on this card.

Built from: Image sample/map-places, Icon, MapPin, Button, Card [Image sample/place-living-room, Button, Switch]

Copy: "Clear sky" · "Edit" · "Casa dolce casa" · "456 Elm Street, Vehicle Bay" · "Get notified when a family member arrives or leaves" · "True"

### places / place-details · delete-confirm

`places/place-details@delete-confirm` · Figma `26349:94209`

The delete question over Place details. The text carries a literal {place name} in Figma; the place's name is used here. Takes its layout from alerts-on.

Built from: Image sample/map-places, Icon, MapPin, Button, Card [Image sample/place-living-room, Button, Switch], Modal [Button ×2]

Copy: "Clear sky" · "Edit" · "Casa dolce casa" · "456 Elm Street, Vehicle Bay" · "Get alerts if someone leaves or arrives" · "True" · "Delete Casa dolce casa from your family?" · "Cancel" · "Delete"

### places / place-details · edit-name-edited

`places/place-details@edit-name-edited` · Figma `26363:65917`

The edit-name dialog with a new, long name typed in. The Save button is the current brand green here (P-11). Takes its layout from alerts-on.

Built from: Image sample/map-places, Icon, MapPin, Button, Card [Image sample/place-living-room, Button, Switch], Modal [InputInline, Button ×2]

Copy: "Clear sky" · "Edit" · "Home sweet Home" · "123 Maplewood Heights Dr." · "Get alerts if someone leaves or arrives" · "True" · "e.g home, work, school" · "Finca El Encanto del Valle Verde" · "Cancel" · "Save"

### places / place-details · edit-name-empty

`places/place-details@edit-name-empty` · Figma `26391:115778`

The edit-name dialog after the name was cleared: a placeholder, no clear button, and Save faded to 0.3 (Disabled in Figma). The Save button is the current brand green here (P-11). Takes its layout from alerts-on.

Built from: Image sample/map-places, Icon, MapPin, Button, Card [Image sample/place-living-room, Button, Switch], Modal [InputInline, Button ×2]

Copy: "Clear sky" · "Edit" · "Home sweet Home" · "123 Maplewood Heights Dr." · "Get alerts if someone leaves or arrives" · "True" · "e.g home, work, school" · "Cancel" · "Save"

### places / place-details · edit-name

`places/place-details@edit-name` · Figma `26296:277164`

The edit-name dialog with the current name and the keyboard. The Save button is the current brand green here (P-11). Takes its layout from alerts-on.

Built from: Image sample/map-places, Icon, MapPin, Button, Card [Image sample/place-living-room, Button, Switch], Modal [InputInline, Button ×2]

Copy: "Clear sky" · "Edit" · "Home sweet Home" · "123 Maplewood Heights Dr." · "Get alerts if someone leaves or arrives" · "True" · "e.g home, work, school" · "Casa dolce casa" · "Cancel" · "Save"

### places / place-details · map-pin-notice

`places/place-details@map-pin-notice` · Figma `26408:76088`

The notice shown when the address of a place saved from a map pin is changed: two buttons one under another. Takes its layout from alerts-on.

Built from: Image sample/map-places, Icon, MapPin, Button, Card [Image sample/place-living-room, Button, Switch], Modal [Button ×2]

Copy: "Clear sky" · "Edit" · "Office" · "(1.290270, 103.851959)" · "Get alerts if someone leaves or arrives" · "True" · "This place was saved as a pin on the map, so it doesn’t have a street address. You can move the pin or search for an address instead." · "Choose on map" · "Search for an address"

### places / place-details · name-updated

`places/place-details@name-updated` · Figma `26363:65797`

After the place was renamed to a long name (two lines), with a message. Takes its layout from alerts-on.

Built from: Image sample/map-places, Icon, MapPin, Button, Card [Image sample/place-living-room, Button, Switch], Snackbar

Copy: "Clear sky" · "Edit" · "Finca El Encanto del Valle Verde" · "456 Elm Street, Vehicle Bay" · "Get alerts if someone leaves or arrives" · "True" · "Place name updated"

### places / place-details · saved-map-pin

`places/place-details@saved-map-pin` · Figma `26380:73955`

A place saved from a map pin: the address is a pair of coordinates. Figma shows another picture in the pin on this frame; the sample one is used. Takes its layout from alerts-on.

Built from: Image sample/map-places, Icon, MapPin, Button, Card [Image sample/place-living-room, Button, Switch]

Copy: "Clear sky" · "Edit" · "Office" · "(1.290270, 103.851959)" · "Get alerts if someone leaves or arrives" · "True"

## Pricing

### pricing / paywall · account-required-redeem

`pricing/paywall@account-required-redeem` · Figma `27725:73638`

The same dialog over Protect yearly without a trial, with the Redeem code button in the top bar.

Built from: ButtonDock [Card [Radio] ×2, Button], NavTop [Button], Card ×2, Modal [Button ×2]

Copy: "₫" · "139,000" · "Monthly" · "1,399,000" · "Yearly" · "Billed yearly. Cancel anytime." · "Purchase Protect" · "Redeem code" · "Protect your family without limits" · "Choose the best plan for The Samarins" · "Care" · "Most popular" …

### pricing / paywall · account-required

`pricing/paywall@account-required` · Figma `27607:166959`

Purchase tapped without an account: a dialog asks to create one. Over Care monthly.

Built from: ButtonDock [Card [Radio] ×2, Button], NavTop, Card ×2, Modal [Button ×2]

Copy: "₫" · "89,000" · "Monthly" · "899,000" · "Yearly" · "14 days free, then ₫89,000/month. Cancel anytime." · "Purchase Care" · "Protect your family without limits" · "Choose the best plan for The Samarins" · "Care" · "Most popular" · "Protect" …

### pricing / paywall · care-monthly

`pricing/paywall@care-monthly` · Figma `27641:92904`

Care and monthly selected, with a free trial. From the 1130-high frame, which shows the whole content; here the dock is fixed as on the 852-high frames.

Built from: ButtonDock [Card [Radio] ×2, Button], NavTop, Card ×2

Copy: "₫" · "89,000" · "Monthly" · "899,000" · "Yearly" · "14 days free, then ₫89,000/month. Cancel anytime." · "Purchase Care" · "Protect your family without limits" · "Choose the best plan for The Samarins" · "Care" · "Most popular" · "Protect" …

### pricing / paywall · continue-on-android

`pricing/paywall@continue-on-android` · Figma `27607:166066`

The purchaser bought the plan on Android and must change it there.

Built from: ButtonDock [Card [Radio] ×2, Button], NavTop, Card ×2, Modal [Button]

Copy: "₫" · "89,000" · "Monthly" · "899,000" · "Yearly" · "14 days free, then ₫89,000/month. Cancel anytime." · "Purchase Care" · "Protect your family without limits" · "Choose the best plan for The Samarins" · "Care" · "Most popular" · "Protect" …

### pricing / paywall · continue-on-ios

`pricing/paywall@continue-on-ios` · Figma `27607:166347`

The purchaser bought the plan on iOS and must change it there.

Built from: ButtonDock [Card [Radio] ×2, Button], NavTop, Card ×2, Modal [Button]

Copy: "₫" · "89,000" · "Monthly" · "899,000" · "Yearly" · "14 days free, then ₫89,000/month. Cancel anytime." · "Purchase Care" · "Protect your family without limits" · "Choose the best plan for The Samarins" · "Care" · "Most popular" · "Protect" …

### pricing / paywall · protect-current-plan

`pricing/paywall@protect-current-plan` · Figma `27565:119847`

The purchaser already has Protect monthly: that choice is shown and the button is disabled.

Built from: ButtonDock [Card [Radio] ×2, Button], NavTop, Card ×2

Copy: "₫" · "139,000" · "Monthly" · "1,399,000" · "Yearly" · "This is your current plan." · "Purchase Protect" · "Protect your family without limits" · "Choose the best plan for The Samarins" · "Care" · "Most popular" · "Protect" …

### pricing / paywall · protect-yearly

`pricing/paywall@protect-yearly` · Figma `27573:120826`

Protect and yearly selected, with a free trial. The layout of the paywall lives here; the other states take it with layoutFrom. Built 2026-12-07 from the 852-high frame: the dock is fixed at the bottom (a Free layer with over) and the content scrolls under it. A selected plan card and column are drawn from the data (fill, stroke, pattern picture, colours). The Protect card's pattern is placed by eye: Figma tiles it and the exact offset was not found. Braces in Figma's texts are localization variables, filled with sample content.

Built from: ButtonDock [Card [Radio] ×2, Button], NavTop, Card ×2

Copy: "₫" · "139,000" · "Monthly" · "1,399,000" · "Yearly" · "14 days free, then ₫1,399,000/year. Cancel any time." · "Purchase Protect" · "Protect your family without limits" · "Choose the best plan for The Samarins" · "Care" · "Most popular" · "Protect" …

### pricing / paywall · purchase-confirm

`pricing/paywall@purchase-confirm` · Figma `27040:118704`

Where the system's own purchase sheet appears. Figma only marks the place with a box that says "Purchase confirm OS"; drawn as a dialog with that title.

Built from: ButtonDock [Card [Radio] ×2, Button], NavTop, Card ×2, Modal

Copy: "₫" · "89,000" · "Monthly" · "899,000" · "Yearly" · "14 days free, then ₫89,000/month. Cancel anytime." · "Purchase Care" · "Protect your family without limits" · "Choose the best plan for The Samarins" · "Care" · "Most popular" · "Protect" …

### pricing / paywall · purchaser-required

`pricing/paywall@purchaser-required` · Figma `27607:166627`

Another member opened the paywall: only the purchaser can change the plan. Figma shows {alias_name}/{name}/{email}; filled with sample content.

Built from: ButtonDock [Card [Radio] ×2, Button], NavTop, Card ×2, Modal [Button]

Copy: "₫" · "89,000" · "Monthly" · "899,000" · "Yearly" · "14 days free, then ₫89,000/month. Cancel anytime." · "Purchase Care" · "Protect your family without limits" · "Choose the best plan for The Samarins" · "Care" · "Most popular" · "Protect" …

### pricing / paywall · server-error

`pricing/paywall@server-error` · Figma `27648:99111`

The purchase could not be started. Figma's frame has the Android status bar; drawn with the iOS one.

Built from: ButtonDock [Card [Radio] ×2, Button], NavTop, Card ×2, Modal [Button ×2]

Copy: "₫" · "89,000" · "Monthly" · "899,000" · "Yearly" · "14 days free, then ₫89,000/month. Cancel any time." · "Purchase Care" · "Protect your family without limits" · "Choose the best plan for The Samarins" · "Care" · "Most popular" · "Protect" …

### pricing / plan-notice · activated-care

`pricing/plan-notice@activated-care` · Figma `27641:94074`

Another member sees that the family now has a plan. The line under the card lies under the dock until the content is scrolled, as in Figma.

Built from: ButtonDock [Button], NavTop, Image illustration/plan-care, Card [Icon]

Copy: "I understand" · "You’re now using KinSense Care" · "The family The Samarins is now protected with KinSense Care. Your benefits include:" · "Smart arrival & departure notifications for up to 5 saved places" · "Renews on 25 Dec 2027, managed by lehoangthao13@gmail.com"

### pricing / plan-notice · activated-protect

`pricing/plan-notice@activated-protect` · Figma `27641:94258`

Another member sees that the family now has a plan. The line under the card lies under the dock until the content is scrolled, as in Figma.

Built from: ButtonDock [Button], NavTop, Image illustration/plan-protect, Card [Icon]

Copy: "I understand" · "You’re now using KinSense Protect" · "The family The Samarins is now protected with KinSense Protect. Your benefits include:" · "Smart arrival & departure notifications for unlimited saved places" · "Renews on 25 Dec 2027, managed by lehoangthao13@gmail.com"

### pricing / plan-notice · cancelled-care

`pricing/plan-notice@cancelled-care` · Figma `27040:117874`

The purchaser's plan was cancelled and the family is back on the Free plan.

Built from: ButtonDock [Button], NavTop, Image illustration/plan-cancelled, Card [Icon]

Copy: "Renew Care" · "Your family plan was cancelled" · "Your Care plan for The Samarins has been cancelled. This family has been moved to the Free plan. Renew Care to restore these benefits:" · "Smart arrival & departure notifications for up to 5 saved places"

### pricing / plan-notice · cancelled-protect

`pricing/plan-notice@cancelled-protect` · Figma `27648:97486`

The purchaser's plan was cancelled and the family is back on the Free plan.

Built from: ButtonDock [Button], NavTop, Image illustration/plan-cancelled, Card [Icon]

Copy: "Renew Protect" · "Your family plan was cancelled" · "Your Protect plan for The Samarins has been cancelled. This family has been moved to the Free plan. Renew Protect to restore these benefits:" · "Smart arrival & departure notifications for unlimited saved places"

### pricing / plan-notice · payment-failed-care

`pricing/plan-notice@payment-failed-care` · Figma `27040:117814`

The purchaser's payment failed and the family is back on the Free plan. The layout of the six plan notices (payment failed, cancelled, activated) lives here. Built 2026-12-07. The pictures are exported from Figma with the screen's pale background in them, so they belong at this place on this background. Braces in Figma's texts are localization variables, filled with sample content.

Built from: ButtonDock [Button], NavTop, Image illustration/payment-failed, Card [Icon]

Copy: "Renew Care" · "Your payment failed" · "Your payment for The Samarins couldn’t be completed. This family has been moved to the Free plan. Renew Care to restore these benefits:" · "Smart arrival & departure notifications for up to 5 saved places"

### pricing / plan-notice · payment-failed-protect

`pricing/plan-notice@payment-failed-protect` · Figma `27648:94940`

The purchaser's payment failed and the family is back on the Free plan.

Built from: ButtonDock [Button], NavTop, Image illustration/payment-failed, Card [Icon]

Copy: "Renew Protect" · "Your payment failed" · "Your payment for The Samarins couldn’t be completed. This family has been moved to the Free plan. Renew Protect to restore these benefits:" · "Smart arrival & departure notifications for unlimited saved places"

### pricing / redeem-code · code-entered

`pricing/redeem-code@code-entered` · Figma `27648:97632`

The system's redeem screen with a code typed in. Built 2026-12-07. The app icon is one picture from Figma.

Built from: NavTop, Image illustration/app-icon

Copy: "Redeem Code for KinSense" · "HTNTXO"

### pricing / redeem-offer · confirmation

`pricing/redeem-offer@confirmation` · Figma `27040:117934`

The offer to redeem, with its terms. Built 2026-12-07. The dock is drawn white without the library dock's shadow.

Built from: ButtonDock [Button ×2], NavTop, Image illustration/redeem-offer

Copy: "Redeem offer" · "Terms and Conditions" · "KinSense Care" · "1 month free, then $5.99/month"

## Settings

### settings / about · default

`settings/about@default` · Figma `24777:101203`

About KinSense: three rows. Built 2026-12-07. The pages behind them (FAQs 24777:101265, Terms 24777:101258, Privacy 24777:101272, 24777:101279) are long texts and are not built, as agreed for such screens.

Built from: NavTop, Card [ListItem [Icon, Icon]] ×3

Copy: "About KinSense" · "FAQs" · "Privacy Policy" · "Terms of Service"

### settings / account · apple

`settings/account@apple` · Figma `24777:98994`

Signed in with Apple.

Built from: NavTop, Card [ListItem [Icon] ×4], Button

Copy: "Account" · "Joined 42 days ago" · "Roman Samarin" · "Signed in with Apple" · "roman.vas@privaterelay.appleid.com" · "You have" · "2 families • 5 members" · "15 places" · "Delete account"

### settings / account · email

`settings/account@email` · Figma `24777:98559`

Signed in with an email address.

Built from: NavTop, Card [ListItem [Icon] ×4], Button

Copy: "Account" · "Joined 42 days ago" · "Roman Samarin" · "roman.vas@gmail.com" · "You have" · "2 families • 5 members" · "15 places" · "Delete account"

### settings / account · google

`settings/account@google` · Figma `24777:99586`

The account, signed in with Google. The layout of the four states lives here. Built 2026-12-07. The thin line is drawn as a 1 pt box. Figma's frame is named 'Map view - caregiver'.

Built from: NavTop, Card [ListItem [Icon] ×4], Button

Copy: "Account" · "Joined 42 days ago" · "Roman Samarin" · "Signed in with Google" · "roman.vas@gmail.com" · "You have" · "2 families • 5 members" · "15 places" · "Delete account"

### settings / account · guest

`settings/account@guest` · Figma `24777:81530`

A guest: no sign-in row, and the button deletes the guest account.

Built from: NavTop, Card [ListItem [Icon] ×3], Button

Copy: "Account" · "Joined as a guest 42 days ago" · "Roman Samarin" · "You have" · "2 families • 5 members" · "15 places" · "Delete guest account"

### settings / avatar-crop · default

`settings/avatar-crop@default` · Figma `24751:182827`

Change avatar: place the photo in the square. A dark screen. The photo is the sample portrait, made taller with a blurred copy of its own edges (Figma's photo is not used). The square cannot be moved yet. Built 2026-12-08.

Built from: Image sample/avatar-crop, NavTop, Button, Button

Copy: "Change avatar" · "Done"

### settings / delete-account · confirm

`settings/delete-account@confirm` · Figma `25011:84736`

After Delete permanently: the confirmation.

Built from: Button, NavTop, Chip ×6, Modal [Button ×2]

Copy: "Delete permanently" · "Delete account" · "Deleting your account will remove you from all families on KinSense and permanently erase your data. Please note:" · "• This action cannot be undone. You’ll be logged out immediately." · "• Your subscription will not be cancelled automatically. Open Subscription Settings and cancel it there." · "Tell us how we can improve (optional)" · "Hard to use" · "Privacy concerns" · "Too expensive" · "Payment issues" · "No longer needed" · "Other" …

### settings / delete-account · default

`settings/delete-account@default` · Figma `24936:72256`

Delete account, reached from Account. The layout of the four states lives here. Built 2026-12-08.

Built from: Button, NavTop, Chip ×6

Copy: "Delete permanently" · "Delete account" · "Deleting your account will remove you from all families on KinSense and permanently erase your data. Please note:" · "• This action cannot be undone. You’ll be logged out immediately." · "• Your subscription will not be cancelled automatically. Open Subscription Settings and cancel it there." · "Tell us how we can improve (optional)" · "Hard to use" · "Privacy concerns" · "Too expensive" · "Payment issues" · "No longer needed" · "Other"

### settings / delete-account · deleting

`settings/delete-account@deleting` · Figma `25011:84899`

After Delete: the loading box. The ring is drawn still.

Built from: Button, NavTop, Chip ×6, Modal

Copy: "Delete permanently" · "Delete account" · "Deleting your account will remove you from all families on KinSense and permanently erase your data. Please note:" · "• This action cannot be undone. You’ll be logged out immediately." · "• Your subscription will not be cancelled automatically. Open Subscription Settings and cancel it there." · "Tell us how we can improve (optional)" · "Hard to use" · "Privacy concerns" · "Too expensive" · "Payment issues" · "No longer needed" · "Other"

### settings / delete-account · reason-selected

`settings/delete-account@reason-selected` · Figma `24777:84282`

One reason picked.

Built from: Button, NavTop, Chip ×6

Copy: "Delete permanently" · "Delete account" · "Deleting your account will remove you from all families on KinSense and permanently erase your data. Please note:" · "• This action cannot be undone. You’ll be logged out immediately." · "• Your subscription will not be cancelled automatically. Open Subscription Settings and cancel it there." · "Tell us how we can improve (optional)" · "Hard to use" · "Privacy concerns" · "Too expensive" · "Payment issues" · "No longer needed" · "Other"

### settings / email-in-use · default

`settings/email-in-use@default` · Figma `24777:85718`

Create account with an email that already has a KinSense profile. Built 2026-12-08.

Built from: Button ×2, NavTop

Copy: "Replace existing data" · "Cancel" · "This email is already in use" · "The email casanova@gmail.com is already linked to another KinSense profile." · "If you continue, the current data on this device (Banehallow the Lycanthrope XIII) will replace the existing data linked to this email. This action cannot be undone." · "Do you want to continue?"

### settings / email-in-use · replace-confirm

`settings/email-in-use@replace-confirm` · Figma `24777:101580`

After Replace existing data: the confirmation.

Built from: Button ×2, NavTop, Modal [Button ×2]

Copy: "Replace existing data" · "Cancel" · "This email is already in use" · "The email casanova@gmail.com is already linked to another KinSense profile." · "If you continue, the current data on this device (Banehallow the Lycanthrope XIII) will replace the existing data linked to this email. This action cannot be undone." · "Do you want to continue?" · "Replace all data?" · "Everything linked to casanova@gmail.com will be replaced. This can’t be undone. Not sure? We’re happy to help at support@getkinsense.com." · "Replace"

### settings / feedback · filled

`settings/feedback@filled` · Figma `24777:96500`

Rated 3, two topics picked and a note written. Figma shows the note scrolled inside the field; here it is shown from its start and the field grows.

Built from: Button, NavTop, Card [Icon, Icon, Icon, Icon, Icon, Icon], Chip ×7, InputTextarea

Copy: "Send feedback" · "Feedback" · "Love KinSense? Tell others. Missing something? Tell us." · "We still have room to improve" · "Tell us how we can improve (optional)" · "Map accuracy" · "Activity detection" · "Incorrect info" · "Notifications" · "Ease of use" · "Payment issues" · "App performance" …

### settings / feedback · not-rated

`settings/feedback@not-rated` · Figma `24562:84844`

Feedback before a rating is given: only the card with five empty stars. Built 2026-12-04. The stars are loose Streamline frames in Figma, kept as product icons.

Built from: NavTop, Card [Icon, Icon, Icon, Icon, Icon]

Copy: "Feedback" · "Love KinSense? Tell others. Missing something? Tell us." · "How’s your experience so far?"

### settings / feedback · rate-limited

`settings/feedback@rate-limited` · Figma `27259:160029`

Send feedback again too soon.

Built from: Button, NavTop, Card [Icon, Icon, Icon, Icon, Icon, Icon], Chip ×7, InputTextarea, Modal [Button]

Copy: "Send feedback" · "Feedback" · "Love KinSense? Tell others. Missing something? Tell us." · "That means a lot to us" · "Tell us how we can improve (optional)" · "Map accuracy" · "Activity detection" · "Incorrect info" · "Notifications" · "Ease of use" · "Payment issues" · "App performance" …

### settings / feedback · rated-1

`settings/feedback@rated-1` · Figma `25011:87108`

Feedback after a rating of 1. Takes its layout from rated-3.

Built from: Button, NavTop, Card [Icon, Icon, Icon, Icon, Icon, Icon], Chip ×7, InputTextarea

Copy: "Send feedback" · "Feedback" · "Love KinSense? Tell others. Missing something? Tell us." · "Oh no, we missed the mark" · "Tell us how we can improve (optional)" · "Map accuracy" · "Activity detection" · "Incorrect info" · "Notifications" · "Ease of use" · "Payment issues" · "App performance" …

### settings / feedback · rated-2

`settings/feedback@rated-2` · Figma `25011:87372`

Feedback after a rating of 2. Takes its layout from rated-3.

Built from: Button, NavTop, Card [Icon, Icon, Icon, Icon, Icon, Icon], Chip ×7, InputTextarea

Copy: "Send feedback" · "Feedback" · "Love KinSense? Tell others. Missing something? Tell us." · "Thanks for being honest" · "Tell us how we can improve (optional)" · "Map accuracy" · "Activity detection" · "Incorrect info" · "Notifications" · "Ease of use" · "Payment issues" · "App performance" …

### settings / feedback · rated-3

`settings/feedback@rated-3` · Figma `24562:84479`

Feedback after a rating of 3. The layout of all five rated states lives here; the others take it with layoutFrom and differ only in data (heading, face, stars). Built 2026-12-04. The Send button sits at a fixed place near the bottom, as in Figma. Stars and faces are loose Streamline frames in Figma, kept as product icons. The Send button is #b4e544 here (the current brand green), not the older green most KinSense screens still carry (P-11), so its fill is set on the instance.

Built from: Button, NavTop, Card [Icon, Icon, Icon, Icon, Icon, Icon], Chip ×7, InputTextarea

Copy: "Send feedback" · "Feedback" · "Love KinSense? Tell others. Missing something? Tell us." · "We still have room to improve" · "Tell us how we can improve (optional)" · "Map accuracy" · "Activity detection" · "Incorrect info" · "Notifications" · "Ease of use" · "Payment issues" · "App performance" …

### settings / feedback · rated-4

`settings/feedback@rated-4` · Figma `25011:87632`

Feedback after a rating of 4. Takes its layout from rated-3.

Built from: Button, NavTop, Card [Icon, Icon, Icon, Icon, Icon, Icon], Chip ×7, InputTextarea

Copy: "Send feedback" · "Feedback" · "Love KinSense? Tell others. Missing something? Tell us." · "Glad KinSense is helping" · "Tell us how we can improve (optional)" · "Map accuracy" · "Activity detection" · "Incorrect info" · "Notifications" · "Ease of use" · "Payment issues" · "App performance" …

### settings / feedback · rated-5

`settings/feedback@rated-5` · Figma `25011:87894`

Feedback after a rating of 5. Takes its layout from rated-3.

Built from: Button, NavTop, Card [Icon, Icon, Icon, Icon, Icon, Icon], Chip ×7, InputTextarea

Copy: "Send feedback" · "Feedback" · "Love KinSense? Tell others. Missing something? Tell us." · "That means a lot to us" · "Tell us how we can improve (optional)" · "Map accuracy" · "Activity detection" · "Incorrect info" · "Notifications" · "Ease of use" · "Payment issues" · "App performance" …

### settings / feedback · sending

`settings/feedback@sending` · Figma `24993:84133`

After Send feedback: the loading box. The ring is drawn still.

Built from: Button, NavTop, Card [Icon, Icon, Icon, Icon, Icon, Icon], Chip ×7, InputTextarea, Modal

Copy: "Send feedback" · "Feedback" · "Love KinSense? Tell others. Missing something? Tell us." · "We still have room to improve" · "Tell us how we can improve (optional)" · "Map accuracy" · "Activity detection" · "Incorrect info" · "Notifications" · "Ease of use" · "Payment issues" · "App performance" …

### settings / language · english

`settings/language@english` · Figma `24777:92996`

Language list, built 2026-12-04. In Figma each row has a flag in the lead slot that is faded to 0 (it keeps its 24 pt place, which is what centres the name on the screen), and the check on the rows not chosen is faded to 0; the files leave the lead empty and set `checked`. The frame is named 'Welcome screen' in Figma.

Built from: NavTop, ListItem ×4

Copy: "Language" · "English" · "Español (Latinoamérica)" · "Filipino" · "Tiếng Việt"

### settings / language · spanish

`settings/language@spanish` · Figma `24777:100296`

Language list, built 2026-12-04. In Figma each row has a flag in the lead slot that is faded to 0 (it keeps its 24 pt place, which is what centres the name on the screen), and the check on the rows not chosen is faded to 0; the files leave the lead empty and set `checked`. The frame is named 'Welcome screen' in Figma. This state is the list after Spanish is chosen, with the title in Spanish.

Built from: NavTop, ListItem ×4

Copy: "Idioma" · "English" · "Español (Latinoamérica)" · "Filipino" · "Tiếng Việt"

### settings / permissions · all-off

`settings/permissions@all-off` · Figma `24562:92494`

Nothing granted: four cards, all off (live location is not offered before location is on). 984 pt long in Figma.

Built from: NavTop, Card [Icon, Switch, ListItem] ×4

Copy: "Permissions" · "Turn them all on for the best KinSense experience" · "False" · "Notifications are off" · "Your family may need you, and you won’t know. Allow notifications to stay connected."

### settings / permissions · all-on

`settings/permissions@all-on` · Figma `24625:100048`

Everything granted: five cards. 1122 pt long in Figma.

Built from: NavTop, Card [Icon, Switch, ListItem] ×5

Copy: "Permissions" · "Turn them all on for the best KinSense experience" · "True" · "Never miss an update" · "Get notified when your family needs you."

### settings / permissions · live-location-enabled

`settings/permissions@live-location-enabled` · Figma `24777:90577`

After turning live location on. Figma shows the list scrolled; here from the top.

Built from: NavTop, Card [Icon, Switch, ListItem] ×5, Snackbar

Copy: "Permissions" · "Turn them all on for the best KinSense experience" · "True" · "Never miss an update" · "Get notified when your family needs you." · "Live location enabled"

### settings / permissions · live-location-off

`settings/permissions@live-location-off` · Figma `24777:90161`

Permissions with five switches, the first one off. Built 2026-12-04. Figma's frame is 1122 high (it scrolls); the fade is set to end where it ends there. The cards are Style=Alpha restyled by hand on every instance to white with a stroke and a shadow. Since 2026-12-07 the layout of all permission states: the cards are drawn from `items` in the data.

Built from: NavTop, Card [Icon, Switch, ListItem] ×5

Copy: "Permissions" · "Turn them all on for the best KinSense experience" · "False" · "Live location is off" · "Your family can’t follow your journey in real time."

### settings / permissions · phone-activity-disabled

`settings/permissions@phone-activity-disabled` · Figma `25011:86522`

After turning phone activity off.

Built from: NavTop, Card [Icon, Switch, ListItem] ×5, Snackbar

Copy: "Permissions" · "Turn them all on for the best KinSense experience" · "True" · "Never miss an update" · "Get notified when your family needs you." · "Phone activity disabled"

### settings / permissions · phone-activity-turn-off-confirm

`settings/permissions@phone-activity-turn-off-confirm` · Figma `25011:85997`

Turning phone activity off asks first.

Built from: NavTop, Card [Icon, Switch, ListItem] ×5, Modal [Button ×2]

Copy: "Permissions" · "Turn them all on for the best KinSense experience" · "True" · "Never miss an update" · "Get notified when your family needs you." · "Turn off phone activity?" · "Your family won’t see when you’re on your phone, a small sign that you’re up and about. You can turn it back on anytime." · "Keep it on" · "Turn off"

### settings / permissions · turn-off-confirm

`settings/permissions@turn-off-confirm` · Figma `25011:85471`

Turning a system permission off: it has to be done in the device's Settings.

Built from: NavTop, Card [Icon, Switch, ListItem] ×5, Modal [Button ×2]

Copy: "Permissions" · "Turn them all on for the best KinSense experience" · "True" · "Never miss an update" · "Get notified when your family needs you." · "Turn off this permission?" · "You can manage permissions in your device Settings. Without this permission, some KinSense features may not work as expected." · "Open Settings" · "Cancel"

### settings / photo-picker · access-notice

`settings/photo-picker@access-notice` · Figma `24777:101552`

The picker when the app may not read the photo that was picked.

Built from: Image system/photo-picker-ios, Modal [Button]

Copy: "To change your avatar, please allow photo access in Settings." · "I understand"

### settings / photo-picker · default

`settings/photo-picker@default` · Figma `24639:113889`

Change avatar: the system's photo picker. A picture, because it is the system's own screen; Figma's is a screenshot too. Its photos of people are replaced by the photo of a laptop that is already in it, and its status bar is painted out (the Player draws one). Built 2026-12-08.

Built from: Image system/photo-picker-ios

### settings / settings · avatar-updated

`settings/settings@avatar-updated` · Figma `25270:157614`

After changing the avatar. Figma's photos here are of colleagues asleep and are not used; a sample picture stands in (Hien, 2026-12-07).

Built from: AvatarImage, NavTop [Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Card [ListItem [Icon]], Snackbar

Copy: "Tín Con 👶" · "Account" · "lehoangthao13@gmail.com" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Log out" · "Version 1.0.0 (48)" · "Avatar changed"

### settings / settings · data-replaced

`settings/settings@data-replaced` · Figma `25270:160920`

After signing in with an email that already had data: the other account's data is shown.

Built from: AvatarImage, NavTop [Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Card [ListItem [Icon]]

Copy: "Banehallow the Lycanthrope XIII" · "Account" · "casanova@gmail.com" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Log out" · "Version 1.0.0 (48)"

### settings / settings · edit-name-current

`settings/settings@edit-name-current` · Figma `24974:78517`

Edit name: the dialog opens with the current name.

Built from: AvatarImage, NavTop [Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Card [ListItem [Icon]], Modal [InputInline, Button ×2]

Copy: "Banehallow the Lycanthrope XIII" · "Account" · "lehoangthao13@gmail.com" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Log out" · "Version 1.0.0 (48)" · "What's your name?" …

### settings / settings · edit-name-edited

`settings/settings@edit-name-edited` · Figma `24974:79135`

Edit name: a new name typed.

Built from: AvatarImage, NavTop [Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Card [ListItem [Icon]], Modal [InputInline, Button ×2]

Copy: "Banehallow the Lycanthrope XIII" · "Account" · "lehoangthao13@gmail.com" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Log out" · "Version 1.0.0 (48)" · "What's your name?" …

### settings / settings · edit-name-empty

`settings/settings@edit-name-empty` · Figma `24974:78826`

Edit name: the field cleared; Save is faded.

Built from: AvatarImage, NavTop [Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Card [ListItem [Icon]], Modal [InputInline, Button ×2]

Copy: "Banehallow the Lycanthrope XIII" · "Account" · "lehoangthao13@gmail.com" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Log out" · "Version 1.0.0 (48)" · "What's your name?" …

### settings / settings · feedback-sent

`settings/settings@feedback-sent` · Figma `24993:84364`

Back in Settings after feedback was sent.

Built from: AvatarImage, NavTop [Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Card [ListItem [Icon]], Snackbar

Copy: "Banehallow the Lycanthrope XIII" · "Account" · "lehoangthao13@gmail.com" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Log out" · "Version 1.0.0 (48)" · "Thank you for your feedback ❤️"

### settings / settings · guest-avatar-account-required

`settings/settings@guest-avatar-account-required` · Figma `25270:158982`

A guest tried to change the avatar.

Built from: AvatarImage, NavTop [Button], Card [Image illustration/account-promo, Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Modal [Button ×2]

Copy: "Banehallow the Lycanthrope XIII" · "Keep your family data safe with an account." · "Create account" · "Account" · "Guest account" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Version 1.0.0 (48)" …

### settings / settings · guest-name-account-required

`settings/settings@guest-name-account-required` · Figma `25270:159523`

A guest tried to edit the name.

Built from: AvatarImage, NavTop [Button], Card [Image illustration/account-promo, Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Modal [Button ×2]

Copy: "Banehallow the Lycanthrope XIII" · "Keep your family data safe with an account." · "Create account" · "Account" · "Guest account" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Version 1.0.0 (48)" …

### settings / settings · guest-profile-actions

`settings/settings@guest-profile-actions` · Figma `25270:158440`

The guest's ⋯ sheet.

Built from: AvatarImage, NavTop [Button], Card [Image illustration/account-promo, Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Sheet [Icon, Icon]

Copy: "Banehallow the Lycanthrope XIII" · "Keep your family data safe with an account." · "Create account" · "Account" · "Guest account" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Version 1.0.0 (48)" …

### settings / settings · guest

`settings/settings@guest` · Figma `24993:82208`

A guest: the drawn avatar, a card inviting to create an account, no Log out row. 1033 pt long in Figma. Built 2026-12-07. The same screen is Figma's 'Transfer limit dismissed' (25270:160136).

Built from: AvatarImage, NavTop [Button], Card [Image illustration/account-promo, Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]]

Copy: "Banehallow the Lycanthrope XIII" · "Keep your family data safe with an account." · "Create account" · "Account" · "Guest account" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Version 1.0.0 (48)"

### settings / settings · logout-confirm

`settings/settings@logout-confirm` · Figma `25270:162684`

Log out: the confirmation. Figma shows it over the scrolled screen; here over the top of the screen.

Built from: AvatarImage, NavTop [Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Card [ListItem [Icon]], Modal [Button ×2]

Copy: "Banehallow the Lycanthrope XIII" · "Account" · "lehoangthao13@gmail.com" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Log out" · "Version 1.0.0 (48)" · "Are you sure you want to log out?" …

### settings / settings · name-updated

`settings/settings@name-updated` · Figma `24974:78200`

After saving the name (the same frame is in Figma twice: 24974:78200, 25270:157105).

Built from: AvatarImage, NavTop [Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Card [ListItem [Icon]], Snackbar

Copy: "Tín Con 👶" · "Account" · "lehoangthao13@gmail.com" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Log out" · "Version 1.0.0 (48)" · "Name updated"

### settings / settings · permissions-off

`settings/settings@permissions-off` · Figma `25270:161494`

No permission granted yet: the Permissions row says so.

Built from: AvatarImage, NavTop [Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Card [ListItem [Icon]]

Copy: "Banehallow the Lycanthrope XIII" · "Account" · "lehoangthao13@gmail.com" · "Permissions" · "0/5 enabled" · "Language" · "English" · "Feedback" · "About KinSense" · "Log out" · "Version 1.0.0 (48)"

### settings / settings · photo-access-denied

`settings/settings@photo-access-denied` · Figma `24993:81646`

Change avatar without access to the photos.

Built from: AvatarImage, NavTop [Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Card [ListItem [Icon]], Modal [Button ×2]

Copy: "Banehallow the Lycanthrope XIII" · "Account" · "lehoangthao13@gmail.com" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Log out" · "Version 1.0.0 (48)" · "To change your avatar, please allow photo access in Settings." …

### settings / settings · photo-permission

`settings/settings@photo-permission` · Figma `24993:81311`

Change avatar: the system asks for the photos. The system's own alert, drawn as Figma draws it.

Built from: AvatarImage, NavTop [Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Card [ListItem [Icon]], SystemAlert

Copy: "Banehallow the Lycanthrope XIII" · "Account" · "lehoangthao13@gmail.com" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Log out" · "Version 1.0.0 (48)" · "“KinSense” Would Like to Access Your Photos" …

### settings / settings · profile-actions

`settings/settings@profile-actions` · Figma `24993:80847`

The sheet behind the ⋯ button: change the avatar or edit the name. Built 2026-12-07.

Built from: AvatarImage, NavTop [Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Card [ListItem [Icon]], Sheet [Icon, Icon]

Copy: "Banehallow the Lycanthrope XIII" · "Account" · "lehoangthao13@gmail.com" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Log out" · "Version 1.0.0 (48)" · "Change your avatar" …

### settings / settings · registered

`settings/settings@registered` · Figma `24974:77160`

Settings / Registered / Default, built 2026-12-04. The picture and the name sit in a Free layer and do not scroll; the white panel starts 377 from the top as in Figma. Not drawn: the panel's faint upward shadow.

Built from: AvatarImage, NavTop [Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Card [ListItem [Icon]]

Copy: "Banehallow the Lycanthrope XIII" · "Account" · "lehoangthao13@gmail.com" · "Permissions" · "All set" · "Language" · "English" · "Feedback" · "About KinSense" · "Log out" · "Version 1.0.0 (48)"

### settings / settings · spanish

`settings/settings@spanish` · Figma `24936:73286`

The same screen in Spanish; the row titles come from the data.

Built from: AvatarImage, NavTop [Button], Card [ListItem [Icon, Icon]] ×4, Card [ListItem [Image settings/about-app, Icon]], Card [ListItem [Icon]]

Copy: "Banehallow the Lycanthrope XIII" · "Cuenta" · "lehoangthao13@gmail.com" · "Permisos" · "Todo listo" · "Idioma" · "Español (Latinoamérica)" · "Comentarios" · "Acerca de KinSense" · "Cerrar sesión" · "Versión 1.0.0 (48)"

### settings / transfer-limit · default

`settings/transfer-limit@default` · Figma `24777:85908`

Create account: the email was moved between devices too often. Built 2026-12-08.

Built from: Button, NavTop

Copy: "I understand" · "Too many recent device transfers" · "For security reasons, this email was recently used to transfer data between devices too many times." · "Please wait a while before trying again." · "If you need help, contact us at support@getkinsense.com"
