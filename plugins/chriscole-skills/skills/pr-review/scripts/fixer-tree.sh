#!/usr/bin/env bash
# A second working tree for a fixer whose build would collide with another fixer's.
#
#   fixer-tree.sh add  <path>   make it at HEAD, with this tree's uncommitted changes copied in
#   fixer-tree.sh back <path>   bring back what changed there since, and remove it
#
# Run from the repo root. <path> lies outside the repo. `add` runs before any fixer starts, `back`
# once every fixer has returned. When the changes don't apply here, this tree is left as it was and
# they stay in <path>.patch.
set -euo pipefail

mode=${1:?usage: fixer-tree.sh add <path> | back <path>}
path=${2:?path}
path=$(cd "$(dirname "$path")" && pwd)/$(basename "$path")

# Everything in $1 that differs from $2 (default: its index), new files included, as a patch on stdout.
changes() {
  # Not `add -N .`: that stages deletions, and they would be missing from the patch.
  git -C "$1" ls-files --others --exclude-standard -z | while IFS= read -r -d '' f; do
    git -C "$1" -c core.safecrlf=false add -N -- "$f"
  done
  git -C "$1" -c core.safecrlf=false diff --binary ${2:+"$2"}
}

case "$mode" in
  add)
    changes . HEAD > "$path.patch"
    git reset -q
    git worktree add -q --detach "$path" HEAD
    # Staged there, so what the fixer changes is the only thing left unstaged.
    if [ -s "$path.patch" ]; then git -C "$path" apply --index "$path.patch"; fi
    rm -f "$path.patch"
    echo "fixer-tree: $path is ready" ;;
  back)
    changes "$path" > "$path.patch"
    if [ -s "$path.patch" ] && ! git apply "$path.patch"; then
      echo "fixer-tree: FAILED — the changes from $path do not apply here; they are in $path.patch" >&2
      failed=1
    fi
    git worktree remove --force "$path" || echo "fixer-tree: could not remove $path; something still uses it" >&2
    [ -z "${failed:-}" ] || exit 1
    if [ -s "$path.patch" ]; then echo "fixer-tree: brought back:"; git apply --numstat "$path.patch" | cut -f3 | sed 's/^/  /'
    else echo "fixer-tree: nothing changed in $path"; fi
    rm -f "$path.patch" ;;
  *) echo "fixer-tree: unknown mode $mode" >&2; exit 2 ;;
esac
