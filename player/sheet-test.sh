#!/bin/bash
# Build the Player, then show the KinSense map sheet screen in serve mode and keep the results.
#
#   bash player/sheet-test.sh
#
# Output in player/out/serve/: shown-001-...live.png (simulator screenshot), .png (off-screen),
# .frames.json (component frames). Used to compare the render with Figma's image.

set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE/.."
SCREEN="design-system/products/kinsense/screens/home/map-view@caregiver.default.json"
ICONS="design-system/products/kinsense/screens/specimen/icons@default.json"
NAV="design-system/products/kinsense/screens/specimen/nav-top@default.json"
FAMILY="design-system/products/kinsense/screens/family/family-details@4-members.json"
JOIN="design-system/products/kinsense/screens/onboarding/join-family@code-empty.json"
JOIN2="design-system/products/kinsense/screens/onboarding/join-family@code-partial.json"
SIX="design-system/products/kinsense/screens/family/family-details@6-members.json"
OWNER="design-system/products/kinsense/screens/family/family-details@owner-only-invite.json"
PERMS="design-system/products/kinsense/screens/settings/permissions@live-location-off.json"
SETTINGS="design-system/products/kinsense/screens/settings/settings@registered.json"
TIP="design-system/products/kinsense/screens/home/map-view@caregiver.preview-tip.json"
MENU="design-system/products/kinsense/screens/family/family-details@actions-menu.json"
LANG1="design-system/products/kinsense/screens/settings/language@english.json"
LANG2="design-system/products/kinsense/screens/settings/language@spanish.json"
FB0="design-system/products/kinsense/screens/settings/feedback@not-rated.json"
FB3="design-system/products/kinsense/screens/settings/feedback@rated-3.json"
FB5="design-system/products/kinsense/screens/settings/feedback@rated-5.json"
PL3="design-system/products/kinsense/screens/home/map-view@places.three.json"
PL2="design-system/products/kinsense/screens/home/map-view@places.two.json"
PL0="design-system/products/kinsense/screens/home/map-view@places.empty.json"
PL1="design-system/products/kinsense/screens/home/map-view@places.place-added.json"
PL4="design-system/products/kinsense/screens/home/map-view@places.long-list.json"
PL5="design-system/products/kinsense/screens/home/map-view@places.name-updated.json"
PL6="design-system/products/kinsense/screens/home/map-view@places.notifications-disabled.json"
PL7="design-system/products/kinsense/screens/home/map-view@places.new-place-highlighted.json"
PL8="design-system/products/kinsense/screens/home/map-view@places.map-pin-added.json"
PD1="design-system/products/kinsense/screens/places/place-details@alerts-on.json"
PD2="design-system/products/kinsense/screens/places/place-details@alerts-off.json"
PD3="design-system/products/kinsense/screens/places/place-details@name-updated.json"
PD4="design-system/products/kinsense/screens/places/place-details@delete-confirm.json"
PD5="design-system/products/kinsense/screens/places/place-details@actions-menu.json"
PD6="design-system/products/kinsense/screens/places/place-details@edit-name.json"
PD7="design-system/products/kinsense/screens/places/place-details@edit-name-empty.json"
PD8="design-system/products/kinsense/screens/places/place-details@map-pin-notice.json"
AS1="design-system/products/kinsense/screens/places/address-search@results.json"
AS2="design-system/products/kinsense/screens/places/address-search@empty.json"
AS3="design-system/products/kinsense/screens/places/address-search@no-results-keyboard-hidden.json"
AS4="design-system/products/kinsense/screens/places/address-search@change-address-current.json"
AP1="design-system/products/kinsense/screens/places/add-place@home-default.json"
AP2="design-system/products/kinsense/screens/places/add-place@home-name-empty.json"
AP3="design-system/products/kinsense/screens/places/add-place@suggested-name.json"
AP4="design-system/products/kinsense/screens/places/add-place@address-without-name.json"
CM1="design-system/products/kinsense/screens/places/choose-on-map@place-and-address.json"
CM2="design-system/products/kinsense/screens/places/choose-on-map@loading.json"
CM3="design-system/products/kinsense/screens/places/choose-on-map@coordinates-only.json"
CM4="design-system/products/kinsense/screens/places/choose-on-map@change-new-map-address.json"
NL1="design-system/products/kinsense/screens/places/notification-limit@after-adding.json"
NL2="design-system/products/kinsense/screens/places/notification-limit@turning-on.json"
ML1="design-system/products/kinsense/screens/home/member-location@add-place-prompt.json"
ML2="design-system/products/kinsense/screens/home/member-location@place-added.json"
PW1="design-system/products/kinsense/screens/pricing/paywall@protect-yearly.json"
PW2="design-system/products/kinsense/screens/pricing/paywall@care-monthly.json"
PW3="design-system/products/kinsense/screens/pricing/paywall@protect-current-plan.json"
PW4="design-system/products/kinsense/screens/pricing/paywall@account-required.json"
PW5="design-system/products/kinsense/screens/pricing/paywall@account-required-redeem.json"
PW6="design-system/products/kinsense/screens/pricing/paywall@server-error.json"
PW7="design-system/products/kinsense/screens/pricing/paywall@continue-on-android.json"
PW8="design-system/products/kinsense/screens/pricing/paywall@continue-on-ios.json"
PW9="design-system/products/kinsense/screens/pricing/paywall@purchaser-required.json"
PN1="design-system/products/kinsense/screens/pricing/plan-notice@payment-failed-care.json"
PN2="design-system/products/kinsense/screens/pricing/plan-notice@payment-failed-protect.json"
PN3="design-system/products/kinsense/screens/pricing/plan-notice@cancelled-care.json"
PN4="design-system/products/kinsense/screens/pricing/plan-notice@cancelled-protect.json"
PN5="design-system/products/kinsense/screens/pricing/plan-notice@activated-care.json"
PN6="design-system/products/kinsense/screens/pricing/plan-notice@activated-protect.json"
FP1="design-system/products/kinsense/screens/family/family-details@care-active.json"
FP2="design-system/products/kinsense/screens/family/family-details@protect-active-notifications-off.json"
FP3="design-system/products/kinsense/screens/family/family-details@care-actions-menu.json"
FP4="design-system/products/kinsense/screens/family/family-details@leave-paying.json"
FP5="design-system/products/kinsense/screens/family/family-details@leave-confirm.json"
FP6="design-system/products/kinsense/screens/family/family-details@plan-purchaser-care.json"
FP7="design-system/products/kinsense/screens/family/family-details@plan-purchaser-protect.json"
FP8="design-system/products/kinsense/screens/family/family-details@plan-member-care.json"
FP9="design-system/products/kinsense/screens/family/family-details@plan-member-protect.json"
FP10="design-system/products/kinsense/screens/family/family-details@plan-limit.json"
EDIT="design-system/products/kinsense/screens/family/family-details@edit-nickname.json"
REMOVE="design-system/products/kinsense/screens/family/family-details@remove-member.json"
UPDATED="design-system/products/kinsense/screens/family/family-details@nickname-updated.json"

echo "== icon packs"
if command -v python3 > /dev/null 2>&1; then
  TOKENS="tools/token-generator/out/resolved-kinsense-light.json"
  for SOURCE in design-system/systems/headless/icons design-system/products/kinsense/icons; do
    python3 tools/icon-pack/build.py "$SOURCE" --tokens "$TOKENS" || { echo "FAILED: icon pack $SOURCE"; exit 1; }
  done
else
  echo "python3 not found; using the icon packs as they are"
fi
echo "== validate"
if command -v node > /dev/null 2>&1; then
  node tools/vdt/vdt.mjs validate "$SCREEN" "$ICONS" "$NAV" "$FAMILY" "$JOIN" "$JOIN2" "$EDIT" "$REMOVE" "$UPDATED" "$SIX" "$OWNER" "$PERMS" "$SETTINGS" "$TIP" "$MENU" "$LANG1" "$LANG2" "$FB0" "$FB3" "$FB5" "$PL3" "$PL2" "$PL0" "$PL1" "$PL4" "$PL5" "$PL6" "$PL7" "$PL8" "$PD1" "$PD2" "$PD3" "$PD4" "$PD5" "$PD6" "$PD7" "$PD8" "$AS1" "$AS2" "$AS3" "$AS4" "$AP1" "$AP2" "$AP3" "$AP4" "$CM1" "$CM2" "$CM3" "$CM4" "$NL1" "$NL2" "$ML1" "$ML2" "$PW1" "$PW2" "$PW3" "$PW4" "$PW5" "$PW6" "$PW7" "$PW8" "$PW9" "$PN1" "$PN2" "$PN3" "$PN4" "$PN5" "$PN6" "$FP1" "$FP2" "$FP3" "$FP4" "$FP5" "$FP6" "$FP7" "$FP8" "$FP9" "$FP10" || { echo "FAILED: the screen file does not validate"; exit 1; }
else
  echo "node not found; skipping validation"
fi
echo "== build"
bash player/run.sh || exit 1
echo "== render"
COUNT=78 bash player/serve-test.sh "$SCREEN" "$ICONS" "$NAV" "$FAMILY" "$JOIN" "$JOIN2" "$EDIT" "$REMOVE" "$UPDATED" "$SIX" "$OWNER" "$PERMS" "$SETTINGS" "$TIP" "$MENU" "$LANG1" "$LANG2" "$FB0" "$FB3" "$FB5" "$PL3" "$PL2" "$PL0" "$PL1" "$PL4" "$PL5" "$PL6" "$PL7" "$PL8" "$PD1" "$PD2" "$PD3" "$PD4" "$PD5" "$PD6" "$PD7" "$PD8" "$AS1" "$AS2" "$AS3" "$AS4" "$AP1" "$AP2" "$AP3" "$AP4" "$CM1" "$CM2" "$CM3" "$CM4" "$NL1" "$NL2" "$ML1" "$ML2" "$PW1" "$PW2" "$PW3" "$PW4" "$PW5" "$PW6" "$PW7" "$PW8" "$PW9" "$PN1" "$PN2" "$PN3" "$PN4" "$PN5" "$PN6" "$FP1" "$FP2" "$FP3" "$FP4" "$FP5" "$FP6" "$FP7" "$FP8" "$FP9" "$FP10"
