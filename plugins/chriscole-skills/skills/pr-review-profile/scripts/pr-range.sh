#!/usr/bin/env bash
# The range a merged PR was reviewed as, printed as "<base> <head>". It holds the whole PR for a
# merge, a squash, a rebase and a fast-forward, since it starts from the PR's own head and not from what landed.
#
#   pr-range.sh <pr-number>
#
# Run from inside the repo. Needs git and an authenticated gh.
set -euo pipefail

n=${1:?usage: pr-range.sh <pr-number>}
ids=$(gh pr view "$n" --json headRefOid,mergeCommit --jq '"\(.headRefOid) \(.mergeCommit.oid // "")"')
head=${ids%% *} merge=${ids#* }
[ -n "$merge" ] || { echo "PR $n has no merge commit" >&2; exit 1; }
git cat-file -e "$head" 2>/dev/null || git fetch -q origin "refs/pull/$n/head"
git cat-file -e "$merge" 2>/dev/null || git fetch -q origin "$merge"
if [ "$merge" = "$head" ]; then # a fast-forward: what landed is the PR's own commits, so merge^ is one of them
  first=$(gh pr view "$n" --json commits --jq '.commits[0].oid')
  base=$(git rev-parse "$first^")
else
  base=$(git merge-base "$head" "$merge^")
fi
echo "$base $head"
