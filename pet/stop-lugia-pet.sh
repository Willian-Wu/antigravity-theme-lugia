#!/usr/bin/env bash
set -euo pipefail

PET_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_PATTERN="$PET_DIR/LugiaPet.app/Contents/MacOS/LugiaPet"

PIDS="$(pgrep -f "$BIN_PATTERN" || true)"
if [[ -z "$PIDS" ]]; then
  echo "LugiaPet is not running."
  exit 0
fi

for pid in $PIDS; do
  kill -TERM "$pid" 2>/dev/null || true
done

for _ in 1 2 3 4 5 6 7 8 9 10; do
  if ! pgrep -f "$BIN_PATTERN" >/dev/null 2>&1; then
    echo "LugiaPet stopped."
    exit 0
  fi
  sleep 0.15
done

for pid in $(pgrep -f "$BIN_PATTERN" || true); do
  kill -KILL "$pid" 2>/dev/null || true
done

echo "LugiaPet stopped (forced)."
