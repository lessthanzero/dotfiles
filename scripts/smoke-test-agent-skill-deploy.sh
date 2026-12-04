#!/usr/bin/env bash
# Exercise skill deployment in an isolated HOME without touching user config.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_root="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-skills.XXXXXX")"
trap 'rm -rf "$tmp_root"' EXIT

export HOME="$tmp_root/home"
export CHEZMOI_SOURCE_DIR="$repo_root"
mkdir -p "$HOME"

# Seed a runtime-only file to ensure the deploy reports drift without deleting it.
mkdir -p "$HOME/.codex/skills/ux-writing"
printf 'runtime-local fixture\n' > "$HOME/.codex/skills/ux-writing/runtime-local.md"

deploy_output="$("$repo_root/scripts/deploy-agent-skills.sh" 2>&1)"
printf '%s\n' "$deploy_output"
if [[ "$deploy_output" != *"WARNING: target-only skill asset: $HOME/.codex/skills/ux-writing/runtime-local.md"* ]]; then
  echo "ERROR: deployment did not report a target-only skill asset" >&2
  exit 1
fi
if [[ ! -f "$HOME/.codex/skills/ux-writing/runtime-local.md" ]]; then
  echo "ERROR: deployment removed a target-only asset" >&2
  exit 1
fi

skill_count=0
for skill_dir in "$repo_root"/skills/*/; do
  [[ -f "${skill_dir}SKILL.md" ]] || continue
  skill_name="$(basename "$skill_dir")"
  [[ "$skill_name" == "catalog.yaml" ]] && continue
  skill_count=$((skill_count + 1))
  for target in "$HOME/.cursor/skills" "$HOME/.gemini/config/skills" "$HOME/.codex/skills" "$HOME/.claude/skills"; do
    if ! cmp -s "${skill_dir}SKILL.md" "$target/$skill_name/SKILL.md"; then
      echo "ERROR: $skill_name was not deployed correctly to $target" >&2
      exit 1
    fi
    for asset in reference.md repos.yaml; do
      if [[ -f "${skill_dir}${asset}" ]] && ! cmp -s "${skill_dir}${asset}" "$target/$skill_name/$asset"; then
        echo "ERROR: $skill_name/$asset was not deployed correctly to $target" >&2
        exit 1
      fi
    done
    if [[ -d "${skill_dir}scripts" ]] && ! diff -qr "${skill_dir}scripts" "$target/$skill_name/scripts" >/dev/null; then
      echo "ERROR: $skill_name/scripts was not deployed correctly to $target" >&2
      exit 1
    fi
  done
done

if [[ "$skill_count" -eq 0 ]]; then
  echo "ERROR: no canonical skills found under $repo_root/skills" >&2
  exit 1
fi

echo "Smoke check passed: $skill_count skill(s) deployed to four isolated runtime directories."
