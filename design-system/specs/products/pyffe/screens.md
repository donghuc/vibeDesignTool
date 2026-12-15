# Pyffe (KinShield in vibeDesignTool): screens

Every screen state built in vibeDesignTool for KinShield, 224 in all, grouped by flow. Generated from the screen files by `tools/specs/screens-catalogue.py kinshield`; do not edit by hand.

Each entry gives the screen's name in vibeDesignTool, its Figma frame (in file `PBk4F1PFus8LNKwIQgOMdf` unless noted), what it is, the components it is built from (outermost first, `[…]` holds what is inside, `×n` repeats), and the copy on it. Use it to find the screen a request means and the parts to build it from. Component specs: `components/` here and the core `specs/components/`.

## Alert OWNER

### Alerts · All devices

`alerts/alerts@all` · Figma `4147:56305`

KS_screen, Normal alert, All selected. Figma's copy is placeholder (Lorem ipsum, %s ago); this file has sample alerts. Built 2026-12-14.

Built from: Image background/screen, TopBar [Button], FilterChip ×4, SingleCard [AlertItem, Button] ×2, SingleCard [AlertItem, Button]

Copy: "Alert" · "All" · "Today" · "A really long device name will show like this" · "A scam website was blocked in Safari before it opened." · "View details" · "Older" · "Tien's iPhone" · "A known scam number called and was blocked."

### Alerts · Basic plan

`alerts/alerts@basic` · Figma `7493:148962`

The Basic plan: only this device's alerts. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], FilterChip ×4, Callout, SingleCard [AlertItem, Button] ×2, SingleCard [AlertItem, Button]

Copy: "Alert" · "All" · "This device is part of Tran family on the Basic plan. Only you can see your scam alerts. Ask your family owner to upgrade for better protection and shared alerts." · "Today" · "Tien Tran" · "A scam website was blocked in Safari before it opened." · "View details" · "Older" · "A known scam number called and was blocked."

### Alerts · Device with no alerts

`alerts/alerts@device-empty` · Figma `7493:149080`

A device with no alerts in the last 30 days. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], FilterChip ×4, Image mascot/all-clear

Copy: "Alert" · "All" · "No alert" · "Alert in the last 30 days will show here when you have it"

### Alerts · One device

`alerts/alerts@device` · Figma `4147:56400`

KS_screen, Normal alert, Mom phone selected: only that device's alerts, the time without the device. Built 2026-12-14.

Built from: Image background/screen, TopBar [Button], FilterChip ×4, SingleCard [AlertItem, Button], SingleCard [AlertItem, Button] ×2

Copy: "Alert" · "All" · "Today" · "Mom Phone" · "A message with a fake delivery link was flagged." · "View details" · "Older" · "A scam website was blocked before it opened."

### Alerts · Plan expired

`alerts/alerts@expired` · Figma `8429:152700`

The family plan expired: the owner's own device is no longer protected. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], FilterChip ×4, Callout, SingleCard [AlertItem, Button] ×2, SingleCard [AlertItem, Button]

Copy: "Alert" · "All" · "This device is no longer protected because the family plan has expired." · "Today" · "Tien Tran" · "A scam website was blocked in Safari before it opened." · "View details" · "Older" · "A known scam number called and was blocked."

### Alerts · One device locked

`alerts/alerts@locked-device` · Figma `7493:149154`

Another device picked on the Basic plan: only the locked card. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], FilterChip ×3, SingleCard [AlertItem, Button]

Copy: "Alert" · "All" · "Other devices’ alerts are locked" · "Upgrade to get scam alert from that device" · "Mom phone" · "Number identified as scam" · "Upgrade to see all"

### Alerts · Other devices locked

`alerts/alerts@locked` · Figma `7493:148672`

On the Basic plan the owner sees only their own device's alerts; the others are locked behind an upgrade. Figma blurs a sample alert; here it is faded. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], FilterChip ×4, SingleCard [AlertItem, Button], SingleCard [AlertItem, Button] ×2, SingleCard [AlertItem, Button]

Copy: "Alert" · "All" · "Other devices’ alerts are locked" · "Upgrade to get scam alert from that device" · "Mom phone" · "Number identified as scam" · "Upgrade to see all" · "Today" · "Tien Tran" · "A scam website was blocked in Safari before it opened." · "View details" · "Older" …

### Alerts · Full access ending

`alerts/alerts@plan-ending` · Figma `7493:149342`

The plan was canceled: full alert access ends soon. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], FilterChip ×4, PromoCard [Button], SingleCard [AlertItem, Button] ×2, SingleCard [AlertItem, Button]

Copy: "Alert" · "All" · "Full alert access ends in 5 days" · "Upgrade" · "Today" · "Tien Tran" · "A scam website was blocked in Safari before it opened." · "View details" · "Older" · "A known scam number called and was blocked."

### Alerts · Plan upgraded

`alerts/alerts@upgraded` · Figma `7493:148456`

Back from the paywall: the whole family's alerts again. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], FilterChip ×4, SingleCard [AlertItem, Button] ×2, SingleCard [AlertItem, Button], Toast

Copy: "Alert" · "All" · "Today" · "Tien Tran" · "A scam website was blocked in Safari before it opened." · "View details" · "Older" · "A known scam number called and was blocked." · "Plan upgraded successfully"

## Alert MEMBER

### Alerts · Member on the Basic plan

`alerts/alerts@member-basic` · Figma `7493:152738`

The family is on the Basic plan: the member sees their own alerts and is told the owner can upgrade. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], Callout, SingleCard [AlertItem, Button] ×2, SingleCard [AlertItem, Button] ×2

Copy: "Alert" · "This device is part of Tran family on the Basic plan. Only you can see your scam alerts. Ask your family owner to upgrade for better protection and shared alerts." · "Today" · "A really long device name will show like this" · "A scam call was blocked before it rang." · "View details" · "Older" · "A known scam number called and was blocked."

### Alerts · Member, no alerts

`alerts/alerts@member-empty` · Figma `4458:71566`

A member with no alerts in the last 30 days. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], Image mascot/all-clear

Copy: "Alert" · "No alert" · "Alert in the last 30 days will show here when you have it"

### Alerts · Member, plan expired

`alerts/alerts@member-expired` · Figma `8429:153078`

The family plan has expired: this device is no longer protected; the alerts stay. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], Callout, SingleCard [AlertItem, Button] ×2, SingleCard [AlertItem, Button] ×2

Copy: "Alert" · "This device is no longer protected because the family plan has expired." · "Today" · "A really long device name will show like this" · "A scam call was blocked before it rang." · "View details" · "Older" · "A known scam number called and was blocked."

### Alerts · Member, this device

`alerts/alerts@member` · Figma `4458:71558`

A member sees only this device's alerts: no device filter, no details button. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [AlertItem] ×2, SingleCard [AlertItem] ×2

Copy: "Alert" · "Today" · "A really long device name will show like this" · "A scam call was blocked before it rang." · "Older" · "A known scam number called and was blocked."

## Call Protection

### Call Protection · Possibly spam

`call/identify@spam` · Figma `7567:125855`

An incoming call with KinShield's card over it. Figma's frame is a photo of an Android call screen; the call screen here is drawn from basic shapes and only the card is KinShield's. Built 2026-12-15.

Built from: Icon, CallAlert, Icon, Icon, Icon, Icon

Copy: "Possibly Spam" · "Message" · "Reminder"

### Call Protection · Report and block

`call/report@form` · Figma `7567:128008`

Reporting a number from the call log. The radios are the Headless Radio in the brand colour (Figma: blue). Built 2026-12-15.

Built from: TopBar [Button, Button], SingleCard [Radio, Radio, Radio, Switch]

Copy: "KinShield" · "Report and Block" · "0125647928" · "What type of scam is this?" · "Scam" · "Spam" · "Other" · "How do you want to block this?" · "Also block for all family devices" · "By submit this form, you agree for KinShield to this information to protect community."

## Check result

### Check result · High risk

`check/result@high-risk` · Figma `4545:113293`

Pyffe-check-result-screen, High Risk (1235 high). Built 2026-12-14.

Built from: StatusGlow, TopBar [Button], RiskGauge, Icon, SingleCard, SingleCard [ListItem, Divider, ListItem, Divider, ListItem], SingleCard [ListItem [Icon]], Button

Copy: "High-Risk" · "What can you do next" · "Don't click links, call numbers, or share information until verified" · "What KinShield found" · "All information processed on device" · "Domain can be a phishing attempt" · "The domain is loosely similar to a known brand without being a direct impersonation" · "URL is no longer accessible" · "https://thanhtoan.vnpt.xyz/88643" · "Suspicious message" · "This message has patterns commonly seen in scams" · "Scanned content" …

### Check result · Medium risk

`check/result@medium` · Figma `1989:227332`

scam_check_scale_result Medium Risk (component 1989:227332); the rest of the screen as on the High Risk frame. Findings written here. Built 2026-12-14.

Built from: StatusGlow, TopBar [Button], RiskGauge, Icon, SingleCard, SingleCard [ListItem, Divider, ListItem, Divider, ListItem], SingleCard [ListItem [Icon]], Button

Copy: "Medium Risk" · "What can you do next" · "Check with the person another way before you reply" · "What KinShield found" · "All information processed on device" · "The sender is not in your contacts" · "Messages from unknown numbers need more care" · "The message asks you to act quickly" · "Urgency is common in scams" · "No harmful links found" · "The links lead to known sites" · "Scanned content" …

### Check result · Likely safe

`check/result@safe` · Figma `1989:227315`

scam_check_scale_result Likely Safe (component 1989:227315); the rest of the screen as on the High Risk frame. Findings written here. Built 2026-12-14.

Built from: StatusGlow, TopBar [Button], RiskGauge, Icon, SingleCard, SingleCard [ListItem, Divider, ListItem, Divider, ListItem], SingleCard [ListItem [Icon]], Button

Copy: "Likely Safe" · "What can you do next" · "Looks fine. Stay careful with requests for money" · "What KinShield found" · "All information processed on device" · "No known scam patterns" · "The wording does not match known scams" · "No suspicious links" · "No links in the message" · "Sender looks ordinary" · "No signs of impersonation" · "Scanned content" …

## Scam Check

### Scam Check · Ask

`check/scam-check@ask` · Figma `8131:28738`

KS-sheet Fill with chatbot-header-mascot and the first question. Built 2026-12-14.

Built from: PageSheet [MascotTitle, ChatBubble, AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Paste a link or message to check"

### Scam Check · High risk

`check/scam-check@high-risk` · Figma `1989:239741`

The verdict: High-Risk with findings and advice. Figma's frame is scrolled, with a second message under it; this file ends at the result. Built 2026-12-14.

Built from: PageSheet [MascotTitle, ChatBubble ×2, ChatBubble [ScanResult [Button]], AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Nhờ con gởi cho mẹ 50.000 để số điện thoại 0903456789. Dì ba cần gấp để đăng ký tien_tran@email.com cho con." · "Done! This is what I found:" · "High-Risk" · "Details" · "Paste a link or message to check"

### Scam Check · Language not supported

`check/scam-check@language-not-supported` · Figma `8131:28110`

A language Scam Check cannot read at all. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble ×2, ChatBubble [BulletList], AskBar]

Copy: "Scam Check" · "What do you want to check?" · "0915679976    30    2569 MyVNPT    180" · "Language not supported! Scam-checking tools only support the following list of languages:" · "Paste a link or message to check"

### Scam Check · Limit reached (member)

`check/scam-check@limit-member` · Figma `8131:28665`

A member whose family used up the free checks: only the owner can upgrade. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble ×3, AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Nhờ con gởi cho mẹ 50.000 để số điện thoại 0903456789. Dì ba cần gấp để đăng ký tien_tran@email.com cho con." · "You have used up your 5 free checks for this month. Please contact your family owner to upgrade your current plan and continue using it." · "Paste a link or message to check"

### Scam Check · Monthly limit reached

`check/scam-check@limit` · Figma `8131:28571`

The free checks for the month are used up: the owner can upgrade. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble ×2, ChatBubble [Button], AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Nhờ con gởi cho mẹ 50.000 để số điện thoại 0903456789. Dì ba cần gấp để đăng ký tien_tran@email.com cho con." · "Limit reached! You've used all free Scam Checks available this month. Upgrade to continue using Scam Check." · "Upgrade" · "Paste a link or message to check"

### Scam Check · Medium risk

`check/scam-check@medium` · Figma `3769:130436`

scan_result Property 1=Medium (component 3769:130436); the chat around it as on the High risk frame. Copy written here; Figma repeats the High-risk findings. Built 2026-12-14.

Built from: PageSheet [MascotTitle, ChatBubble ×2, ChatBubble [ScanResult [Button]], AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Nhờ con gởi cho mẹ 50.000 để số điện thoại 0903456789. Dì ba cần gấp để đăng ký tien_tran@email.com cho con." · "Done! This is what I found:" · "Medium-Risk" · "Details" · "Paste a link or message to check"

### Scam Check · No connection

`check/scam-check@no-connection` · Figma `8131:29565`

Sending failed with no internet: try again. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble ×2, AskBar]

Copy: "Scam Check" · "What do you want to check?" · "(tin thứ 1) Nhờ con gởi cho mẹ 50.000 để số điệnthoại 0903456789. Dì ba cần gấp để đăng ký tien_tran@email.com cho con." · "Paste a link or message to check"

### Scam Check · Likely safe

`check/scam-check@safe` · Figma `3769:130528`

scan_result Property 1=Safe (component 3769:130528); mascot All Clear. Copy written here. Built 2026-12-14.

Built from: PageSheet [MascotTitle, ChatBubble ×2, ChatBubble [ScanResult [Button]], AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Nhờ con gởi cho mẹ 50.000 để số điện thoại 0903456789. Dì ba cần gấp để đăng ký tien_tran@email.com cho con." · "Done! This is what I found:" · "Likely Safe" · "Details" · "Paste a link or message to check"

### Scam Check · Scanning

`check/scam-check@scanning` · Figma `1989:240498`

The assistant scanning: the loading result card with spinners. Figma's frame is scrolled to a second check under an earlier result; this file shows the first check. Built 2026-12-14.

Built from: PageSheet [MascotTitle, ChatBubble ×2, ChatBubble [ScanResult], AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Nhờ con gởi cho mẹ 50.000 để số điện thoại 0903456789. Dì ba cần gấp để đăng ký tien_tran@email.com cho con." · "Give me a minute, I’m scanning..." · "Checking message…" · "Paste a link or message to check"

### Scam Check · Message sent

`check/scam-check@sent` · Figma `1989:237344`

The pasted message and the assistant typing. Built 2026-12-14.

Built from: PageSheet [MascotTitle, ChatBubble ×3, AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Nhờ con gởi cho mẹ 50.000 để số điện thoại 0903456789. Dì ba cần gấp để đăng ký tien_tran@email.com cho con." · "Paste a link or message to check"

### Scam Check · Device suspended

`check/scam-check@suspended` · Figma `8131:28193`

This device is suspended (not protected): reactivate it to check. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble ×2, ChatBubble [Button], AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Nhờ con gởi cho mẹ 50.000 để số điện thoại 0903456789. Dì ba cần gấp để đăng ký tien_tran@email.com cho con." · "Device suspended! Reactivate this device and keep it protected." · "Reactivate" · "Paste a link or message to check"

### Scam Check · Message too long

`check/scam-check@too-long` · Figma `7567:27902`

Past the limit: the field turns red and the message can't be sent. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble, AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Paste a link or message to check" · "Send Pyffe any suspicious message, from a new friend or an unknown number, and get a calm, plain answer. Talk to Pyffe the way you would with a friend, or use its built-in scam check. Either way, you get the same direct answer. Send Pyffe any suspicious message, from a new friend or an unknown number, and get a calm, plain answer. Talk to Pyffe the way you would with a friend, or use its built-in scam check. Either way, you get the same direct answer."

### Scam Check · Long message (Basic)

`check/scam-check@typing-long` · Figma `3655:69395`

A long message on the Basic plan: up to 200 characters. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble, AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Paste a link or message to check" · "Send Pyffe any suspicious message, from a new friend or an unknown number, and get a calm, plain answer. Talk to Pyffe the way you would with a friend, or use its built-in scam check. Either way, you get the same direct answer."

### Scam Check · Long message (Standard)

`check/scam-check@typing-standard` · Figma `3655:70033`

On Standard the limit is 1000 characters, no upgrade link. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble, AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Paste a link or message to check" · "Send Pyffe any suspicious message, from a new friend or an unknown number, and get a calm, plain answer. Talk to Pyffe the way you would with a friend, or use its built-in scam check. Either way, you get the same direct answer."

### Scam Check · Typing, limit reached

`check/scam-check@typing` · Figma `8131:28775`

The field focused with the keyboard; the hint shows the checks used and the Upgrade link. Built 2026-12-14.

Built from: PageSheet [MascotTitle, ChatBubble, AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Paste a link or message to check"

### Scam Check · Language not on the plan (member)

`check/scam-check@unsupported-language-member` · Figma `8131:28028`

A member: the language needs a higher plan, which the owner buys. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble ×3, AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Nhờ con gởi cho mẹ 50.000 để số điện thoại 0903456789. Dì ba cần gấp để đăng ký tien_tran@email.com cho con." · "Unsupported language. Your current family plan doesn't support Scam Check for this input. Ask your family owner to upgrade the plan to unlock this feature." · "Paste a link or message to check"

### Scam Check · Language not on the plan

`check/scam-check@unsupported-language` · Figma `8131:27934`

The message's language needs a higher plan. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble ×2, ChatBubble [Button], AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Nhờ con gởi cho mẹ 50.000 để số điện thoại 0903456789. Dì ba cần gấp để đăng ký tien_tran@email.com cho con." · "Unsupported language. Your current family plan doesn't support Scam Check for this input. Upgrade to access more Scam Check protection." · "Upgrade" · "Paste a link or message to check"

### Scam Check · Unverified

`check/scam-check@unverified` · Figma `3769:130595`

scan_result Property 1=Unknow (component 3769:130595); mascot Question. Copy written here. Built 2026-12-14.

Built from: PageSheet [MascotTitle, ChatBubble ×2, ChatBubble [ScanResult [Button]], AskBar]

Copy: "Scam Check" · "What do you want to check?" · "Nhờ con gởi cho mẹ 50.000 để số điện thoại 0903456789. Dì ba cần gấp để đăng ký tien_tran@email.com cho con." · "Done! This is what I found:" · "Unverified" · "Details" · "Paste a link or message to check"

## Family management

### Family · Device added

`family/add-device@added` · Figma `6603:207005`

The device is added; enable its protection. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble ×2, ChatBubble [QuoteBox], ChatBubble, Button ×2]

Copy: "Add new device" · "Hi! I’m here to help you add a new device to Tran family" · "Which device do you want to add?" · "I added a device" · "Device name: Mom’s phone Protection: Web Protection" · "You need to enable protection so KinShield can protect this device" · "Enable now" · "Later"

### Family · Add new device

`family/add-device@start` · Figma `1709:138426`

The add-device chat in a sheet. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble ×2, Button]

Copy: "Add new device" · "Hi! I’m here to help you add a new device to Tran family" · "Which device do you want to add?" · "Let’s start"

### Family · Devices, left the family

`family/devices@empty-left` · Figma `4894:158617`

After leaving the family: no devices, with the toast. Figma has the empty picture and an Add device button in the dock; here the button sits under the text. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], IconBox, Tabs, Image mascot/no-devices, Button, Toast

Copy: "Tran family" · "No device added" · "No devices added" · "Your family devices will show here after you add them" · "Add device" · "You have left the family"

### Devices · Leave the family?

`family/devices@leave-confirm` · Figma `4894:155843`

Removing this device itself means leaving the family; Leave unlocks after a countdown. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatars, Tabs, SingleCard [DeviceRow], Button, Dialog [Button ×2]

Copy: "Tran family" · "1 device protected" · "Add device" · "Are you sure you want to leave?" · "You are going to leave family Tran family. This cannot be undone after you leave:" · "Leave (5s)" · "Cancel"

### Family · Devices, limit reached

`family/devices@limit` · Figma `7567:94857`

Adding one device too many: the Limit reached dialog over the list. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatar ×3, Tabs, SingleCard [DeviceRow] ×2, Dialog [Button ×2]

Copy: "Tran family" · "Not protected" · "Limit reached" · "You need to upgrade your plan to add more devices" · "Upgrade" · "Later"

### Family · Devices

`family/devices@list` · Figma `2355:349306`

The devices tab with the Add device button. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatars, Tabs, SingleCard [DeviceRow] ×4, Button

Copy: "Tran family" · "10 devices protected" · "Add device"

### Family · Devices, not protected

`family/devices@not-protected` · Figma `4894:161871`

Devices that lost protection: reactivate one, finish setup on another (1073 high). Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatar ×3, Tabs, SingleCard [DeviceRow, Button], SingleCard [DeviceRow, Callout, Button]

Copy: "Tran family" · "Not protected" · "Reactivate" · "Protection setup is not complete. Set it up now to start protecting this device." · "Set up"

### Devices · Device reactivated

`family/devices@reactivated` · Figma `4894:167239`

After Reactivate. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatar ×3, Tabs, SingleCard [DeviceRow, Button], SingleCard [DeviceRow, Callout, Button], Toast

Copy: "Tran family" · "Not protected" · "Reactivate" · "Protection setup is not complete. Set it up now to start protecting this device." · "Set up" · "Successfully reactivate device"

### Devices · Remove this device?

`family/devices@remove-confirm` · Figma `4894:158278`

Removing a device from the family; Remove unlocks after a countdown. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatars, Tabs, SingleCard [DeviceRow] ×4, Button, Dialog [Button ×2]

Copy: "Tran family" · "10 devices protected" · "Add device" · "Are you sure you want to remove Mito phone?" · "All data on this device will be deleted. This cannot be undone after removal." · "Remove (5s)" · "Cancel"

### Devices · Remove failed

`family/devices@remove-failed` · Figma `4894:160026`

Removing failed offline. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatars, Tabs, SingleCard [DeviceRow] ×4, Button, Toast

Copy: "Tran family" · "10 devices protected" · "Add device" · "Can not remove. Check your connection"

### Devices · Device removed

`family/devices@removed` · Figma `4894:159424`

After removing a device. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatars, Tabs, SingleCard [DeviceRow] ×4, Button, Toast

Copy: "Tran family" · "10 devices protected" · "Add device" · "Successfully removed device"

### Family · Devices, only this device

`family/devices@this-device` · Figma `4894:155327`

One device, marked This device. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatars, Tabs, SingleCard [DeviceRow], Button

Copy: "Tran family" · "1 device protected" · "Add device"

### Devices · Plan upgraded

`family/devices@upgraded` · Figma `7567:94785`

Back from the paywall after Limit reached. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatar ×3, Tabs, SingleCard [DeviceRow, Button], SingleCard [DeviceRow, Callout, Button], Toast

Copy: "Tran family" · "Not protected" · "Reactivate" · "Protection setup is not complete. Set it up now to start protecting this device." · "Set up" · "Plan upgraded successfully"

### Family · How we count this

`family/how-we-count@default` · Figma `1989:201912`

The explanation sheet; its drawing is one picture cropped from Figma at 3x. Built 2026-12-15.

Built from: PageSheet [Image illustration/how-we-count]

Copy: "How we count this" · "This counts the number of times KinShield blocked or flagged a scam threat, on every device in your family, in the last 7 days. Updates can take up to 15 minutes to appear" · "A higher number doesn’t always mean more risk—it may increase when you add devices or KinShield improves its protection. Usually, it simply means KinShield is working to keep your family safe." · "Some activity may not be counted due to device restrictions. Devices that leave your family remain included for the days they were protected."

### Family · Statistic, all devices

`family/statistic@all` · Figma `1989:195517`

Pyffe-family-management-screen, statistic, all devices (968 high). Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatars, Tabs, Stat, Button, BarChart, MiniStat ×2, SingleCard [ListItem [IconBox, Icon]]

Copy: "Tran family" · "10 devices protected" · "Protected last 7 days" · "890" · "All device" · "Call protected" · "999" · "Url protected" · "How we count this"

### Family · Statistic, one device

`family/statistic@device` · Figma `1989:200780`

Statistic filtered to one device (the filter in brand outline). Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatars, Tabs, Stat, Button, BarChart, MiniStat ×2, SingleCard [ListItem [IconBox, Icon]]

Copy: "Tran family" · "10 devices protected" · "Protected last 7 days" · "890" · "Mito Phone" · "Call protected" · "999" · "Url protected" · "How we count this"

### Family · Statistic, cannot load

`family/statistic@error` · Figma `1989:209168`

Statistics failed to load. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatars, Tabs, Image mascot/fail, Button

Copy: "Tran family" · "10 devices protected" · "Can not load your data" · "Your statistics are temporarily unavailable. Try again." · "Reload"

### Statistic · Choose a family

`family/statistic@family-picker` · Figma `3892:115917`

An owner of several families picks which one to see. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatars, Tabs, Stat, Button, BarChart, MiniStat ×2, SingleCard [ListItem [IconBox, Icon]], PageSheet [ChoiceCard ×3, Button]

Copy: "Tran family" · "10 devices protected" · "Protected last 7 days" · "890" · "All device" · "Call protected" · "999" · "Url protected" · "How we count this" · "Tien Tran" · "7 devices" · "Grandma's family" …

### Family · Statistic, upgrade

`family/statistic@upgrade` · Figma `7493:155623`

Free plan: the total only, and an upgrade prompt. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatars, Tabs, Stat, Image illustration/statistics-upgrade, Button, SingleCard [ListItem [IconBox, Icon]]

Copy: "Tran family" · "10 devices protected" · "Protected last 7 days" · "890" · "Upgrade for more insight" · "Upgrade to see a breakdown by call, message, and web" · "Upgrade" · "How we count this"

### Family · View by, all devices

`family/view-by@all` · Figma `9618:218781`

Choosing which device the statistics show. Figma spells it "All devcie"; written All devices here. The note under the list is drawn as a Callout (Figma: a plain line with an info icon). Built 2026-12-15.

Built from: PageSheet [ChoiceCard ×5, Callout]

Copy: "View by" · "All devices" · "KinShield device" · "Mito phone" · "Dad’s iPad" · "Mom’s phone" · "Devices that are no longer protected won't appear in this list."

### Family · View by, one device

`family/view-by@device` · Figma `9618:219202`

One device chosen. Built 2026-12-15.

Built from: PageSheet [ChoiceCard ×5, Callout]

Copy: "View by" · "All devices" · "KinShield device" · "Mito phone" · "Dad’s iPad" · "Mom’s phone" · "Devices that are no longer protected won't appear in this list."

## Family blocklist

### Block number · Pick from the call log

`family/block-number@call-log` · Figma `7224:283334`

Get from Call history: recent callers to add. Built 2026-12-15.

Built from: PageSheet [Button, Divider, Button, Divider, Button, Divider, Button, Divider, Button, Divider, Button, Divider, Button, Divider, Button, Divider, Button, Divider, Button]

Copy: "Select the phone numbers that you want to add to Family Blocklist" · "+84091234567" · "(name from contact)" · "Select"

### Block number · Empty

`family/block-number@empty` · Figma `7102:145451`

Adding a number: nothing typed yet, Done is off. Built 2026-12-15.

Built from: PageSheet [TextField, Icon, Radio, Radio, Radio, Button]

Copy: "Block number" · "KinShield will stop calls from this number from reaching your family." · "Phone number" · "Enter phone number" · "Get from Call history" · "Why do you want to block this call?" · "Scam" · "Spam" · "Other" · "Done"

### Block number · Invalid number

`family/block-number@invalid` · Figma `7102:154212`

The number is too short. Built 2026-12-15.

Built from: PageSheet [TextField, TagChip ×5, Link, Radio, Radio, Radio, Button]

Copy: "Block number" · "KinShield will stop calls from this number from reaching your family." · "Phone number" · "Enter phone number" · "111" · "+8412345678" · "See all" · "Why do you want to block this call?" · "Scam" · "Spam" · "Other" · "Done"

### Block number · Other reason

`family/block-number@other` · Figma `7102:155579`

Other reason picked: a field to say more. Built 2026-12-15.

Built from: PageSheet [TextField, TagChip ×5, Link, Radio, Radio, Radio, TextField, Button]

Copy: "Block number" · "KinShield will stop calls from this number from reaching your family." · "Phone number" · "Enter phone number" · "12345678" · "+8412345678" · "See all" · "Why do you want to block this call?" · "Scam" · "Spam" · "Other" · "Share with us more about this call" …

### Block number · Recent numbers

`family/block-number@recent` · Figma `7102:148378`

Recent numbers from the call log to pick from. Built 2026-12-15.

Built from: PageSheet [TextField, TagChip ×5, Link, Radio, Radio, Radio, Button]

Copy: "Block number" · "KinShield will stop calls from this number from reaching your family." · "Phone number" · "Enter phone number" · "+8412345678" · "See all" · "Why do you want to block this call?" · "Scam" · "Spam" · "Other" · "Done"

### Block number · Typing

`family/block-number@typing` · Figma `7102:152797`

Typing the number with the keypad. Built 2026-12-15.

Built from: PageSheet [TextField, TagChip ×5, Link, Radio, Radio, Radio, Button]

Copy: "Block number" · "KinShield will stop calls from this number from reaching your family." · "Phone number" · "Enter phone number" · "12345678" · "+8412345678" · "See all" · "Why do you want to block this call?" · "Scam" · "Spam" · "Other" · "Done"

### Blocklist settings

`family/blocklist-settings@off` · Figma `7102:131953`

Blocking scam and spam calls for the whole family automatically. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [ListItem [Switch]] ×2

Copy: "Family Blocklist Settings" · "We help protect you from scam and spam automatically" · "Auto-block scam calls" · "Auto-block spam calls"

### Blocklist settings · Scam calls on

`family/blocklist-settings@scam-on` · Figma `7224:279999`

Blocking scam and spam calls for the whole family automatically. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [ListItem [Switch]] ×2

Copy: "Family Blocklist Settings" · "We help protect you from scam and spam automatically" · "Auto-block scam calls" · "Auto-block spam calls"

### Blocklist · Number added

`family/blocklist@added` · Figma `7102:132117`

After adding a number. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button], TextField, SingleCard [ListItem [Button]] ×5, Button, Toast

Copy: "Phone Family Blocklist" · "Blocked numbers will never be able to call you and your family. This list will sync to family devices when they’re online and active." · "Search" · "+84901234567" · "Mom's old SIM" · "Add new" · "Number added to family blocklist"

### Blocklist · Delete this number?

`family/blocklist@delete-confirm` · Figma `7976:145694`

Before deleting a number. Figma's button reads "Cancle"; written Cancel here. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button], TextField, SingleCard [ListItem [Button]] ×5, Button, Dialog [Button ×2]

Copy: "Phone Family Blocklist" · "Blocked numbers will never be able to call you and your family. This list will sync to family devices when they’re online and active." · "Search" · "+84901234567" · "Mom's old SIM" · "Add new" · "Are you sure you want to delete this numbers?" · "This action can not be undone" · "Delete" · "Cancel"

### Blocklist · Delete failed

`family/blocklist@delete-failed` · Figma `7976:146912`

Deleting a number failed. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button], TextField, SingleCard [ListItem [Button]] ×5, Button, Toast

Copy: "Phone Family Blocklist" · "Blocked numbers will never be able to call you and your family. This list will sync to family devices when they’re online and active." · "Search" · "+84901234567" · "Mom's old SIM" · "Add new" · "Something went wrong, try again!"

### Blocklist · Number deleted

`family/blocklist@deleted` · Figma `7976:146436`

After deleting a number. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button], TextField, SingleCard [ListItem [Button]] ×5, Button, Toast

Copy: "Phone Family Blocklist" · "Blocked numbers will never be able to call you and your family. This list will sync to family devices when they’re online and active." · "Search" · "+84901234567" · "Mom's old SIM" · "Add new" · "Successfully deleted number"

### Blocklist · No numbers

`family/blocklist@empty` · Figma `7102:131824`

No number blocked yet. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button], TextField, Image mascot/empty, Button ×2

Copy: "Phone Family Blocklist" · "Blocked numbers will never be able to call you and your family. This list will sync to family devices when they’re online and active." · "Search" · "No numbers added" · "Your blocked numbers will appear here once you add them" · "Add new" · "Customize settings"

### Blocklist · Numbers

`family/blocklist@list` · Figma `7102:131906`

The family blocklist: numbers no one in the family can be called from. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button], TextField, SingleCard [ListItem [Button]] ×5, Button

Copy: "Phone Family Blocklist" · "Blocked numbers will never be able to call you and your family. This list will sync to family devices when they’re online and active." · "Search" · "+84901234567" · "Mom's old SIM" · "Add new"

### Blocklist · No internet

`family/blocklist@offline` · Figma `7102:131837`

The list could not load. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button], TextField, Image mascot/no-internet, Button

Copy: "Phone Family Blocklist" · "Blocked numbers will never be able to call you and your family. This list will sync to family devices when they’re online and active." · "Search" · "No internet" · "Check your connection and try again" · "Try again"

### Family · Settings tab

`family/settings@tab` · Figma `7102:130988`

The family's third tab: the blocklist entry. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button, Button], DeviceAvatars, Tabs, SingleCard [ListItem [IconBox, Icon]]

Copy: "Tran family" · "10 devices protected" · "Phone Family Blocklist" · "Numbers blocked across your family"

## Home OWNER

### Home · Your family, no alerts

`home/home@all-clear` · Figma `10085:158975`

Pyffe-home-owner Family with no alerts: the All clear! state (from the VPN page). Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Button, DeviceAvatars, SingleCard [Stat]], SingleCard [Image mascot/all-clear], AskBar

Copy: "Hi there! Everything is running well." · "Tien Tran" · "Manage" · "6 devices protected" · "Protected last 7 days" · "220" · "Alerts" · "All clear!" · "Alert in the last 30 days will show here when you have it" · "Paste a link or message to check"

### Home · This device

`home/home@device` · Figma `10519:202534`

Pyffe-home-owner, Property 1=Device, need setup (1117 high in Figma; the alert card under it is from 10519:202596). Placeholders filled with sample data. Built 2026-12-14.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble [Button], HeaderCard [Image badge/subscription-paid, Callout, Stat, BarChart, SingleCard [ListItem [IconBox]], SingleCard [ListItem [IconBox, Button]]], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "Always-on Web Protection is off" · "Enable now" · "This device" · "Family: Tran family" · "2 protections need to be enabled" · "Protected last 7 days" · "890" · "Call Protection" · "Active" · "Web Protection" · "Enable" · "Blocks 1,000,000 malware websites and viruses before they reach you" …

### Home · Your family

`home/home@family` · Figma `8367:150866`

Pyffe-home-owner, Property 1=Family (1268 high). Figma shows placeholders (%s, {device_name}, "Demo content for alert"); this file fills them with sample data. Built 2026-12-14.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Button, DeviceAvatars, SingleCard [Stat]], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "Hi there! Everything is running well." · "Tien Tran" · "Manage" · "6 devices protected" · "Protected last 7 days" · "220" · "Alerts" · "A really long device name will show like this" · "Blocked a scam call" · "Tien's iPhone" · "Blocked a fake bank message" · "Emma's iPad" …

### Home · This device was removed

`home/home@removed` · Figma `4894:161073`

The owner removed this device from the family. Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Button, DeviceAvatars, SingleCard [Stat]], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar, Dialog [Button]

Copy: "Hi there! Everything is running well." · "Tien Tran" · "Manage" · "6 devices protected" · "Protected last 7 days" · "220" · "Alerts" · "A really long device name will show like this" · "Blocked a scam call" · "Tien's iPhone" · "Blocked a fake bank message" · "Emma's iPad" …

### Home · Signed out

`home/home@signed-out` · Figma `3845:63737`

After signing out: this device stays protected. Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble [Button], HeaderCard [Image badge/subscription-paid, Callout, Stat, BarChart, SingleCard [ListItem [IconBox]], SingleCard [ListItem [IconBox, Button]]], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar, Toast

Copy: "Always-on Web Protection is off" · "Enable now" · "This device" · "Family: Tran family" · "2 protections need to be enabled" · "Protected last 7 days" · "890" · "Call Protection" · "Active" · "Web Protection" · "Enable" · "Blocks 1,000,000 malware websites and viruses before they reach you" …

## Subscription OWNER

### Home · Plan expired, family not protected

`home/home@expired` · Figma `7493:134373`

The family plan has expired: the bubble asks to protect the family again, the card turns red and every device shows as not protected. Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble, HeaderCard [Image badge/subscription-unpaid, Button, DeviceAvatars, Icon ×2], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "Protect family again" · "Tien Tran" · "Manage" · "Not protected" · "Resubscribe family protection" · "Alerts" · "A really long device name will show like this" · "KinShield detected a possible scam message" · "Tien's iPhone" · "Emma's iPad" · "See all" · "Paste a link or message to check"

### Home · Plan ends soon

`home/home@plan-ending` · Figma `7493:134928`

The plan is canceled and ends on a date: the bubble reminds the owner to keep the family protected. Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Button, DeviceAvatars, SingleCard [Stat]], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "Keep family protected" · "Tien Tran" · "Manage" · "6 devices protected" · "Protected last 7 days" · "220" · "Alerts" · "A really long device name will show like this" · "Blocked a scam call" · "Tien's iPhone" · "Blocked a fake bank message" · "Emma's iPad" …

### Home · Plan restored

`home/home@restored` · Figma `7493:141516`

Restore your plan worked: the success message over home. Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Button, DeviceAvatars, SingleCard [Stat]], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar, Toast

Copy: "Hi there! Everything is running well." · "Tien Tran" · "Manage" · "6 devices protected" · "Protected last 7 days" · "220" · "Alerts" · "A really long device name will show like this" · "Blocked a scam call" · "Tien's iPhone" · "Blocked a fake bank message" · "Emma's iPad" …

### Home · After upgrading

`home/home@upgraded` · Figma `7493:135355`

After buying a plan: the family card offers the new features (exclusive features, the family blocklist). Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Button, DeviceAvatars, SingleCard [Stat], ListItem [Icon, Icon] ×2], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "Hi there! Everything is running well." · "Tien Tran" · "Manage" · "6 devices protected" · "URLs protected last 7 days" · "220" · "Enhance your protection" · "Explore your exclusive features" · "Set up Family Blocklist" · "Alerts" · "A really long device name will show like this" · "Blocked a scam call" …

### Privacy Policy

`legal/privacy@policy` · Figma `7866:202465`

T&C section of the Subscription page: the policy in a sheet, with arrows between pages. Figma's text is lorem ipsum, kept as is. Built 2026-12-15.

Built from: PageSheet [Button ×2]

Copy: "KinShield Privacy Policy" · "1. Condition of use" · "Lorem ipsum dolor sit amet, second page something elit. Pellentesque rutrum consequat diam a ultrices. Donec tincidunt massa sed risus mattis scelerisque. Vestibulum vel est in odio feugiat rutrum id et neque. Cras risus velit, pellentesque vitae est sed, molestie ultrices nibh. Morbi a metus dolor. Phasellus dignissim tortor congue sodales convallis." · "2. Something something" · "3. Something something"

### Privacy Policy · Page 2

`legal/privacy@second-page` · Figma `1709:182140`

The second page of the policy: both arrows on. Built 2026-12-15.

Built from: PageSheet [Button ×2]

Copy: "2nd page" · "1. Condition of use" · "Lorem ipsum dolor sit amet, second page something elit. Pellentesque rutrum consequat diam a ultrices. Donec tincidunt massa sed risus mattis scelerisque. Vestibulum vel est in odio feugiat rutrum id et neque. Cras risus velit, pellentesque vitae est sed, molestie ultrices nibh. Morbi a metus dolor. Phasellus dignissim tortor congue sodales convallis." · "2. Something something" · "3. Something something"

### Compare features

`subscription/compare@features` · Figma `7493:135337`

Compare features, opened from the paywall: Basic against Standard. The frame is 980 high; the last row (Auto web protection: Basic / Advanced) falls below the screen and is left out, since the sheet keeps its bottom when its content is too tall. Built 2026-12-15.

Built from: PageSheet [Icon, Icon, Divider, Icon, Icon, Icon]

Copy: "Compare features" · "Basic" · "Standard" · "Family management" · "Devices per family" · "Phones you can protect in one family" · "2" · "10" · "Scam alert history" · "Alerts from every phone in your family" · "Limited" · "Full" …

### Paywall · Plan bought on another platform

`subscription/paywall@active-elsewhere` · Figma `7493:134765`

Buying when the store account's plan was bought elsewhere. Built 2026-12-15.

Built from: PageSheet [Tabs, SingleCard [PlanPrice, Button ×2], Link], Dialog [Button]

Copy: "Protect more with KinShield Pro" · "Protect more devices across your family with full KinShield protection." · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy" · "Already have an active plan" · "Your subscription was purchased on another platform. To make changes, please use the device and account you subscribed with." · "Done"

### Paywall · Restore failed

`subscription/paywall@restore-failed` · Figma `7493:141481`

Restore your plan found no purchase to restore. Built 2026-12-15.

Built from: PageSheet [Tabs, SingleCard [PlanPrice, Button ×2], Link], Toast

Copy: "Protect more with KinShield Pro" · "Protect more devices across your family with full KinShield protection." · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy" · "Failed to restore"

### Paywall · Restoring the plan

`subscription/paywall@restoring` · Figma `7493:141357`

Restore your plan, while it checks the store. Built 2026-12-15.

Built from: PageSheet [Tabs, SingleCard [PlanPrice, Button ×2], Link], Image mascot/sand-clock

Copy: "Protect more with KinShield Pro" · "Protect more devices across your family with full KinShield protection." · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy" · "Updating" · "Please wait"

### Paywall · Active subscription found

`subscription/paywall@subscription-found` · Figma `7866:200561`

The store account already pays for another KinShield account. Built 2026-12-15.

Built from: PageSheet [Tabs, SingleCard [PlanPrice, Button ×2], Link], Dialog [Button]

Copy: "Protect more with KinShield Pro" · "Protect more devices across your family with full KinShield protection." · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy" · "Active subscription found" · "Your store account already has an active subscription linked to a different KinShield account. Sign in to the original KinShield account to manage your subscription." · "Done"

### Welcome to KinShield Pro

`subscription/welcome@pro` · Figma `7493:134381`

After buying a plan. The confetti (images/illustration/confetti) and the mascot (images/mascot/upgrade-done) are Figma's pictures. Built 2026-12-15.

Built from: Image background/screen, Image illustration/confetti, Image mascot/upgrade-done, Button ×2

Copy: "Welcome to KinShield Pro" · "Enjoy more protection with the features included in your plan" · "Explore exclusive features" · "Done"

## Home MEMBER

### Home · Member (only this device)

`home/home@member-device` · Figma `1989:213829`

A member's home: no family tab, the KinShield lockup instead, and the call and URL counts under the chart. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image brand/lockup, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Stat, BarChart, MiniStat ×2, SingleCard [ListItem [IconBox]] ×2], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "Hi there! Everything is running well." · "This device" · "Family: Tran family" · "Protected last 7 days" · "890" · "Call protected" · "999" · "Url protected" · "Call Protection" · "Active" · "Web Protection" · "Alerts" …

### Home · Member, plan expired

`home/home@member-expired` · Figma `4147:198734`

Pyffe-home-member (1091 high), home_this_device Not join: the family plan has expired. Built 2026-12-14.

Built from: Image background/screen, TopBar [Image brand/lockup, Button], MascotBubble, HeaderCard [Image badge/subscription-unpaid, Callout], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "This device is no longer protected" · "This device" · "Family: Tran family" · "This device is no longer protected because the family plan has expired." · "Alerts" · "A really long device name will show like this" · "KinShield detected a possible scam message" · "Anna's iPhone" · "See all" · "Paste a link or message to check"

### Home · Member, this device

`home/home@member` · Figma `4894:37524`

Pyffe-home-owner This device, as a member with every protection on (on the Alert MEMBER page). Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Stat, BarChart, SingleCard [ListItem [IconBox]] ×2], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "Hi there! Everything is running well." · "This device" · "Family: Tran family" · "Protected last 7 days" · "890" · "Call Protection" · "Active" · "Web Protection" · "Alerts" · "A really long device name will show like this" · "Blocked a scam call" · "Tien's iPhone" …

### Home · Not in a family

`home/home@no-family` · Figma `6603:207549`

A phone that is in no family: not protected until it joins one. Alerts show All clear. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image brand/lockup, Button], MascotBubble, HeaderCard [Button], SingleCard [Image mascot/all-clear, Button], AskBar

Copy: "This device needs to join a family to be protected!" · "This device" · "Not protected" · "Join family to be protected" · "Alerts" · "All clear!" · "Scam alerts from the last 30 days will appear here when you have them" · "See all" · "Paste a link or message to check"

## Update AI Model

### Home · New scam check model

`home/home@model-available` · Figma `10092:169948`

A new model is ready: the bubble offers to update. Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble [Button], HeaderCard [Image badge/subscription-paid, Stat, BarChart, SingleCard [ListItem [IconBox]] ×2], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "Update model now" · "Update now" · "This device" · "Family: Tran family" · "Protected last 7 days" · "890" · "Call Protection" · "Active" · "Web Protection" · "Alerts" · "A really long device name will show like this" · "Blocked a scam call" …

### Home · Model updated

`home/home@model-done` · Figma `10092:170016`

The update finished. Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Stat, BarChart, SingleCard [ListItem [IconBox]] ×2], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "Update done" · "This device" · "Family: Tran family" · "Protected last 7 days" · "890" · "Call Protection" · "Active" · "Web Protection" · "Alerts" · "A really long device name will show like this" · "Blocked a scam call" · "Tien's iPhone" …

### Home · Model downloading

`home/home@model-downloading` · Figma `10092:169994`

The model downloads in the background. Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Stat, BarChart, SingleCard [ListItem [IconBox]] ×2], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "Downloading... 25%" · "This device" · "Family: Tran family" · "Protected last 7 days" · "890" · "Call Protection" · "Active" · "Web Protection" · "Alerts" · "A really long device name will show like this" · "Blocked a scam call" · "Tien's iPhone" …

### Home · Model update failed

`home/home@model-failed` · Figma `10092:173928`

The update failed: try again or later. Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble [Button ×2], HeaderCard [Image badge/subscription-paid, Stat, BarChart, SingleCard [ListItem [IconBox]] ×2], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "Update fail" · "Try again" · "Later" · "This device" · "Family: Tran family" · "Protected last 7 days" · "890" · "Call Protection" · "Active" · "Web Protection" · "Alerts" · "A really long device name will show like this" …

### Home · Model verifying

`home/home@model-verifying` · Figma `10092:174713`

Checking the downloaded model. Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Stat, BarChart, SingleCard [ListItem [IconBox]] ×2], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "Verifying..." · "This device" · "Family: Tran family" · "Protected last 7 days" · "890" · "Call Protection" · "Active" · "Web Protection" · "Alerts" · "A really long device name will show like this" · "Blocked a scam call" · "Tien's iPhone" …

### Model updated

`update/model@done` · Figma `10092:172016`

The new model is in place. Built 2026-12-15.

Built from: Image background/screen, Image mascot/check, Button

Copy: "Update completed" · "All done. Enjoy using KinShield" · "Done"

### Downloading the model

`update/model@downloading` · Figma `10092:169916`

Downloading the new model. Built 2026-12-15.

Built from: Image background/screen, ProgressRing, Button

Copy: "Downloading..." · "Keep KinShield open until it’s done. Your phone stays protected in the meantime." · "Cancel"

### Model update failed

`update/model@failed` · Figma `10092:169905`

The download or check failed: the error message over the update screen. Built 2026-12-15.

Built from: Image background/screen, Image mascot/update, Button ×2, Toast

Copy: "Your scam protection needs an update" · "KinShield needs a new scam detection model to keep checking messages and links on your phone" · "Update now" · "Switch to default mode" · "Something went wrong, try again"

### Scam check model needs an update

`update/model@required` · Figma `10092:169895`

The on-device scam check model is out of date. Built 2026-12-15.

Built from: Image background/screen, Image mascot/update, Button ×2

Copy: "Your scam protection needs an update" · "KinShield needs a new scam detection model to keep checking messages and links on your phone" · "Update now" · "Switch to default mode"

### Verifying the model

`update/model@verifying` · Figma `10092:169927`

Checking the downloaded model. Built 2026-12-15.

Built from: Image background/screen, ProgressRing, Button

Copy: "Verifying..." · "Almost done. Checking that everything works." · "Cancel"

## Update T&C

### Home · Agreeing failed

`home/home@terms-failed` · Figma `4642:150517`

Saving the agreement failed. Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Button, DeviceAvatars, SingleCard [Stat]], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar, Dialog [Button]

Copy: "Hi there! Everything is running well." · "Tien Tran" · "Manage" · "6 devices protected" · "Protected last 7 days" · "220" · "Alerts" · "A really long device name will show like this" · "Blocked a scam call" · "Tien's iPhone" · "Blocked a fake bank message" · "Emma's iPad" …

### Home · We have updated our terms

`home/home@terms-update` · Figma `4642:149395`

Opened from the "Terms updated" notification. Built 2026-12-15.

Built from: Image background/screen, TopBar [Tabs, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Button, DeviceAvatars, SingleCard [Stat]], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar, Dialog [Button ×2]

Copy: "Hi there! Everything is running well." · "Tien Tran" · "Manage" · "6 devices protected" · "Protected last 7 days" · "220" · "Alerts" · "A really long device name will show like this" · "Blocked a scam call" · "Tien's iPhone" · "Blocked a fake bank message" · "Emma's iPad" …

### Updated terms · Read and agree

`legal/privacy@terms-update` · Figma `7904:230462`

The updated terms, opened from the notice: Agree or Later at the bottom. Built 2026-12-15.

Built from: PageSheet [Button ×2, Button ×2]

Copy: "KinShield Privacy Policy" · "1. Condition of use" · "Lorem ipsum dolor sit amet, second page something elit. Pellentesque rutrum consequat diam a ultrices. Donec tincidunt massa sed risus mattis scelerisque. Vestibulum vel est in odio feugiat rutrum id et neque. Cras risus velit, pellentesque vitae est sed, molestie ultrices nibh. Morbi a metus dolor. Phasellus dignissim tortor congue sodales convallis." · "2. Something something" · "3. Something something" · "Agree" · "Later"

### Settings · Terms to agree

`settings/settings@terms-pending` · Figma `4642:152233`

The terms were not agreed yet ("Later"): a card at the top of Settings. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [SectionTitle, Divider, ListItem [Icon, Icon], ListItem [Icon, Icon], PromoCard [Button]], SingleCard [ListItem [Icon, Icon]], SingleCard [SectionTitle, Divider, ListItem [Icon, Icon] ×3], SingleCard [ListItem [Icon, Icon] ×4], Button

Copy: "Settings" · "This account" · "abc*@email.com" · "Manage your login account" · "Free plan" · "Explore your exclusive benefits" · "Protect your whole family" · "Upgrade" · "Update Terms and Conditions" · "KinShield preferences" · "Notification settings" · "Manage alerts from KinShield" …

## Web Protection

### Home · Reconnecting DNS

`home/home@web-connecting` · Figma `10092:197680`

Resume now: connecting again. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image brand/lockup, Button], MascotBubble [Button], HeaderCard [Image badge/subscription-paid, Callout, Stat, BarChart, SingleCard [ListItem [IconBox]], SingleCard [ListItem [IconBox, Icon], Divider, Icon ×2, Icon]], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar, Toast

Copy: "Always-on protection is paused until 12:52PM" · "Resume now" · "This device" · "Family: Tran family" · "2 protections need to be enabled" · "Protected last 7 days" · "890" · "Call Protection" · "Active" · "Web Protection" · "Always-on protection" · "Paused until 12:52PM" …

### Home · Web Protection on

`home/home@web-on` · Figma `10334:187257`

Web Protection opened: both parts on (always-on VPN and the Safari warning). Built 2026-12-15.

Built from: Image background/screen, TopBar [Image brand/lockup, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Stat, BarChart, MiniStat ×2, SingleCard [ListItem [IconBox]], SingleCard [ListItem [IconBox, Icon], Divider, Icon ×2, Icon]], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "Hi there! Everything is running well." · "This device" · "Family: Tran family" · "Protected last 7 days" · "890" · "Call protected" · "999" · "Url protected" · "Call Protection" · "Active" · "Web Protection" · "Always-on protection" …

### Home · Pause Always-on protection?

`home/home@web-pause` · Figma `10334:186696`

Tapping Always-on protection: pause it for a while or turn it off. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image brand/lockup, Button], MascotBubble, HeaderCard [Image badge/subscription-paid, Stat, BarChart, MiniStat ×2, SingleCard [ListItem [IconBox]], SingleCard [ListItem [IconBox, Icon], Divider, Icon ×2, Icon]], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar, Dialog [Button ×3]

Copy: "Hi there! Everything is running well." · "This device" · "Family: Tran family" · "Protected last 7 days" · "890" · "Call protected" · "999" · "Url protected" · "Call Protection" · "Active" · "Web Protection" · "Always-on protection" …

### Home · Always-on protection paused

`home/home@web-paused` · Figma `10092:165819`

Always-on protection paused: the card turns amber and the bubble offers to resume. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image brand/lockup, Button], MascotBubble [Button], HeaderCard [Image badge/subscription-paid, Callout, Stat, BarChart, SingleCard [ListItem [IconBox]], SingleCard [ListItem [IconBox, Icon], Divider, Icon ×2, Icon]], SingleCard [AlertItem, Divider, AlertItem, Divider, AlertItem, Button], AskBar

Copy: "Always-on protection is paused until 12:52PM" · "Resume now" · "This device" · "Family: Tran family" · "2 protections need to be enabled" · "Protected last 7 days" · "890" · "Call Protection" · "Active" · "Web Protection" · "Always-on protection" · "Paused until 12:52PM" …

### Default browser · Proceed anyway?

`web/browser@proceed` · Figma `10519:201644`

Opening a flagged link: the warning over the High-Risk result. Built 2026-12-15.

Built from: StatusGlow, TopBar [Button], RiskGauge, Icon, SingleCard, SingleCard [ListItem, Divider, ListItem, Divider, ListItem], SingleCard [ListItem [Icon]], Button, Dialog [Button ×3]

Copy: "High-Risk" · "What can you do next" · "Don't click links, call numbers, or share information until verified" · "What KinShield found" · "All information processed on device" · "Domain can be a phishing attempt" · "The domain is loosely similar to a known brand without being a direct impersonation" · "URL is no longer accessible" · "https://thanhtoan.vnpt.xyz/88643" · "Suspicious message" · "This message has patterns commonly seen in scams" · "Scanned content" …

### Web Protection · Before you turn it on

`web/protection@before-vpn` · Figma `10334:184626`

Before iOS asks for the VPN configuration: what KinShield does and does not see. Built 2026-12-15.

Built from: PageSheet [Icon, SingleCard [Icon, Icon, Icon]]

Copy: "Before you turn it on" · "KinShield will ask you to allow a VPN configuration" · "Checked on this device" · "KinShield compares the address of each website with a list of risk sites. Risky ones are stopped before they load." · "Your browsing stays private" · "KinShield never sees what you read, type or send. Safe websites are not recorded" · "Your family owner is told about risks" · "Only the address of a risky website and its type of risk are shared, and whether protection is on."

### Web Protection · Connecting

`web/protection@connecting` · Figma `10092:168944`

Both permissions given: the DNS profile is connecting. Built 2026-12-15.

Built from: PageSheet [Image illustration/web-protection, SingleCard [PermissionRow, Divider], SingleCard [PermissionRow], Button], Toast

Copy: "Enable Web Protection" · "Blocks 1,000,000 malware websites and viruses before they reach you" · "Block scam sites in every app, all the time" · "KinShield will ask for Always-on Web Protection permission" · "Before your turn this on, read our Document" · "Scan URLs before you click" · "KinShield will ask for Safari Extension permission" · "Enable later" · "Connecting your DNS..."

### Web Protection (Android) · Enable

`web/protection@enable-android` · Figma `10404:196128` · android

On Android the second part asks to be the default browser. Built 2026-12-15.

Built from: PageSheet [Image illustration/web-protection, SingleCard [PermissionRow, Divider], SingleCard [PermissionRow], Button]

Copy: "Enable Web Protection" · "Blocks 1,000,000 malware websites and viruses before they reach you" · "Block scam sites in every app, all the time" · "KinShield will ask for Always-on Web Protection permission" · "Before your turn this on, read our Document" · "Scan URLs before you click" · "KinShield will ask for Default browser permission" · "Enable later"

### Web Protection · Enable

`web/protection@enable` · Figma `10334:181207`

Turning on Web Protection from home: always-on (VPN) and the Safari warning. Built 2026-12-15.

Built from: PageSheet [Image illustration/web-protection, SingleCard [PermissionRow, Divider] ×2, Button]

Copy: "Enable Web Protection" · "Blocks 1,000,000 malware websites and viruses before they reach you" · "Block scam sites in every app, all the time" · "KinShield will ask for Always-on Web Protection permission" · "Before your turn this on, read our Document" · "Warning you when a website looks unsafe" · "KinShield will ask for Safari Extension permission" · "By enabling this protection, you agree to our Terms and Conditions" · "Enable later"

### Safari extension · Finish setup

`web/safari@finish` · Figma `6908:87058`

The Safari extension sheet after turning it on. The app tile is drawn from the brandmark (ic-kinshield-mark in the KinShield pack) on sem.surface.brand. Built 2026-12-15.

Built from: PageSheet [Icon, Icon, Button]

Copy: "Open KinShield to finish setup" · "Open KinShield"

## Onboarding

### Onboarding · Demo, done

`onboarding/chat@demo-done` · Figma `7582:44101`

After the demo: why it matters, and Get started. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image mascot/protected, Button], ChatColumn [ChatBubble [QuoteBox], ChatBubble ×2, ChatBubble [ScanResult], ChatBubble ×2], Button

Copy: "Pyffe" · "Skip" · "Bank name" · "Your account is locked due to unusual activity. Verify within 24h to avoid suspension: bank-secure-verify.co/login" · "A message just arrived. Take a look." · "Do you think this is a scam?" · "It’s a scam" · "Done! This is what I found:" · "High-Risk" · "Not everyone spots these." · "Parents and grandparents often tap before they think." · "Get started"

### Onboarding · Demo, is it a scam?

`onboarding/chat@demo-question` · Figma `1187:90899`

A sample scam message and two answers. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image mascot/protected, Button], ChatBubble, ChatBubble [QuoteBox], ChatBubble, Button ×2

Copy: "Pyffe" · "Skip" · "Hi, I'm here to help keep your family safe from scams." · "Bank name" · "Your account is locked due to unusual activity. Verify within 24h to avoid suspension: bank-secure-verify.co/login" · "A message just arrived. Take a look." · "Do you think this is a scam?" · "Yes, it's a scam" · "Looks ok to me"

### Onboarding · Demo, result

`onboarding/chat@demo-result` · Figma `1836:117521`

The demo verdict, High-Risk, and typing. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image mascot/protected, Button], ChatColumn [ChatBubble, ChatBubble [QuoteBox], ChatBubble ×2, ChatBubble [ScanResult], ChatBubble]

Copy: "Pyffe" · "Skip" · "Hi, I'm here to help keep your family safe from scams." · "Bank name" · "Your account is locked due to unusual activity. Verify within 24h to avoid suspension: bank-secure-verify.co/login" · "A message just arrived. Take a look." · "Do you think this is a scam?" · "It’s a scam" · "Done! This is what I found:" · "High-Risk"

### Onboarding · Demo, scanning

`onboarding/chat@demo-scanning` · Figma `1331:69120`

The answer and the demo scan; the chat shows its end, as Figma scrolls it. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image mascot/protected, Button], ChatColumn [ChatBubble, ChatBubble [QuoteBox], ChatBubble ×2, ChatBubble [ScanResult]]

Copy: "Pyffe" · "Skip" · "Hi, I'm here to help keep your family safe from scams." · "Bank name" · "Your account is locked due to unusual activity. Verify within 24h to avoid suspension: bank-secure-verify.co/login" · "A message just arrived. Take a look." · "Do you think this is a scam?" · "It’s a scam" · "Give me a minute, I’m scanning..." · "Checking message…"

### Onboarding · First message

`onboarding/chat@first-message` · Figma `1187:90766`

The chat header with Pyffe; the first message and typing. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image mascot/protected, Button], ChatBubble ×2

Copy: "Pyffe" · "Skip" · "Hi, I'm here to help keep your family safe from scams."

### Onboarding · Greeting

`onboarding/chat@greeting` · Figma `1690:13729`

The mascot says Hello! and starts typing. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], MascotTitle, ChatBubble

Copy: "Skip" · "Hello!"

### Onboarding · Intro

`onboarding/chat@intro` · Figma `1187:90611`

The welcome messages and what Pyffe can do (936 high in Figma). Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], MascotTitle, ChatBubble ×2, ChatBubble [BulletList], ChatBubble, Button

Copy: "Skip" · "Hello!" · "Welcome to KinShield, the app that helps protect you and your family from scams." · "I’m Pyffe, your scam-check assistant." · "I can help you:" · "I’m always here in KinShield to help you use the app. First, let me show you how I spot a scam." · "Let’s start"

### Connection code · Expired

`onboarding/connection-code@expired` · Figma `7493:131426`

A member setting up their own phone shows this code to the owner; it has run out. Built 2026-12-15.

Built from: PageSheet [SingleCard, Button]

Copy: "Your connection code" · "Share this code with the family owner to join their family" · "316247" · "Code expired" · "Refresh"

### Connection code · New code

`onboarding/connection-code@refreshed` · Figma `7493:131937`

A fresh code after Refresh. Built 2026-12-15.

Built from: PageSheet [SingleCard, Button], Toast

Copy: "Your connection code" · "Share this code with the family owner to join their family" · "316247" · "This code expires in 10:00" · "Refresh" · "Your code has been refreshed"

### Device setup · Name

`onboarding/device@name-empty` · Figma `7908:234251`

Step 1: naming the device, with the keyboard. Built 2026-12-15.

Built from: PageSheet [StepDots, Button, TextField]

Copy: "Give device a name" · "Why device name matters" · "Device name" · "Ex: Mom’s phone, Dad’s tablet"

### Device setup · Name filled

`onboarding/device@name-filled` · Figma `7908:234161`

Step 1 with a name: Next. Built 2026-12-15.

Built from: PageSheet [StepDots, Button, TextField, Button]

Copy: "Give device a name" · "Why device name matters" · "Device name" · "Ex: Mom’s phone, Dad’s tablet" · "Mom’s phone" · "Next"

### Device setup · Protection chosen

`onboarding/device@plan-selected` · Figma `7908:233873`

Both protections chosen: Done. Built 2026-12-15.

Built from: PageSheet [Button, StepDots, SelectCard ×2, Button]

Copy: "Select protection plan" · "Based on who will use this device, you can select the right protection" · "Call Protection" · "Detects scam signals from calls" · "Web Protection" · "Warns you about suspicious websites and links" · "Done"

### Device setup · Choose protection

`onboarding/device@plan` · Figma `7908:234038`

Step 2: choosing protections, none chosen. Built 2026-12-15.

Built from: PageSheet [Button, StepDots, SelectCard ×2]

Copy: "Select protection plan" · "Based on who will use this device, you can select the right protection" · "Call Protection" · "Detects scam signals from calls" · "Web Protection" · "Warns you about suspicious websites and links"

### Family setup · Empty

`onboarding/family@empty` · Figma `7006:118442`

Create family sheet over the chat: name empty, Done disabled. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image mascot/protected], ChatColumn [ChatBubble ×4, ChatBubble [QuoteBox], ChatBubble], Button, PageSheet [TextField ×2, Button]

Copy: "Pyffe" · "Who are you setting up KinShield for?" · "Depending on how you use KinShield, setup is a little different." · "I want to protect my family" · "Wonderful! I'll guide you step by step. First, log in. If you don't have an account yet, I'll create one for you." · "Sign up with email" · "abc*@email.com" · "You’re in! Now let’s create your first family." · "Create family" · "Let’s set up your family" · "Give your family a name easy to remember." · "Input family name" …

### Family setup · Filled

`onboarding/family@filled` · Figma `7006:121133`

Name filled in: Done enabled. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image mascot/protected], ChatColumn [ChatBubble ×4, ChatBubble [QuoteBox], ChatBubble], Button, PageSheet [TextField ×2, Button]

Copy: "Pyffe" · "Who are you setting up KinShield for?" · "Depending on how you use KinShield, setup is a little different." · "I want to protect my family" · "Wonderful! I'll guide you step by step. First, log in. If you don't have an account yet, I'll create one for you." · "Sign up with email" · "abc*@email.com" · "You’re in! Now let’s create your first family." · "Create family" · "Let’s set up your family" · "Give your family a name easy to remember." · "Input family name" …

### Family setup · Typing

`onboarding/family@typing` · Figma `7006:120293`

The name field focused with the keyboard. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image mascot/protected], ChatColumn [ChatBubble ×4, ChatBubble [QuoteBox], ChatBubble], Button, PageSheet [TextField ×2]

Copy: "Pyffe" · "Who are you setting up KinShield for?" · "Depending on how you use KinShield, setup is a little different." · "I want to protect my family" · "Wonderful! I'll guide you step by step. First, log in. If you don't have an account yet, I'll create one for you." · "Sign up with email" · "abc*@email.com" · "You’re in! Now let’s create your first family." · "Create family" · "Let’s set up your family" · "Give your family a name easy to remember." · "Input family name" …

### Onboarding · Hello

`onboarding/hello@default` · Figma `1331:28701`

The big Hello! mascot on soft rings (chatbot-header-mascot XL). Built 2026-12-15.

Built from: Image background/screen, Rings, MascotTitle

Copy: "Hello!"

### Login · Invalid email

`onboarding/login@email-invalid` · Figma `7595:108577`

The email is not valid: the field turns red and Continue stays off. Built 2026-12-15.

Built from: PageSheet [Button ×2, Divider ×2, TextField, Button]

Copy: "Login / Signup" · "Continue with Apple" · "Continue with Google" · "Or continue with email" · "Enter your email" · "43" · "Continue with Email" · "By continuing, you agree to our Terms and Conditions"

### Login · Email too short

`onboarding/login@email-short` · Figma `7595:107988`

Continue with Email with too short an email. Built 2026-12-15.

Built from: PageSheet [Button ×2, Divider ×2, TextField, Button], Toast

Copy: "Login / Signup" · "Continue with Apple" · "Continue with Google" · "Or continue with email" · "Enter your email" · "Continue with Email" · "By continuing, you agree to our Terms and Conditions" · "Your email is too short"

### Login · Typing email

`onboarding/login@email` · Figma `7911:20637`

The email typed, with the keyboard; the sheet shows its lower part, as Figma does. Built 2026-12-15.

Built from: PageSheet [Button ×2, Divider ×2, TextField, Button]

Copy: "Login / Signup" · "Continue with Apple" · "Continue with Google" · "Or continue with email" · "Enter your email" · "email@email.com" · "Continue with Email" · "By continuing, you agree to our Terms and Conditions"

### Login · Methods

`onboarding/login@methods` · Figma `7911:21151`

Login / Signup sheet (Pyffe-sheet, KS-sheet Hug). Built 2026-12-15.

Built from: PageSheet [Button ×2, Divider ×2, TextField, Button]

Copy: "Login / Signup" · "Continue with Apple" · "Continue with Google" · "Or continue with email" · "Enter your email" · "Continue with Email" · "By continuing, you agree to our Terms and Conditions"

### Onboarding · Notifications

`onboarding/permission@notifications` · Figma `1465:15816`

Asking for notifications: the mascot and two sample notifications are one picture (cropped from Figma at 3x). Built 2026-12-15.

Built from: Image background/screen, Image illustration/notifications-preview, Button ×2

Copy: "KinShield can protect you way better with notifications" · "Enable notifications" · "Later"

### Call Protection (Android) · Enable

`onboarding/protection@call-android` · Figma `1465:101462` · android

Android's call protection asks for Manage Calls and Default Caller ID. Built 2026-12-15.

Built from: PageSheet [StepDots, Image illustration/call-protection, SingleCard [PermissionRow] ×2, Button]

Copy: "Enable Call Protection" · "Protects you from being scammed by more than 1,000,000 scam numbers" · "Block unwanted calls" · "KinShield will ask for Manage Calls permission" · "Identify incoming calls" · "KinShield will ask for Default Caller ID permission" · "Enable later"

### Call Protection enabled

`onboarding/protection@call-enabled` · Figma `7908:233561`

Both call permissions enabled: on to the next protection. Built 2026-12-15.

Built from: PageSheet [StepDots, Image illustration/call-protection, SingleCard [PermissionRow] ×2, Button]

Copy: "Enable Call Protection" · "Protects you from being scammed by more than 1,000,000 scam numbers" · "Block unwanted calls" · "KinShield will ask for Manage Calls permission" · "Identify incoming calls" · "KinShield will ask for Default Caller ID permission" · "Enable next protection"

### Call Protection · Not every toggle on

`onboarding/protection@call-incomplete` · Figma `7911:36073`

Back from Settings with only some of KinShield's call blocking toggles on: the warning under Block unwanted calls. iOS wording of the permissions. Built 2026-12-15.

Built from: PageSheet [Image illustration/call-protection, SingleCard [PermissionRow, Callout], SingleCard [PermissionRow], Button]

Copy: "Enable Call Protection" · "Protects you from being scammed by more than 1,000,000 scam numbers" · "Block unwanted calls" · "KinShield will ask for Calls Identification permission" · "Turn on all KinShield toggles to enable" · "Identify incoming calls" · "KinShield will ask for Live Caller ID Lookup permission" · "Enable later"

### Enable Call Protection

`onboarding/protection@call` · Figma `7908:233696`

Call protection with its two permissions to enable. Built 2026-12-15.

Built from: PageSheet [StepDots, Image illustration/call-protection, SingleCard [PermissionRow] ×2, Button]

Copy: "Enable Call Protection" · "Protects you from being scammed by more than 1,000,000 scam numbers" · "Block unwanted calls" · "KinShield will ask for Manage Calls permission" · "Identify incoming calls" · "KinShield will ask for Default Caller ID permission" · "Enable later"

### Web Protection enabled

`onboarding/protection@web-enabled` · Figma `7908:233326`

Step 2: web protection enabled: Done. Built 2026-12-15.

Built from: PageSheet [StepDots, Image illustration/web-protection, SingleCard [PermissionRow], Button]

Copy: "Enable Web Protection" · "Blocks 1,000,000 malware websites and viruses before they reach you" · "Warning you when a website looks unsafe" · "KinShield will ask for Safari Extension permission" · "By enabling this protection, you agree to our Terms and Conditions" · "Done"

### Onboarding · Device added

`onboarding/setup@device-added` · Figma `2294:330002`

The device is added; enable its protection now or later. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image mascot/protected], ChatColumn [ChatBubble [QuoteBox], ChatBubble, ChatBubble [QuoteBox], ChatBubble], Button ×2

Copy: "Pyffe" · "Here is my family information" · "Country: Vietnam Name: Tran family" · "Your family is ready. Now add a device so it can be protected." · "I added a device" · "Device name: Mom’s phone Protection: Call Protection Web Protection" · "You need to enable protection so KinShield can protect this device" · "Enable now" · "Later"

### Onboarding · Family ready

`onboarding/setup@family-ready` · Figma `1202:30335`

The family is made; add this device or another one. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image mascot/protected], ChatColumn [ChatBubble ×4, ChatBubble [QuoteBox], ChatBubble, ChatBubble [QuoteBox], ChatBubble], Button ×2

Copy: "Pyffe" · "Who are you setting up KinShield for?" · "Depending on how you use KinShield, setup is a little different." · "I want to protect my family" · "Wonderful! I'll guide you step by step. First, log in. If you don't have an account yet, I'll create one for you." · "Sign up with email" · "abc*@email.com" · "You're signed in! We only keep your email hidden, like above, to keep your personal information safe." · "Here is my family information" · "Country: Vietnam Name: Tran family" · "Your family is ready. Now add a device so it can be protected." · "Add this device" …

### Onboarding · Log in first

`onboarding/setup@login` · Figma `1189:14724`

After choosing to protect a family: log in or sign up. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image mascot/protected, Button], ChatBubble ×4, Button

Copy: "Pyffe" · "Cancel" · "Who are you setting up KinShield for?" · "Depending on how you use KinShield, setup is a little different." · "I want to protect my family" · "Wonderful! I'll guide you step by step. First, log in. If you don't have an account yet, I'll create one for you." · "Login / Signup"

### Onboarding · Ready to protect

`onboarding/setup@protected` · Figma `1673:137050`

Protection on: what KinShield now does, and Get started. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image mascot/protected], ChatColumn [ChatBubble [QuoteBox], ChatBubble, ChatBubble [QuoteBox], ChatBubble, ChatBubble [BulletList]], Button

Copy: "Pyffe" · "I added a device" · "Device name: Mom’s phone Protection: Call Protection Web Protection" · "You need to enable protection so KinShield can protect this device" · "I have enabled protection" · "Web Protection" · "Good job! You can start using KinShield" · "KinShield is ready to protect you:" · "Get started"

### Onboarding · Signed in

`onboarding/setup@signed-in` · Figma `1189:24833`

Signed in with email; next, create the family. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image mascot/protected], ChatColumn [ChatBubble ×4, ChatBubble [QuoteBox], ChatBubble], Button

Copy: "Pyffe" · "Who are you setting up KinShield for?" · "Depending on how you use KinShield, setup is a little different." · "I want to protect my family" · "Wonderful! I'll guide you step by step. First, log in. If you don't have an account yet, I'll create one for you." · "Sign up with email" · "abc*@email.com" · "You're signed in! We only keep your email hidden, like above, to keep your personal information safe." · "Create family"

### Onboarding · Who is it for

`onboarding/setup@who` · Figma `1205:43106`

Choosing the role: protect a family or be protected. Built 2026-12-15.

Built from: Image background/screen, TopBar [Image mascot/protected], ChatBubble ×2, Button ×2

Copy: "Pyffe" · "Who are you setting up KinShield for?" · "Depending on how you use KinShield, setup is a little different." · "I want to protect my family" · "I want to be protected"

### Onboarding · Splash

`onboarding/splash@default` · Figma `4633:135111`

The splash: the KinShield lockup in the middle. Built 2026-12-15.

Built from: Image background/screen, Image brand/lockup

### Verify email · Checking the code

`onboarding/verify@checking` · Figma `7595:110242`

The code is being checked. Built 2026-12-15.

Built from: PageSheet [Button, InputVerify, Button], Image mascot/investigating

Copy: "Verify your Email" · "Enter the code we sent to abc*@email.com" · "Resend in 0:30" · "Checking"

### Verify email · Empty

`onboarding/verify@empty` · Figma `7911:20860`

The 6-digit code, empty and focused, with the number pad. Built 2026-12-15.

Built from: PageSheet [Button, InputVerify, Button]

Copy: "Verify your Email" · "Enter the code we sent to abc*@email.com" · "Resend in 0:30"

### Verify email · Incorrect code

`onboarding/verify@incorrect` · Figma `7595:112586`

A wrong code. Built 2026-12-15.

Built from: PageSheet [Button, InputVerify, Button]

Copy: "Verify your Email" · "Enter the code we sent to abc*@email.com" · "Resend in 0:30"

### Verify email · Resend limit reached

`onboarding/verify@limit` · Figma `10034:144337`

Too many codes requested. Built 2026-12-15.

Built from: PageSheet [Button, InputVerify, Button], Toast

Copy: "Verify your Email" · "Enter the code we sent to abc*@email.com" · "Resend code" · "You reached the limit code request. Please try again later."

### Verify email · New code sent

`onboarding/verify@resent` · Figma `7595:110646`

After Resend code: a new code is on its way. Built 2026-12-15.

Built from: PageSheet [Button, InputVerify, Button], Toast

Copy: "Verify your Email" · "Enter the code we sent to abc*@email.com" · "Resend in 0:30" · "A new code has been sent, please check your email."

### Verify email · Wrong code 3 times

`onboarding/verify@too-many` · Figma `7595:111945`

The third wrong code. Built 2026-12-15.

Built from: PageSheet [Button, InputVerify, Button]

Copy: "Verify your Email" · "Enter the code we sent to abc*@email.com" · "Resend in 0:30"

### Verify email · Typing

`onboarding/verify@typing` · Figma `7911:21000`

Three digits typed. Built 2026-12-15.

Built from: PageSheet [Button, InputVerify, Button]

Copy: "Verify your Email" · "Enter the code we sent to abc*@email.com" · "471" · "Resend in 0:30"

## Mode and Permission

### Permission guide (Android) · Default Browser

`permission/guide@android-browser` · Figma `1465:105171` · android

How to turn the permission on in Android settings. The screenshot cards are cropped from Figma's 3x export (images/permission/android-*). Built 2026-12-15.

Built from: PageSheet [Step ×2, Step [Image permission/android-browser-1], Step [Image permission/android-browser-2], Step, Button]

Copy: "How to enable Default Browser permission" · "The screenshots are for reference only. Actual screens may vary depending on your Android device and version." · "Open App settings" · "Enter Default apps" · "Enter Browser app" · "Select KinShield" · "Go back to KinShield"

### Permission guide (Android) · Call Logs

`permission/guide@android-call-logs` · Figma `1465:108238` · android

How to turn the permission on in Android settings. The screenshot cards are cropped from Figma's 3x export (images/permission/android-*). Built 2026-12-15.

Built from: PageSheet [Step ×2, Step [Image permission/android-call-logs-1], Step [Image permission/android-call-logs-2], Step, Button]

Copy: "How to enable Call Logs permission" · "The screenshots are for reference only. Actual screens may vary depending on your Android device and version." · "Open App settings" · "Enter Permission" · "Under Not allowed enter Call logs" · "Select Allow" · "Go back to KinShield"

### Permission guide (Android) · Calls Redirection

`permission/guide@android-call-redirection` · Figma `1465:103751` · android

Making KinShield the call redirecting app. Greyed out in Figma, built on request; the screenshot cards are cropped from Figma's export with its dark overlay divided out. Built 2026-12-15.

Built from: PageSheet [Step ×2, Step [Image permission/android-redirect-1], Step [Image permission/android-redirect-2], Step, Button]

Copy: "How to enable Calls Redirection permission" · "The screenshots are for reference only. Actual screens may vary depending on your Android device and version." · "Open App settings" · "Enter Default apps" · "Enter Call redirecting app" · "Select KinShield" · "Go back to KinShield" · "Open settings"

### Permission guide (Android) · Default caller ID

`permission/guide@android-caller-id` · Figma `1465:102073` · android

How to turn the permission on in Android settings. The screenshot cards are cropped from Figma's 3x export (images/permission/android-*). Built 2026-12-15.

Built from: PageSheet [Step ×2, Step [Image permission/android-caller-id-1], Step [Image permission/android-caller-id-2], Step, Button]

Copy: "How to enable Default caller ID permission" · "The screenshots are for reference only. Actual screens may vary depending on your Android device and version." · "Open App settings" · "Enter Default apps" · "Enter Caller ID & Spam app" · "Select KinShield" · "Go back to KinShield"

### Permission guide (Android) · Contacts

`permission/guide@android-contacts` · Figma `1465:107918` · android

How to turn the permission on in Android settings. The screenshot cards are cropped from Figma's 3x export (images/permission/android-*). Built 2026-12-15.

Built from: PageSheet [Step ×2, Step [Image permission/android-contacts-1], Step [Image permission/android-contacts-2], Step, Button]

Copy: "How to enable Contacts permission" · "The screenshots are for reference only. Actual screens may vary depending on your Android device and version." · "Open App settings" · "Enter Permission" · "Under Not allowed enter Contacts" · "Select Allow" · "Go back to KinShield"

### Permission guide (Android) · DNS Protection, DNS copied

`permission/guide@android-dns-copied` · Figma `1465:107321` · android

After Copy. Greyed out in Figma, built on request; the screenshot cards are cropped from Figma's export with its dark overlay divided out. Built 2026-12-15.

Built from: PageSheet [Tabs, Step [Button], Step, Step [Image permission/android-dns-private-1], Step [Image permission/android-dns-private-2], Step, Button ×2], Toast

Copy: "How to enable DNS Protection permission" · "The screenshots are for reference only. Actual screens may vary depending on your Android device and version." · "Copy the DNS below" · "208.67.220.22.208.67.220.22" · "Copy" · "Open App settings" · "Search and enter “Private DNS”" · "Paste the DNS to the Private DNS provider hostname and save" · "Go back to KinShield" · "I've done this" · "Copied code in your clipboard"

### Permission guide (Android) · DNS Protection, profile downloaded

`permission/guide@android-dns-downloaded` · Figma `1465:106554` · android

The profile is downloaded. Greyed out in Figma, built on request; the screenshot cards are cropped from Figma's export with its dark overlay divided out. Built 2026-12-15.

Built from: PageSheet [Tabs, SingleCard [Icon], Button ×2], Toast

Copy: "How to enable DNS Protection permission" · "Download file “KinShield_profile.pem”" · "KinShield_profile.pem" · "Download" · "I've done this" · "Successful downloaded profile"

### Permission guide (Android) · DNS Protection, step 1

`permission/guide@android-dns-step1` · Figma `1465:106441` · android

Step 1 of setting up DNS protection on Android: download the profile. Greyed out in Figma, built on request; the screenshot cards are cropped from Figma's export with its dark overlay divided out. Built 2026-12-15.

Built from: PageSheet [Tabs, SingleCard [Icon], Button ×2]

Copy: "How to enable DNS Protection permission" · "Download file “KinShield_profile.pem”" · "KinShield_profile.pem" · "Download" · "I've done this"

### Permission guide (Android) · DNS Protection, step not finished

`permission/guide@android-dns-step2-unfinished` · Figma `1465:106885` · android

"I've done this" before the step was finished. Greyed out in Figma, built on request; the screenshot cards are cropped from Figma's export with its dark overlay divided out. Built 2026-12-15.

Built from: PageSheet [Tabs, Step, Step [Image permission/android-dns-ca-1], Step [Image permission/android-dns-ca-2], Step ×2, Button ×2], Toast

Copy: "How to enable DNS Protection permission" · "The screenshots are for reference only. Actual screens may vary depending on your Android device and version." · "Open App settings" · "Search and enter “CA Certificate”" · "Select “Install anyway” in CA certificate" · "Select file “KinShield_profile” that you had downloaded to install" · "Go back to KinShield" · "I've done this" · "Finish step 2 to enable"

### Permission guide (Android) · DNS Protection, step 2

`permission/guide@android-dns-step2` · Figma `1465:106667` · android

Step 2: install the profile as a CA certificate. Greyed out in Figma, built on request; the screenshot cards are cropped from Figma's export with its dark overlay divided out. Built 2026-12-15.

Built from: PageSheet [Tabs, Step, Step [Image permission/android-dns-ca-1], Step [Image permission/android-dns-ca-2], Step ×2, Button ×2]

Copy: "How to enable DNS Protection permission" · "The screenshots are for reference only. Actual screens may vary depending on your Android device and version." · "Open App settings" · "Search and enter “CA Certificate”" · "Select “Install anyway” in CA certificate" · "Select file “KinShield_profile” that you had downloaded to install" · "Go back to KinShield" · "I've done this"

### Permission guide (Android) · DNS Protection, step 3

`permission/guide@android-dns-step3` · Figma `1465:107103` · android

Step 3: set the Private DNS. Greyed out in Figma, built on request; the screenshot cards are cropped from Figma's export with its dark overlay divided out. Built 2026-12-15.

Built from: PageSheet [Tabs, Step [Button], Step, Step [Image permission/android-dns-private-1], Step [Image permission/android-dns-private-2], Step, Button ×2]

Copy: "How to enable DNS Protection permission" · "The screenshots are for reference only. Actual screens may vary depending on your Android device and version." · "Copy the DNS below" · "208.67.220.22.208.67.220.22" · "Copy" · "Open App settings" · "Search and enter “Private DNS”" · "Paste the DNS to the Private DNS provider hostname and save" · "Go back to KinShield" · "I've done this"

### Permission guide (Android) · Manage Calls

`permission/guide@android-manage-calls` · Figma `1465:101911` · android

How to turn the permission on in Android settings. The screenshot cards are cropped from Figma's 3x export (images/permission/android-*). Built 2026-12-15.

Built from: PageSheet [Step ×2, Step [Image permission/android-manage-calls-1], Step [Image permission/android-manage-calls-2], Step, Button]

Copy: "How to enable Manage Calls permission" · "The screenshots are for reference only. Actual screens may vary depending on your Android device and version." · "Open App settings" · "Enter Permission" · "Under Not allowed enter Phone" · "Select Allow" · "Go back to KinShield"

### Permission guide · Call Blocking & Identification

`permission/guide@call-blocking` · Figma `1465:94316`

How to turn the permission on in iOS Settings. The screenshot cards and app icons are cropped from Figma's 3x export (images/permission, images/app). Built 2026-12-15.

Built from: PageSheet [Step ×3, Step [Image permission/call-blocking-1], Step [Image permission/call-blocking-2], Step, Button]

Copy: "How to enable Call Blocking & Identification permission" · "Open <app/settings> Settings" · "Enter <app/apps> Apps" · "Scroll down and enter <app/phone> Phone" · "Scroll down and enter Call Blocking & Identification" · "Turn on all KinShield" · "Go back to KinShield" · "Open settings"

### Permission guide · Live Caller ID Lookup

`permission/guide@caller-id` · Figma `7493:129223`

How to turn the permission on in iOS Settings. The screenshot cards and app icons are cropped from Figma's 3x export (images/permission, images/app). Built 2026-12-15. Figma numbers the steps 1, 2, 2, 3, 4, 5; here they run 1 to 6.

Built from: PageSheet [Step ×3, Step [Image permission/caller-id-1], Step [Image permission/caller-id-2], Step, Button]

Copy: "How to enable Live Caller ID Lookup permission" · "Open <app/settings> Settings" · "Enter <app/apps> Apps" · "Scroll down and enter <app/phone> Phone" · "Scroll down and enter Call Blocking & Identification" · "Turn on  KinShield - Identify Call" · "Go back to KinShield" · "Open settings"

### Permission guide · Notifications

`permission/guide@notifications` · Figma `1465:96162`

How to turn the permission on in iOS Settings. The screenshot cards and app icons are cropped from Figma's 3x export (images/permission, images/app). Built 2026-12-15.

Built from: PageSheet [Step ×3, Step [Image permission/notifications-1], Step [Image permission/notifications-2], Step, Button]

Copy: "How to enable Notifications permission" · "Open <app/settings> Settings" · "Enter <app/apps> Apps" · "Scroll down and enter <app/kinshield> KinShield" · "Enter <app/notifications> Notification" · "Select Allow Notifications" · "Go back to KinShield" · "Open settings"

### Permission guide · Safari Extension

`permission/guide@safari` · Figma `1465:96483`

How to turn the permission on in iOS Settings. The screenshot cards and app icons are cropped from Figma's 3x export (images/permission, images/app). Built 2026-12-15.

Built from: PageSheet [Step ×4, Step [Image permission/safari-1], Step [Image permission/safari-2], Step, Button]

Copy: "How to enable Safari Extension permission" · "Open <app/settings> Settings" · "Enter <app/apps> Apps" · "In your app list enter <app/safari> Safari" · "Scroll down to section General to enter Extensions" · "Inside section Allow These Extensions enter <app/kinshield> KinShield" · "Turn on Allow extension" · "Go back to KinShield" · "Open settings"

## Settings

### Settings · FAQ

`settings/about@faq` · Figma `1709:183203`

FAQ sheet (About Us). Figma shows Lorem ipsum questions in a dimmed frame; the questions here are written for the sample. Built 2026-12-15.

Built from: PageSheet [ListItem [Icon], Divider, ListItem [Icon], Divider, ListItem [Icon], Divider, ListItem [Icon], Divider, ListItem [Icon], Divider, ListItem [Icon], Divider, ListItem [Icon], Divider, ListItem [Icon]]

Copy: "Frequently asked questions" · "FAQ website" · "How does KinShield spot a scam?" · "Does KinShield read my messages?" · "What happens when a call is blocked?" · "Can I use KinShield without an account?" · "How do I add a family device?" · "What does Web Protection block?" · "How is my data kept private?" · "How do I cancel my plan?"

### About KinShield

`settings/about@us` · Figma `1709:181883`

About us, opened from Settings. Figma's copy is lorem ipsum, kept as is. Built 2026-12-15.

Built from: PageSheet

Copy: "About KinShield" · "Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur." · "Lorem ipsum dolor sit amet consectetur adipiscing elit. Quisque faucibus ex sapien vitae pellentesque sem placerat. In id cursus mi pretium tellus duis convallis. Tempus leo eu aenean sed diam urna tempor. Pulvinar vivamus fringilla lacus nec metus bibendum egestas." · "Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Lorem ipsum dolor sit amet consectetur adipiscing elit. Quisque faucibus ex sapien vitae pellentesque sem placerat. In id cursus mi pretium tellus duis convallis. Tempus leo eu aenean sed diam urna tempor. Pulvinar vivamus fringilla lacus nec metus bibendum egestas."

### Delete account · Wrong email

`settings/account@delete-email-wrong` · Figma `1490:99770`

The typed email is not the account's. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], IconBox, SingleCard [Icon], TextField, Button

Copy: "Confirm before delete" · "Deleting your account will permanently remove your personal data. This cannot be undone." · "After deleted:" · "•  Families you manage will be deleted •  You’ll be signed out on every device" · "If you still want to delete your account, type the email you use to sign in to confirm" · "Email" · "Enter your email" · "778@meil.con" · "Delete"

### Delete account · Type your email

`settings/account@delete-email` · Figma `1490:98941`

The account signed in with email: type the email to confirm. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], IconBox, SingleCard [Icon], TextField, Button

Copy: "Confirm before delete" · "Deleting your account will permanently remove your personal data. This cannot be undone." · "After deleted:" · "•  Families you manage will be deleted •  You’ll be signed out on every device" · "If you still want to delete your account, type the email you use to sign in to confirm" · "Email" · "Enter your email" · "Delete"

### Delete account · Ready to delete

`settings/account@delete-ready` · Figma `1490:100315`

The right email: Delete is on. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], IconBox, SingleCard [Icon], TextField, Button

Copy: "Confirm before delete" · "Deleting your account will permanently remove your personal data. This cannot be undone." · "After deleted:" · "•  Families you manage will be deleted •  You’ll be signed out on every device" · "If you still want to delete your account, type the email you use to sign in to confirm" · "Email" · "Enter your email" · "abc_1234@gmail.com" · "Delete"

### Settings · Confirm delete

`settings/account@delete` · Figma `1490:98672`

Deleting the account: type delete to enable the button (still disabled here). Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], IconBox, SingleCard [Icon], TextField, Button

Copy: "Confirm before delete" · "Deleting your account will permanently remove your personal data. This cannot be undone." · "After deleted:" · "•  Families you manage will be deleted •  You’ll be signed out on every device" · "If you still want to delete your account, type “delete” to confirm" · "Type “delete”" · "Delete"

### Settings · Account information

`settings/account@info` · Figma `1490:96535`

The account page: email, the family, Sign out and Delete account. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [ListItem [Icon]], SingleCard [Icon, Stat, DeviceAvatars], Button ×2

Copy: "Account information" · "abc*@email.com" · "Login email" · "Your family" · "Tien Tran" · "Protected last 7 days" · "220" · "Sign out" · "Delete account"

### Delete account · Remove all devices?

`settings/account@remove-devices-confirm` · Figma `2159:318081`

Confirming the removal of every device. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], IconBox, SingleCard [Icon], Button ×2, Dialog [Button ×2]

Copy: "Remove all devices to delete account" · "6 devices are still under your family protection" · "After removed:" · "•  Can not undo this action •  These devices will no longer be protected" · "Remove 6 devices" · "Cancel" · "Are you sure you want to remove all devices?" · "This will remove every device from your family. You can’t undo this action." · "Confirm remove all"

### Delete account · Remove all devices

`settings/account@remove-devices` · Figma `1490:100693`

An owner whose family still has devices must remove them before deleting the account. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], IconBox, SingleCard [Icon], Button ×2

Copy: "Remove all devices to delete account" · "6 devices are still under your family protection" · "After removed:" · "•  Can not undo this action •  These devices will no longer be protected" · "Remove 6 devices" · "Cancel"

### Account · Sign out?

`settings/account@sign-out-confirm` · Figma `3845:63625`

Signing out of an account that manages a family. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [ListItem [Icon]], SingleCard [Icon, Stat, DeviceAvatars], Button ×2, Dialog [Button ×2]

Copy: "Account information" · "abc*@email.com" · "Login email" · "Your family" · "Tien Tran" · "Protected last 7 days" · "220" · "Sign out" · "Delete account" · "Are you sure you want to sign out of abc*@email.com?" · "This account is managing protection of Family Tran family" · "Cancel"

### Settings · App feedback

`settings/feedback@start` · Figma `7567:96867`

The feedback chat: topics and the field. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble, TagChip ×5, AskBar]

Copy: "App feedback" · "What do you like/not like about KinShield?" · "Suggestion" · "Bug Report" · "UI/UX" · "Scam Check Result" · "General feedback" · "Share your thought"

### Settings · App feedback, typing

`settings/feedback@typing` · Figma `7567:96907`

A topic chosen and the keyboard up. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble, TagChip ×5, AskBar]

Copy: "App feedback" · "What do you like/not like about KinShield?" · "Suggestion" · "Bug Report" · "UI/UX" · "Scam Check Result" · "General feedback" · "Share your thought"

### Settings · Language

`settings/language@sheet` · Figma `7904:226449`

The language sheet over Settings. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [SectionTitle, Divider, ListItem [Icon, Icon], ListItem [Icon, Icon], PromoCard [Button]], SingleCard [SectionTitle, Divider, ListItem [Icon, Icon] ×3], SingleCard [ListItem [Icon, Icon] ×4], Button, PageSheet [ChoiceCard ×6]

Copy: "Settings" · "This account" · "abc*@email.com" · "Manage your login account" · "Free plan" · "Explore your exclusive benefits" · "Protect your whole family" · "Upgrade" · "KinShield preferences" · "Notification settings" · "Manage alerts from KinShield" · "Scam Detection" …

### Settings · Left the family

`settings/leave-family@left` · Figma `4147:164464`

After leaving the family: the toast, and Pyffe starts over. Built 2026-12-15.

Built from: Image background/screen, MascotTitle, ChatBubble, Toast

Copy: "Hello there" · "You have left the family"

### Settings · Notifications off

`settings/notifications@off` · Figma `1709:155867`

Notifications are off: ask to turn them on. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], Image mascot/notifications, Button

Copy: "Notification settings" · "Stay up to date with us" · "Never miss important alerts and news" · "Enable now"

### Rate our app · Sending failed

`settings/rate@failed` · Figma `7567:125201`

Sending the rating failed. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble ×2, ChatBubble [Stars]]

Copy: "Rate our app" · "How was your experience with us so far?" · "How many stars?" · "I give you 3 stars"

### Rate our app · Tell us more

`settings/rate@feedback` · Figma `7567:99114`

Three stars: what to improve, by topic. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble ×2, ChatBubble [Stars], ChatBubble, TagChip ×5, AskBar]

Copy: "Rate our app" · "How was your experience with us so far?" · "How many stars?" · "I give you 3 stars" · "What do you like/not like about KinShield?" · "Suggestion" · "Bug Report" · "UI/UX" · "Scam Check Result" · "General feedback" · "Share your thought"

### Settings · Rate our app

`settings/rate@stars` · Figma `7567:99087`

Asking for a star rating. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble ×2, Stars]

Copy: "Rate our app" · "How was your experience with us so far?" · "How many stars?"

### Rate our app · Thank you

`settings/rate@thanks` · Figma `9440:188981`

After rating with four stars. Built 2026-12-15.

Built from: PageSheet [MascotTitle, ChatBubble ×2, ChatBubble [Stars], ChatBubble]

Copy: "Rate our app" · "How was your experience with us so far?" · "How many stars?" · "I give you 4 stars" · "Thank you for your rating"

### Settings · Scam Detection

`settings/scam-detection@default` · Figma `1709:174556`

Choosing the scam detection model. Figma puts "Download required" between the title and the text; here the note sits under the text. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [ChoiceCard, Divider, ChoiceCard]

Copy: "Scam Detection" · "Detection Model" · "Select the detection model that works best for you" · "Default" · "Personal information will be redacted before sending to server" · "On device only" · "All information will be processed on this device."

### Settings · Plan expired

`settings/settings@expired` · Figma `7866:179823`

The plan has expired: the account card asks to resubscribe. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [SectionTitle, Divider, ListItem [Icon, Icon], ListItem [Icon, Icon], PromoCard [Button]], SingleCard [SectionTitle, Divider, ListItem [Icon, Icon] ×3], SingleCard [ListItem [Icon, Icon] ×4], Button

Copy: "Settings" · "This account" · "abc*@email.com" · "Manage your login account" · "Free plan" · "Explore your exclusive benefits" · "Protect family again" · "Resubscribe" · "KinShield preferences" · "Notification settings" · "Manage alerts from KinShield" · "Scam Detection" …

### Settings · Not logged in

`settings/settings@guest` · Figma `4147:161095`

Pyffe-Settings without an account: an Account row with Log in. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [ListItem [Icon, Button]], SingleCard [SectionTitle, Divider, ListItem [Icon, Icon] ×3], SingleCard [ListItem [Icon, Icon] ×4], Button

Copy: "Settings" · "Account" · "Log in to manage family" · "Log in" · "KinShield preferences" · "Notification settings" · "Manage alerts from KinShield" · "Scam Detection" · "How KinShield scans for scams" · "Language" · "Language KinShield uses on this device" · "App feedback" …

### Settings · Owner

`settings/settings@owner` · Figma `4562:123924`

Pyffe-Settings, Property 1=Owner (1271 high). Built 2026-12-14.

Built from: Image background/screen, TopBar [Button], SingleCard [SectionTitle, Divider, ListItem [Icon, Icon], ListItem [Icon, Icon], PromoCard [Button]], SingleCard [SectionTitle, Divider, ListItem [Icon, Icon] ×3], SingleCard [ListItem [Icon, Icon] ×4], Button

Copy: "Settings" · "This account" · "abc*@email.com" · "Manage your login account" · "Free plan" · "Explore your exclusive benefits" · "Protect your whole family" · "Upgrade" · "KinShield preferences" · "Notification settings" · "Manage alerts from KinShield" · "Scam Detection" …

### Settings · Plan ends soon

`settings/settings@plan-ending` · Figma `7866:179441`

The plan is canceled and ends on a date: the account card offers to resume it. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [SectionTitle, Divider, ListItem [Icon, Icon], ListItem [Icon, Icon], PromoCard [Button]], SingleCard [SectionTitle, Divider, ListItem [Icon, Icon] ×3], SingleCard [ListItem [Icon, Icon] ×4], Button

Copy: "Settings" · "This account" · "abc*@email.com" · "Manage your login account" · "Free plan" · "Explore your exclusive benefits" · "Keep family protected" · "Resume" · "KinShield preferences" · "Notification settings" · "Manage alerts from KinShield" · "Scam Detection" …

### Settings · With SMS (Android)

`settings/settings@sms` · Figma `8077:152556`

Pyffe-Settings with the Experimental protection section (SMS filtering). Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [SectionTitle, Divider, ListItem [Icon, Icon], ListItem [Icon, Icon], PromoCard [Button]], SingleCard [SectionTitle, Divider, ListItem [Icon, Icon] ×3], SingleCard [SectionTitle, Divider, ListItem [Icon, Icon]], SingleCard [ListItem [Icon, Icon] ×4], Button

Copy: "Settings" · "This account" · "abc*@email.com" · "Manage your login account" · "Free plan" · "Explore your exclusive benefits" · "Protect your whole family" · "Upgrade" · "KinShield preferences" · "Notification settings" · "Manage alerts from KinShield" · "Scam Detection" …

### Settings · SMS

`settings/sms@off` · Figma `8077:155143`

SMS filtering, off. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [ListItem [Icon, Switch]]

Copy: "SMS" · "Filter scam message" · "KinShield will ask for View SMS messages permission"

### Settings · Subscription benefits

`settings/subscription@benefits` · Figma `7898:222627`

What the Standard plan includes (1513 high). Built 2026-12-15.

Built from: Image background/screen, TopBar [Button, Button], MascotTitle, SingleCard [ListItem [Icon] ×3] ×3, SingleCard [ListItem [Icon] ×2]

Copy: "Subscription" · "Manage" · "Standard plan" · "Family management" · "More devices" · "Protect up to 6 devices per family" · "Full scam alert" · "See all alerts from all protected devices in your family." · "Protection statistics" · "How KinShield protects each phone, by threat and risk" · "Scam Check" · "On-Device Processing" …

### Settings · Subscription, canceled

`settings/subscription@canceled` · Figma `7567:58247`

Subscription management after canceling: the plan and a Resume button. Figma shows "Nope" as the empty value; written None here. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [SectionTitle, Divider, Icon, Icon, Button]

Copy: "Subscription management" · "Your plan" · "Current plan" · "Standard monthly" · "Next billing date" · "None" · "Next price plan" · "Subscription canceled" · "After your plan end date, you will no longer have access to Standard. You can restart your subscription at any time." · "Resume subscription"

### Subscription management · Current plan

`settings/subscription@plan` · Figma `10253:178407`

An active plan: name, price and the next billing date. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [SectionTitle, Divider, Icon]

Copy: "Subscription management" · "Current plan" · "Plan name" · "Standard Monthly" · "Plan price" · "$4.99/month" · "Billing date" · "01/02/2027"

### Subscription management · Plan change coming

`settings/subscription@upcoming` · Figma `10253:178488`

Switching from annual to monthly: the annual plan ends, the monthly one starts after it. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], SingleCard [SectionTitle, Divider, Icon, Callout], SingleCard [Divider, Icon]

Copy: "Subscription management" · "Current plan" · "Plan name" · "Standard Annual" · "End on: 31/12/2027" · "Upcoming plan" · "This plan will be active after the current plan ended" · "Standard Monthly" · "Billing date" · "01/01/2028" · "Plan price" · "$4.99/month"

## Account

### Account · Can not delete account

`settings/account@delete-blocked` · Figma `1490:101736`

Deleting started on another device. Built 2026-12-15.

Built from: Image background/screen, TopBar [Button], IconBox, Button

Copy: "Can not delete account" · "Another device is deleting this account. Finish it there or try again later." · "Got it"

### Account · Your account has been deleted

`settings/account@deleted` · Figma `1490:102224`

The account is gone. Built 2026-12-15.

Built from: Image background/screen, Image mascot/check, Button

Copy: "Your account has been deleted" · "You’ve been signed out and your data has been removed" · "Done"

## Paywall OWNER

### Paywall · Annual

`subscription/paywall@annual` · Figma `7863:159287`

Pyffe-paywall Default use, Annual chosen: the yearly price with the monthly price, the old price struck through and SAVE. Figma shows SAVE %d%%; 40% is filled in here. Built 2026-12-14.

Built from: PageSheet [Tabs, SingleCard [PlanPrice, Button ×2], Link]

Copy: "Protect more with KinShield Pro" · "Protect more devices across your family with full KinShield protection." · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy"

### Paywall · Auto-block scam and spam calls

`subscription/paywall@auto-block` · Figma `7493:75151`

A targeted paywall (Paywall OWNER page; greyed out in Figma, built on request). Picture: images/illustration/auto-block. Figma's subtitle reads "automanically"; written automatically here. Built 2026-12-15.

Built from: PageSheet [Image illustration/auto-block, Tabs, SingleCard [PlanPrice, Button ×2], Link]

Copy: "Auto-block scam and spam calls" · "Block unwanted calls automatically" · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy"

### Paywall · Protect your family, everywhere they chat

`subscription/paywall@chat-apps` · Figma `7493:75331`

A targeted paywall (Paywall OWNER page; greyed out in Figma, built on request). Picture: images/illustration/chat-apps; Figma's frame is greyed, so the picture was recovered by dividing out its 80% black overlay. Built 2026-12-15.

Built from: PageSheet [Image illustration/chat-apps, Tabs, SingleCard [PlanPrice, Button ×2], Link]

Copy: "Protect your family, everywhere they chat" · "Scam alerts for the whole family across all chat apps" · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy"

### Paywall · Scam Check in more languages

`subscription/paywall@check-languages` · Figma `8131:27800`

A paywall opened from a Scam Check limit, with its own title and picture (images/illustration/check-languages). Built 2026-12-15.

Built from: PageSheet [Image illustration/check-languages, Tabs, SingleCard [PlanPrice, Button ×2], Link]

Copy: "Scam Check in more languages" · "Upgrade to check messages in any language KinShield supports" · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy"

### Paywall · Check longer messages

`subscription/paywall@check-longer` · Figma `8131:29250`

A paywall opened from a Scam Check limit, with its own title and picture (images/illustration/check-longer). Built 2026-12-15.

Built from: PageSheet [Image illustration/check-longer, Tabs, SingleCard [PlanPrice, Button ×2], Link]

Copy: "Check longer messages" · "Upgrade to check messages with more characters" · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy"

### Paywall · Check more, worry less

`subscription/paywall@check-more` · Figma `8131:28437`

A paywall opened from a Scam Check limit, with its own title and picture (images/illustration/check-more). Built 2026-12-15.

Built from: PageSheet [Image illustration/check-more, Tabs, SingleCard [PlanPrice, Button ×2], Link]

Copy: "Check more, worry less" · "Upgrade to get more Scam Checks each month" · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy"

### Paywall · Your data stays with you

`subscription/paywall@data-local` · Figma `7493:74701`

A targeted paywall (Paywall OWNER page). Picture: images/illustration/data-local. Built 2026-12-15.

Built from: PageSheet [Image illustration/data-local, Tabs, SingleCard [PlanPrice, Button ×2], Link]

Copy: "Your data stays with you" · "Analyze threats locally without sharing your data" · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy"

### Paywall · Family-wide scam alerts

`subscription/paywall@family-alerts` · Figma `7493:148294`

Opened from the locked alerts. The hero (images/illustration/family-alerts) is cropped from Figma's 3x export. Built 2026-12-15.

Built from: PageSheet [Image illustration/family-alerts, Tabs, SingleCard [PlanPrice, Button ×2], Link]

Copy: "Family-wide scam alerts" · "See scam alerts from every device in your family, not just your own." · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy"

### Paywall · Keep your kids safe online

`subscription/paywall@kids-safe` · Figma `7493:75241`

A targeted paywall (Paywall OWNER page; greyed out in Figma, built on request). Picture: images/illustration/kids-safe; Figma's frame is greyed, so the picture was recovered by dividing out its 80% black overlay. Built 2026-12-15.

Built from: PageSheet [Image illustration/kids-safe, Tabs, SingleCard [PlanPrice, Button ×2], Link]

Copy: "Keep your kids safe online" · "Full protection, calls limited to trusted numbers" · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy"

### Paywall · Monthly

`subscription/paywall@monthly` · Figma `7863:155851`

Pyffe-paywall Default use (General paywall): KS-sheet Hug with the mascot above it. Built 2026-12-14. Not drawn: the links' underline.

Built from: PageSheet [Tabs, SingleCard [PlanPrice, Button ×2], Link]

Copy: "Protect more with KinShield Pro" · "Protect more devices across your family with full KinShield protection." · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy"

### Paywall · Add and protect more devices

`subscription/paywall@more-devices` · Figma `7493:75507`

A targeted paywall (Paywall OWNER page). Picture: images/illustration/more-devices. Built 2026-12-15.

Built from: PageSheet [Image illustration/more-devices, Tabs, SingleCard [PlanPrice, Button ×2], Link]

Copy: "Add and protect more devices" · "Keep yourself and your family safe with full KinShield protection" · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy"

### Paywall · More data, more insight

`subscription/paywall@more-insight` · Figma `7493:74611`

A targeted paywall (Paywall OWNER page). Picture: images/illustration/more-insight. Built 2026-12-15.

Built from: PageSheet [Image illustration/more-insight, Tabs, SingleCard [PlanPrice, Button ×2], Link]

Copy: "More data, more insight" · "Full view of your family protection statistics" · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy"

### Paywall · Two plans

`subscription/paywall@two-plans` · Figma `7863:157794`

Two plans side by side, scrolling sideways (Premium peeks in). Figma's Premium card says "Get Standard"; written Get Premium here. Built 2026-12-15.

Built from: PageSheet [Tabs, SingleCard [PlanPrice, Button ×2], Link]

Copy: "Protect more with KinShield Pro" · "Protect more devices across your family with full KinShield protection." · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy"

### Paywall · Keep unsafe sites away from your family

`subscription/paywall@unsafe-sites` · Figma `7493:75061`

A targeted paywall (Paywall OWNER page; greyed out in Figma, built on request). Picture: images/illustration/unsafe-sites. Built 2026-12-15.

Built from: PageSheet [Image illustration/unsafe-sites, Tabs, SingleCard [PlanPrice, Button ×2], Link]

Copy: "Keep unsafe sites away from your family" · "Block unsafe websites on all devices" · "Standard plan" · "Complete protection for one family, with more devices and advanced features." · "Get Standard" · "Compare features" · "Restore your plan" · "By continuing, you agree to our Terms and Conditions and Privacy Policy"

## Force Update App

### No internet on launch

`update/app@offline` · Figma `10367:191993`

Starting without internet. Figma's copy is Vietnamese ("Please connect to the internet and try again"); kept as in Figma. Built 2026-12-15.

Built from: Image background/screen, Image mascot/no-internet, Button

Copy: "Vui lòng kết nối internet của bạn và thử lại" · "Thử lại"

### Update the app to continue

`update/app@required` · Figma `10092:169887`

This version is no longer supported: the only way on is the App Store. Built 2026-12-15.

Built from: Image background/screen, Image mascot/update, Button

Copy: "Update KinShield to continue" · "This version of KinShield is no longer supported. Update the app to keep using." · "Update now"

## Maintenance Mode

### Maintenance mode

`update/maintenance@default` · Figma `10311:179935`

The service is down for maintenance. Built 2026-12-15.

Built from: Image background/screen, Image mascot/maintenance

Copy: "Maintenance Mode" · "We are updating our system. During this period, certain features will not work. This process should not take long. Please come back later"
