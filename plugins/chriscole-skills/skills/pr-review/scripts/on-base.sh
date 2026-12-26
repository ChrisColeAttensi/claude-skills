#!/usr/bin/env bash
# Run a command with some files as they were at the PR base, then put them back.
#
#   on-base.sh <PR base> <files...> -- <command...>
#
# Shows that a bug fix fixes something: its test, or a live check, has to fail on the old code. Refuses
# files with uncommitted changes. They are put back however the command ends, also when it is interrupted.
# Exits with the command's own code; 2 when it refused. Run from the repo root.
set -uo pipefail

base=${1:?usage: on-base.sh <PR base> <files...> -- <command...>}; shift
files=(); while [ $# -gt 0 ] && [ "$1" != "--" ]; do files+=("$1"); shift; done
[ "${1:-}" = "--" ] && shift
if [ ${#files[@]} -eq 0 ] || [ $# -eq 0 ]; then echo "on-base: needs files, --, and a command" >&2; exit 2; fi
git rev-parse -q --verify "$base^{commit}" >/dev/null || { echo "on-base: no commit $base" >&2; exit 2; }
if [ -n "$(git status --porcelain -- "${files[@]}")" ]; then
  echo "on-base: uncommitted changes in these files, nothing done" >&2; exit 2
fi

# From the index, which matches HEAD here: checkout also updates its file sizes, so git status stays clean.
put_back() {
  local f; for f in "${files[@]}"; do
    if git ls-files --error-unmatch -- "$f" >/dev/null 2>&1; then git checkout -q -- "$f"; else rm -f -- "$f"; fi
  done
}
trap put_back EXIT
trap 'exit 130' INT TERM HUP
for f in "${files[@]}"; do
  if git cat-file -e "$base:$f" 2>/dev/null; then git restore --source="$base" --worktree -- "$f"; else rm -f -- "$f"; fi
done
"$@"
