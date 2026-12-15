#!/bin/bash
# Draw only the screens that changed, instead of the whole library (player/sheet-test.sh).
#
#   bash player/quick-test.sh                      screens changed since the last commit
#   bash player/quick-test.sh a.json b.json        these screen files
#
# Rebuilds the Player only when its Swift sources changed since the last build made by this
# script or by sheet-test.sh. Results: player/out/serve-quick/ and player/out/serve-quick.txt.
# Before a commit that touches the Player or a shared layout, run sheet-test.sh once: it
# draws everything and so also catches a screen that broke without being edited.

set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE/.."

FILES=("$@")
if [ ${#FILES[@]} -eq 0 ]; then
  while IFS= read -r LINE; do
    [ -n "$LINE" ] && [ -f "$LINE" ] && FILES+=("$LINE")
  done < <( { git diff --name-only HEAD -- design-system/products; git ls-files --others --exclude-standard -- design-system/products; } | grep '/screens/.*\.json$' | sort -u )
fi
if [ ${#FILES[@]} -eq 0 ]; then
  echo "No screen file changed since the last commit. Name the files to draw, or run player/sheet-test.sh."
  exit 0
fi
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
SERVE_NAME=serve-quick PASSES=shown COUNT=${#FILES[@]} bash player/serve-test.sh "${FILES[@]}"
