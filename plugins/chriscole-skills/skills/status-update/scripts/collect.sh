#!/usr/bin/env bash
# Everything you shipped in this repo since a point in time: your PRs (merged, open, closed) with
# the first release tag that contains each merge, plus commits you pushed straight to the default
# branch. Also keeps the "last run" marker that a bare /status-update starts from.
#
#   collect.sh                    # since the last run (marked with --mark); 7 days if none
#   collect.sh --since 2026-11-25 # since a date or ISO datetime
#   collect.sh --gates            # also print flag/claim-looking lines each PR added
#   collect.sh --mark             # record now as the last run, print it, do nothing else
#   collect.sh --last             # print the last run, or nothing
#
# Run from inside the repo. Needs git and an authenticated gh.
set -euo pipefail

since="" gates=0
state_dir="$(git rev-parse --path-format=absolute --git-common-dir)/chriscole-status-update"
state="$state_dir/last-run"

while [ $# -gt 0 ]; do
  case "$1" in
    --since) since="$2"; shift 2 ;;
    --gates) gates=1; shift ;;
    --mark)
      mkdir -p "$state_dir"
      date -u +%Y-%m-%dT%H:%M:%SZ | tee "$state"
      exit ;;
    --last) [ -f "$state" ] && cat "$state"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

source_note="given"
if [ -z "$since" ]; then
  if [ -f "$state" ]; then
    since=$(cat "$state"); source_note="last run"
  else
    since=$(date -u -v-7d +%Y-%m-%d 2>/dev/null || date -u -d '7 days ago' +%Y-%m-%d)
    source_note="no previous run, defaulted to 7 days"
  fi
fi

git fetch -q --tags origin 2>/dev/null || echo "warning: git fetch failed, tags may be stale" >&2

repo_info=$(gh repo view --json defaultBranchRef,nameWithOwner --jq '.defaultBranchRef.name + " " + .nameWithOwner')
read -r base repo <<< "$repo_info"
me_name=$(git config user.name || true)
me_email=$(git config user.email || true)
latest_tag=$(git tag --sort=-creatordate | head -1)

release_of() { # first tag (by creation) containing the commit, or UNRELEASED / NOT-FETCHED
  local c=$1 t
  git cat-file -e "$c^{commit}" 2>/dev/null || { echo NOT-FETCHED; return; }
  t=$(git tag --contains "$c" --sort=creatordate 2>/dev/null | head -1)
  echo "${t:-UNRELEASED}"
}

echo "repo: $repo   default branch: $base   latest tag: ${latest_tag:-none}"
echo "since: $since ($source_note)"
echo

# Search on updated: so a PR opened before the cut-off but merged or closed after it is still
# caught; the filter below keeps only what actually happened in the window.
echo "## PRs (number | state | created | merged/closed | release | title)"
gh pr list --repo "$repo" --author @me --state all --limit 200 \
  --search "updated:>=$since" \
  --json number,title,state,createdAt,mergedAt,closedAt,mergeCommit,url \
  --jq ".[] | select((.mergedAt // .closedAt // .createdAt) >= \"$since\" or .state == \"OPEN\")
        | [.number, .state, .createdAt[:10], ((.mergedAt // .closedAt // \"\")[:10]),
           (.mergeCommit.oid // \"\"), .title] | map(tostring) | join(\"\\u001f\")" |
while IFS=$'\x1f' read -r n st created ended oid title; do
  rel="-"
  [ "$st" = MERGED ] && [ -n "$oid" ] && rel=$(release_of "$oid")
  printf '#%s | %s | %s | %s | %s | %s\n' "$n" "$st" "$created" "${ended:--}" "$rel" "$title"
  if [ "$gates" = 1 ] && [ "$st" != CLOSED ]; then
    # Added lines only, test files skipped: tests name roles and claims constantly and gate nothing.
    gh pr diff "$n" --repo "$repo" 2>/dev/null |
      awk '/^\+\+\+ /{ skip = ($2 ~ /(test|spec|__mocks__|fixtures?)[\/._]/) } !skip && /^\+[^+]/' |
      grep -iE 'feature.?flag|featureflag|claim|entitle|permission|isEnabled|is_enabled|rollout|superuser|hasRole' |
      cut -c1-220 | sort -u | head -12 | sed 's/^/    gate? /' || true
  fi
done
echo

# Open PRs nobody touched in the window miss the updated: search above, but are still work in
# progress worth a mention.
echo "## Still open, not updated since then (number | created | title)"
gh pr list --repo "$repo" --author @me --state open --limit 100 \
  --search "updated:<$since" --json number,title,createdAt \
  --jq '.[] | "#\(.number) | \(.createdAt[:10]) | \(.title)"'
echo

# Direct pushes: your commits on the default branch that did not come from a squash-merged PR.
echo "## Commits on $base without a PR number (sha | date | release | subject)"
author_re="${me_email:-$me_name}"
git log "origin/$base" --since="$since" --author="$author_re" --format='%h%x09%ad%x09%s' --date=short |
  grep -vE '\(#[0-9]+\)$' |
while IFS=$'\t' read -r sha d subj; do
  printf '%s | %s | %s | %s\n' "$sha" "$d" "$(release_of "$sha")" "$subj"
done || true
echo

echo "## Releases cut since then (tag | date)"
git for-each-ref refs/tags --sort=creatordate --format='%(refname:short)%09%(creatordate:short)' |
  awk -F'\t' -v s="${since:0:10}" '$2 >= s { print $1 " | " $2 }'
