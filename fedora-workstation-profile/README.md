# Fedora KDE Workstation Profile

This profile targets **mutable Fedora Workstation with DNF and KDE Plasma**.
It is the single Fedora desktop profile in this repository. The profile
directory is Git-managed and deliberately excluded from chezmoi deployment.

## Current host

The Fedora PC was observed on 2026-12-04 as Fedora 44, kernel 7.1.7,
Plasma/KWin 6.7.5, Ryzen 3 5300U, 32 GiB installed RAM (30.7 GiB visible to
Linux), AMD integrated graphics, and encrypted NVMe storage. See `STATE.md` for
the dated sanitized audit summary.

Codex CLI 0.174.0 is installed user-locally at `~/.local/bin/codex`. Node and
npm were already present. A user-local reinstall, if needed, is:

```bash
npm_config_prefix="$HOME/.local" npm install -g @openai/codex@latest
```

The shared `uk-sole-trader-invoicing` skill is in Fedora's canonical dotfiles
source and deployed to all four agent skill directories. See the dated state
entry for runtime gaps and the measured local-model route.

`bootstrap.sh` defaults to a no-change preview. `--apply` runs its package,
Flatpak, shell-tool, and host-service setup. Review that script before applying
it to an existing workstation: it enables services and changes user-level
files. It does not run `chezmoi apply`; review `chezmoi diff` and resolve target
conflicts separately. Never use `chezmoi apply --force` here.

Appearance, display, and input changes remain a separate interactive KDE
phase. Do not run graphical display tools through SSH; the audit script omits
them because a previous remote KScreen query aborted.

## Reversible color-scheme check

The current installed native dark candidate is Breeze Dark. A backup was made
before setting `ColorScheme=BreezeDark` in `~/.config/kdeglobals` over SSH. This
is a first comparison only, not the final palette selection. The session may
need a sign-out/sign-in to refresh. To repeat with another installed KDE scheme:

```bash
bash fedora-workstation-profile/scripts/backup.sh
bash fedora-workstation-profile/scripts/apply-colorscheme.sh --dry-run BreezeDark
bash fedora-workstation-profile/scripts/apply-colorscheme.sh --apply BreezeDark BACKUP_DIR
```

The script supports `--rollback BACKUP_DIR` and restores only the prior color
scheme value.
