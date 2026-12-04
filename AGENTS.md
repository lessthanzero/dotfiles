# Dotfiles — Agent Operating Protocol

This file governs how AI coding assistants (Antigravity, Cursor, Codex, Claude Code) interact with this repository.

---

## 1. Operating Boundaries & Architecture

- **Project Role**: System configuration, shell environments, agent skills, and peer review tooling managed via `chezmoi`.
- **Workbench Profile**: `systems/dotfiles`.
- **Key Directories**:
  - `dot_config/`: Configurations for Kitty, Hammerspoon, etc.
  - `scripts/agent/`:
    - `consilium.sh`: Multi-model peer review harness (local Qwen + cloud models).
    - `flow-analyzer.sh`: Client UX review CLI wrapper.
    - `sync-forgejo.sh`: Mirroring to Fedora PC homelab Forgejo instance.
  - `skills/`: Reusable agent skills symlinked into `~/.gemini/config/skills/`.
  - `dot_zshrc`: Shell aliases and environment paths.

---

## 2. Chezmoi & Synchronization Protocol

- Root files without `dot_` prefix are chezmoi metadata/docs and are ignored by chezmoi sync (configured in `.chezmoiignore`).
- Dotfiles to be deployed to `$HOME` must follow the `dot_` naming convention (e.g. `dot_zshrc` -> `~/.zshrc`).
- Verify changes with `chezmoi diff` before applying.

## 3. Gmail for Sasha's career workflow

- Use Gmail API helpers from `~/Developer/personal-tools` and its `.venv`; do not use the Codex Apps Gmail connector for Sasha's mailbox.
- Use only the mailbox explicitly authorized in the local user setup. Call `users.getProfile(userId="me")` through personal-tools and require the live identity to match that locally authorized address before every Gmail read or write operation. Never hardcode or log the address. Stop on mismatch or unknown identity.
- Reuse `personal_tools.gmail.reader` for listing, fetching, and extracting message content. The Gmail token now uses the user's explicitly authorized `gmail.modify` scope, and the service builder checks the live profile before API access.
- Persist parsed jobs and source message IDs in the same durable SQLite transaction before acknowledging. Retry pending label/archive actions before collection. Label/archive only ingested mail with `Job Search/LinkedIn Alerts`; leave failed or unparsed messages retryable. Trash only ledger-verified mail with a durable per-message triage marker and explicit confirmation. Never permanently erase it.
- Scheduled jobs must fail fast on invalid OAuth and never wait for desktop authorization. Reauthenticate interactively and verify mailbox/scope before restarting them.
- See `~/Developer/job-search/docs/gmail-role-alerts.md` for current pipeline state and recovery details.
