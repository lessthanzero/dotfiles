#!/usr/bin/env bash
# Fedora KDE Workstation (mutable Fedora): dev and homelab bootstrap.
# Uses DNF, Flatpak, Homebrew, OMZ/p10k, and optional local Ollama/Open WebUI.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APPLY=0

usage() {
    cat <<'EOF'
Usage: bootstrap.sh [--dry-run | --apply]

Default: inspect the package manifests and summarize the changes without applying them.
--apply: install configured packages and set up the workstation's optional host tools.
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run) APPLY=0; shift ;;
        --apply) APPLY=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage; exit 2 ;;
    esac
done

echo "==> Verifying platform compatibility..."
if [ ! -f /etc/os-release ] || ! grep -q '^ID=fedora$' /etc/os-release; then
    echo "ERROR: This script is intended for Fedora Workstation." >&2
    exit 1
fi
if command -v rpm-ostree &>/dev/null || ! command -v dnf &>/dev/null; then
    echo "ERROR: This profile requires mutable Fedora with DNF; Atomic Fedora is not supported." >&2
    exit 1
fi

if (( APPLY == 0 )); then
    echo "Dry run only; no changes made."
    echo "DNF package manifest: ${SCRIPT_DIR}/packages/dnf.txt"
    sed -E '/^[[:space:]]*(#|$)/d' "${SCRIPT_DIR}/packages/dnf.txt" | sed 's/^/  /'
    echo "Flatpak manifest: ${SCRIPT_DIR}/packages/flatpaks.txt"
    sed -E '/^[[:space:]]*(#|$)/d' "${SCRIPT_DIR}/packages/flatpaks.txt" | sed 's/^/  /'
    cat <<'EOF'
Applying also configures RPM Fusion/Flathub, DNF download-only updates,
SSH/Tailscale, local Ollama/Open WebUI, user services, shell tools, and the
default login shell. Review the script before using --apply on an existing host.
EOF
    exit 0
fi

# Ask for sudo upfront if needed
if ! sudo -n true 2>/dev/null; then
    echo "==> Some commands require administrative privileges. Please authenticate:"
    sudo -v
fi

# Keep-alive: update existing `sudo` time stamp until script has finished
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

echo "==> Enabling RPM Fusion repositories..."
if [ ! -f /etc/yum.repos.d/rpmfusion-free.repo ]; then
    sudo dnf install -y \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm"
else
    echo "RPM Fusion is already enabled."
fi

echo "==> Enabling Flathub repository..."
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

echo "==> Installing system packages..."
to_install=()
while read -r pkg; do
    # Skip comments and empty lines
    [[ "$pkg" =~ ^# ]] || [[ -z "$pkg" ]] && continue
    if ! rpm -q "$pkg" &>/dev/null; then
        to_install+=("$pkg")
    fi
done < "${SCRIPT_DIR}/packages/dnf.txt"

if [ ${#to_install[@]} -gt 0 ]; then
    echo "Installing: ${to_install[*]}..."
    sudo dnf install -y "${to_install[@]}"
else
    echo "All system packages are already installed."
fi

echo "==> Installing Flatpaks..."
while read -r app; do
    [[ "$app" =~ ^# ]] || [[ -z "$app" ]] && continue
    echo "Flatpak: $app..."
    flatpak install --or-update -y flathub "$app"
done < "${SCRIPT_DIR}/packages/flatpaks.txt"

echo "==> Setting up Homebrew..."
if [ ! -d "/home/linuxbrew/.linuxbrew" ]; then
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Load Homebrew environment for this session
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

echo "==> Installing Homebrew developer packages..."
brew install mise uv just direnv

echo "==> Configuring DNF automatic downloads..."
if ! rpm -q dnf5-plugin-automatic &>/dev/null && ! rpm -q dnf-automatic &>/dev/null; then
    sudo dnf install -y dnf5-plugin-automatic || sudo dnf install -y dnf-automatic
fi
sudo cp "${SCRIPT_DIR}/../root/etc/dnf/automatic.conf" /etc/dnf/automatic.conf
sudo systemctl enable --now dnf5-automatic.timer 2>/dev/null || \
    sudo systemctl enable --now dnf-automatic.timer

echo "==> Installing Plasma safe-upgrade scripts..."
sudo install -m 0755 "${SCRIPT_DIR}/scripts/plasma-safe-upgrade.sh" /usr/local/bin/plasma-safe-upgrade
sudo install -m 0755 "${SCRIPT_DIR}/scripts/verify-plasma-versions.sh" /usr/local/bin/verify-plasma-versions.sh

echo "==> Ensuring /tmp/.X11-unix persists across reboots..."
sudo cp "${SCRIPT_DIR}/../root/etc/tmpfiles.d/x11-unix.conf" /etc/tmpfiles.d/x11-unix.conf
sudo systemd-tmpfiles --create /etc/tmpfiles.d/x11-unix.conf

# Create systemd user timer for Flatpak auto-updates
mkdir -p ~/.config/systemd/user
cat << 'EOF' > ~/.config/systemd/user/flatpak-update.service
[Unit]
Description=Update Flatpaks
Documentation=man:flatpak(1)

[Service]
Type=oneshot
ExecStart=/usr/bin/flatpak update -y
EOF

cat << 'EOF' > ~/.config/systemd/user/flatpak-update.timer
[Unit]
Description=Update Flatpaks Daily

[Timer]
OnCalendar=daily
Persistent=true

[Install]
WantedBy=timers.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now flatpak-update.timer

echo "==> Running firmware update check..."
if command -v fwupdmgr &>/dev/null; then
    sudo fwupdmgr refresh || true
    fwupdmgr get-updates || true
fi

echo "==> Configuring system services (SSH & Tailscale)..."
sudo systemctl enable --now sshd
sudo systemctl enable --now tailscaled

echo "==> Enabling user session lingering (allows headless user containers)..."
sudo loginctl enable-linger "$USER"

echo "==> Setting up host Ollama service..."
mkdir -p ~/.local/bin
if [ ! -f ~/.local/bin/ollama ]; then
    curl -L https://ollama.com/download/ollama-linux-amd64 -o ~/.local/bin/ollama
    chmod +x ~/.local/bin/ollama
fi

cat << 'EOF' > ~/.config/systemd/user/ollama.service
[Unit]
Description=Ollama Service
After=network-online.target

[Service]
ExecStart=%h/.local/bin/ollama serve
User=%u
Restart=always
RestartSec=3
Environment="OLLAMA_HOST=0.0.0.0"

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now ollama.service

echo "==> Setting up Open WebUI container (Podman)..."
cat << 'EOF' > ~/.config/systemd/user/open-webui.service
[Unit]
Description=Open WebUI Container
After=ollama.service

[Service]
Restart=always
ExecStartPre=-/usr/bin/podman stop open-webui
ExecStartPre=-/usr/bin/podman rm open-webui
ExecStart=/usr/bin/podman run \
    --name open-webui \
    -p 3000:8080 \
    -e OLLAMA_BASE_URL=http://host.containers.internal:11434 \
    --add-host=host.containers.internal:host-gateway \
    -v open-webui:/app/backend/data \
    ghcr.io/open-webui/open-webui:main
ExecStop=/usr/bin/podman stop open-webui

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now open-webui.service

echo "==> Setting up Oh My Zsh + Powerlevel10k..."
bash "${SCRIPT_DIR}/../scripts/install-omz-p10k.sh"

echo "==> Changing default login shell to Zsh..."
if [ "${SHELL}" != "$(command -v zsh)" ]; then
    chsh -s "$(command -v zsh)"
fi

echo "==> Checking chezmoi dotfiles..."
if command -v chezmoi &>/dev/null; then
    echo "Review the changes above, then run 'chezmoi apply' manually after resolving conflicts."
elif [ -f ~/.local/bin/chezmoi ]; then
    echo "Review the changes with '~/.local/bin/chezmoi diff', then apply manually after resolving conflicts."
else
    echo "Warning: chezmoi not found. Please install chezmoi and run 'chezmoi apply' manually."
fi

echo ""
echo "============================================="
echo "Fedora KDE Workstation bootstrap completed!"
echo "Next steps:"
echo "  1. Review any package transaction and reboot only if requested."
echo "  2. Run 'sudo tailscale up' to connect to your Tailnet."
echo "  3. Verify services using: bash fedora-workstation-profile/verify.sh"
echo "  4. Apply system updates with: plasma-safe-upgrade (never: dnf upgrade -y kf6-* alone)"
echo "  5. Access Open WebUI at http://localhost:3000"
echo "============================================="
