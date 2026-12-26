#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-toggle}"
case "$MODE" in
  toggle|lugia|greninja) ;;
  *)
    echo "Usage: $0 [toggle|lugia|greninja]" >&2
    exit 1
    ;;
esac

STATE_FILE="/tmp/lugia-pet-state.json"
TMP_FILE="/tmp/.lugia-pet-state.$$.$(date +%s).tmp"

TS_MS="$(python3 -c 'import time; print(int(time.time() * 1000))')"
printf '{"species":"%s","updatedAt":%s}\n' "$MODE" "$TS_MS" > "$TMP_FILE"
mv -f "$TMP_FILE" "$STATE_FILE"

if pgrep -f "LugiaPet.app/Contents/MacOS/LugiaPet" >/dev/null 2>&1; then
  echo "Sent pet switch command (species=$MODE) to running LugiaPet."
else
  echo "Wrote pet switch state (species=$MODE); start LugiaPet via start-lugia-pet.sh to apply."
fi
