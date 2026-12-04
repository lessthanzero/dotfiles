# Writing assistant (Grammarly replacement)

Updated 2026-11-09.

## Machine

- MacBook Pro (Apple M1 Pro), 32 GB RAM, macOS 27.0.1.
- Free disk at decision time ~43 GB on Data; `~/.ollama` already ~35 GB.
- Local Ollama already provides `qwen2.5:7b` and `qwen2.5:3b` (plus larger vision/coding tags).

## Decision

**Primary:** [Refine](https://refine.sh/) (`brew install --cask refine`) as the system-wide Grammarly replacement.

**Why not the lighter apps:** TextWarden (~24 MB) and Harper Desktop (~49 MB) are English-only (Harper engine). They can skip non-English text, but they do not proofread Russian. LanguageTool local needs multi-GB n-gram data and Java — too heavy for the free disk. SnipLang supports RU+EN but sends full grammar/tone checks to its servers, so it fails the local-models requirement.

**Footprint path:** Install the Refine app only (~141 MB on disk after install). Skip Refine’s bundled generative weight downloads. Point grammar / rewrite / translation tasks at existing Ollama models so incremental cost stays at the app binary, not another multi-GB model tree.

Consilium peers (qwen, agy, codex) all recommended this same path on 2026-11-09.

## Configuration (must do once in the UI)

1. Grant **Accessibility** (and any prompted Input Monitoring) for Refine.
2. During onboarding / Models: **do not download** Refine-bundled Gemma/Qwen weights while free disk is tight.
3. Add provider **Ollama** at `http://127.0.0.1:11434`.
4. Task mapping (starting point):
   - Everyday EN/RU grammar & rewrites → `qwen2.5:7b`
   - Faster / lower-stakes checks → `qwen2.5:3b`
5. Enable EN + RU (and any regional EN variety you actually write).
6. Exclude coding apps / terminals if inline rewrites get noisy.
7. Optional Obsidian plugin from [refine-sh](https://github.com/refine-sh) after the system app proves useful.

License: free trial, then optional one-time license (~$38 / one Mac). Buy only after EN+RU latency and suggestion quality feel acceptable.

## Dotfiles reflection

| File | Change |
|------|--------|
| [`macos/Brewfile`](../macos/Brewfile) | `cask "refine"` |
| [`macos/install.sh`](../macos/install.sh) | Removed MAS `Grammarly for Safari` (`1462114288`) |
| [`Applications.md`](../Applications.md) | Lists `Refine.app` |
| [`macos/verify.sh`](../macos/verify.sh) | Soft check that Refine.app exists |

## Rejected / deferred

| Option | Verdict |
|--------|---------|
| TextWarden | Smallest OSS footprint; EN-only — keep as emergency lightweight EN checker only if Refine is too heavy in practice |
| Harper Desktop | Same EN-only limit as TextWarden’s engine |
| LanguageTool local | RU capable but disk/RAM footprint too large here |
| SnipLang | Multilingual UX good; not local-first for full grammar |
| Grammarly | Cloud; removed from bootstrap |

## Verify after setup

- English and Russian paragraphs in Notes, Mail/Canary, Obsidian, Safari/Chrome fields.
- Mixed EN+RU document: Russian passages checked as Russian, not flagged as broken English.
- With Ollama-only config: no unexpected multi-GB downloads under Refine’s Application Support.
- Optional egress check (Little Snitch / `lsof -i` during a local-only session) before paying for the license.
