#!/usr/bin/env bash
# List the open PRs that change the same files as this branch, the closest first.
#
#   overlaps.sh <fixed-point> [-- <files...>]
#
# With files after --, those count instead of the branch's own. Tests, docs and lockfiles don't count. A file
# that few open PRs touch says more than one that many do, so it weighs more. Other people's PRs come first.
# Prints "none" when there are none. Exits 1 when the PRs can't be read. Run from the repo root.
set -uo pipefail

from=${1:?usage: overlaps.sh <fixed-point> [-- <files...>]}; shift
[ "${1:-}" = "--" ] && shift
limit=200
prs=$(mktemp); mine=$(mktemp); trap 'rm -f "$prs" "$mine"' EXIT

if [ $# -gt 0 ]; then printf '%s\n' "$@"; else git -c core.quotepath=off diff --name-only "$from"...HEAD; fi > "$mine"
gh pr list --state open --limit $limit \
  --json number,title,author,isDraft,createdAt,headRefName,headRefOid,files \
  --jq '.[]|. as $p|(.files[]?.path)|[$p.number,$p.author.login,(if $p.isDraft then "draft" else "ready" end),$p.createdAt[:10],$p.headRefName,$p.headRefOid,($p.title|gsub("\t";" ")),.]|@tsv' \
  > "$prs" 2>/dev/null || { echo "overlaps: can't read the open PRs" >&2; exit 1; }

me=$(awk -F'\t' -v b="$(git branch --show-current)" -v h="$(git rev-parse HEAD)" '($5==b && b!="") || $6==h {print $2; exit}' "$prs")
[ -n "$me" ] || me=$(gh api user --jq .login 2>/dev/null)

awk -F'\t' -v me="$me" -v b="$(git branch --show-current)" -v h="$(git rev-parse HEAD)" -v limit=$limit '
  function counts(f) { return f !~ /(^|\/)(__tests__|tests?|docs)\/|\.(test|spec)\.|Tests?\.cs$|_test\.|\.md$|\.lock$|package(-lock)?\.json$|pnpm-lock/ }
  NR==FNR { if (counts($0)) want[$0]; next }
  !($1 in seen) { seen[$1]; n++ }
  counts($8) { users[$8]++; row[++r]=$1 "\t" $8; if ($8 in want) hit[r] }
  { info[$1]="#" $1 " · " $2 " · " $3 ", opened " $4 " · " $7; who[$1]=$2; own[$1]=($5==b && b!="") || $6==h }
  END {
    for (i in hit) { split(row[i],x,"\t"); if (own[x[1]]) continue
      weight[x[1]]+=1/users[x[2]]; shared[x[1]]++
      if (shared[x[1]]<=3) files[x[1]]=files[x[1]] (files[x[1]]?", ":"") x[2] }
    for (p in weight) printf "%d\t%.4f\t%s · %d shared: %s%s\n", (who[p]==me), weight[p], info[p], shared[p], files[p], (shared[p]>3?", …":"")
    if (n>=limit) print "2\t0\t(only the newest " limit " open PRs were read)"
  }' "$mine" "$prs" | sort -t"$(printf '\t')" -k1,1n -k2,2nr | awk -F'\t' '
  $1==0 && ++o<=8 { print $3 }
  $1==1 { if (!s++) print "By the same author:"; if (s<=5) print $3 }
  $1==2 { print $3 }
  END { if (!NR) print "none" }'
