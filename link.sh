#!/usr/bin/env bash
# Links the rules (AGENTS.md) and the skills in this folder to Claude, Codex, OpenCode, Antigravity and Grok Build.
# Run it on a new machine and after adding or removing a skill. It can be repeated safely.
set -euo pipefail

agents=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
rules="$agents/rules/AGENTS.md"
shared="$agents/skills"
backup="$HOME/dotfiles-conflicts-$(date +%Y%m%d-%H%M%S)"

set_aside() {
  local rel=${1#"$HOME/"}
  mkdir -p -- "$(dirname -- "$backup/$rel")"
  mv -- "$1" "$backup/$rel"
  printf '  Backed up: %s\n' "$rel"
}

# Rules: each program looks for the file under its own name.
rule_links=(
  "$HOME/.agents/AGENTS.md"
  "$HOME/.claude/CLAUDE.md"
  "$HOME/.codex/AGENTS.md"
  "$HOME/.config/opencode/AGENTS.md"
  "$HOME/.gemini/config/AGENTS.md"
  "$HOME/.grok/AGENTS.md"
)
# Second Claude account, only on the machines that have it.
if [[ -d "$HOME/.claude_personal" ]]; then rule_links+=("$HOME/.claude_personal/CLAUDE.md"); fi
for link in "${rule_links[@]}"; do
  [[ -L "$link" && "$(readlink "$link")" == "$rules" ]] && continue
  mkdir -p -- "$(dirname -- "$link")"
  if [[ -L "$link" ]]; then rm -- "$link"; elif [[ -e "$link" ]]; then set_aside "$link"; fi
  ln -s -- "$rules" "$link"
done

# Grok inside T3 doesn't read the paths above, only ~/AGENTS.md, and it discards symbolic links.
# It gets a short notice and not the full text: Claude also reads ~/AGENTS.md and would receive the rules twice,
# and a hard link keeps the old version when git replaces the original.
home_rules="$HOME/AGENTS.md"
notice="If your instructions don't already include a section \"# Global rules\", read all of $rules before answering and follow it. If they do, ignore this notice."
if [[ -L "$home_rules" || "$(cat -- "$home_rules" 2>/dev/null)" != "$notice" ]]; then
  if [[ -L "$home_rules" || "$home_rules" -ef "$rules" ]]; then rm -- "$home_rules"; elif [[ -e "$home_rules" ]]; then set_aside "$home_rules"; fi
  printf '%s\n' "$notice" > "$home_rules"
fi

# Codex reads ~/.agents/skills. OpenCode and Antigravity use their own path.
for target in "$HOME/.agents/skills" "$HOME/.config/opencode/skills" "$HOME/.gemini/config/skills"; do
  [[ -L "$target" && "$(readlink "$target")" == "$shared" ]] && continue
  if [[ -d "$target" && ! -L "$target" ]]; then
    # A skill that only existed there moves to the shared folder.
    for skill in "$target"/*/; do
      skill=${skill%/}
      name=${skill##*/}
      [[ -f "$skill/SKILL.md" && ! -e "$shared/$name" && ! -L "$shared/$name" ]] || continue
      cp -RP -- "$skill" "$shared/$name"
      printf '  Added to the shared folder: %s\n' "$name"
    done
  fi
  if [[ -e "$target" || -L "$target" ]]; then set_aside "$target"; fi
  mkdir -p -- "$(dirname -- "$target")"
  ln -s -- "$shared" "$target"
done

# Claude keeps skills of its own (synced/) in its folder, so it gets one link per skill.
# Linking the whole folder would show them to the other agents too.
claude="$HOME/.claude/skills"
mkdir -p -- "$claude"
for link in "$claude"/*; do
  if [[ -L "$link" && ! -e "$link" ]]; then rm -- "$link"; fi
done
for skill in "$shared"/*/; do
  skill=${skill%/}
  link="$claude/${skill##*/}"
  [[ -L "$link" && "$(readlink "$link")" == "$skill" ]] && continue
  if [[ -e "$link" || -L "$link" ]]; then set_aside "$link"; fi
  ln -s -- "$skill" "$link"
done

# Codex already reads the shared folder: a link in ~/.codex/skills would show the skill twice.
for link in "$HOME"/.codex/skills/*; do
  if [[ -L "$link" && ( -e "$shared/${link##*/}" || ! -e "$link" ) ]]; then rm -- "$link"; fi
done

printf 'Rules linked: %s. Skills linked: %s\n' "${#rule_links[@]}" "$(find -L "$shared" -maxdepth 2 -name SKILL.md | wc -l | tr -d ' ')"
