#!/bin/bash
# When the Player stops answering: record what it is doing for 3 seconds.
#
#   bash player/hang-sample.sh
#
# Run it while the Player is frozen. Writes player/out/hang.txt.

HERE="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$HERE/out"
PID="$(pgrep -x Player | head -1)"
if [ -z "$PID" ]; then
  echo "The Player is not running."
  exit 1
fi
if sample "$PID" 3 -file "$HERE/out/hang.txt" >/dev/null 2>&1; then
  echo "Written: player/out/hang.txt"
else
  echo "Could not sample the Player (process $PID)."
  exit 1
fi
