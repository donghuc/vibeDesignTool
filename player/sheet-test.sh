#!/bin/bash
# Build the Player, then draw every library screen in serve mode and keep the results.
#
#   bash player/sheet-test.sh
#
# Draws every file in design-system/products/*/screens/*/*.json (all products), each shown on
# screen and off screen. Output in player/out/serve/: shown-NNN-...live.png (simulator
# screenshot), .png (off-screen), .frames.json (component frames); report in player/out/serve.txt.
# For a few screens use quick-test.sh; for the smoke set use smoke-test.sh.

set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE/.."
FILES=()
while IFS= read -r F; do FILES+=("$F"); done < <(ls design-system/products/*/screens/*/*.json | sort)
[ ${#FILES[@]} -gt 0 ] || { echo "FAILED: no screen files found"; exit 1; }
echo "screens: ${#FILES[@]}"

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
else
  echo "python3 not found; using the icon packs as they are"
fi
echo "== validate"
if command -v node > /dev/null 2>&1; then
  node tools/vdt/vdt.mjs validate "${FILES[@]}" | grep -E '^ +error|^FAIL' && { echo "FAILED: a screen file does not validate"; exit 1; }
else
  echo "node not found; skipping validation"
fi
echo "== build"
bash player/run.sh || exit 1
touch player/out/built.stamp
echo "== render"
COUNT=${#FILES[@]} bash player/serve-test.sh "${FILES[@]}"
