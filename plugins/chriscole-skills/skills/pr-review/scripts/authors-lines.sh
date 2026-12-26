#!/usr/bin/env bash
# The lines the working tree removes or rewrites that the PR's author wrote.
#
#   authors-lines.sh <PR base> <start> -- <files...>
#
# <PR base>      where the whole PR starts, from step 1 — not the reviewed range's fixed point
# <start>        the SHA before the loop's first fix (L0); commits after it are the loop's own
#
# Compares with <start>, so it also sees a line that an earlier round rewrote or put back.
# Prints `file:line  <blame line>` for each author line touched; nothing means none.
set -euo pipefail

fp=${1:?}; start=${2:?}; shift 2
# No commit in between, as on a branch made for one fix: no line is the author's.
[ "$(git rev-parse "$fp")" = "$(git rev-parse "$start")" ] && exit 0
[ "${1:-}" = "--" ] && shift

git diff -U0 "$start" -- "$@" | awk '
  function flush() { if (args != "") print file, args; args = "" }
  /^--- a\// { flush(); file = substr($0, 7); next }
  /^--- /    { flush(); file = ""; next }
  /^@@/ && file != "" {
    split($2, a, ","); line = substr(a[1], 2); count = (2 in a) ? a[2] : 1
    if (count > 0) args = args " -L" line ",+" count
  }
  END { flush() }' | while read -r file args; do
  git blame -s -l "$fp".."$start" $args -- "$file" 2>/dev/null \
    | awk -v f="$file" 'substr($0,1,1) != "^" { print f ": " $0 }'
done
