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

echo "== validate"
if command -v node > /dev/null 2>&1; then
  node tools/vdt/vdt.mjs validate "$SCREEN" || { echo "FAILED: the screen file does not validate"; exit 1; }
else
  echo "node not found; skipping validation"
fi
echo "== build"
bash player/run.sh || exit 1
echo "== render"
COUNT=1 bash player/serve-test.sh "$SCREEN"
