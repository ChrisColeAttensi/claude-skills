# The fix loop

Every code fix in this skill goes through this file: rounds of fix, prove, re-review and commit (L2 to
L6), then one **verify** of the whole PR (L7). Only verify makes it green. The main session runs every
step and fan-out; fixing and proving go to agents, since whoever wrote a fix is the worst judge of it.

**The round cap.** Fix once: **1**. Fix until green (`/pr-review loop`, or chosen at step 8): **4**. Two kinds of
round come on top of it:

- one **repair round**: L2 to L6 once more, only for what the loop's own fixes brought (`brought`, L1), when that turns
  up in the last round or in verify. The user should not get a commit back with a new fault in it;
- one for an **answer that came while a round ran**, for what it names.

**No round follows** once the cap is reached and none on top of it is due, or once a finding that is not `picked` has
failed two attempts; for a `picked` one, when it has failed two itself. In the last round, go by that until one on
top turns out to be due. Steps below name what changes then.

**The user says to stop looking** ("just fix what's open") → from then on leave out L4's finders and
verify's V2. Every other check stays, the skeptic for each `candidate` too. What was left out goes under **Not checked** (report.md, **Where it stands**).

## The author's lines

A line from a commit in `<PR base>..<start>` is the **author's**: a decision the PR made. `<PR base>` is as
SKILL.md step 1 defines it, in every round. A `^` line predates the PR; one after `<start>` is the loop's
own. A fix that removes or rewrites an author's line is **held**, unless the line is **covered**.

**Three checks find them**, and any one is enough: the fixer's `REVERSES` (L2), `authors-lines.sh`
on the uncommitted fixes (L3), and a skeptic or finder in L3 or L4 naming a decision the fix undoes.

**Covered** — only these four:

- the finding's own `Where` line, when what the finding says is wrong is that line's text: a false
  sentence, a wrong value;
- a line the finding's **Decided** line names, or, for a **Step back** redesign, any line of the code it replaces;
- a carrier edit: the author's line survives word for word, with a trailing comma for an added
  argument, or moved unchanged into a variable;
- a test line changed only to add a case, or to strengthen the test the finding calls weak: every input and
  assertion it had still holds.

A line the decision only seems to imply is a new choice, so it is held. Covered lines still go into the L3
skeptic's prompt, each marked with what covers it. A rewrite already ruled covered, or decided to stand, is
not raised again.

**Held** — waiting for a decision. A fix not committed yet leaves the tree: `hold.sh out
<scratch>/<id>.held.patch <FILES and TEST>`. When its files hold another finding's hunks, only its own go
into that patch (**own hunks only**, below); when they can't be told apart, hold the whole group. A fix L4
holds stays in until the answer. A held fix goes to L2b with "keep the author's line" as one option and the
fix as the other. Go by what the `DECISION` keeps, not by `CHANGE` alone:

- **the fix stands** → the lines the decision names are now covered, and quoted in the **Decided** line so
  they stay so. A fix still in the tree is `fixed`. One held out of it goes back with `hold.sh in` next
  round, and through L3 again.
- **the author's line stays** → the fix stays out. One still in the tree comes out now, **own hunks only**; a
  committed one, in a commit of its own. `CHANGE: needed` → `open`, with "keep the author's line" in its
  **Decided** line. `CHANGE: none` → `ruled-fine`. Other findings held with it go back to `open`, with no
  attempt counted.
- **escalated** → the author's line stays, as above, until the user answers.

## Taking a fix out

A fix that failed leaves the tree, so L5 never commits it and the next fixer starts from the defect:
`hold.sh drop <FILES and TEST>`. The fixer returned no files or test → nothing to take out, and no call:
given none, the script acts on the whole tree.

**Its files hold another finding's hunks, and a round follows** → revert nothing. Those files stay out of
this round's commit, and **Last attempt failed because** says the old edit is still there, to be undone
before the new test is run. A fixed finding in those files stays `fixed`, and its commit is the round
that commits the file.

**Own hunks only** — when no round follows, or where a step says so. `git add -- <files>`, undo the finding's
change and take its test out by hand, save `git diff -R -- <files>` as its patch (`hold.sh in` puts it back),
and `git reset -q -- <files>`. A committed fix: undo it by hand, and commit that. Run the machine checks on
what is left, so the good fix beside it is committed now, unless the file still holds an `open` finding's
hunks. The changes can't be told apart, or the checks fail without them → take the whole group out, with
`hold.sh drop`, or `git revert <sha>` when it is committed. Its findings go back to `open`, or, when no round
follows, a `picked` one to `noted` or `adjacent`. A held one takes the state its decision gives.

**What came `from` a fix goes with it**: `dropped`, once the fix is out, by hand or by revert, unless it still
happens without that fix. Another of the loop's fixes can cause it too, and it is `from` that one then. One that
Blocks is `dropped` only after a skeptic has checked that.

### L0. Preflight

Under `/pr-review loop` it already ran at step 1: go to L1. Chosen at step 8: read
[loop-preflight.md](./loop-preflight.md) and run its checks, then L1.

**Scripts.** `<skill dir>` is the base directory the skill was loaded from. Four scripts do the
loop's git work, from the repo root:

- `bash <skill dir>/scripts/hold.sh out <patch> <files…>` saves the files' changes to `<patch>` and
  takes them out of the tree, new files included. `hold.sh in <patch>` puts them back and fails loudly
  if they do not re-apply. `hold.sh drop <files…>` takes them out and keeps nothing.
- `bash <skill dir>/scripts/authors-lines.sh <PR base> <start> -- <files…>` prints every author's line that
  the working tree removes or rewrites, with its blame. Nothing printed means none.
- `bash <skill dir>/scripts/tree-id.sh [<rev>]` prints the tree id of the working tree, new files
  included, or of `<rev>`. Equal ids are identical trees.
- `bash <skill dir>/scripts/fixer-tree.sh add <path>` makes a second working tree, with the uncommitted fixes
  copied in. `fixer-tree.sh back <path>` brings back what a fixer changed there and removes it.

### L1. Set up the ledger

**First tell the user where the PR stands**, unless 7d's full report is on screen: the verdict line, the titles
under **Change before merge**, any **Step back** entry, one line each, and how many are Noted. When nothing Blocks,
say that the PR can merge as it is, and that the rounds to come only fix Noted findings. Print it when this step's
deciders or L2's fixers are running, as the message that ends the turn: what they return starts the next one.

**Keep the review's intent brief, standards digest, usage map, Decisions in the code and counterpart.**
Every round reuses them.

**Keep a ledger** in `<scratch>/pr-<n>-loop.md`, one line per finding for the whole loop: `#<id> · path:line ·
<title> · <state> · attempts <k>`, with its **Decided** line when it has one. Ids are `R1-1`, `R1-2`, … and
never change. A finding that came out of a fix, whichever step found it, is marked `from <id>`: the finding
that fix was for. Mark it `brought` too when something that worked at `<start>` no longer does: the commit
that holds `<id>`'s fix brought it. A message or a hint that is wrong about something that failed at `<start>` too
is not `brought`. The loop repairs what it broke: a `brought` finding that is only Noted goes in as `open`, marked
`picked`, until the repair round has run. Each finding starts in the state its report section gives it:

- **Change before merge** → `open`: this is what the loop fixes. One that no fixer can cure, a merge
  conflict or a false claim in the PR's description, → `author-step`.
- **Decided for you** → `ruled-fine`. **Needs your decision** → `escalated`: nobody in the loop decides it.
- **Noted** → `noted`. **Worth its own PR** → `adjacent`. Both stay out, except the ones the user picked: those go
  in as `open`, marked `picked`. An older one that an earlier run listed is looked up again first, as SKILL.md 7c says. With a yes to preflight's question about Noted bugs, so does every `noted` finding
  from the first review that has not failed two attempts, where something goes wrong for whoever uses the product
  that didn't, or clearly less, at the `<PR base>`. One that is only a missing test, clumsy wording or a broken rule
  waits for a pick by number, and so does one that a later step turns up, unless it is `brought`.

Later steps add `held`, `fixed`, `stuck`, `dropped`, and `candidate`: claimed, with no skeptic's verdict yet.

**An `author-step`** skips L2, spends no attempts, and waits under **Change before merge** with the exact
action as its **Fix**: merge the base, or the sentence to change. A Noted one that no fixer can cure stays
`noted`, with its action. The user naming the number is the request to take it: read
[author-step.md](./author-step.md) and do it now, before L2.

**A `picked` finding never holds up the verdict.** One that is still unfixed when no round follows goes
back to `noted` or `adjacent` with the reason, and its fix comes out, **own hunks only**. So does the fix of one that
brought a fault that Blocks, when that fault is still there and no round follows. One that verify found waits for the
user's answer instead (verify.md **No round left**).

**A Step back redesign the user picked** goes in as `open`, marked `picked`, with its *ask* as the **Fix**. They have
decided to do it, so its decider settles only the shape. The `open` findings it replaces join its fixer's group, and
their Repros are its Repro. With none, it has no claim of its own: the tests that guard the concept stay green, and its
skeptic's claim is that the faults the found log lists under the concept can still happen. When it fails, it is a **Step
back** entry again, with its answer taken out of the found log.

**Settle the shape before L2**, also in a round that L8's question starts, so that round can fix it. Run
[decide.md](./decide.md) on an `open` finding, and apply the answer as L2b does, when any of these holds:

- its **Fix** names more than one shape, or it is a **Step back** redesign, and it has no **Decided** line;
- it has no **Decided** line, and its **Fix** lists by hand the cases it covers, or it shares its concept (SKILL.md
  **The PR's logs**) with two or more other `open` findings that have none. Ask one question for the whole group:
  which one rule would make them all impossible? The answer is the **Decided** line of each;
- its **Fix** removes or rewrites an author's line that is not covered. Blame the lines it would change:
  `git blame -s -l <PR base>..HEAD -L <line>,+<count> -- <file>`. The options are "keep the author's line"
  and the fix. When the fix stands, quote those lines in its **Decided** line, which covers them. A choice
  already made stands: quote the lines, ask nothing.

**Nothing `open`, and no base merge just marked `fixed`** → skip to L8. The PR is **already green** when its
build and tests are, and no `escalated` or `author-step` finding Blocks.

### L2. Fix

**Group the open findings by the files their fixes touch**: where the fault is, and every file the **Fix** or
**Decided** line needs changed. Findings that share a file or test file, or a file and its direct caller, are
one group. Two fixers never hold the same file: nothing stops one overwriting the other. A finding whose
**Decided** line says to add a test harness also owns the manifest, lockfile, solution and config files the
harness needs: name them in its file set.

Spawn one `pr-review-fixer` per group, **all in a single message**, to work in this tree.

**When two groups' checks build into the same output**, the second would compile the first's half-written edit,
so it waits for the first. When waiting costs more than one more install and cold build, give it a tree of its
own instead: `fixer-tree.sh add` on a path outside the repo before any fixer starts, that path as its
`<repo path>`, and `fixer-tree.sh back` once every fixer has returned. When `back` fails, the groups
overlapped: run that group's fixer again in this tree.

> Fix these confirmed defects in `<repo path>`, test first: for each one that breaks a claim, write a test from its Repro, run it and see it fail for the finding's reason, then make the smallest change that turns it green. Your files: `<paths>`, plus their test files. Touch nothing else.
>
> **Finding <id>:** <title>
> `path:line`
> - **What happens** — <copied from the report>
> - **Why** — <copied>
> - **Repro** — <copied>
> - **Fix** — <copied>
> - **Decided** — <copied, when the finding has one>
>
> <next finding in the group…>
>
> **Checks for these files:**
> ```
> <the build and test commands step 2 found, narrowed to these files' project or module>
> ```
>
> **Existing tests for these files:** `<test paths, or "none — nearest tests for this project: <path>">`
>
> **Standards digest for these files:**
> ```
> <the digest entries for these paths>
> ```
>
> **Stated intent — verbatim, so the fix does not undo a decision the author made:**
> ```
> <the Stated intent block, whole>
> ```
>
> **Decisions in the code — comments this PR added in these files that state a choice. Fix inside them; reversing one is `needs-decision`:**
> ```
> <the 4b entries for these paths, or "none">
> ```
>
> **Counterpart — the other system's source, read-only:** `<path>`, version `<branch or tag>`; look in <where to look>. Omit when the review had none.
>
> **Who wrote what:** the PR starts after `<PR base>`; the loop's own commits start after `<start>`. A line from a commit in `<PR base>..<start>` is the author's; one from after `<start>` is the loop's.
>
> Return the schema from your instructions and nothing else.

Copy the finding's bullets, do not re-summarise them; a `picked` Noted one has its Repro and Fix in
the waiting file or the noted log. On a second attempt, add why the first one failed under the finding, as **Last attempt
failed because:** — the skeptic's `REPRO` against the fixed code, the red check that passed, or the
failing check line.

**Apply the returns:**

- `needs-decision` → L2b, with the fixer's `OPTIONS`.
- `failed` → one attempt; back to L2 next round.
- `fixed`, with `RED` and `GREEN` filled in → L3.
- `fixed`, with `RED: none — no claim` → check the change. It leaves behaviour as it was (copy, layout,
  styling, a label, docs, a rule breach cured, or a redesign) → L3, where the skeptic is the whole proof. It
  changes what the code does → `failed`: "the change has a claim, and no test".
- `fixed`, with any other `RED: none` → L3 without the red check, and `no test` in the ledger and the
  report.
- `fixed`, with a test but no `RED` line → `failed`: "the test was never seen to fail".

Then two more fields of a `fixed` one:

- **`REVERSES`** lists a line that is not covered → held.
- **`COUNTERPART: not checked`** on a fix that crosses a boundary → `failed`, "the other system's handling
  was not read", when the review had a counterpart. When it had none, carry `counterpart unchecked` into
  the ledger and the report.

**Take every `failed` fix out before L3**, whichever rule failed it.

### L2b. Decide

Only when something waits on a choice: a fixer returned `needs-decision`, a fix is **held**, an L3 skeptic
left a fix unsettled, or there is a chain (L4). The first two, when they come from this round's fixers, run
now, with every fixer back and the tree quiet. What L3 raises runs in the next round's L2b, or, when no round
follows, before L5 commits. What L4 raises, and any chain, runs right after L4, before L5 commits, in every round.

Spawn one `pr-review-decider` per question, **all in a single message**, with
[decide.md](./decide.md)'s prompt: the question is the fixer's `NOTE`, the competing shapes are its
`OPTIONS`, and the intent brief, digest and overrides log are the review's. Apply what comes back:

- **decided, `CHANGE: needed`** → `open`, with the decision as its **Decided** line, for the next round.
  Asking **does not count as an attempt**.
- **decided, `CHANGE: none`** → `ruled-fine`, when it passes decide.md's check of what it costs.
- **settled confirmed** → `open`, with the decider's `REPRO`. **Settled refuted** → `dropped`, with the
  evidence in the discarded file.
- **escalate** → `escalated`, once it clears the bar as decide.md says. The loop goes on without it.

A held fix goes by **The author's lines** instead, and a chain that is taken out or replaced by L4. A fix L3 left
unsettled goes by what the answer keeps: settled refuted, or a `DECISION` that keeps the fix → `fixed`, with
any decision as its **Decided** line. Any other answer takes its state from the list, and the fix comes out,
**own hunks only**; **settled confirmed** counts as an attempt.

A finding a fixer sends back to L2b a second time, after it already had a decision, is `stuck`. When no
round follows, a decision that needs one to apply (`CHANGE: needed`, or a fix held out of the tree that
stands) leaves the finding `open`, with its **Decided** line, for the report.

### L3. Prove

**Red check first**, to see that each test catches its defect:

```bash
bash <skill dir>/scripts/hold.sh out <scratch>/<id>.fix.patch <the finding's non-test FILES>
<the fixer's RUN command> 2>&1 | tail -30   # must FAIL, for the finding's reason
bash <skill dir>/scripts/hold.sh in <scratch>/<id>.fix.patch
<the fixer's RUN command> 2>&1 | tail -30   # must PASS
```

One finding at a time. When its non-test files hold another finding's hunks, take the whole group's
non-test files out together, and expect every one of the group's tests to fail. `hold.sh in` failing is
failure-modes' "patch does not re-apply": stop.

- **Fails without the fix for the finding's reason, passes with it** → proved. On to the next check.
- **Passes without the fix, or fails for another reason** (a missing import, a broken setup) → the test
  proves nothing. Take the fix out, one attempt, back to `open`, with that as the reason.
- **Can't compile without the fix**, since it names something the fix added, or passes because another uncommitted
  fix went out with it → take out by hand only the line that stops the Repro, see the test fail for the finding's
  reason, and put the line back. `tree-id.sh` has to print the same id before and after.

**A finding that is itself a missing or weak test** has only tests in `FILES`. Skip `hold.sh` for it: given
no files, it acts on the whole tree. Make the fixer's `BREAK` edit, run the test, and undo the edit: it must
fail with the edit in place, and pass without it.

**Then the author's lines**, whatever the fixer's `REVERSES` said. For each fixed finding, `authors-lines.sh
<PR base> <start> -- <the finding's FILES and TEST>`: compared with `<start>`, it also sees a line that an earlier
round rewrote or put back. A line it prints is held unless covered.

**Then the machine**: the repo's build and full test suite, filtered, as step 2 does. It catches a fix in
one group breaking another. When it is green, record in the ledger `machine green at tree
$(bash <skill dir>/scripts/tree-id.sh)`, its filtered totals, and for each fixed finding's `TEST` the line
from that run showing it passed (grep its name from the runner's verbose or list output). Verify reuses
this when nothing has changed since.

A failure is a finding of its own. It needs no skeptic, its failing line is its `Repro`, and the failing
test is already its red. Never commit a red tree: the failure joins the next round's fixes, so go straight
back to L2 with it.

**When no round follows**, find the group whose fix turns it red instead: take groups out with `hold.sh
out`, one at a time, and put each back with `hold.sh in` before the next. In a group that mixes `picked`
findings with others, take the `picked` hunks out first and rerun.

- **Green again with only `picked` hunks out** → those findings go back to `noted` or `adjacent`, with the
  broken test as the reason. The failure is `dropped`: it left with them.
- **Otherwise** → the whole group stays out, its findings go back to `open`, and the failure is
  reported under **Change before merge**.

Then rerun the machine checks on the tree that remains, and record that run.

**Then one skeptic per fixed finding**, a `pr-review-verifier` with the claim as it was, all in a single
message, and L4's finders in that message too. All of them only read: change nothing in the tree until the last one
is back.

> Try to refute this claim about `<repo path>`, as the code stands in the working tree now.
>
> **Claim:** <the original defect sentence>
> **Consequence claimed:** <what breaks and when>
> **Where:** `<path>:<line>`
> **The repro that confirmed it before:** <the original REPRO>
> **Rule:** <as in step 6's prompt, and omitted when that omits it>
>
> The code was changed to address this. The change:
> ```diff
> <git diff -- <the fixer's FILES>, for this finding's hunks, test included>
> ```
>
> **The regression test:** `<TEST>`, run with `<RUN>`. It failed without the change and passes with it. Judge whether it actually exercises the claim — a test that asserts something next to the fault proves nothing. *Or, for a fix with no claim:* none, since it changes only <what the fixer's `RED` names>. Judge the change itself. *Or, for a finding that is a missing or weak test:* `<TEST>` is the fix. It fails with `<BREAK>` in place and passes without it.
>
> **Lines this PR wrote that the change removes or rewrites:** <the author's-lines check above, each with what it said and, when covered, what covers it: "the finding's own line", "named in Decided", "replaced by the redesign", or "carrier edit" — or "none">
> **Decided:** <the finding's Decided line, copied — or "none">
> **Stated intent and Decisions in the code:** <the review's blocks for these files>
> **Counterpart:** `<path>`, version `<branch or tag>`; the fixer cited `<COUNTERPART>`. Omit when the review had none.
>
> Three questions. Does the repro still reach the fault? What worked before the change, on the other routes through these lines, and no longer does? And does the change undo anything the author decided — a line above, the stated intent, a comment? Name what you find for the last two in `CORRECTION`, whatever the verdict.
>
> Run the repro against the code as it is now. **Refuted** means the repro no longer reaches the fault — then `WHY` names the line in the change that stops it. Refuted for any other reason (unreachable, already handled elsewhere) is a different answer: say so in `CORRECTION`.

Apply the verdicts:

- **refuted, with `WHY` naming a line in the change** → `fixed`, unless `CORRECTION` names a decision
  the change undoes: then held.
- **refuted for another reason** → `fixed` too, but the finding was wrong or the fix incidental. Log the
  `CORRECTION` in the discarded file, so the next round's finders look at that code fresh.
- **refuted, and `CORRECTION` gives another trigger, or a fault the change brings** → the finding goes by the
  lines above. What `CORRECTION` gives is a new finding, `from` this one. When the skeptic ran it with and
  without the change, it is confirmed. Otherwise it goes into the ledger as `candidate`, and gets a skeptic with
  L4's. When this one is held, it goes into the L2b question instead: a fix that goes back in meets a skeptic
  again.
- **confirmed** → the repro in the prompt still reaches the fault: the fix did not take. Take it out,
  one attempt, back to `open`. **Last attempt failed because** says the old test passed while the fault
  remained, so the next test is written from the skeptic's `REPRO`.
- **unsettled** → `open`, and to L2b with what would settle it.

A live check was approved → L7 drives the app, once. A finding that reproduces there is not fixed,
whatever the skeptic said.

### L4. Re-review the round

A fix is new code, so run SKILL.md steps 1 to 7 on **this round's fixes** before they are committed: the working
tree against `<round-k-base>`, which is `git rev-parse HEAD` as the round's first fixer starts. Nothing `fixed` this
round → skip L4, and say so. These parts differ:

- **Always in an agent.** Where step 1 would have you read the diff yourself, spawn one `pr-review-finder`: the
  session that made the fixes is the worst judge of them. Only a round that changed nothing but comments or docs
  goes without, since L3's skeptics read all of it. Once the finder has returned, write
  `round <k>: re-reviewed by <agent id>` in the ledger.
- **The diff includes new files**: `git add -N` them, use `git diff <round-k-base>` for each `...HEAD` diff, then
  `git reset -q`. Name in every prompt the `open` findings whose old edits are still in a file: those get undone,
  so nothing is raised on them.
- **Add to every finder's prompt**: "These are fixes that a review applied to the PR. Look first for what worked
  before them and no longer does, and for a behaviour the PR states that a fix stops from running."
- **Add**, as **In the ledger**: every ledger entry for its files, with its state (`fixed` for one that is with L3's
  skeptics now), and this: "The loop already has these, so this goes before the rule for **Already raised**: report
  one again only when it is marked `fixed` or `dropped` and still happens, or marked `noted`, `adjacent` or `picked`
  and this diff makes it Block."
- **Reuse what L1 kept** instead of rebuilding it in steps 3 to 4b.
- **Skip steps 2 and 6b.** L7 drives the app. L3 ran the machine on this tree, and
  `<scratch>/pr-<n>-baseline.txt` stays the first review's, for verify to compare against.
- **Step 6 applies whole**: each new finding, and each `candidate` from L3, gets a skeptic of its own. Add to its
  prompt: "If confirmed, say in `CORRECTION` whether it also happens at `<start>`." That settles `brought`. One that
  stays unsettled and would only be Noted is `dropped`.
- **Append to `<scratch>/pr-<n>-discarded.md`**, under a `Round <k>` heading.
- **Print no 7d report**, and leave the found log to L8. Findings go to the ledger, and L6 prints one line.

New confirmed findings get new ids (`R2-1`, …) and a concept (SKILL.md **The PR's logs**), and go into the ledger:
the ones that Block as `open` or `author-step`, the rest as `noted`, unless L1 makes them `open`. One the ledger
already holds is new only when every entry for it is `fixed` or `dropped`, and then it is `from` the latest `fixed`
one. Otherwise it keeps its id and its state, except that a `noted`, `adjacent` or `picked` one that now Blocks
becomes `open` or `author-step`, without the `picked` mark, and `from` the finding whose fix did that.

**A chain** is a new `open` finding, `from` one that is itself `from` another. So are three or more new `open`
findings of one round under the same concept, together with the fixes they are `from`. When a round follows, it goes
to L2b before any fixer gets it, as one question, with every **Decided** line in the chain and these options: a
different shape, a narrower one, one simpler rule that replaces the chain's fixes and decisions, keeping the fault
when it is only Noted, or taking every fix in the chain out.

- **A simpler rule** → the new finding stays `open`. Its **Decided** line names the fixes the rule takes out, and any
  of their tests that assert a replaced decision. The fixer changes those tests, and each still runs its finding's
  Repro. The earlier findings stay `fixed`: their tests show that the rule stops them too. In the report and in V2's
  list, the rule's commit, change and **Decided** line replace theirs.
- **The fixes come out**, **own hunks only** → each finding that isn't `from` a fix is `stuck`, and takes over the Repros
  of those `from` its fix, and why each fix failed. Those are `dropped`.

### L5. Commit the round

**One commit per fixer group**, the fix and its test together, so verify can take one group's fix out by
its commit:

```bash
git add <the group's FILES paths and TEST files from fixed findings>
git commit -m "fix(review): <the group's short titles>"
```

Leave out any file that also holds an `open` finding's hunks, and the other files of each `fixed` finding in
it. A new finding `from` a fix has no hunks yet, so it keeps nothing out. Before adding,
`git status --porcelain` — not `git diff --stat`, which misses new files — must show only what you are about
to add, plus the files you are leaving out on purpose.

Follow the repo's commit convention when it has one (`git log --format=%s -15` shows it). Nothing that can be
committed → say so, and go on.

### L6. Converged, stuck, or another round

**An answer that came while the round ran** goes into the ledger first, as L1 says.

**Converged**, and on to L7, when all of these hold:

- no `open`, `held` or `candidate` finding left, and none that Blocks is `escalated`, `stuck` or `author-step`;
- build and tests pass on the last commit;
- `noted` findings, however many, call for no round. When the yes to preflight's question about them came since,
  apply L1's rule first.

**Stop, not green**, when it has not converged and any of these holds:

- a finding that is not `picked` has failed **two** attempts since the last answer → `stuck`;
- the round cap has been reached, and no round on top is due: no answer waits, and the repair round has run or no
  `open` finding is `brought`;
- nothing is `open` or `held`, and a finding that Blocks is `escalated`, `stuck` or `author-step`.

A stop still goes through L7 when any round committed: the report must say whether those commits broke
anything.

Otherwise, back to L2 with the `open` findings. A `held` fix still waiting on a decision, or one L3 left
unsettled, skips the fixers and goes to that round's L2b.

Say one line per round as it ends, in the user's terms:
`Round 2: fixed 3 of 4, 1 new finding from the re-review, build green.`

### L7. Verify

Read [verify.md](./verify.md) and follow it, at the last round's commit, with `<start>` from L0 and what
L1 kept from the review. The fixed findings' `TEST` lines are what V1 looks for in the suite's output.

- **Passes** → **green**, when the loop converged. On to L8.
- **Fails, after a converged loop with rounds left**, or a repair round for what a fix brought → every failure goes
  into the ledger as `V<k>-<n>`, `open`, marked as L1 says, and the loop goes on from L2, with the rounds it has left.
- **Fails with no round left, or after a stop** → verify.md's **No round left** finds the cause and reports it.

Say one line when it ends: `Verify: build and 412 tests green, 6 fix tests green, fixes read
together — no regression.` or what failed.

### L8. Report, then deliver

Step 7d's report **for the whole PR as it now stands**: `<fixed-point>` → `HEAD` in the facts row. After
fixes, also `🔁 <k> rounds · <n> fixed in <c> commits` and `🔬 verify **passed** at <sha>`. Its sections, where the loop adds to them:

- **🔧 Fixed by the loop · <n>** — new: one bullet per fixed finding, its plain-language title, then:
  - `↳ <commit short sha> · <the fixer's CHANGE sentence>`
  - `↳ test: <TEST> · red → green`, or `↳ ⚠️ no test — <why>` when a claim went without one, or
    `↳ no test needed — <what the fixer's RED names>` when there was no claim
  - `↳ done: <PR text changed, or base merged at <sha>>` instead of those two, for an author's step
  - `↳ counterpart: <path:line> · <what it does with the new value>`, or `↳ ⚠️ counterpart not read`, when
    the fix crosses a boundary
  - `↳ changes the author's line: "<what it said>" · decided: <decision>`, or `· covered: <by what>`, for
    every author's line it rewrote except a carrier edit
  - `↳ decided: <decision> · basis: <basis> · still goes wrong: <COST>`, for every **Decided** line, so it can be
    overruled. Leave out a `COST` of none
  - `↳ live check: failed first, because of <the suspected part> · passed without it`, when verify.md V3 repeated
    it. A premise point gets the same line, under **Not checked**

  Above about 15 fixes, write one line per area instead, with its commits. The lines that carry a decision or a
  warning stay, each on its own.
- **🛠️ Change before merge** — everything still `open` or `author-step`, with its **Decided** line.
- **⚖️ Decided for you** — also every `ruled-fine` decision from L2b. One marked `brought` names the commit
  that brought it, and what worked before.
- **🤔 Needs your decision** — every `escalated` question, and every `stuck` finding with the reason each
  fix failed, in one line each.
- **📝 Noted** — every `noted` finding, from the first review and each round. One marked `brought` names
  the commit that brought it, and what worked before. A `picked` one that came back says why it was not fixed.

The verdict is **✅ Approve** only when nothing that Blocks is left — `open`, `escalated`, `stuck` or
`author-step` — and the tree is proved: verify passed at the commit being reported, or nothing was
committed and the PR is **already green** (L1). Otherwise **🛑 Request changes**, and the reason names what
is left, or what the fixes broke.

**Take every `fixed` or `dropped` finding's line out of the noted log and the waiting file**: if the fault
ever comes back, it is news. Do it again after the answer, and put back the line of one that is `noted` again.

**Before you print it**, so that it can say how these went:

1. **Push, if the user already said yes**, on their own branch, when verify passed, nothing that Blocks is left but an
   `author-step`, and item 2 below has nothing to ask. Search the ledger for `brought` to know: one that is neither
   `fixed` nor `dropped` holds the push. Then [deliver.md](./deliver.md)'s **Closing** push, description and record.
2. Write the ledger's last state into the discarded-reasoning file the footer points at, and again after
   the answer when it changed a state. Stop a live check's app, but keep its harness and scripts in `<scratch>`: an
   answer can start another round.
3. Move the lines still waiting into the noted log (SKILL.md **The PR's logs**), and add to this run's part of the
   found log what the loop confirmed since 7d, except `adjacent` and `dropped` findings, each with `· round <k>`.
   Mark each `ruled-fine` one `stays`, and each `escalated` one that Blocks `asked`. Do it again after the answer.
4. **After a push, start the CI watch, and print the report without its result.** Start it as verify.md **Pushed**
   says, in the background and awaited nowhere, a script included. CI can take longer than the whole last round, and
   the user is waiting for a report that is ready. Its end starts a turn of its own, for the
   **Where it stands** block alone.

**Then print it whole, and end the same message with report.md's Where it stands block.** Its choices are the ones
below that apply, in this order. None applies → ask nothing: do what **After the answer** says first, and end the turn
with the report. Of what is `open` now, the rounds an answer starts fix only what the answer names:

1. **Needs your decision** items — an answer that accepts the code as it is makes its item `ruled-fine`. The
   others become **Decided** lines, each item's `REPRO` from `<scratch>/pr-<n>-repros.md` becomes its Repro
   (a `stuck` finding keeps its own), and the loop runs again from L2, same ledger, two more rounds, every
   finding's attempts back at 0. One marked `not this PR's` first gets its place, as deliver.md says; only a
   fold goes to L2.
2. **A verify failure the loop caused** (verify.md's **No round left**), a `picked` fix that did not work in the
   app, or an `open`, `noted`, `ruled-fine`, `escalated` or `stuck` finding marked `brought` — revert the named
   commit, keep it, or one more round that fixes the fault, however many have run. Keeping it takes the mark off one
   that is `noted` or `ruled-fine`. A revert puts that commit's other findings back to `open`, or a `picked` one to
   `noted` or `adjacent`, before the verdict is restated. One of them marked `brought` is asked about the same way
   before any push. One more round runs from L2, same ledger, with the fault as `open`, marked `picked` unless it
   Blocks, and the user's answer in place of its **Decided** line.
3. **Step back** entries — the redesign here, or as work of its own, a smaller scope, a fix in the other system, or
   carry on with the design as it is. Here, it runs one more round, however many have run, as L1 says. The other
   three are work outside the loop, and so is what they would replace. Log the answer (SKILL.md **The PR's logs**).
4. **Anything else still `open`** — fix until green, from L2, same ledger, up to three more rounds.
5. **`author-step`** items — take any of the actions, by number, as L1 says. Taking in the base is one more
   round, however many have run. Read author-step.md before you offer it: in a stack it takes a force push.
6. **Noted** and **Worth its own PR** items — fix or fold any into this branch, by number as deliver.md
   takes it, fix an older one on a branch of its own, or leave them; name the tracker if the repo has one. A pick joins the
   ledger as L1 says, one a decider returned with its Repro and **Decided** line from
   `<scratch>/pr-<n>-repros.md`, and runs one more round from L2, however many have run; the question says so. One
   that only changes comments or docs goes by deliver.md instead.
7. **The push**, and the PR's description after it — on the user's own branch, when verify passed and nobody has asked
   about them yet.

An overrule of anything in **Decided for you** or a Fixed-by-the-loop decision is handled like 1, and
logged as deliver.md says.

**After the answer**, restate the verdict, then do what is left of deliver.md's **Closing**: the push; the
comment or short note if that was chosen, otherwise, on somebody else's PR, offer it once; the PR's description, on a
yes; the record. Push only if **verify
passed**, nothing that Blocks is left but an `author-step`, and nothing is marked `brought`: on the user's branch, whatever
the answer added or made green, under the same yes; on someone else's, after asking once, there. After a push, verify.md's **Pushed** gets
the last word: red CI is a verify failure, one more round if the cap allows, otherwise the verdict is
restated as not green. The message ends with **Where it stands**, as it is now.