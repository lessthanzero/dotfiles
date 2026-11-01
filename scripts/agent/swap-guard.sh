#!/usr/bin/env bash
# swap-guard.sh - Proactive virtual memory and disk space monitor for macOS.
# Alerts early when swap usage or disk pressure climbs, before hitting kernel limits.

set -euo pipefail

LOG_FILE="${HOME}/Library/Logs/swap-guard.log"
COOLDOWN_FILE="/tmp/.swap-guard-cooldown"
ALERT_SWAP_MB=6000
ALERT_DISK_GB=35
COOLDOWN_SECS=900 # 15 minutes

# Extract used swap in MB
SWAP_USED_MB=$(sysctl -n vm.swapusage | awk -F'used = ' '{print $2}' | awk '{print $1}' | cut -d'.' -f1)

# Extract available disk in GB on root container
AVAIL_DISK_GB=$(df -g / | awk 'NR==2 {print $4}')

NOW=$(date +%s)
LAST_ALERT=0
if [[ -f "$COOLDOWN_FILE" ]]; then
  LAST_ALERT=$(cat "$COOLDOWN_FILE" 2>/dev/null || echo 0)
fi

if (( SWAP_USED_MB > ALERT_SWAP_MB || AVAIL_DISK_GB < ALERT_DISK_GB )); then
  if (( NOW - LAST_ALERT > COOLDOWN_SECS )); then
    echo "$NOW" > "$COOLDOWN_FILE"
    MSG="Swap: ${SWAP_USED_MB}MB used (threshold: ${ALERT_SWAP_MB}MB). Free disk: ${AVAIL_DISK_GB}GB."
    
    # Send desktop notification
    osascript -e "display notification \"${MSG}\" with title \"System Memory Guard\" subtitle \"Virtual Memory Pressure Warning\"" 2>/dev/null || true
    
    # Log top 5 memory consumers
    echo "[$(date -u '+%Y-%m-%d %H:%M:%S UTC')] ALERT: ${MSG}" >> "$LOG_FILE"
    echo "Top memory consumers:" >> "$LOG_FILE"
    ps -eo pid,rss,pmem,comm -r | head -n 6 >> "$LOG_FILE"
    echo "----------------------------------------------------" >> "$LOG_FILE"
  fi
fi
