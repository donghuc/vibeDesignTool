#!/bin/bash
# Draw a small set of library screens that together use every component and variant
# (player/smoke-screens.txt, made by tools/smoke/pick.py), instead of the whole library.
#
#   bash player/smoke-test.sh                 the smoke set
#   bash player/smoke-test.sh a.json ...      the smoke set plus these screen files
#
# Use it when the Player changed while working on another product: about 25 screens instead
# of the whole library (375). Run player/sheet-test.sh now and then (and before a change that touches how every
# screen is laid out) to catch what the smoke set cannot.
# Results: player/out/serve-smoke/ and player/out/serve-smoke.txt.

set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE/.."

FILES=()
while IFS= read -r LINE; do
  case "$LINE" in ''|'#'*) ;; *) [ -f "$LINE" ] && FILES+=("$LINE") ;; esac
done < player/smoke-screens.txt
FILES+=("$@")
echo "== ${#FILES[@]} screen(s)"

echo "== icon packs"
if command -v python3 > /dev/null 2>&1; then
  TOKENS="tools/token-generator/out/resolved-kinsense-light.json"
  for SOURCE in design-system/systems/headless/icons design-system/products/kinsense/icons; do
    python3 tools/icon-pack/build.py "$SOURCE" --tokens "$TOKENS" || { echo "FAILED: icon pack $SOURCE"; exit 1; }
  done
  if [ -d design-system/products/kchat/icons/svg ]; then
    python3 tools/icon-pack/build.py design-system/products/kchat/icons --tokens tools/token-generator/out/resolved-kchat-light.json || { echo "FAILED: icon pack kchat"; exit 1; }
  fi
  if [ -d design-system/products/kinshield/icons/svg ]; then
    python3 tools/icon-pack/build.py design-system/products/kinshield/icons --tokens tools/token-generator/out/resolved-kinshield-light.json || { echo "FAILED: icon pack kinshield"; exit 1; }
  fi
fi
echo "== validate"
if command -v node > /dev/null 2>&1; then
  node tools/vdt/vdt.mjs validate "${FILES[@]}" | grep -E '^ +error|^FAIL' && { echo "FAILED: a screen file does not validate"; exit 1; }
fi

STAMP="player/out/built.stamp"
if [ ! -f "$STAMP" ] || [ -n "$(find player/Player -name '*.swift' -newer "$STAMP" -print -quit)" ] || [ ! -f player/out/bundle-id.txt ]; then
  echo "== build (the Player's sources changed)"
  bash player/run.sh || exit 1
  touch "$STAMP"
else
  echo "== build skipped (the Player's sources have not changed)"
fi
echo "== render"
SERVE_NAME=serve-smoke PASSES=shown COUNT=${#FILES[@]} bash player/serve-test.sh "${FILES[@]}"
