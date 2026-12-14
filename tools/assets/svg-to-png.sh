#!/bin/bash
# Draws an SVG exported from Figma as a transparent PNG with headless Google Chrome, for
# artwork the icon pack cannot hold (gradients, masks).
#
#   bash tools/assets/svg-to-png.sh in.svg out.png <width> <height> [scale]
#
# Figma's SVG export of a node inside a page carries the page's background rectangles; they
# are removed first: a full-size fill as the first child, a huge black page rect, and the
# purple dashed component-set outline. Look at the result before using it.
set -eu
IN="$1"; OUT="$2"; W="$3"; H="$4"; SCALE="${5:-3}"
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
TMP="$(mktemp -d)"
python3 - "$IN" "$TMP/clean.svg" <<'PY'
import re, sys
s = open(sys.argv[1]).read()
s = re.sub(r'(<svg[^>]*>\s*)<rect width="[\d.]+" height="[\d.]+" fill="#[0-9A-Fa-f]{6}"/>', r'\1', s, count=1)
s = re.sub(r'<rect width="\d{3,}" height="\d{3,}"[^>]*fill="black"/>', '', s)
s = re.sub(r'<rect [^>]*stroke="#9747FF"[^>]*/>', '', s)
open(sys.argv[2], 'w').write(s)
PY
PW=$((W * SCALE)); PH=$((H * SCALE))
echo "<html><body style=\"margin:0;background:transparent\"><img src=\"clean.svg\" style=\"width:${PW}px;height:${PH}px;display:block\"></body></html>" > "$TMP/page.html"
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --default-background-color=00000000 \
  --force-device-scale-factor=1 --window-size=$PW,$PH --screenshot="$OUT" "file://$TMP/page.html" 2>/dev/null
rm -rf "$TMP"
echo "$OUT ${PW}x${PH}"
