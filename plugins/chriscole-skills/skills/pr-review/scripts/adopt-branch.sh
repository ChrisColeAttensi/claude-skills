#!/usr/bin/env bash
# Give a PR the logs and the last-review endpoint that its branch got while it had no PR.
#
#   adopt-branch.sh <pr-number>
#
# Moves only what the PR doesn't have yet, and prints it. Nothing printed means nothing to move. Does
# nothing unless the PR's branch is the one checked out, by name and by commit: a fork's branch can share
# its name with ours. It asks gh for that name itself, since whoever opens the PR chose it and a name can
# hold shell syntax. Run from the repo root.
set -euo pipefail

n=${1:?usage: adopt-branch.sh <pr-number>}
pr=$(gh pr view "$n" --json headRefName,headRefOid --jq '.headRefOid + " " + .headRefName' 2>/dev/null) \
  || { echo "adopt-branch: can't read PR $n" >&2; exit 1; }
oid=${pr%% *}; head=${pr#* }
[ "$(git branch --show-current)" = "$head" ] || exit 0
git merge-base --is-ancestor "$oid" HEAD 2>/dev/null || exit 0

dir=$(git rev-parse --git-common-dir)
for log in noted refuted found; do
  old="$dir/pr-review-$log-$(printf %s "$head" | tr / -).md"; new="$dir/pr-review-$log-$n.md"
  if [ -f "$old" ] && [ ! -e "$new" ]; then mv "$old" "$new"; echo "adopted: the $log log"; fi
done

if last=$(git config --local --get "pr-review.$head.last") \
  && ! git config --local --get "pr-review.last-$n" >/dev/null; then
  git config --local "pr-review.last-$n" "$last"
  git config --local --unset "pr-review.$head.last"
  echo "adopted: the last review's endpoint, $last"
fi
