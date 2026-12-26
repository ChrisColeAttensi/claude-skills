# Step 8 — fix or comment

When what blocks is small, a comment is ceremony wrapped around work we could just do.

**Invoked as `/pr-review loop`** → preflight already asked. Ask nothing here. **Without `loop`, but with a yes to fixing Noted bugs in the command** → that chooses **fix until green**. Whether to push, if the command didn't say, goes in loop.md L8's question. Either way, go
straight to [loop.md](./loop.md) L0, and come back to **Closing** below from its L8.

**Whose branch it is does not enter this decision.** Not the author, not the remote, not whether we can push. Ask only, of the findings under **Change before merge**:

- Is every one a contained edit — a few files, no open design decision?
- Do the repo's checks run locally, so we can prove the fix?

Both yes, fixing wins. Otherwise comment: a finding that needs the author's decision, or a fix that reshapes the change. With no PR, or on the user's own, the report on screen is the comment: post it there only when they ask.

**Noted findings and Worth-its-own-PR findings sit outside this decision.** Each one is the user's call: fix a Noted one or leave it, fold an older one into this branch, fix it on a branch of its own, or raise it for later. Leave both out of the fix batch until the user picks them — every fix grows the diff the author has to defend, and brings a test and another re-review along. A PR comment carries the Noted list, without the line that asks for a number, and leaves the older ones out until they are picked.

**Nothing under Change before merge, and no open decision that would Block** → the PR is ready as it is, so recommend leaving it. Ask only about what is there, in report.md's **Where it stands** block: which **Noted** items to fix and which **Worth its own PR** ones to fold in or raise, by number, and whether to push those changes and update the PR's description (as **Whose push** below says); what to do about a **Step back** entry; and, on somebody else's PR, whether to post the comment. A pick here runs as **fix once**, one round, and the question says so, unless it only changes comments or docs (below). Nothing on that list → ask nothing, and go to **Closing**.

The question goes out in the 7d report's own message, in its closing block: the user decides fix or comment from the findings above it.

**Decisions ride with the fix.** A finding with a **Decided** bullet is fixed the way it was decided, and a **Decided for you** entry needs nothing. Do not ask about them one by one; the report already invites an overrule. **Needs your decision** items are the exception: they wait for the user's answer, and are fixed only once they have one. Ask for it in the question below, by number, with the options. An answer that calls for a change puts the item in the fix batch; one that accepts the code goes in the found log as `stays`.

**A pick that only changes comments or docs skips the loop.** Edit it here, have one `pr-review-verifier` check the new wording against the code, run the build when a compiled file changed, and commit. Push it on a yes to pushing, and take its line out of the noted log. The verdict stays as it was, with "since then only comments or docs changed" beside it.

**An older one on a branch of its own.** Add a worktree outside the repo, on a new branch from the default branch: `git worktree add -b <branch> <path> <remote>/<default branch>`. Run **fix once** there for it: settle its shape (loop.md L1), L2 to L5, then verify's V1, and V3 when a live check was approved. Leave the worktree, and say where it is and what passed, also when the fix failed. Open a PR for it only when the user asks.

**A change to older code needs a place.** When an answer or an overrule calls for a change to an item marked `not this PR's`, the user also picks where it goes: folded in here, or **Worth its own PR**. An answer that says to fix it here is the fold; one that only says what the code should do ("yes, it should reject") leaves the place open, so ask. A fold joins the ledger as `open`, marked `picked`, with the answer as its **Decided** line. The rest move to **Worth its own PR** (`adjacent` in the ledger), out of the fix batch, with the answer added as the **Decided** line of their entry in `<scratch>/pr-<n>-repros.md`.

**An overrule is a lesson, so write it down.** When the user overrules a decision — "4 should reject, not default" — do it their way, then append one line to the overrides log:

```bash
echo "$(date +%F) · <TOPIC> · <path> · decided: <decision> · user: <what they chose instead>" \
  >> "$(git rev-parse --git-common-dir)/pr-review-overrides.md"
```

Step 6c feeds that log to every decider, so the next review leans their way. When the log holds three or more overrides on the same topic, all the same way, say so once and offer the line for the repo's profile decision policy — written down, it applies to everyone who reviews this repo, not just this clone.

Ask in report.md's **Where it stands** block, whose last line recommends one, with the reason. What blocks has one line, under its own numbers, with a letter for each way that applies (`**1–2. Fix what blocks:** **1a** one round · **1b** until green`):

- **fix once** — one round of [loop.md](./loop.md): fix test-first, prove, re-review, verify;
- **fix until green** — the same, round after round, up to the cap;
- **post the comment**, on somebody else's PR;
- **fix once and post a short note** at **Closing**, on somebody else's PR.

A **Step back** entry has a line of its own, with a letter for each way that fits: the redesign here (loop.md L8, item 3), or as work of its own, or a smaller scope. A pick there leaves out of the fix what it would replace.

On fix, the **Noted** and **Worth its own PR** lists are asked in loop.md L8's question. On comment, ask about them separately, and name the tracker if the repo has one. Either way, take the answer by number — "fix 5", "fold 7, 9", "fold all", "none" — reading each number against the report the user is answering, since L8's report counts afresh. A "fix" that reaches into **Worth its own PR** ("fix 1-10") starts with the rest, and asks where those go: here, or on a branch of their own. A pick given up front, alongside the fix choice, counts: those items join the fix batch from the start. So does one from an earlier run's noted log, named by its title. A finding that takes a base merge or an edit to the PR's text (loop.md L1, `author-step`) is left out of both fix choices unless its number comes with the choice: name those in the question.

Fixes are always committed locally — editing and running checks is reversible on any branch, so where they land is never a reason not to do the work.

**Whose push.** The branch is the user's when the PR's author is them (`gh pr view <n> --json author --jq .author.login` equals `gh api user --jq .login`), or, with no PR, when it is their local branch.

- **The user's branch** → add to the same question, worded so commits are never in question: "Fixes are always committed locally. Push them once verify passes, and bring the PR's description in line? (default: no, you push)". A yes is the go-ahead for both; Closing does not ask again.
- **Someone else's branch** → don't ask now: a yes here would still need a second ask at Closing, so the first one is noise. Closing asks once, after verify passes.

A branch that won't take our push gets `git format-patch`, a branch to pull, or a diff in the comment instead.

**On fix** — follow [loop.md](./loop.md) from L0, with the round cap the user picked. Its L8 report replaces the 7d one, and it comes back here for **Closing**. Anything left alone goes into the comment with the reason.

**On comment** — the same plain language, and **the same layout as 7d**, with three changes for the thread:

- **Demote every heading one level.** `## <what this PR does>` for the title and `### ✅ Approve` for the verdict, because GitHub already gives the comment a frame. Everything else keeps its shape — the facts row, the numbered findings one level down, the labelled bullets, the rules.
- **Open with one sentence naming the fixed point**, under the verdict heading, so nobody reads a narrowed review as a full one.
- **Drop the 🗂️ footer and the Where it stands block**, which are for us, and put its **Not checked** line under the verdict.

Quote the author back to themselves on any declared finding and say why it still stands. Show the full draft, then ask before posting.

```bash
gh pr comment <number> --body-file <file>
```

Write the body to a scratch file first, so the markdown survives the shell.

## Closing

Push only what verify passed, or what changed only comments or docs since. On the user's branch, push if they said yes earlier, without asking again, when loop.md L8 says, and leave the commits local if they said no. On someone else's branch, ask once now: "Verify passed. Push the fixes to `<author>`'s branch?". Post the comment or short note when one was chosen, after showing the draft — the short note is the L8 report's verdict and Fixed-by-the-loop section, in the comment layout above. Record where this review reached, right after that push or else last, so the next one starts here.

**The PR's description**, on a yes and after the push. It tells somebody who never saw the review what the whole change does, compared with the base. A fault that this PR brought and the review fixed is not in that story: the reader never met it. So most fixes call for no edit, and "nothing needed changing" is a good answer. Read it again, and change only:

- a sentence that the fixes made untrue;
- something the PR now does, or no longer does, that a reader would want to know;
- evidence that no longer holds;
- an older bug that was folded in from **Worth its own PR**. The base has it too, so the reader needs to know, but it only rides along. Give those a short list of their own after the main story, "Also fixed along the way" or the place the repo's template has for it. One line each: what went wrong, for whom, and that it is older than this PR. The title, the summary and the main evidence stay about what the PR is for.

Rewrite those sentences where they stand, with `gh pr edit <n> --body-file <file>`. The review, its rounds and its fixes are not mentioned, and the text gets no longer unless the PR does more, a folded-in fix included. When it has already grown into a log of earlier fixes, offer to write it from scratch, from the diff against the base and in the repo's template. **Where it stands** says what changed. Not pushed yet → leave it, say so, and offer it for after the push.

The record:

```bash
git config --local pr-review.last-<pr-number> $(git rev-parse HEAD)
git config --local "pr-review.$(git branch --show-current).last" $(git rev-parse HEAD)   # with no PR, instead
```
