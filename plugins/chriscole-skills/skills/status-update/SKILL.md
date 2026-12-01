---
name: status-update
description: List what you shipped in the current repo since the last run (or since a date you name), ranked by impact for a non-technical status update, with each item's release and the feature flags or claims it hides behind. Use when the user asks "what have I done since …", wants a status update, standup-style summary, or weekly recap of their own work in this codebase.
argument-hint: "[since: a date like 2026-11-25, 'last wednesday', '2 weeks'; omit for since the last run]"
---

# status-update

Turns your PRs and commits in this repo into a ranked status list that a non-technical audience can
follow. It answers three questions per item: **what changed for users, is it live, and who can see
it.**

The data comes from `scripts/collect.sh` (next to this file). It needs git and an authenticated
`gh`, and it runs from inside the repo.

## 1. Settle the start point

- **The user named one** (an ISO date, "last wednesday", "two weeks ago", "since the 18th"): turn it
  into an ISO date yourself against today's date, and say which date you used. Weekday names mean
  the most recent past one ("last wednesday", said on a Tuesday, is six days ago).
- **The user named none**: run with no `--since`. The script starts from the last run in this repo.
  If there was no last run, it falls back to 7 days and says so. Pass that on to the user.

The marker sits in the git common dir (`.git/chriscole-status-update/last-run`). Every worktree of
the repo shares it, and it is never committed.

## 2. Collect

```bash
"<skill dir>/scripts/collect.sh" [--since <ISO date>] --gates
```

It prints:
- **your PRs** in the window: merged, open, and closed without merging. Each merged one shows the
  first release tag that contains it, `UNRELEASED` when no tag does yet, or `NOT-FETCHED`.
- **flag- or claim-looking lines** each PR added (`gate?`), with test files skipped
- **your still-open PRs** that weren't touched in the window. They go under work in progress, not
  under new items.
- **commits you pushed to the default branch** without going through a PR
- **releases** cut in the window

`gate?` lines are leads, not answers: most are noise (a JWT's claims are not an access gate). To
confirm a gate:
1. Look for the repo's own access documentation first: a feature-flag or access matrix, a
   permissions doc, or whatever its `CLAUDE.md` / `AGENTS.md` points at. When the PR changed that
   doc, the doc's row for the feature is the answer.
2. Otherwise read the PR's diff around the `gate?` line (`gh pr diff <n>`).
3. A flag being *defined* is not the same as it being *on*. If the docs or the flag's definition say
   it is off, unreleased, or rolling out in production, report that. It is the single most useful
   thing for this audience to know.

Skip confirming gates for items you will put in "skip" (step 3). Nobody asks who can see a CI change.

When a repo has no release tags, "released" means merged to the default branch. Say so once rather
than marking every row.

## 3. Rank and write

Order by **impact a non-technical listener would care about**, most first:
1. New things users can do, the bigger the capability the higher
2. Releases that put those things live
3. Fixes users would notice: data loss, crashes, mismatches, security
4. Speed or quality improvements users feel
5. Work in progress worth a mention (open PRs for real features)
6. Reliability and monitoring, bundled into one line

Put **"Probably skip"** last: CI, docs, tooling, process, dependency bumps, refactors, reverts of
your own experiments. Fold the related PRs of one feature into one line (`#1248, #1252`). Leave
out closed-unmerged PRs unless one was replaced by a later one. Then mention it in a footnote only
if the user asks for everything.

Write each item in plain words: what a user can now do, not how it was built. No jargon, no
component names. The gate column is the exception: there, use the real flag or claim name so the
reader can look it up.

Output a table:

| # | Item | Released? | Gate |
|---|---|---|---|

- **Released?**: the tag (`v2026.12.1`), **Not released yet** (merged after the latest tag), or
  **Not merged** (open PR). For a fold of several PRs released in different tags, name both.
- **Gate**: the flag or claim, and what it means in plain words ("superusers only", "companies with
  AI consent"). Write `None` when everyone gets it. Bold anything that means users *don't* see it
  yet, such as a flag that is off in production.

Under the table, at most three **things to watch** bullets for the update: a gate that hides
several items at once, a feature that is built but switched off, something limited to admins. Then
one line on scope: only this repo's git and GitHub, no Linear, Slack or other repos. If a Linear
or similar tool is connected and the user wants it, offer to add tickets they moved.

Follow the user's own style instructions (for example, being extremely concise) over this file's
wording.

## 4. Mark the run

Once the list is delivered, and only when the start point came from the last-run marker or the
user asked for "since last time", record this run:

```bash
"<skill dir>/scripts/collect.sh" --mark
```

Don't mark after a run with an explicit past date. Someone asking "since the 1st" to settle an
argument has not reset their weekly cadence. If unsure, don't mark. A missed mark only makes the
next list longer, but a wrong one silently drops items from it.
