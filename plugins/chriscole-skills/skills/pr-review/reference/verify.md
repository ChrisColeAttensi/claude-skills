# Loop step L7 — verify the PR as it now stands

Each fix was checked alone. The PR the user ships is all of them at once, and that is where it
breaks: fix A passes, fix B passes, and together they stop the feature working. **Green describes
the tree you hand over.** So the last thing before a verdict is one pass over the final commit, and
nothing is green until it passes.

Skip this step when nothing was committed and no base merge was marked `fixed`.

**Verify the tree, not the transcript.** Everything runs at one SHA, `<final>`, on a clean tree.
Results from before it — a fixer's GREEN, a round's machine run — came from a different tree.

```bash
git status --porcelain        # must be empty
git rev-parse HEAD            # <final>
```

A loop that stopped can leave uncommitted hunks behind: `git stash push -u` them first, and
`git stash pop` after. `<start>` is the SHA before the first fix — the loop's preflight (L0)
records it.

**Spend it in order of cost**: V1, then V2, then V3, each once the one before it is green. V1 is a shell run; V2
and V3 are agents and run only when they can find something V1 cannot. A failure in one changes the tree that
the next would read or drive.

**A check that is still running has not passed.** Say verify passed, and push, only when the last one is back.

## V1. The machine, whole

The repo's full build, full suite and analyzers, filtered exactly as step 2 does — never a fixer's
narrowed command.

**Already run on this exact tree** → reuse it. When the ledger's last `machine green at tree <id>`
equals `bash <skill dir>/scripts/tree-id.sh <final>`, L3 ran this whole check on the tree you are
verifying: check its recorded totals and fix-test lines below instead of running it again, and say
`V1 (reused from L3)` in the facts row. A fix test with no recorded line is checked by running it
alone. Any other id — a file left out of the commit, a fix reverted after L3, a
later round — runs it fresh.

Then check two things in the output:

- **Every fix's regression test ran and passed**, for the fixes that have one. They are in the suite, so this costs nothing
  extra; it catches a later fix quietly undoing an earlier one. A fix test that did not run at all
  is a failure — the suite does not pick it up, and nothing guards that fix.
- **Nothing is red.** Step 2 reported every failure as a finding, so none should be left.

Only when something is red: tell whether the fixes caused it. When step 2 has the local result in
`<scratch>/pr-<n>-baseline.txt`, compare. When step 2 took CI's word, run the failing tests alone at
`<start>` — not the whole suite. Passed at `<start>`, fails now → a fix broke it, or a
base merged since did (**No round left** tells them apart). That is the headline failure of this step.
Red at the baseline or at `<start>` too → the fixes did not cause it: it is an open finding the
ledger already holds, reported under **Change before merge**, and it does not fail verify — but the
verdict stays **Request changes** while it is red.

A test that fails once and passes on one rerun is flaky: name it in the report, it does not fail
the step. Twice is not flaky.

## V2. The fixes, read together

One `pr-review-finder` over the cumulative fix diff, `<start>..<final>`. Never inline — the session
that made the fixes is the worst judge of them. Runs only when the fixes have a way to collide that
nobody has read: **two or more rounds committed**, on the first verify only. One round's fixes
were re-reviewed together in L4; a round started by a verify failure is re-reviewed there too.

Write the diff to `<scratch>/pr-<n>-fixes.diff`. The prompt is short on purpose — the fixes are
small, and step 5's full paste would cost more than the reading:

> Read `<scratch>/pr-<n>-fixes.diff`, in `<repo path>`. It is not the PR; it is the fixes a review
> applied to it. The PR itself is `<PR base>..<start>` — context, not target.
>
> Two questions only:
> 1. **Does the PR still do what its Stated intent says?** A fix that removes a finding by stopping
>    the feature from running is the defect to find. Trace the stated behaviour through the fixed
>    code, end to end.
> 2. **Do the fixes break each other?** Two fixes on one path, a contract one changes and another
>    relies on, a guard one adds and another assumes absent.
>
> **Stated intent, verbatim:** <the round-1 block, whole>
> **Decisions in the code, for these files:** <the 4b entries, or "none">
> **Callers of these files:** <the usage map lines for them>
> **Fixes:** `<id> · path:line · <title> · <the fix's one-sentence change>`, one per line
> **Counterpart:** <only when a fix crossed the boundary — `<path>`, `<version>`, the fixer's citation>
> **Severity — the level to propose for each finding:** <SKILL.md's Severity block, whole>
>
> Return the schema from your instructions and nothing else.

Each candidate goes to one `pr-review-verifier`, all in one message, as step 6, with L4's question about
`<start>` — at most the four of highest consequence; a focused read of a small diff that returns more is guessing. Confirmed with
a `REPRO`, and through 7a, it goes by where it came from, by the same two rules as an `ALSO WRONG` under V3. One
that is only Noted has its line added to the waiting file, as SKILL.md 7c says.

## V3. The premise, in the app

Only when a live check was approved, and in one pass — at `<final>`, not per fix and not per round. One
`pr-review-live-checker` gets `<scratch>`, the **premise** from [live-check.md](./live-check.md) step 0 and every
fixed finding the app can show, in one list: one app, one login, one driver. Reuse the running app; it has to run
`<final>`, so rebuild it when it runs from a build of its own, and restart it when a fix touched how it starts. Once
V3 has run whole, a later one repeats only the points that the new round's files can change, always in the agent.
For each fixed finding, have it also take the step back and repeat it: the pointer leaves, the dialog closes, the
switch goes off and on again.

Premise no longer holds, or a fixed finding that Blocks reproduces → a verify failure. A `picked` finding that
reproduces goes back to `noted` or `adjacent`, with what was seen. Its commit stays: the report
names it, says the fix did not work, and loop.md L8's question offers to revert it, as under **No round left**.

**A premise point that failed, or a fixed finding that reproduced, stays so when you think the check itself is
wrong**, until the checker repeats it without the part you suspect and it passes. For a fixed finding, the
same repeat also has to fail without the fix: once no other agent is reading the tree, take its commit out as
**No round left** does, restart the app on that code, have the checker repeat it, then reset and restart. The
report gives the first failure, the suspected part and the repeat. A variant of a fixed finding that fails is
`ALSO WRONG`, whatever heading it came back under.

What comes back under `ALSO WRONG` goes to a skeptic, as a V2 candidate does. Confirmed, it depends on where it
came from:

- **A fix brought it**: it does not happen at `<start>`. It Blocks → a verify failure. Only Noted → the
  state loop.md L1 gives it, and still `brought` at L8, its question offers to revert that commit. 7b never drops it: a
  sentence in the PR that names this exact behaviour sends it to **Decided for you**, with the sentence quoted.
- **It was there at `<start>`** → nothing to revert. 7b and 7c as usual: one this PR owns that Blocks is
  `open`, for L2 or, with no round left, **Change before merge**. An older one is `adjacent`.

## Green, or not

**Passes** when, at `<final>`: V1 is green with every fix test in it (flakes named), and V2 and V3
found nothing that Blocks — or had no reason to run. Only then is the verdict **✅ Approve**, and only then is
anything pushed. Facts row: `🔬 verify **passed** at <final short sha>`, with what ran — `V1`,
`V1 V2`, `V1 V2 V3`. One that ran at an earlier commit names it: `V2 at <sha>`.

**Fails** → nothing is pushed, the verdict is not Approve, and every failure is reported like any
finding, effect first, so the user sees what the fix broke. Then:

- **Rounds left**, a repair round (loop.md) included — each failure becomes a finding, `V<k>-1`, `V<k>-2`, …, `open`, its failing line
  or the skeptic's `REPRO` as its Repro. A V1 failure is its own red, as loop L3 says. Back to loop
  L2; the round cap still holds.
- **No round left**, or the loop stopped. See below.

## No round left

Each fixer group is its own commit (L5), so find the cause with the failing check alone:
`git revert --no-commit <group sha>`, rerun it, `git reset --hard <final>`; one group at a time,
newest first. The group whose removal turns it green is the cause. Do this for each failing check
the fixes caused, not only the first.

**Report only — revert nothing the user has not seen.** Each cause goes in the report under
**Change before merge**, naming its commit and what it broke; the failure is `open` in the ledger. The
verdict says the loop's own commits broke something, and loop.md L8's question asks whether to
revert them, keep them, or run one more round. On a revert, `git revert <group sha>` — a new commit, so
nothing is lost — mark the findings `↳ fix reverted: <what it broke>`, and rerun **V1 only** on the new `<final>`: removing a
fix cannot create what V2 or V3 look for. No single group is the cause → when the range
holds a base merge, take every group out together and rerun: still red → the failure is the merge's, as
[author-step.md](./author-step.md) says, and no fix is offered for revert. Otherwise the fixes interact; see failure-modes.

A loop that stopped with something that Blocks left is not green, even when its tree is no worse than
`<start>`: the verdict is **Request changes**, naming what is left.

Never push a tree that failed verify, and never call it green. A reverted fix and an honest
**Request changes** costs an afternoon; a broken main costs a week.

## Pushed

CI runs on a machine this review did not, and it gets the last word. Start it in the background, and go on to the
report without it. When it ends, it starts a turn of its own:

```bash
bash <skill dir>/scripts/watch-ci.sh <n>
```

Stop the watch of an earlier push first. Keep to the script: `gh pr checks --watch` can end green before the test runs
have started. Its last line decides:

- **passed** → CI is green. Say which workflows it names as not run, unless the repo skips them for these files.
- **failed** → red.
- **can't tell** → the verdict keeps "verify passed locally", and says why CI isn't known. Runs still open → start the
  watch once more.
- **no checks ran** → leave CI out of the verdict.

Until it returns, an Approve reads `✅ Approve — verify passed locally; CI pending on <sha>`. Red
CI is a verify failure, handled as above, and the verdict is restated in one line, with what is still open of
report.md's **Your call** under it.

`gh pr view <n> --json mergeable` answers for the pushed head, so ask it again now, and repeat while it says
`UNKNOWN`. A `CONFLICTING` that the ledger doesn't hold yet is handled like red CI, except that its
finding goes in as `author-step`, for L8's question to offer.
