#!/usr/bin/env bash
# Step 4b's three shell facts, in one run: usage map, omission check, decisions in the code.
#
#   surroundings.sh <fixed-point> [search-root]
#
# Run from the repo root. search-root defaults to the whole repo (tracked files only).
# Prints three labelled sections; paste them per area into the agents' prompts.
set -uo pipefail

fp=${1:?usage: surroundings.sh <fixed-point> [search-root]}
root=${2:-.}
# git grep: tracked files only, so node_modules and build output never match. Docs and styles are not callers.
skip=(':!*.md' ':!*.css' ':!*.scss' ':!*.lock' ':!*.snap')

changed=$(git diff --name-only "$fp"...HEAD)
patch=$(git diff -U0 "$fp"...HEAD)
n=$(printf '%s\n' "$changed" | grep -c . || true)

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

# Reads "name<TAB>own file" lines, and prints per line the files that use the name, its own left out. One git grep
# finds every name at once, as one alternation: a git grep per name takes minutes on a large diff. At most six per
# line; a seventh hit means the list was cut. $1 = extra "name<TAB>file" pairs to leave out, or /dev/null.
users_of() {
  cat > "$tmp/list"
  cut -f1 "$tmp/list" | grep . | sort -u | sed 's/[][\.*^$+?(){}|]/\\&/g' | paste -sd '|' - > "$tmp/names"
  : > "$tmp/hits"
  grep -q . "$tmp/names" && git grep -IowE -f "$tmp/names" -- "$root" "${skip[@]}" 2>/dev/null > "$tmp/hits"
  awk -F '\t' -v pairs="$1" -v hits="$tmp/hits" '
    BEGIN {
      while ((getline line < pairs) > 0) out[line] = 1
      while ((getline line < hits) > 0) {
        file = line; sub(/:[^:]*$/, "", file); name = substr(line, length(file) + 2)
        if (!((name "\t" file) in out)) { out[name "\t" file] = 1; files[name] = files[name] file "\n" }
      }
    }
    {
      printf "%s <- ", ($2 == "" ? $1 : $2)
      n = split(files[$1], f, "\n"); shown = 0
      for (i = 1; i < n; i++) {
        if (f[i] == $2) continue
        if (++shown > 6) { printf "(more) "; break }
        printf "%s ", f[i]
      }
      print ""
    }' "$tmp/list"
}

echo "## Usage map — importers found per changed file, at most six; (more) means the list stopped there, an empty line means none found"
printf '%s\n' "$changed" | while read -r f; do
  [ -z "$f" ] && continue
  b=${f##*/}; [ -n "${b%.*}" ] && b=${b%.*}
  printf '%s\t%s\n' "$b" "$f"
done | users_of /dev/null

names=$(printf '%s\n' "$patch" | grep '^+' \
  | grep -oE 'export (default )?(async )?(function|const|let|class|type|interface|enum) [A-Za-z_][A-Za-z0-9_]*' \
  | awk '{print $NF}' | sort -u)
echo
echo "## Newly exported names — files that use each, outside its own; an empty line means none found"
if [ -z "$names" ]; then
  echo "(none — reads ES-module export syntax only; in other languages, not checked)"
else
  # Every word after an "export", as a pair with its file: a file that exports the name is not a user of it.
  git grep -E 'export .' -- "$root" 2>/dev/null | awk '
    { file = $0; sub(/:.*/, "", file); rest = substr($0, length(file) + 2); rest = substr(rest, index(rest, "export ") + 7) }
    { n = split(rest, w, /[^A-Za-z0-9_]+/); for (i = 1; i <= n; i++) if (w[i] != "") print w[i] "\t" file }' \
    | sort -u > "$tmp/exports"
  printf '%s\n' "$names" | users_of "$tmp/exports"
fi

echo
echo "## Normally changes alongside these files, and did not this time (history of the first ten changed files)"
if [ "$n" -gt 40 ]; then
  echo "(skipped: $n files changed, over 40)"
else
  printf '%s\n' "$changed" | head -10 | while read -r f; do
    [ -z "$f" ] && continue
    git log --full-diff --name-only --format= -n 15 "$fp" -- "$f"
  done | grep . | grep -vxF -f <(printf '%s\n' "$changed") | sort | uniq -c | sort -rn | head -15
fi

echo
echo "## Decisions in the code — added comments that state a choice"
printf '%s\n' "$patch" | awk '
  /^\+\+\+ / { file = substr($0, 7) }
  /^\+[^+]/ && tolower($0) ~ /(\/\/|#|--|\/?\*|<!--).*(deliberate|on purpose|intentional|by design|never|always|instead of|rather than|stays|keeps|must not|so that|so we|we accept|as entered|on the assumption|by choice|we want|we chose)/ \
    { print file ": " substr($0, 2) }' | head -150
