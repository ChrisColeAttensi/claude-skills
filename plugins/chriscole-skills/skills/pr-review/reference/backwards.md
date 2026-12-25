# Step 5: the backwards finder

The area finders read forwards, from the diff to what it breaks, each inside its own files. A path that
starts in one area and does its harm in another belongs to none of them, so this finder starts from the harm.

## Choose the outcomes

Three to five. Take them from the first source that has them, and fill up from the next:

1. **The profile's worst outcomes** — the ones this diff's code can reach.
2. **The PR's own promises**, turned around: what the title, the summary and any section on risk (**Merge
   Danger** or the like) say always happens, or can no longer happen. "A failed upload stops the run" becomes
   "a release is announced that nobody can download".
3. **The Severity clauses, asked of this diff** — what it does that can't be taken back, what it stores, whom it
   lets in, what runs when the product starts.

When others write against what the PR ships, an API, a schema or a file format, one of them is "somebody who follows
only the docs gets an error".

Write each as one sentence about something a person would meet, bad enough to Block: "publishes without a
confirming click", "installed apps can't start". Name the outcome alone: a cause you suspect narrows the search to it.

## Spawn it

One `pr-review-finder`, in the same message as the area finders:

> Work backwards from outcomes, in `<repo path>`. The change is `<fixed-point>` to `HEAD`. **PR base:** `<PR base from step 1>`. All of it is yours, across areas, with whatever code it calls or is called by. Read the files at HEAD; the patches, `<every area-<name>.diff path>`, are there for what a line replaced. Other finders read the diff forwards. The order below replaces **Read risk-first** in your instructions, and looking a line up in the patches replaces reading your patch first.
>
> **The outcomes:**
> 1. <outcome>
> 2. …
>
> For each one:
>
> 1. **Find the acts**: every line where the outcome happens to the person who meets it. The call that sends, writes, deletes, starts or lets in, or the check that should have stopped it and passed. An act is often in code the diff leaves alone, in another program that reads what this one writes: follow the data there.
> 2. **Walk out from each act** through its callers to where each route starts: a click, a key, a timer, a startup, a retry, an undo, a message, another person or process doing the same thing. Search for the callers. Every one the search finds is on a line in `TRACED`, on a route that holds or one that doesn't.
> 3. **Name the guard** on each route, the line that stops the outcome there, and try to get past it. The input comes twice, or early. The state it checked changes before the act runs. An earlier step failed, was cancelled or never ran. The app restarted in between. It has nothing to compare, and passes. Read the guard's code and whatever sets the state it reads: its name, its comment and its test say what it was meant to do.
>
> An outcome about following the docs has other acts: write a few uses from the docs alone, in `<scratch>`, and run them. Each one is a route.
>
> A route with no guard, or one you can get past, is a finding, and has to clear your bar like any other. An outcome is done when every act has its routes, and every route has its guard. Reach done on each outcome before you go deeper on any.
>
> **Already answered by the machine — do not re-derive, do not report:** <as for an area finder>
>
> **Intent brief — the author's own account. Stated intent is verbatim:** <the brief, whole>
>
> **Severity — the level to propose for each finding:** <the block, whole, and any rule the profile marks as blocking>
>
> **Usage map:** <whole> · **Decisions in the code:** <whole, or "none"> · **Counterpart:** <as for an area finder, or "none">
>
> Write paths from the repo root. Return the schema from your instructions, with this block before `COVERAGE`, and nothing else:
> ```
> TRACED
> <outcome number> | act path:line | <where the route starts → what it passes through> | guard path:line, or none | <result>
> <outcome number> | not traced — <why>
> ```
> The result is one of these:
> - `holds — tried: <twice | early | state changed before the act | an earlier step failed | restarted> → <the line that stops each>`. List every one that can happen on this route. For a use written from the docs: `holds — ran`. What the guard is for is no reason that it holds.
> - `reaches — <the finding>`
> - `known — <an entry marked older under Noted before, or one under Refuted before>`
> - `declared — "<the PR's sentence that leaves it open>"`

## What comes back

Its findings join the candidate pool and go through a skeptic in step 6 like any other.

Then read `TRACED`. An outcome counts as traced when each of its acts has a route, and each route has one of the
four results. A `holds` that only says what the guard is for is none of them. Send what isn't traced back once,
together, quoting what is missing. The report says how many were traced, names what still isn't, and counts an
outcome with a `declared` route as left open by the PR instead.
