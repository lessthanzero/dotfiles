#!/usr/bin/env bash
# Privacy-conscious, read-only audit for mutable Fedora KDE Workstation.
set -euo pipefail

if [[ ! -r /etc/os-release ]] || ! grep -q '^ID=fedora$' /etc/os-release; then
  echo "ERROR: Fedora is required." >&2
  exit 1
fi
if command -v rpm-ostree >/dev/null 2>&1 || ! command -v dnf >/dev/null 2>&1; then
  echo "ERROR: mutable Fedora with DNF is required." >&2
  exit 1
fi

echo "== OS / desktop =="
cat /etc/fedora-release
printf 'Fedora package release: '; rpm -E %fedora
printf 'Kernel: '; uname -r
printf 'Session type: %s\n' "${XDG_SESSION_TYPE:-unknown}"
kwin_wayland --version 2>/dev/null | head -1 || true

echo "== Hardware summary =="
lscpu | awk -F: '/Model name|^CPU\(s\)|Core\(s\) per socket|Thread\(s\) per core/ {gsub(/^[[:space:]]+/, "", $2); print $1 ": " $2}'
free -h | awk 'NR <= 2'
lsblk -dn -o NAME,SIZE,ROTA,TRAN 2>/dev/null | sed -E 's/[[:space:]]+/ /g'

echo "== Security / storage =="
printf 'SELinux: '; getenforce 2>/dev/null || echo unknown
printf 'firewalld: '; systemctl is-active firewalld 2>/dev/null || true
df -h / | awk 'NR <= 2'

echo "== Enabled repository IDs =="
dnf repolist --enabled 2>/dev/null | awk 'NR > 1 && NF {print $1}'

echo "== KDE versions =="
rpm -q plasma-workspace kwin kscreenlocker 2>/dev/null || true

echo "== Failed unit counts =="
system_failed=$(systemctl --failed --no-legend 2>/dev/null | awk 'NF {n++} END {print n+0}')
user_failed=$(systemctl --user --failed --no-legend 2>/dev/null | awk 'NF {n++} END {print n+0}')
printf 'System units: %s\nUser units: %s\n' "$system_failed" "$user_failed"

echo "== Coredump count, past 24 hours =="
if command -v coredumpctl >/dev/null 2>&1; then
  coredumpctl --since '24 hours ago' --no-pager list --no-legend 2>/dev/null | awk 'NF {n++} END {print n+0}'
else
  echo "coredumpctl unavailable"
fi

echo "== Temperatures =="
if command -v sensors >/dev/null 2>&1; then
  sensors 2>/dev/null | grep -E '^(k10temp|amdgpu|nvme|Tctl:|edge:|Composite:)' || true
else
  echo "lm_sensors unavailable"
fi

echo "== Live load =="
uptime
if command -v top >/dev/null 2>&1; then
  top -b -d 2 -n 2 -w 120 | awk '/^top -|^%Cpu|plasmashell|kwin_wayland/ {print}'
fi

echo "== Relevant chezmoi conflicts =="
if command -v chezmoi >/dev/null 2>&1; then
  chezmoi status 2>/dev/null | grep -E 'kitty/kitty\.conf|environment\.d/10-qt-theme' || true
else
  echo "chezmoi unavailable"
fi

echo "Audit complete. No graphical display commands or configuration changes were run."
