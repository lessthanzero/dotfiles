# Decisions

- Support mutable Fedora Workstation only; use DNF for RPM operations.
- Keep Fedora setup in this directory and keep it out of chezmoi's target tree.
- Preserve Tokyo Night and JetBrains Mono in Kitty. Keep the voice-agent socket
  only on macOS; do not expose a wrong macOS path on Linux.
- Set the Qt5ct environment override only on Linux Mint, where the XFCE setup
  may use it. Fedora KDE uses native Plasma Qt integration.
- Do not remove packages, disable services, install themes, or change KDE
  appearance before measurements and local-session review.
- Keep backups and profile artifacts outside Git. Review `chezmoi diff`; never
  force-overwrite a modified target.
- Select the desktop palette only after testing the five specified candidates
  for contrast and readability in a real KDE session.
- Breeze Dark is the first reversible comparison because it is already
  installed; it is not the selected final palette.
- 2026-12-04: Set Fedora's general worker route to installed `phi4-mini:latest`
  because the previous `llama3.2:3b` route was absent and left general jobs
  unleaseable. Keep this as a reversible operational fix: the measured screen
  was preliminary and parsed 10/12 structured JSON outputs. Prior settings are
  backed up at `~/.config/local-harness/settings.json.before-general-route-2026-12-04`.
