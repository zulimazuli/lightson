#!/bin/bash
# LightsOn — keep the Mac awake and active.
#
# Long-running jobs (builds, downloads, AI agents) keep going, and chat apps
# that watch the idle timer keep showing you as Available instead of Away.
#
# How it works:
#   - caffeinate keeps display and system awake for as long as this script runs.
#   - Every INTERVAL seconds it reads the macOS idle timer (HIDIdleTime).
#   - Once idle >= IDLE_LIMIT, it posts a zero-pixel mouse move. That resets the
#     idle timer before typical ~5 min "Away" thresholds are reached.
#   - No focus stealing, no keystrokes, no dependencies. While you work, it does nothing.
#
# Worst-case idle before a nudge = IDLE_LIMIT + INTERVAL (default 240 s < 300 s).
#
# Requirements: the terminal app running this needs Accessibility permission
#   (System Settings > Privacy & Security > Accessibility).
# Limits: a locked screen still shows Away; a closed lid on battery still sleeps.
#
# Usage: ./lightson.sh        (Ctrl+C to stop; caffeinate stops with it)

IDLE_LIMIT=${IDLE_LIMIT:-180}   # nudge only after this many idle seconds
INTERVAL=${INTERVAL:-60}        # how often to check

caffeinate -dims -w $$ &        # exits automatically when this script exits

idle() {
  ioreg -c IOHIDSystem | awk '/HIDIdleTime/ {print int($NF/1e9); exit}'
}

nudge() {
  osascript -l JavaScript -e 'ObjC.import("CoreGraphics");
    var p = $.CGEventGetLocation($.CGEventCreate(null));
    $.CGEventPost($.kCGHIDEventTap,
      $.CGEventCreateMouseEvent(null, $.kCGEventMouseMoved, p, 0));' >/dev/null
}

echo "LightsOn running (nudge after ${IDLE_LIMIT}s idle, check every ${INTERVAL}s). Ctrl+C to stop."

while true; do
  idle_s=$(idle)
  if (( ${idle_s:-0} >= IDLE_LIMIT )); then
    nudge && echo "$(date +%T) nudged (idle ${idle_s}s)"
  fi
  sleep "$INTERVAL"
done
