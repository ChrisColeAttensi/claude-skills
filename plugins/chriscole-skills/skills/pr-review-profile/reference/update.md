# Updating a profile that exists

The profile is somebody's work, and some of its claims hold what no file in the repo can confirm: an
incident, a preference, a lesson from a review. So the update proves what is there, asks before it changes
what a rule demands, and edits in place.

## U1. Explore

Read the profile first: its limits on what to run here bind this update too. Then run SKILL.md step 2 in
full, with the same sample a new profile gets: a gap is often as old as the profile. Proving needs what
this turns up.

`git log --follow -p --format='%h %cs %s%n%b' -- <profile>` shows why its claims were added and what was taken out.

## U2. Judge what is there

Prove the profile as it stands, by SKILL.md step 5, and give every **claim** one verdict. A bullet or a
table row can hold several. Step 5 says how to prove a claim; this table says what happens to one that
fails or can't be proven. U4 proves again, so keep the worktree until then.

The profile to prove is the one SKILL.md step 1 found in the user's checkout, uncommitted edits included; the
worktree can hold an older one. Where a claim rests on something the user's branch changed, such as a folder it
renamed, copy that change into the worktree and prove the claim there.

| Verdict | When | What to do |
|---|---|---|
| **holds** | it proved | leave its wording alone |
| **wrong detail** | the rule stands, but a path, name, branch, number, command, filter, reason or source in it is wrong, whether it moved or never worked | correct it, and list it |
| **dead** | it cannot change a review: it names files git doesn't track, or a test or CI fails on the same line | cut it, and list it |
| **contradicted** | the repo now says otherwise, or a correction would change what the rule demands | ask in U3, with the evidence |
| **noise** | a tripwire that fires on harmless merges | ask in U3, with the hits |
| **unconfirmed** | nothing in the repo speaks for it or against it | leave it, and name it at the end |

When two verdicts fit, the one that asks wins.

Then set U1's candidates against the profile and keep the **gaps**: what it lacks. A rule it already states
in other words is covered, and one somebody removed on purpose stays out unless there is newer evidence. A
new demand added to an old row is a gap, and so gets asked about.

**A profile can hand its rules to another file**, such as a `REVIEW.md` that other tools read. Prove the
pointer and the claims that rest on it. A gap that belongs in that file is proposed for it in U3, by name.

A recipe that starts the app is checked on paper here: its paths, scripts and flags. Running it waits for a
yes in U3.

Done when every claim has a verdict and every candidate is covered, a gap, or dropped.

## U3. Ask

As SKILL.md step 3, in one message: the contradicted and noisy claims, each quoted with its evidence, then
the gaps, then whether you may start the app to prove a recipe, old or new. Ask the usual questions only
where the profile has no answer yet. A claim whose answer the user couldn't judge counts as **unconfirmed**: it
keeps its wording, and U5 names it with the evidence, as a question for whoever can judge it.

Nothing to ask → go on.

## U4. Edit

Edit the file where it is, keeping its headings, order and voice. SKILL.md step 4 governs what you add;
claims that hold stay as they are, even where you would have written them differently.

Then prove what you added or corrected, by step 5, and run every recipe that got its yes, old or new. A
claim the running app disproves gets its verdict now: correct or cut it, and say so in U5.

## U5. Hand over

As SKILL.md step 6, with the change as a list: corrected, removed, added, each with its reason in one
clause. Then the unconfirmed claims, so the user can say which have gone stale. A profile where every claim
held and nothing was missing is a good result: say so, and leave the file untouched.
