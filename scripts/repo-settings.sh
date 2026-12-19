#!/usr/bin/env bash
# Applies the security and workflow settings that every public repository of the organisation
# jouleon gets (docs/roadmap/multi-repo-strategy.md §5 in jouleon/jouleon). Safe to run again.
#
#   scripts/repo-settings.sh [--dry-run] [--umbrella] [--check NAME]... owner/repo
#
#   --umbrella    keep the wiki on (only jouleon/jouleon has one)
#   --check NAME  required status check of the ruleset "main" (job name as shown on a PR,
#                 e.g. "Rust (ubuntu-latest)"); repeat for several. Without --check the ruleset
#                 only blocks force pushes and deletion of the default branch and asks for PRs.
#
# Needs `gh` logged in as an organisation owner (admin rights on the repository) and `jq`.
# Run it on your own computer: cloud agent sessions may not change repository settings.
#
# Not available through the REST API, set once in the browser:
#   - Wiki › "Restrict editing to collaborators only" (umbrella only).
#   - CLA Assistant (#256) – installed per organisation.
set -euo pipefail

dry_run=0
umbrella=0
checks=()
repo=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) dry_run=1 ;;
    --umbrella) umbrella=1 ;;
    --check) checks+=("$2"); shift ;;
    -h|--help) sed -n '2,19p' "$0"; exit 0 ;;
    */*) repo="$1" ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
  shift
done
[[ -n "$repo" ]] || { echo "usage: $0 [--dry-run] [--umbrella] [--check NAME]... owner/repo" >&2; exit 2; }

# api METHOD PATH [JSON body]
api() {
  local method="$1" path="$2" body="${3:-}"
  if [[ $dry_run -eq 1 ]]; then
    echo "$method $path${body:+ $body}"
    return 0
  fi
  if [[ -n "$body" ]]; then
    gh api -X "$method" "$path" --input - --silent <<<"$body"
  else
    gh api -X "$method" "$path" --silent
  fi
}

has_wiki=false
[[ $umbrella -eq 1 ]] && has_wiki=true

echo "== $repo: repository options, secret scanning, push protection"
# Merge commits only (Lukas 2026-12-10: no squash); head branches are deleted after merge.
api PATCH "repos/$repo" "$(jq -cn --argjson wiki "$has_wiki" '{
  has_wiki: $wiki,
  allow_merge_commit: true,
  allow_squash_merge: false,
  allow_rebase_merge: false,
  delete_branch_on_merge: true,
  security_and_analysis: {
    secret_scanning: {status: "enabled"},
    secret_scanning_push_protection: {status: "enabled"}
  }
}')"

echo "== $repo: Dependabot alerts and security updates, private vulnerability reporting"
api PUT "repos/$repo/vulnerability-alerts"
api PUT "repos/$repo/automated-security-fixes"
api PUT "repos/$repo/private-vulnerability-reporting"

echo "== $repo: read-only GITHUB_TOKEN, Actions approval for all external contributors"
api PUT "repos/$repo/actions/permissions/workflow" \
  '{"default_workflow_permissions":"read","can_approve_pull_request_reviews":false}'
# Newer endpoint; if the API refuses it, set Settings › Actions › General › "Approval for
# running fork pull request workflows" to "Require approval for all external contributors".
api PUT "repos/$repo/actions/permissions/fork-pr-contributor-approval" \
  '{"approval_policy":"all_external_contributors"}' ||
  echo "warning: set the fork PR approval in the browser (Settings › Actions › General)" >&2

echo "== $repo: ruleset \"main\" on the default branch"
checks_json="$(printf '%s\n' "${checks[@]+"${checks[@]}"}" | jq -R 'select(length > 0) | {context: .}' | jq -cs .)"
ruleset="$(jq -cn --argjson checks "$checks_json" '{
  name: "main",
  target: "branch",
  enforcement: "active",
  conditions: {ref_name: {include: ["~DEFAULT_BRANCH"], exclude: []}},
  # Repository admins (Lukas) may bypass, e.g. for a release fix.
  bypass_actors: [{actor_id: 5, actor_type: "RepositoryRole", bypass_mode: "always"}],
  rules: ([
    {type: "deletion"},
    {type: "non_fast_forward"},
    {type: "pull_request", parameters: {
      required_approving_review_count: 0,
      dismiss_stale_reviews_on_push: false,
      require_code_owner_review: false,
      require_last_push_approval: false,
      required_review_thread_resolution: false,
      allowed_merge_methods: ["merge"]
    }}
  ] + (if ($checks | length) > 0 then [{type: "required_status_checks", parameters: {
      strict_required_status_checks_policy: false,
      required_status_checks: $checks
    }}] else [] end))
}')"
existing=""
if [[ $dry_run -eq 0 ]]; then
  existing="$(gh api "repos/$repo/rulesets" --jq '.[] | select(.name == "main") | .id' || true)"
fi
if [[ -n "$existing" ]]; then
  api PUT "repos/$repo/rulesets/$existing" "$ruleset"
else
  api POST "repos/$repo/rulesets" "$ruleset"
fi

echo "== $repo: done"
if [[ $umbrella -eq 1 ]]; then
  echo "Reminder: Wiki › Restrict editing to collaborators only (browser, no API)."
fi
