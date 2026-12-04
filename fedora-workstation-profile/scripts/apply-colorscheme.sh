#!/usr/bin/env bash
# Reversibly set a KDE color scheme using a verified profile backup.
set -euo pipefail
umask 077

usage() {
  cat <<'EOF'
Usage:
  apply-colorscheme.sh --dry-run SCHEME
  apply-colorscheme.sh --apply SCHEME BACKUP_DIR
  apply-colorscheme.sh --rollback BACKUP_DIR

SCHEME is the basename of an installed .colors file, for example BreezeDark.
The backup must be created by scripts/backup.sh.
EOF
}

die() { echo "ERROR: $*" >&2; exit 1; }
[[ $# -gt 0 ]] || { usage >&2; exit 2; }
mode="$1"; shift

case "$mode" in
  --help|-h) usage; exit 0 ;;
  --dry-run)
    [[ $# -eq 1 ]] || { usage >&2; exit 2; }
    scheme="$1"
    [[ "$scheme" =~ ^[A-Za-z0-9._+-]+$ ]] || die "Invalid scheme name."
    file=""
    for candidate in "/usr/share/color-schemes/$scheme.colors" "$HOME/.local/share/color-schemes/$scheme.colors"; do
      [[ -f "$candidate" ]] && file="$candidate" && break
    done
    [[ -n "$file" ]] || die "Scheme $scheme is not installed."
    echo "Dry run: set KDE color scheme to $scheme using kwriteconfig6."
    echo "Scheme file: $file"
    echo "No changes made."
    ;;
  --apply)
    [[ $# -eq 2 ]] || { usage >&2; exit 2; }
    scheme="$1"; backup="$2"
    [[ "$scheme" =~ ^[A-Za-z0-9._+-]+$ ]] || die "Invalid scheme name."
    [[ -x "$(command -v kwriteconfig6 || true)" ]] || die "kwriteconfig6 is unavailable."
    [[ -x "$(command -v kreadconfig6 || true)" ]] || die "kreadconfig6 is unavailable."
    file=""
    for candidate in "/usr/share/color-schemes/$scheme.colors" "$HOME/.local/share/color-schemes/$scheme.colors"; do
      [[ -f "$candidate" ]] && file="$candidate" && break
    done
    [[ -n "$file" ]] || die "Scheme $scheme is not installed."
    root="$(realpath "$HOME/.local/state/fedora-workstation-profile/backups")"
    backup="$(realpath "$backup")"
    [[ "$backup" == "$root"/* ]] || die "Backup must be under $root."
    [[ -f "$backup/profile.tar.gz" && -f "$backup/SHA256SUMS" && -f "$backup/manifest.txt" ]] || die "Backup files are incomplete."
    (cd "$backup" && sha256sum -c SHA256SUMS >/dev/null) || die "Backup checksum failed."
    grep -Fxq '.config/kdeglobals' "$backup/manifest.txt" || die "Backup does not contain kdeglobals."

    kwriteconfig6 --file "$HOME/.config/kdeglobals" --group General --key ColorScheme "$scheme"
    actual="$(kreadconfig6 --file "$HOME/.config/kdeglobals" --group General --key ColorScheme 2>/dev/null || true)"
    [[ "$actual" == "$scheme" ]] || die "KDE did not retain the requested color scheme. Restore with --rollback '$backup'."
    echo "KDE color scheme set to $scheme."
    echo "The running session may require sign-out/sign-in to refresh every application."
    echo "Rollback: $0 --rollback '$backup'"
    ;;
  --rollback)
    [[ $# -eq 1 ]] || { usage >&2; exit 2; }
    backup="$(realpath "$1")"
    root="$(realpath "$HOME/.local/state/fedora-workstation-profile/backups")"
    [[ "$backup" == "$root"/* ]] || die "Backup must be under $root."
    [[ -f "$backup/profile.tar.gz" && -f "$backup/SHA256SUMS" ]] || die "Backup files are incomplete."
    (cd "$backup" && sha256sum -c SHA256SUMS >/dev/null) || die "Backup checksum failed."
    temp="$(mktemp)"
    trap 'rm -f "$temp"' EXIT
    tar -xOf "$backup/profile.tar.gz" .config/kdeglobals > "$temp" || die "Backup lacks kdeglobals."
    previous="$(kreadconfig6 --file "$temp" --group General --key ColorScheme 2>/dev/null || true)"
    if [[ -n "$previous" ]]; then
      kwriteconfig6 --file "$HOME/.config/kdeglobals" --group General --key ColorScheme "$previous"
    else
      kwriteconfig6 --file "$HOME/.config/kdeglobals" --group General --key ColorScheme --delete
    fi
    actual="$(kreadconfig6 --file "$HOME/.config/kdeglobals" --group General --key ColorScheme 2>/dev/null || true)"
    [[ "$actual" == "$previous" ]] || die "Could not verify color scheme rollback."
    echo "Color scheme restored to ${previous:-the original unset value}."
    echo "Sign out/sign in if the current session does not refresh automatically."
    ;;
  *) usage >&2; exit 2 ;;
esac
