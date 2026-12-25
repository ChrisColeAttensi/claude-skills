# Taking an author's step

The user named the number of a finding no fixer can cure. Take the action in the main session, and mark
the finding `fixed`. An action that fails leaves its state as it was, with the reason.

**The PR's text** → `gh pr edit`. The tree is unchanged, so nothing is left to prove.

**The base**, by a merge, unless the PR is in a stack (below):

```bash
git fetch <the remote that hosts the PR's base> <baseRefName>
git merge FETCH_HEAD
```

- The merge is a commit of its own, before the round's fixes.
- **"Already up to date"** when `HEAD` is ahead of the pushed head → the merge is already here and only
  needs the push: `fixed`. When `HEAD` is the pushed head → the action failed.
- Once the merge is `fixed`, the round runs L3 to L7, even with nothing `open`.
- L4 reads the merge too, beside the fixes. Give its finders `git log -p --first-parent --remerge-diff <range>`, from
  the commit before the merge: it shows how the conflict was resolved and leaves out what the base brought. Use it
  for verify's V2 as well, when its range holds the merge.
- An author's line the merge itself rewrote is the merge's: L3 holds no fix for it. For a file the base
  renamed, give `authors-lines.sh` the old path too.
- A failure that no fixer group causes is the merge's: it stays `open`, and the merge stays in.

**In a stack, by a rebase.** The PR is in one when its base is another open PR's branch, or when
`gh pr list --base "$(git branch --show-current)"` lists a PR on top of it. A merge commit there is in the way of
the stack's next rebase. Name the PRs above it when you offer this, and say that it needs a force push of each. A yes
to that offer covers those pushes, with `--force-with-lease`. A yes to pushing alone doesn't. Use the repo's stack
tool (`gh stack`), or `git rebase`.

- **Before the review** → rebase this branch: the review reads the result.
- **With the loop's commits on the branch** → do the merge above first, and let its round verify it. Then
  rebase, which leaves the merge commit out. The same id from `tree-id.sh` as the verified merge means that the proof
  still holds; another id → run verify again. The loop's commits and `<start>` have new ids now: write them in the
  ledger, and give the commits' in the report.
- **The PRs above it** come last: rebase and push them after this branch's final push, if the yes was to that too.
  Otherwise say in the report that they are behind.
