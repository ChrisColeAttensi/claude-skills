#!/usr/bin/env bash
# The lists behind step 2's source table, each in a file of its own, so a long one is read whole
# instead of losing its middle in shell output.
#
#   explore.sh <remote> <default branch> <out dir>
#
# Run from the repo root, with an out dir outside it. Prints one line per list: file, line count,
# what it holds. A list that fails says so, and the others still run. Needs git and an authenticated gh.
set -uo pipefail

remote=${1:?usage: explore.sh <remote> <default branch> <out dir>}
default=${2:?usage: explore.sh <remote> <default branch> <out dir>}
out=${3:?usage: explore.sh <remote> <default branch> <out dir>}
mkdir -p "$out" || exit 1

list() { # <file> <what it holds> <function>, which can set reach to add to the line
  reach=
  if "$3" >"$out/$1" 2>"$out/$1.err"; then
    rm -f "$out/$1.err"
    echo "$out/$1 · $(wc -l <"$out/$1" | tr -d ' ') lines · $2$reach"
  else
    echo "$out/$1 · FAILED, see $out/$1.err · $2"
  fi
}

# The files come from a call per PR, since gh pr list gives at most 100 of each PR's.
merged_prs() {
  local prs n title
  prs=$(gh pr list --state merged --limit 60 --json number,title,author \
    --jq '[.[] | select(.author.is_bot | not)][:20][] | "\(.number) \(.title)"') || return 1
  [ -n "$prs" ] || return 0
  while read -r n title; do
    echo "#$n $title"
    gh api --paginate "repos/{owner}/{repo}/pulls/$n/files?per_page=100" --jq '.[] | "  " + .filename' || return 1
  done <<<"$prs"
}

fix_prs() {
  gh pr list --state merged --limit 100 --json number,title,body \
    --jq '.[] | select(.title | test("^(fix|revert)"; "i")) | "#\(.number) \(.title) · \(.body | length) chars\n\(.body[0:1200])\n"'
}

fix_commits() { git log "$remote/$default" --no-merges -i -E --grep='fix|crash|revert' -60 --format='%h %cs %s'; }

# Dependabot's own update runs can fill the newest failures, so they are dropped from a longer list.
failed_runs() {
  local runs run oldest
  # The first row is how far back the list reaches: its last run when cut at 10, else the oldest run fetched.
  runs=$(gh run list --branch "$default" --status failure --limit 100 --json databaseId,createdAt,workflowName \
    --jq 'map(select(.workflowName != "Dependabot Updates")) as $kept
      | (if ($kept | length) > 10 then $kept[9].createdAt[0:10] elif length == 100 then .[-1].createdAt[0:10] else "the first" end),
        $kept[:10][].databaseId') || return 1
  oldest=${runs%%$'\n'*}
  reach=" · back to $oldest, without Dependabot's update runs"
  for run in $(tail -n +2 <<<"$runs"); do
    gh run view "$run" --json displayTitle,createdAt,jobs \
      --jq '"\(.createdAt) \(.displayTitle): \([.jobs[] | select(.conclusion == "failure") | .name] | join(", "))"' || return 1
  done
}

# Closed ones too: what already hurt and got fixed is the best evidence.
issues() {
  local state
  for state in open closed; do
    gh issue list --state "$state" --limit 40 --json number,state,title,body \
      --jq '.[] | "#\(.number) \(.state) \(.title) · \(.body | length) chars"' || return 1
  done
}

# Bots can fill whole pages, so each kind pages on until it has 100 comments from people, 20 pages at most.
comments() {
  local kind page people rows oldest
  for kind in pulls issues; do
    people=0
    for ((page = 1; page <= 20 && people < 100; page++)); do
      # The first row is the date of the page's oldest comment, empty past the last page.
      rows=$(gh api "repos/{owner}/{repo}/$kind/comments?sort=created&direction=desc&per_page=100&page=$page" \
        --jq '(.[-1].created_at // "" | .[0:10]), (.[] | select(.user.type != "Bot") | "\(.html_url) \(.path // "") \(.body | length) chars — \(.body | gsub("\\s+"; " ") | .[0:200])")') || return 1
      oldest=${rows%%$'\n'*}
      if [ -z "$oldest" ]; then oldest="the first"; break; fi
      tail -n +2 <<<"$rows"
      people=$((people + $(wc -l <<<"$rows") - 1))
    done
    reach="$reach · $kind: $people back to $oldest"
  done
}

# Text sent with a review: neither comments endpoint returns it.
reviews() {
  gh api graphql -F owner='{owner}' -F repo='{repo}' -f query='query($owner: String!, $repo: String!) {
    repository(owner: $owner, name: $repo) { pullRequests(states: MERGED, first: 60,
      orderBy: {field: UPDATED_AT, direction: DESC}) { nodes {
      reviews(first: 100) { nodes { url state body author { __typename } } } } } } }' \
    --jq '.data.repository.pullRequests.nodes[].reviews.nodes[] | select(.body != "" and .author.__typename != "Bot")
      | "\(.url) \(.state) \(.body | length) chars — \(.body | gsub("\\s+"; " ") | .[0:200])"'
}

overrides() {
  local log
  log="$(git rev-parse --git-common-dir)/pr-review-overrides.md"
  if [ -f "$log" ]; then cat "$log"; fi
}

# The common dir, so that it also finds the clones beside the main checkout from inside a worktree.
siblings() {
  local beside repo f
  beside="$(git rev-parse --path-format=absolute --git-common-dir)/../.."
  for repo in "$beside"/*/; do
    for f in .claude/pr-review.md docs/agents/pr-review.md .agents/pr-review.md PR_REVIEW.md; do
      if [ -f "$repo$f" ]; then echo "$repo$f"; fi
    done
  done
}

list merged-prs.txt "the last 20 merged PRs no bot wrote, with their files" merged_prs
list fix-prs.txt "merged fix and revert PRs, the first 1200 characters of each body" fix_prs
list fix-commits.txt "fix, crash and revert commits, also those that had no PR" fix_commits
list failed-runs.txt "red CI runs on $default, with the jobs that failed" failed_runs
list issues.txt "the newest open and closed issues, titles only" issues
list comments.txt "PR and issue comments, the first 200 characters of each" comments
list reviews.txt "text sent with a review, the first 200 characters of each" reviews
list overrides.txt "pr-review decisions the user has overruled" overrides
list sibling-profiles.txt "profiles in the clones beside this one" siblings
