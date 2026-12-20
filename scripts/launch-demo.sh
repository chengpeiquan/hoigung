#!/usr/bin/env bash
set -euo pipefail

LANG_MODE="${1:-zh}"
if [ "$LANG_MODE" != "zh" ] && [ "$LANG_MODE" != "en" ]; then
  echo "Usage: $0 [zh|en]"
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DEMO_DIR="$ROOT_DIR/.demo-workspace"
CONFIG_DIR="$DEMO_DIR/config-$LANG_MODE"

if pgrep -x Hoigung >/dev/null 2>&1; then
  echo "Hoigung is currently running. Please quit the active instance first (Cmd+Q) so demo mode can launch cleanly."
  exit 1
fi

"$ROOT_DIR/scripts/setup-demo-workspace.sh"

DERIVED_DATA="$ROOT_DIR/build/DemoDerivedData"
echo "Building Hoigung (Debug)..."
xcodebuild \
  -project "$ROOT_DIR/Hoigung.xcodeproj" \
  -scheme Hoigung \
  -configuration Debug \
  -derivedDataPath "$DERIVED_DATA" \
  build >/dev/null

APP_BIN="$DERIVED_DATA/Build/Products/Debug/Hoigung.app/Contents/MacOS/Hoigung"
if [ ! -x "$APP_BIN" ]; then
  echo "Failed to locate built binary at $APP_BIN"
  exit 1
fi

if [ "$LANG_MODE" = "zh" ]; then
  APPLE_LANG='(zh-Hans)'
else
  APPLE_LANG='(en)'
fi

echo "Launching Hoigung in isolated demo mode ($LANG_MODE)..."
echo "Data dir: $CONFIG_DIR"
HOIGUNG_DATA_DIR="$CONFIG_DIR" \
HOIGUNG_SKIP_CODEX_DISCOVERY=1 \
  "$APP_BIN" -AppleLanguages "$APPLE_LANG"
