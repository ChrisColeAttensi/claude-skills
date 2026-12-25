# Fix loop L0: preflight

Before any fixer runs:

- **The branch must be checked out here.** If the PR's head is not the current branch, ask before
  `gh pr checkout <n>` — it changes the user's working tree.
- **The working tree must be clean.** `git status --porcelain` empty. Otherwise stop and say so:
  the loop commits, and it must never sweep the user's unfinished work into a commit.
- **Record the start:** `git rev-parse HEAD` is `<start>`. Every commit after it is the loop's own.

**Invoked as `/pr-review loop`** — this runs right after step 1 resolves the target, before any
agent, and asks everything the loop will need **once, together**, so it can run unattended:

- any `ask-first` pass the repo's profile would fire, and the live check if there is one — one yes
  covers every round, and the app stays up across them;
- **take the base in first?** — only on the user's own branch, when `gh pr view <n> --json mergeable` says
  `CONFLICTING` (ask it again while it says `UNKNOWN`). Read [author-step.md](./author-step.md) before you ask: in a
  stack it is a rebase and a force push. Say why now: taken in after the fixes, everything is verified a second time. A yes that comes before
  the finders are out is carried out first; then resolve step 1 and record `<start>` again.
  A later one waits for loop.md L8;
- **push when done?** — only on the user's own branch (see deliver.md **Whose push**). Word it so
  commits are never in question: "Fixes are always committed locally. Push them automatically once
  verify passes? (default: no, you push)". A yes is the go-ahead: Closing pushes without asking
  again. On someone else's branch, don't ask here — Closing asks once, after verify, when the
  answer means something. Never push mid-loop;
- **fix the bugs this PR introduced, also when they are only Noted?** (default: no, the final report lists them).
  Say that a yes covers what the first review finds: what later rounds turn up is listed, unless a fix broke it.

Ask in your message text, not in a question box, and go on without waiting. Until an answer comes, it is a no: no
push, no Noted fixes, and each optional pass is offered and skipped. A yes that comes later counts from the next
step that uses it. Only a checkout question waits for its answer: the loop can't run on another branch.

Then return to SKILL.md step 2. Steps 2 to 7 run as written, step 8 asks nothing, and the loop
starts at [loop.md](./loop.md) L1.

**Chosen at step 8** — the user is here, so the step-8 question already covered whether to push (or left
it to Closing, on someone else's branch). Run the three checks above, then loop.md L1.
