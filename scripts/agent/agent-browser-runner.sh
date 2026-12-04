#!/usr/bin/env bash
# Clean runner for agent-browser with session isolation and loopback safety.
set -euo pipefail

SESSION="${1:-default}"
shift || true

SOCKET_DIR="/private/tmp/ab-${SESSION}"
mkdir -p "$SOCKET_DIR"

export AGENT_BROWSER_NAMESPACE="ptbench"
export AGENT_BROWSER_SOCKET_DIR="$SOCKET_DIR"
export AGENT_BROWSER_DEFAULT_TIMEOUT="25000"

cleanup() {
  if [[ "${AUTO_CLOSE:-0}" -eq 1 ]]; then
    npx agent-browser --session "$SESSION" close >/dev/null 2>&1 || true
    rm -rf "$SOCKET_DIR"
  fi
}
trap cleanup EXIT

npx agent-browser --session "$SESSION" "$@"
