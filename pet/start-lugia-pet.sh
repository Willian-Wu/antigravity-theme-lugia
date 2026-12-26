#!/usr/bin/env bash
set -euo pipefail

PET_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$PET_DIR/LugiaPet.app"
BIN_PATH="$APP_DIR/Contents/MacOS/LugiaPet"
LOG_FILE="/tmp/lugia-pet.log"

# Stop any prior instance cleanly
"$PET_DIR/stop-lugia-pet.sh" >/dev/null 2>&1 || true

# Build automatically if bundle binary is missing
if [[ ! -x "$BIN_PATH" ]]; then
  echo "LugiaPet.app binary not found; running build.sh..."
  "$PET_DIR/build.sh"
fi

# Launch via macOS LaunchServices so bundle metadata & menu bar work seamlessly
if ! open -g -a "$APP_DIR" 2>>"$LOG_FILE"; then
  nohup "$BIN_PATH" >>"$LOG_FILE" 2>&1 </dev/null &
  disown || true
fi

# Verify process comes up and stays alive
PID=""
for _ in 1 2 3 4 5 6 7 8 9 10; do
  PID="$(pgrep -f "$BIN_PATH" | head -n 1 || true)"
  if [[ -n "$PID" ]]; then
    break
  fi
  sleep 0.2
done

if [[ -z "$PID" ]]; then
  echo "Error: LugiaPet failed to start. Check $LOG_FILE" >&2
  exit 1
fi

sleep 0.4
if ! kill -0 "$PID" 2>/dev/null; then
  echo "Error: LugiaPet exited unexpectedly (PID $PID). Check $LOG_FILE" >&2
  exit 1
fi

echo "LugiaPet is running (PID: $PID)"
