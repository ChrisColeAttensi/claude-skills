#!/usr/bin/env bash
# Wait for a PR's CI on one commit, and print how it ended.
#
#   watch-ci.sh <pr-number> [<sha> — default: HEAD]
#
# `gh pr checks --watch` stops once every check it can see is done. Right after a push that can be a lone
# deployment, with the test runs not started yet, and it would call that green. So this first waits for the
# workflows that ran on the branch's previous commit to start on this one, five minutes at most.
# Exits 0 when CI passed, 1 when it failed, 3 when it can't tell. Run from the repo, after the push.
set -uo pipefail

pr=${1:?usage: watch-ci.sh <pr-number> [<sha>]}
sha=$(git rev-parse "${2:-HEAD}") || exit 3
pause=${WATCH_CI_PAUSE:-15}
branch=$(gh pr view "$pr" --json headRefName --jq .headRefName 2>/dev/null) || { echo "watch-ci: no PR $pr" >&2; exit 3; }

started() { gh run list --commit "$sha" --limit 50 --json workflowName --jq '.[].workflowName' 2>/dev/null | sort -u; }
unfinished() { gh run list --commit "$sha" --limit 50 --json status --jq '[.[]|select(.status!="completed")]|length' 2>/dev/null; }
expected=$(gh run list --branch "$branch" --limit 50 --json headSha,workflowName,event \
  --jq "[.[]|select(.headSha!=\"$sha\" and (.event|test(\"^(push|pull_request)\")))]|(.[0].headSha) as \$last|.[]|select(.headSha==\$last)|.workflowName" 2>/dev/null | sort -u)

[ -n "$(ls "$(git rev-parse --show-toplevel)"/.github/workflows/*.y*ml 2>/dev/null)" ] && workflows=1 || workflows=
missing=
for _ in $(seq 1 20); do
  now=$(started)
  missing=$(comm -23 <(printf '%s\n' "$expected") <(printf '%s\n' "$now") | sed '/^$/d')
  # The branch's first commit with CI has nothing to compare with: one run will do, or one check without workflows.
  if [ -n "$expected" ]; then [ -z "$missing" ] && break
  elif [ -n "$workflows" ]; then [ -n "$now" ] && break
  elif [ -n "$(gh pr checks "$pr" 2>/dev/null)" ]; then break; fi
  sleep "$pause"
done

# A job that waits for another one shows up late, so look again while a run is still open. One that waits for
# somebody's approval stays open, so that ends after ten minutes.
open=0
for _ in $(seq 1 40); do
  gh pr checks "$pr" --watch --fail-fast --interval "$pause" >/dev/null 2>&1; code=$?
  open=$(unfinished); [ $code -eq 0 ] && [ "${open:-0}" -gt 0 ] || break
  sleep "$pause"
done

gh pr checks "$pr" 2>/dev/null
head=$(gh pr view "$pr" --json headRefOid --jq .headRefOid 2>/dev/null)
if [ "$head" != "$sha" ]; then echo "CI: can't tell, the PR's head is now $head, not $sha"; exit 3; fi
if [ $code -ne 0 ]; then
  if [ -z "$(gh pr checks "$pr" 2>/dev/null)" ]; then echo "CI: no checks ran on $sha"; exit 3; fi
  echo "CI: failed on $sha"; exit 1
fi
if [ "${open:-0}" -gt 0 ]; then echo "CI: can't tell, $open runs on $sha are still open"; exit 3; fi
if [ -n "$missing" ]; then echo "CI: passed on $sha, but these ran on the commit before and not on this one: $(printf '%s' "$missing" | paste -sd, -)"; exit 0; fi
if [ -n "$workflows" ] && [ -z "$now" ]; then echo "CI: can't tell, no workflow started on $sha"; exit 3; fi
echo "CI: passed on $sha"
