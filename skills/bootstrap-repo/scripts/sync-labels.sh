#!/usr/bin/env bash
# Create or update the workflow labels on a GitHub repo from ../assets/labels.tsv.
#
# Safe to run again: a label that already exists gets its color and description
# updated, and labels that are not in the file are left alone.
#
# Usage: sync-labels.sh [owner/name]    (default: the repo of the current directory)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
labels_file="$here/../assets/labels.tsv"
[ -f "$labels_file" ] || { echo "labels file not found: $labels_file" >&2; exit 1; }

repo="${1:-}"
if [ -z "$repo" ]; then
  repo="$(gh repo view --json nameWithOwner --jq .nameWithOwner)"
fi

count=0
while IFS=$'\t' read -r name color description || [ -n "${name:-}" ]; do
  case "$name" in ''|'#'*) continue ;; esac
  gh label create "$name" --repo "$repo" --color "$color" --description "$description" --force </dev/null >/dev/null
  echo "  $name"
  count=$((count + 1))
done < "$labels_file"
echo "$count labels in place on $repo"
