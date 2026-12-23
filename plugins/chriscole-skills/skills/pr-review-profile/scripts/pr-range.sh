#!/usr/bin/env bash
# The range a merged PR was reviewed as, printed as "<base> <head>". It holds the whole PR for a
# merge, a squash, a rebase and a fast-forward, since it starts from the PR's own head and not from what landed.
#
#   pr-range.sh <remote> <pr-number>
#
# Run from inside the repo. Needs git and an authenticated gh.
set -euo pipefail

remote=${1:?usage: pr-range.sh <remote> <pr-number>}
n=${2:?usage: pr-range.sh <remote> <pr-number>}
ids=$(gh pr view "$n" --json headRefOid,baseRefOid,mergeCommit --jq '"\(.headRefOid) \(.baseRefOid) \(.mergeCommit.oid // "")"')
read -r head target merge <<<"$ids"
[ -n "$merge" ] || { echo "PR $n has no merge commit" >&2; exit 1; }
git cat-file -e "$head" 2>/dev/null || git fetch -q "$remote" "$head"
git cat-file -e "$merge" 2>/dev/null || git fetch -q "$remote" "$merge"
if [ "$merge" = "$head" ]; then # a fast-forward: what landed is the PR's own commits, so merge^ is one of them
  git cat-file -e "$target" 2>/dev/null || git fetch -q "$remote" "$target"
  base=$(git merge-base "$target" "$head")
else
  base=$(git merge-base "$head" "$merge^")
fi
echo "$base $head"
