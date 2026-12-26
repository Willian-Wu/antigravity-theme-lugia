#!/usr/bin/env bash
set -euo pipefail

PET_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="$(cd "$PET_DIR/.." && pwd)"
SRC_FILE="$PET_DIR/LugiaPet.swift"
PLIST_SRC="$PET_DIR/Info.plist"
APP_DIR="$PET_DIR/LugiaPet.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
BIN_PATH="$MACOS_DIR/LugiaPet"

if [[ ! -f "$SRC_FILE" ]]; then
  echo "Error: missing source file $SRC_FILE" >&2
  exit 1
fi

if [[ ! -f "$PLIST_SRC" ]]; then
  echo "Error: missing Info.plist $PLIST_SRC" >&2
  exit 1
fi

mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"
cp "$PLIST_SRC" "$CONTENTS_DIR/Info.plist"

if [[ -x /usr/libexec/PlistBuddy ]]; then
  /usr/libexec/PlistBuddy -c "Set :LugiaPluginRoot $PLUGIN_ROOT" "$CONTENTS_DIR/Info.plist" 2>/dev/null \
    || /usr/libexec/PlistBuddy -c "Add :LugiaPluginRoot string $PLUGIN_ROOT" "$CONTENTS_DIR/Info.plist"
fi

echo "Compiling LugiaPet (arm64, -O)..."
swiftc -O \
  -target arm64-apple-macos13.0 \
  -framework Cocoa \
  -framework SwiftUI \
  "$SRC_FILE" \
  -o "$BIN_PATH"

chmod +x "$BIN_PATH"

echo "Ad-hoc signing $APP_DIR..."
codesign --force --deep --sign - "$APP_DIR"
codesign --verify --deep --strict "$APP_DIR"

echo "Built successfully: $APP_DIR"
file "$BIN_PATH"
