#!/bin/bash
# Build, install, launch and screenshot the Player in the iOS Simulator.
#
#   bash player/run.sh                 build and launch
#   bash player/run.sh -screen foo     same, passing launch arguments to the app
#   SHOW=1 bash player/run.sh          also open the Simulator window
#
# Results are written to player/out/:
#   status.txt      what happened, step by step
#   build.log       full xcodebuild output
#   errors.txt      compiler errors only (when the build fails)
#   screen.png      screenshot after launch
#   simulators.txt  device types, runtimes and devices on this Mac
#
# Simulator: the UDID in player/simulator-udid.txt if that file exists,
# otherwise the first simulator that is already booted.

set -u
cd "$(dirname "$0")"

PROJECT="Player/Player.xcodeproj"
OUT="out"
mkdir -p "$OUT"
LOG="$OUT/build.log"
STATUS="$OUT/status.txt"
rm -f "$OUT/errors.txt" "$OUT/screen.png"
: > "$STATUS"
say() { echo "$1" | tee -a "$STATUS"; }

say "run started: $(date '+%Y-%m-%d %H:%M:%S')"
say "xcode: $(xcodebuild -version 2>/dev/null | tr '\n' ' ')"

{
  echo "== iPhone device types"; xcrun simctl list devicetypes | grep -i iphone
  echo; echo "== runtimes"; xcrun simctl list runtimes
  echo; echo "== available devices"; xcrun simctl list devices available
} > "$OUT/simulators.txt" 2>&1

# Scheme: the shared scheme in the project, whatever it is called.
SCHEME=$(ls "$PROJECT/xcshareddata/xcschemes" 2>/dev/null | head -1 | sed 's/\.xcscheme$//')
[ -z "$SCHEME" ] && SCHEME="Player"
say "scheme: $SCHEME"

# Simulator.
UDID=""
[ -f simulator-udid.txt ] && UDID=$(tr -d '[:space:]' < simulator-udid.txt)
if [ -z "$UDID" ]; then
  UDID=$(xcrun simctl list devices booted | grep -Eo '[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}' | head -1)
fi
if [ -z "$UDID" ]; then
  say "FAILED: no simulator. Boot one in the Simulator app, or put a UDID in player/simulator-udid.txt (see out/simulators.txt)."
  exit 1
fi
say "simulator: $UDID ($(xcrun simctl list devices | grep "$UDID" | sed 's/ (.*//' | xargs))"

# 1. Build.
say "building..."
START=$(date +%s)
xcodebuild -project "$PROJECT" -scheme "$SCHEME" -configuration Debug \
  -destination "id=$UDID" build > "$LOG" 2>&1
RESULT=$?
say "build time: $(( $(date +%s) - START ))s"
if [ $RESULT -ne 0 ]; then
  grep -E "error:|error :" "$LOG" | sort -u | head -60 > "$OUT/errors.txt"
  say "FAILED: build. See out/errors.txt and out/build.log."
  exit 1
fi
say "build: ok"

# 2. Locate the built app.
SETTINGS=$(xcodebuild -project "$PROJECT" -scheme "$SCHEME" -configuration Debug \
  -destination "id=$UDID" -showBuildSettings 2>/dev/null)
PRODUCTS=$(echo "$SETTINGS" | awk -F' = ' '/^ *BUILT_PRODUCTS_DIR = /{print $2; exit}')
APPNAME=$(echo "$SETTINGS" | awk -F' = ' '/^ *FULL_PRODUCT_NAME = /{print $2; exit}')
APP="$PRODUCTS/$APPNAME"
if [ ! -d "$APP" ]; then
  say "FAILED: built app not found at $APP"
  exit 1
fi
BUNDLE_ID=$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP/Info.plist" 2>/dev/null)
say "app: $APPNAME ($BUNDLE_ID)"
echo "$BUNDLE_ID" > "$OUT/bundle-id.txt"
echo "$UDID" > "$OUT/udid.txt"

# 3. Boot, install, launch.
xcrun simctl boot "$UDID" 2>/dev/null
# The Simulator window is not needed for rendering. Set SHOW=1 to open it.
if [ "${SHOW:-0}" = "1" ]; then
  open "$(xcode-select -p)/Applications/Simulator.app" 2>/dev/null || true
fi
xcrun simctl bootstatus "$UDID" -b > /dev/null 2>&1
xcrun simctl terminate "$UDID" "$BUNDLE_ID" 2>/dev/null
if ! xcrun simctl install "$UDID" "$APP" >> "$LOG" 2>&1; then
  say "FAILED: install. See out/build.log."
  exit 1
fi
if ! xcrun simctl launch "$UDID" "$BUNDLE_ID" "$@" >> "$LOG" 2>&1; then
  say "FAILED: launch. See out/build.log."
  exit 1
fi
say "launched with arguments: ${*:-none}"

# 4. Screenshot as proof.
sleep 2
if xcrun simctl io "$UDID" screenshot "$OUT/screen.png" >> "$LOG" 2>&1; then
  say "screenshot: out/screen.png ($(sips -g pixelWidth -g pixelHeight "$OUT/screen.png" 2>/dev/null | awk '/pixel/{printf "%s ", $2}'))"
else
  say "FAILED: screenshot."
  exit 1
fi
say "DONE"
