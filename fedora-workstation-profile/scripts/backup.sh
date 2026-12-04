#!/usr/bin/env bash
# Save a private, timestamped snapshot of KDE, theme, font, and input settings.
set -euo pipefail
umask 077

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  echo "Usage: backup.sh"
  echo "Creates an archive under ~/.local/state/fedora-workstation-profile/backups/."
  exit 0
fi
if [[ $# -gt 0 ]]; then
  echo "Unknown option: $1" >&2
  exit 2
fi

root="$HOME/.local/state/fedora-workstation-profile/backups"
stamp="$(date -u +%Y%m%dT%H%M%SZ)"
dest="$root/$stamp"
mkdir -p "$dest"
chmod 700 "$root" "$dest"

targets=(
  .config/kdeglobals
  .config/kwinrc
  .config/kwinrulesrc
  .config/kglobalshortcutsrc
  .config/kcminputrc
  .config/plasma-org.kde.plasma.desktop-appletsrc
  .config/plasmarc
  .config/kscreenlockerrc
  .config/kscreen
  .config/gtk-3.0/settings.ini
  .config/gtk-4.0/settings.ini
  .config/qt5ct/qt5ct.conf
  .config/qt6ct/qt6ct.conf
  .config/environment.d/10-qt-theme.conf
  .config/kitty/kitty.conf
  .config/plasma-workspace/env/steam-dbus-env.sh
  .config/solaar
  .config/piper
  .config/libratbag
  .config/fontconfig
  .local/share/color-schemes
  .local/share/plasma/desktoptheme
)

present=()
for rel in "${targets[@]}"; do
  if [[ -e "$HOME/$rel" || -L "$HOME/$rel" ]]; then
    present+=("$rel")
  fi
done
if [[ ${#present[@]} -eq 0 ]]; then
  rmdir "$dest"
  echo "No profile files found; no backup created." >&2
  exit 1
fi

printf '%s\n' "${present[@]}" > "$dest/manifest.txt"
tar -C "$HOME" -czf "$dest/profile.tar.gz" -- "${present[@]}"
(cd "$dest" && sha256sum profile.tar.gz > SHA256SUMS)
chmod 600 "$dest/manifest.txt" "$dest/profile.tar.gz" "$dest/SHA256SUMS"
printf 'Backup created: %s\n' "$dest"
printf 'Items saved: %d\n' "${#present[@]}"
