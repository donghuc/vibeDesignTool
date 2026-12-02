#!/bin/bash
# Show screen files in the already-installed Player, without building.
#
#   bash player/render.sh path/to/screen.json [more.json ...]
#
# For each file: relaunches the Player with that file, waits until the Player says the
# screen has appeared, and saves a screenshot to player/out/<file name>.png.
# Timings are written to player/out/render.txt. If the Player never reports, its log
# is saved to player/out/<file name>.log.
# Run player/run.sh once first, so the Player is built and installed.

set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/out"
REPORT="$OUT/render.txt"
now() { perl -MTime::HiRes=time -e 'printf "%.3f\n", time'; }

if [ ! -f "$OUT/bundle-id.txt" ] || [ ! -f "$OUT/udid.txt" ]; then
  echo "FAILED: run player/run.sh first."
  exit 1
fi
BUNDLE_ID=$(cat "$OUT/bundle-id.txt")
UDID=$(cat "$OUT/udid.txt")
SETTLE="${SETTLE:-0.3}"     # pause after the Player reports, so the frame is on screen
TIMEOUT="${TIMEOUT:-10}"    # seconds to wait for the Player to report

: > "$REPORT"
echo "render started: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$REPORT"
xcrun simctl boot "$UDID" 2>/dev/null
xcrun simctl bootstatus "$UDID" -b > /dev/null 2>&1

for FILE in "$@"; do
  ABS="$(cd "$(dirname "$FILE")" && pwd)/$(basename "$FILE")"
  NAME="$(basename "$FILE" .json)"
  READY="$OUT/.ready-$NAME"
  rm -f "$READY" "$OUT/$NAME.png" "$OUT/$NAME.log"
  if [ ! -f "$ABS" ]; then
    echo "$NAME: FAILED, file not found: $FILE" | tee -a "$REPORT"
    continue
  fi
  T0=$(now)
  xcrun simctl terminate "$UDID" "$BUNDLE_ID" 2>/dev/null
  if ! xcrun simctl launch "$UDID" "$BUNDLE_ID" -screenFile "$ABS" -readyFile "$READY" > /dev/null 2>&1; then
    echo "$NAME: FAILED to launch" | tee -a "$REPORT"
    continue
  fi
  T1=$(now)
  WAITED=0
  while [ ! -f "$READY" ] && [ "$(echo "$WAITED < $TIMEOUT" | bc)" = "1" ]; do
    sleep 0.05
    WAITED=$(echo "$WAITED + 0.05" | bc)
  done
  T2=$(now)
  if [ -f "$READY" ]; then
    sleep "$SETTLE"
    STATE="$(cat "$READY")"
  else
    STATE="NO REPORT after ${TIMEOUT}s (log saved to out/$NAME.log)"
    xcrun simctl spawn "$UDID" log show --last 30s --style compact \
      --predicate 'process == "Player"' > "$OUT/$NAME.log" 2>&1
  fi
  xcrun simctl io "$UDID" screenshot "$OUT/$NAME.png" > /dev/null 2>&1
  T3=$(now)
  echo "$NAME: launch $(echo "$T1 - $T0" | bc)s, until screen appeared $(echo "$T2 - $T1" | bc)s, total $(echo "$T3 - $T0" | bc)s | $STATE" | tee -a "$REPORT"
done
echo "DONE" | tee -a "$REPORT"
