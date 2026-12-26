# Step 6c: decide

A review that ends in a list of questions has handed its hardest work back to the user. Most of those questions have an answer in the repo — in the dependency's source, a probe test, the commit that added the guard, or the five other places this codebase already made the same call. Go and get it. **The default is to decide, and show the reasoning so a wrong call costs one line to overrule.** The user is asked only what genuinely needs them.

**What counts as an open question:**

- every **unsettled** finding from step 6 that would Block if it were true, and every such finding 6b sent here;
- every question an extra pass raised;
- every confirmed finding that Blocks and whose fix has **more than one reasonable shape** with different effects — the finder's or skeptic's `Fix` names a choice ("either reject it or default it"), or the right behaviour is a product call rather than a correction.

A confirmed finding with one obvious fix is not a question. Leave it alone. Neither is a **Noted** one, handled as SKILL.md step 6c says: when the user picks it, the fix loop decides it.

**Spawn one `pr-review-decider` per question, all in a single message.** The agent definition holds the evidence ladder and the escalation bar. The prompt carries:

> Answer this open question about `<repo path>`. Scratch directory for probes: `<scratch>`.
>
> **Question:** <the claim and what is unknown about it, or the fix and its competing shapes, or the profile's question and the hit that raised it>
> **Where:** `<path>:<line>`
> **What would settle it:** <the skeptic's note, what the profile says would, or "a choice, not a fact">
>
> ```diff
> <the hunk, plus enough surrounding lines to judge it>
> ```
>
> **Stated intent — verbatim:**
> ```
> <the brief's Stated intent block, whole>
> ```
>
> **Written rules that apply:**
> ```
> <the digest entries for this path>
> ```
>
> **Decisions in the code — comments this PR added near here that state a choice:**
> ```
> <the 4b entries for this path, or "none">
> ```
>
> **Counterpart:** `<path>`, version `<branch or tag>`; look in <where to look> — or "none"
>
> **Profile decision policy:** <quoted, or "none">
>
> **Overrides log — decisions this user has overruled before:**
> ```
> <the overrides log, filtered to this topic and path's area, or "none">
> ```
>
> Live check: <"not approved", or the URL, mode and driver from step 0>
>
> **Severity:** <SKILL.md's block, whole>
>
> Return the schema from your instructions and nothing else.

The overrides log lives in the repo's git directory, so it follows the clone and never gets committed:

```bash
cat "$(git rev-parse --git-common-dir)/pr-review-overrides.md" 2>/dev/null
```

**Apply what comes back:**

- **settled confirmed** → a finding like any other, with the decider's `REPRO`. It goes through 7a to 7c.
- **settled refuted** → dropped, into the discarded file with the evidence, and into the refuted log with its `DECISION` as the reason. An extra pass's question goes to **Decided for you** instead, without the *instead of*: the repo asked for an answer.
- **decided, `CHANGE: needed`** → rule on 7c first: a finding at its own level when this PR owns it, **Worth its own PR** when it does not, carrying the decision either way. A Change-before-merge finding gets a **Decided** bullet in the report. Its `REPRO` is the skeptic's when it has one, otherwise the decider's.
- **decided, `CHANGE: none`** → the report's **Decided for you** section, so the user can see what was ruled fine and why, with the decider's `COST`: what still goes wrong. A change it asks for in the PR's text is a finding of its own.
- **escalate** → **Needs your decision**, with the decider's `QUESTION` and the bar it cleared.

**Rule on 7c for each question that lands in Decided for you or Needs your decision too**, as if the answer were that the code has to change. Mark one this PR does not own `not this PR's`, in the report and in its repros entry below: [deliver.md](./deliver.md) asks where a change to it goes. Items from loop.md's L2b skip this; they are this PR's, or already folded in.

**Append the `REPRO` of every item in those two sections**, chosen as above, to `<scratch>/pr-<n>-repros.md`, under its `path:line` and title: as you apply it here, and again for each item loop.md's L2b sends there. Append that of each item a decider returned and 7c sends to **Noted** or **Worth its own PR** too, with its decision. A fix the user asks for, by answering or overruling, or by picking or folding in one of these, starts from that file.

**Check the escalations before you accept them.** An escalation whose `ESCALATE` reason does not match the evidence in its own return — no irreversible effect named, no security surface, precedent cited and still "no evidence" — is the decider being cautious, not careful. Send it back once, with the bar quoted. A decision that touches security or something irreversible goes to **Needs your decision** whatever the decider said: those are never decided for the user.

**Check the decisions too, cheaply.** A `precedent` basis has to cite at least two `path:line` sites that agree. One site is an anecdote: treat the basis as `default`, which is still a decision, and say so. A `CHANGE: none` that leaves a confirmed finding that Blocks, or whose `COST` meets a clause of **Severity**, is not accepted: send it back once with the clause quoted. Unchanged, it goes to **Needs your decision**.

No open questions: skip this step and say nothing about it.
