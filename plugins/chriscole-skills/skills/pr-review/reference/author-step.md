# Taking an author's step

The user named the number of a finding no fixer can cure. Take the action in the main session, and mark
the finding `fixed`. An action that fails leaves its state as it was, with the reason.

**The PR's text** → `gh pr edit`. The tree is unchanged, so nothing is left to prove.

**The base:**

```bash
git fetch <the remote that hosts the PR's base> <baseRefName>
git merge FETCH_HEAD
```

- The merge is a commit of its own, before the round's fixes.
- **"Already up to date"** when `HEAD` is ahead of the pushed head → the merge is already here and only
  needs the push: `fixed`. When `HEAD` is the pushed head → the action failed.
- Once the merge is `fixed`, the round runs L3 to L7, even with nothing `open`.
- Where L5 and verify's V2 diff a range that holds the merge, use `git log -p --first-parent
  --remerge-diff <range>`: it shows how the conflict was resolved and leaves out what the base brought.
- An author's line the merge itself rewrote is the merge's: L3 holds no fix for it. For a file the base
  renamed, give `authors-lines.sh` the old path too.
- A failure that no fixer group causes is the merge's: it stays `open`, and the merge stays in.
