#!/usr/bin/env bash
# Quickshell Workspace Overview toggle
set -euo pipefail

OVERVIEW_DIR="$HOME/.config/quickshell/overview"

# If quickshell overview daemon is not running, start it
if ! pgrep -f "qs -p .*quickshell/overview" >/dev/null 2>&1; then
    qs -p "$OVERVIEW_DIR" -d &
    sleep 0.25
fi

# Toggle overview via IPC
qs ipc -p "$OVERVIEW_DIR" call overview toggle || true
