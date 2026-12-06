#!/usr/bin/env bash
set -euo pipefail

# run-sai2.sh — Launch PaintTool SAI2 (Windows) on Linux via Wine.
#
# What this does:
# - Uses your Wine prefix (defaults to ~/.wine).
# - Loads a small WinTab/XInput shim via LD_PRELOAD to work around Wine bug 60550,
#   where tablet pressure is lost on Xwayland (Wine >= 11.17) in WinTab apps.
# - Starts sai2.exe from the same directory as this script.
#
# Notes:
# - The shim is only applied for this launch (no global Wine/system changes).
# - If the compiled shim is missing, this script downloads the public .c source and
#   compiles it locally (requires curl/wget and gcc).
# - Source: https://github.com/codicusmaximus/CrapStudioPaint (wintab-xi1-fix.c)

# Directory containing this script (and sai2.exe).
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# Wine prefix to use. Override by running: WINEPREFIX=/path/to/prefix ./run-sai2.sh
export WINEPREFIX="${WINEPREFIX:-$HOME/.wine}"

# WinTab Xwayland fix shim (Wine bug 60550).
SHIM="$DIR/wintab-xi1-fix.so"
SHIM_SRC="$DIR/wintab-xi1-fix.c"
SHIM_URL="https://raw.githubusercontent.com/codicusmaximus/CrapStudioPaint/07392ab23f9aafc51cca0506c4a513ee42793cf5/patches/wintab-xi1-fix.c"

# If the compiled shim is not present, fetch source and build it.
if [ ! -f "$SHIM" ]; then
  if [ ! -f "$SHIM_SRC" ]; then
    if command -v curl >/dev/null 2>&1; then
      curl -sL "$SHIM_URL" -o "$SHIM_SRC"
    elif command -v wget >/dev/null 2>&1; then
      wget -qO "$SHIM_SRC" "$SHIM_URL"
    fi
  fi
  if [ -f "$SHIM_SRC" ] && command -v gcc >/dev/null 2>&1; then
    gcc -shared -fPIC -O2 -o "$SHIM" "$SHIM_SRC" -ldl
  fi
fi

# Preload the shim when available (only affects this Wine process).
if [ -f "$SHIM" ]; then
  export LD_PRELOAD="$SHIM${LD_PRELOAD:+:$LD_PRELOAD}"
fi

# Launch SAI2.
exec wine "$DIR/sai2.exe" "$@"