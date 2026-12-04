# Fedora Workstation State

Sanitized read-only observations from 2026-11-09. Hostnames, addresses,
hardware identifiers, user data, and full logs are intentionally omitted.

- Fedora 44 mutable Workstation; DNF available, rpm-ostree unavailable.
- Kernel 7.1.7; Plasma and KWin 6.7.5; SSH audit sessions are TTY-only.
- Ryzen 3 5300U (4 cores / 8 threads), 16 GB-class RAM (14 GiB visible), AMD
  Lucienne integrated graphics using `amdgpu`, encrypted 512 GB NVMe.
- SELinux enforcing; firewalld active; root filesystem 28% used.
- Fedora repositories plus RPM Fusion and Tailscale repositories are enabled.
- The desktop has one bottom stock Plasma panel and a stock Folder View desktop.
- Latest follow-up samples showed 94–98% CPU idle, Plasma and KWin at 0% CPU,
  CPU 41.5°C, GPU 39°C, and NVMe 38.9°C.
- There are 34 failed user units: 30 Firefox app scopes and one each for Steam,
  input-method startup, and the Bluetooth wizard. No failed system units were
  reported. These counts alone do not establish active faults.
- Three coredumps were recorded within 24 hours. A `kscreen-doctor` and a
  `plasmashell` `SIGABRT` were recorded in the same minute; the KScreen query
  was the audit command that produced the `kscreen-doctor` dump, and their
  relationship is unknown. A later `plasmashell --version` audit command also
  aborted in the SSH TTY and produced another core. The audit script no longer
  launches `plasmashell`; investigate the remaining desktop crash records from
  a local session before changing desktop settings.
- Remote chezmoi status showed the deployed Kitty config diverged from its
  last chezmoi-written state and current target. The Qt environment file sets
  `QT_QPA_PLATFORMTHEME=qt5ct`, while `qt5ct` is not installed on Fedora. Both
  are preserved for manual review; this profile does not force-apply them.
- A private backup was created before changing the user KDE color-scheme key.
  `BreezeDark` is now set as a reversible first comparison; the visible result
  has not been checked in the local desktop session.
- The backup is at
  `~/.local/state/fedora-workstation-profile/backups/20261109T154838Z` (12
  items). Its SHA-256 check passed, and the color-scheme rollback/reapply path
  was exercised successfully.

The profile scripts collect summaries only. They do not save logs, full package
inventories, coredumps, credentials, or network/device identifiers.

## Update — 2026-12-04

- RAM was upgraded to 32 GiB; `/proc/meminfo` reports 30.7 GiB `MemTotal`.
- Fedora is reachable over LAN and Tailscale SSH. Read-only health checks
  passed for Plasma/KWin 6.7.5, `plasmalogin`, Ollama, and Open WebUI.
- The profile source and Fedora copy contain the same 12 files by SHA-256.
  No profile scripts were executed.
- Codex CLI 0.174.0 is installed in `~/.local/bin`. Cursor Agent and
  Antigravity are present; Cursor IDE, Claude Code CLI, and Gemini CLI are not.
- The worker's stale general route was missing `llama3.2:3b`. After a bounded
  model screen, general now routes to installed `phi4-mini:latest`; coding and
  vision routes are unchanged. Previous settings are backed up at
  `~/.config/local-harness/settings.json.before-general-route-2026-12-04`.
- The first two queued general jobs completed on their first attempt; the
  worker timer remains enabled. Phi‑4 Mini's quality screen is preliminary:
  24/24 requests returned, but 10/12 structured JSON outputs parsed. A GLM
  attempt coincided with zram use peaking around 2.5 GiB, so that screen was
  stopped; no model weights were added or removed.
