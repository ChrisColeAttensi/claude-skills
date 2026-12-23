# Step 5: the backwards finder

The area finders read forwards, from the diff to what it breaks, each inside its own files. A path that
starts in one area and does its harm in another belongs to none of them. This finder starts from the harm. It
takes the worst things this PR could let happen and traces each one back to every path that could cause it.

## Choose the outcomes

Three to five. Take them from the first source that has them, and fill up from the next:

1. **The profile's worst outcomes** — the ones this diff's code can reach.
2. **The PR's own promises**, turned around: what the title, the summary and any section on risk (**Merge
   Danger** or the like) say always happens, or can no longer happen. "A failed upload stops the run" becomes
   "a release is announced that nobody can download".
3. **The Severity clauses, asked of this diff** — what it does that can't be taken back, what it stores, whom it
   lets in, what runs when the product starts.

Write each as one sentence about something a person would meet, bad enough to Block: "publishes without a
confirming click", "installed apps can't start". Leave out any cause you suspect: the finder would check that
path and stop.

## Spawn it

One `pr-review-finder`, in the same message as the area finders:

> Work backwards from outcomes, in `<repo path>`. The change is `<fixed-point>` to `HEAD`. Its patches are `<every area-<name>.diff path>`, and all of its files are yours, across areas, with whatever code they call or are called by. Other finders read the diff forwards. This order replaces **Read risk-first** in your instructions.
>
> **The outcomes:**
> 1. <outcome>
> 2. …
>
> For each one:
>
> 1. **Find the act**: every line where the outcome happens. The call that sends, writes, deletes, starts or lets in, or the check that should have stopped it and passed.
> 2. **Walk out from it** through every caller to where each route starts: a click, a key, a timer, a startup, a retry, an undo, a message, another process. Every route in gets a line in `TRACED`, the ones that hold too.
> 3. **Name the guard** on each route, the line that stops the outcome there, and try to get past it. The input comes twice, or early. The state it checked changes before the act runs. An earlier step failed, was cancelled or never ran. The app restarted in between. It has nothing to compare, and passes. Read the guard's code and whatever sets the state it reads: its name, its comment and its test say what it was meant to do.
>
> A route with no guard, or one you can get past, is a finding, and has to clear your bar like any other. Finish every outcome before you go deeper on one.
>
> **Already answered by the machine — do not re-derive, do not report:** <as for an area finder>
>
> **Intent brief — the author's own account. Stated intent is verbatim:** <the brief, whole>
>
> **Severity — the level to propose for each finding:** <the block, whole, and any rule the profile marks as blocking>
>
> **Usage map:** <whole> · **Decisions in the code:** <whole, or "none"> · **Counterpart:** <as for an area finder, or "none">
>
> Return the schema from your instructions, with this block before `COVERAGE`, and nothing else:
> ```
> TRACED
> <outcome number> | act path:line | <where the route starts → what it passes through> | guard path:line, or none | holds — <why>, or reaches — <the finding>
> <outcome number> | not traced — <why>
> ```

## What comes back

Its findings join the candidate pool and go through a skeptic in step 6 like any other.

Then read `TRACED`. Done when every outcome has at least one route with a guard named or a finding. Send an
outcome that has none back once, on its own. One still untraced after that goes in the report: the facts row
counts the traced ones, and one line under the verdict names the rest. Nobody checked it, and the reader has
to know that.
