#!/usr/bin/env bash
# Creates or updates the shared labels of labels.json in the given repositories.
# Existing labels with the same name get the colour and description from labels.json; other
# labels of the repository stay untouched.
#
#   scripts/labels.sh [--dry-run] jouleon/jouleon jouleon/jouleon-core ...
#
# Needs `gh` (logged in with a token that may write issues of the repositories) and `jq`.
# New repositories also get these labels as organisation defaults: enter them once under
# github.com/organizations/jouleon/settings/repository-defaults (no REST API for that list).
set -euo pipefail

here="$(cd "$(dirname "$0")/.." && pwd)"
dry_run=0
repos=()
for arg in "$@"; do
  case "$arg" in
    --dry-run) dry_run=1 ;;
    -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
    */*) repos+=("$arg") ;;
    *) echo "unknown argument: $arg" >&2; exit 2 ;;
  esac
done
[[ ${#repos[@]} -gt 0 ]] || { echo "usage: $0 [--dry-run] owner/repo..." >&2; exit 2; }

count="$(jq length "$here/labels.json")"
for repo in "${repos[@]}"; do
  for ((i = 0; i < count; i++)); do
    name="$(jq -r ".[$i].name" "$here/labels.json")"
    color="$(jq -r ".[$i].color" "$here/labels.json")"
    desc="$(jq -r ".[$i].description" "$here/labels.json")"
    if [[ $dry_run -eq 1 ]]; then
      echo "$repo: label '$name' #$color – $desc"
      continue
    fi
    enc="$(jq -rn --arg s "$name" '$s|@uri')"
    if gh api "repos/$repo/labels/$enc" --silent 2>/dev/null; then
      gh api -X PATCH "repos/$repo/labels/$enc" -f color="$color" -f description="$desc" --silent
      echo "$repo: updated '$name'"
    else
      gh api -X POST "repos/$repo/labels" -f name="$name" -f color="$color" -f description="$desc" --silent
      echo "$repo: created '$name'"
    fi
  done
done
