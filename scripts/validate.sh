#!/usr/bin/env bash
# Check every skill has a SKILL.md with frontmatter `name` (matching its folder) and a
# `description` that parses as YAML, and that every skill it refers to exists in this repo.
set -euo pipefail
cd "$(dirname "$0")/../skills"
fail=0
for d in */; do
  name="${d%/}"; f="$name/SKILL.md"
  [ -f "$f" ] || { echo "✗ $name: missing SKILL.md"; fail=1; continue; }
  [ "$(head -1 "$f")" = "---" ] || { echo "✗ $name: no frontmatter"; fail=1; continue; }
  fm="$(awk 'NR==1{next} /^---$/{exit} {print}' "$f")"
  fm_name="$(printf '%s\n' "$fm" | sed -n 's/^name: *//p')"
  case "$name" in _*) ;; *)
    [ "$fm_name" = "$name" ] || { echo "✗ $name: frontmatter name '$fm_name' != folder"; fail=1; } ;;
  esac
  printf '%s\n' "$fm" | grep -q '^description: *.\+' || { echo "✗ $name: missing description"; fail=1; }
  # An unquoted YAML value breaks on ": " or " #", and the skill then fails to load.
  desc="$(printf '%s\n' "$fm" | sed -n 's/^description: *//p')"
  case "$desc" in
    \"*|\'*|'>'*|'|'*) ;;
    *": "*|*" #"*) echo "✗ $name: unquoted description contains ': ' or ' #' (quote it or reword)"; fail=1 ;;
  esac
  # Every "`name` skill" this skill mentions must be a skill in this repo.
  for ref in $(grep -rhoIE '`[a-z0-9][a-z0-9-]*` skill' "$name" 2>/dev/null | sed -E 's/^`([^`]+)`.*/\1/' | sort -u); do
    [ -f "$ref/SKILL.md" ] || { echo "✗ $name: refers to the '$ref' skill, which is not in this repo"; fail=1; }
  done
done
[ "$fail" = 0 ] && echo "✓ all skills valid"
exit "$fail"
