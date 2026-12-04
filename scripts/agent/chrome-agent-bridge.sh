#!/usr/bin/env bash
# Dedicated, persistent Google Chrome profile for agent workflows.
# Bypasses 2FA/login friction without sharing or exposing your daily browsing profile.
set -euo pipefail

PROFILE_DIR="$HOME/Library/Application Support/Google/Chrome-AgentProfile"
PORT="${CHROME_DEBUG_PORT:-9222}"
mkdir -p "$PROFILE_DIR"

if lsof -Pi :"$PORT" -sTCP:LISTEN -t >/dev/null 2>&1; then
  echo "Chrome Agent Bridge already listening on loopback port $PORT"
  exit 0
fi

echo "Launching Chrome Agent Bridge on loopback port $PORT..."
echo "Profile directory: $PROFILE_DIR"

"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --remote-debugging-port="$PORT" \
  --remote-debugging-address=127.0.0.1 \
  --user-data-dir="$PROFILE_DIR" \
  --no-first-run \
  --no-default-browser-check \
  >/dev/null 2>&1 &

echo "Chrome Agent Bridge started (PID: $!)."
