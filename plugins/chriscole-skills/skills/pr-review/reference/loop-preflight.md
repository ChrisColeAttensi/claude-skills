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
  stack it is a rebase and a force push. Say why now: taken in after the fixes, everything is verified a second
  time. A yes that comes before the finders are out is carried out first; then resolve step 1 and record `<start>`
  again. A later one waits for loop.md L8;
- **push when done?** — only on the user's own branch (see deliver.md **Whose push**). Word it so
  commits are never in question. A yes is the go-ahead: Closing pushes without asking
  again. On someone else's branch, don't ask here — Closing asks once, after verify, when the
  answer means something. Never push mid-loop;
- **update the PR's description when done?** — only on the user's own PR, and only after the push. A yes covers what
  deliver.md **Closing** says;
- **fix the bugs this PR introduced, also when they are only Noted?** A yes covers what the first review finds: what
  later rounds turn up is listed, unless a fix broke it.

**Ask at once.** The user has just pressed enter and is still there. One batch of commands is all it takes: the
profile lookup (SKILL.md step 0), `gh pr view` with `mergeable`, `git status`, the names of the changed files, and
step 1's `adopt-branch.sh` and `overlaps.sh`. Then judge the overlaps as step 1 says, with its tracker searches and the
`overlap` lines in the found log. Leave the PR's own diff, the comments, the other logs and every other file until the
answer is in.

**An overlap is asked about first, and alone**, as SKILL.md step 1 words it, also when the command said `yes`. The
questions below follow on a "go on".

**How to ask.** Leave out what the command already answered. Nothing left → go on. Otherwise start a three-minute
timer in the background (`sleep 180`, by whatever this session has for that), and end the turn with the questions and
nothing else, as your message text and not in a question box:

```
## ❓ <n> quick questions

Reply **y** for all, **n** for none, or the numbers you want: **1 3**

1. **Push when done** to `<branch>`, once verify passes. Otherwise the fixes stay local.
2. **Bring the PR's description in line** after that, where the fixes changed what it says.
3. **Fix small bugs too**, the ones this PR introduced. Otherwise the report lists them.
4. **Live check**: <what it tries, and what it runs on>.

No answer in 3 minutes: I go on with none of them. Next time, `loop <n> yes` skips this.
```

Each is one line, worded as something the user gets by naming its number. A plain **y** has to be enough: when one
needs a project name or other data, pick a default that works and say it in the line. For a live check that is
made-up content. A login is asked for when it comes to that.

- **An answer** → stop the timer, and go on with it. What it leaves out is a no.
- **The timer first** → a no to each: no push, no new description, no Noted fixes, and each optional pass is offered
  and skipped. A yes that comes later counts from the next step that uses it.
- **A checkout question** has no timer either: the loop can't run on another branch.
- **Nobody there to ask** (`-p`) → don't ask. The answers are no, and the report says so.

Then return to SKILL.md step 2. Steps 2 to 7 run as written, step 8 asks nothing, and the loop
starts at [loop.md](./loop.md) L1.

**Chosen at step 8** — the user is here, so the step-8 question already covered whether to push (or left
it to Closing, on someone else's branch). Run the three checks above, then loop.md L1.
