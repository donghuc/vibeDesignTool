#!/bin/bash
# Run the Player in serve mode and time it (started as spike S1).
#
#   bash player/serve-test.sh screen1.json [screen2.json ...]
#
# Starts the Player in serve mode once, then sends COUNT requests (default 20) twice,
# cycling through the given screen files: once shown on screen (with component frames),
# once rendered off screen only. Results go to player/out/serve/, the report to
# player/out/serve.txt. Run player/run.sh first.

set -u
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/out"
# SERVE_NAME: the results folder and report under out/ (default "serve"; quick-test.sh uses
# "serve-quick" so a quick run does not wipe the full run's pictures).
# PASSES: "both" (default) or "shown" (skip the off-screen pass).
SERVE_NAME="${SERVE_NAME:-serve}"
PASSES="${PASSES:-both}"
SERVE="$OUT/$SERVE_NAME"
REPORT="$OUT/$SERVE_NAME.txt"
COUNT="${COUNT:-20}"
now() { perl -MTime::HiRes=time -e 'printf "%.3f\n", time'; }
say() { echo "$1" | tee -a "$REPORT"; }

if [ ! -f "$OUT/bundle-id.txt" ] || [ ! -f "$OUT/udid.txt" ]; then
  echo "FAILED: run player/run.sh first."
  exit 1
fi
if [ $# -eq 0 ]; then
  echo "FAILED: give at least one screen file."
  exit 1
fi
BUNDLE_ID=$(cat "$OUT/bundle-id.txt")
UDID=$(cat "$OUT/udid.txt")

FILES=()
for FILE in "$@"; do
  FILES+=("$(cd "$(dirname "$FILE")" && pwd)/$(basename "$FILE")")
done

# Start from an empty results folder. Only files this script created are removed.
mkdir -p "$SERVE"
find "$SERVE" -maxdepth 1 -type f \( -name '*.done' -o -name '*.png' -o -name '*.json' -o -name '*.tmp' -o -name 'ready' \) -delete
: > "$REPORT"
say "serve test started: $(date '+%Y-%m-%d %H:%M:%S'), requests: $COUNT"

xcrun simctl boot "$UDID" 2>/dev/null
xcrun simctl bootstatus "$UDID" -b > /dev/null 2>&1
xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState discharging --batteryLevel 100 --wifiBars 3 --cellularBars 4 > /dev/null 2>&1
xcrun simctl terminate "$UDID" "$BUNDLE_ID" 2>/dev/null

wait_for() {  # wait_for <file> <seconds>
  local waited=0
  while [ ! -f "$1" ] && [ "$(echo "$waited < $2" | bc)" = "1" ]; do
    sleep 0.01
    waited=$(echo "$waited + 0.01" | bc)
  done
  [ -f "$1" ]
}

T0=$(now)
if ! xcrun simctl launch "$UDID" "$BUNDLE_ID" -serveDir "$SERVE" > /dev/null 2>&1; then
  say "FAILED: launch"
  exit 1
fi
if ! wait_for "$SERVE/ready" 10; then
  xcrun simctl spawn "$UDID" log show --last 30s --style compact --predicate 'process == "Player"' > "$OUT/serve.log" 2>&1
  say "FAILED: the Player did not report ready within 10s. Log saved to out/serve.log."
  exit 1
fi
say "player ready after $(echo "$(now) - $T0" | bc)s"

FAILED=0

# send <pass name> <show: true|false> <take live screenshots: yes|no>
run_pass() {
  local PASS="$1" SHOW="$2" LIVE="$3"
  say ""
  say "== $PASS"
  local T_ALL=$(now)
  for i in $(seq 1 "$COUNT"); do
    local FILE="${FILES[$(( (i - 1) % ${#FILES[@]} ))]}"
    local NAME="$PASS-$(printf '%03d' "$i")-$(basename "$FILE" .json)"
    local PREFIX="$SERVE/$NAME"
    local T1=$(now)
    printf '{"id":"%s","screenFile":"%s","outPrefix":"%s","show":%s}\n' "$NAME" "$FILE" "$PREFIX" "$SHOW" > "$SERVE/$NAME.tmp"
    mv "$SERVE/$NAME.tmp" "$SERVE/$NAME.request.json"
    if wait_for "$PREFIX.done" 10; then
      local T2=$(now)
      say "$NAME: $(echo "$T2 - $T1" | bc)s | $(cat "$PREFIX.done")"
      case "$(cat "$PREFIX.done")" in ok*) ;; *) FAILED=$((FAILED + 1)) ;; esac
      if [ "$LIVE" = "yes" ] && [ "$i" -le "${#FILES[@]}" ]; then
        xcrun simctl io "$UDID" screenshot "$PREFIX.live.png" > /dev/null 2>&1
      fi
    else
      say "$NAME: NO ANSWER after 10s"
      FAILED=$((FAILED + 1))
      xcrun simctl spawn "$UDID" log show --last 30s --style compact --predicate 'process == "Player"' > "$OUT/serve.log" 2>&1
      return
    fi
  done
  say "$PASS: total for $COUNT requests $(echo "$(now) - $T_ALL" | bc)s"
}

run_pass "shown" true yes
if [ "$PASSES" = "both" ]; then run_pass "offscreen" false no; fi

say ""
say "failed: $FAILED"
if [ "$FAILED" -eq 0 ]; then say "DONE"; else say "DONE WITH FAILURES"; exit 1; fi
