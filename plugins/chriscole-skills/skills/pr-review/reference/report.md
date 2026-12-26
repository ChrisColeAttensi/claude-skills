# Step 7d: write the report

**The report answers one question: can this merge?** A title saying what the PR does, then the answer, then only what someone has to act on or may want to. A reader who does everything under **Change before merge** has a mergeable PR, and nothing in the report exists that they cannot act on.

##### Write it so a tired person understands it

The author is reading this at the end of their day, on a phone, on a change they wrote three days ago. Write for them.

**Say what happens before you say why.** Every finding has an effect a person can picture and a mechanism only the code explains. The effect comes first, in its own sentence, and it is the sentence someone who has never opened this repo can still act on.

| Don't | Do |
|---|---|
| "The broadcast reads a snapshot taken before the mutation." | "A second author keeps seeing the old order until they reload." |
| "`reorderMomentsChain` is non-atomic." | "The drag sticks about half the time. The other half it springs back." |
| "Null dereference on the deleted-entity path." | "Open a moment someone else just deleted and the editor goes blank." |
| "The lookup is not locale-aware." | "An en-GB project shows American spelling." |

**Rules that make that happen:**

- **One idea per sentence. Twenty words at most.** Active voice, present tense. Two short sentences always beat one correct long one.
- **Name a person and what they are doing.** "An author dragging a moment", "a learner halfway through a module", "whoever deploys this next". Not "the caller", "the consumer", "the client".
- **Use the repo's nouns and no others.** The repo's glossary is the vocabulary — `CONTEXT.md`, `GLOSSARY.md`, or whatever the profile names. Define anything it omits in one clause, the first time. If you invented the word, it was probably not worth saying.
- **Keep code-internal words out of the effect sentence.** Payload, snapshot, invariant, idempotent, propagate, hydrate, dereference, non-atomic, race — these describe the machine, not the person. They belong in the mechanism sentence, once, or nowhere.
- **Prefer the concrete.** "Loses the order" over "fails to persist state". "Twice in a row" over "under concurrent invocation". "Half the time" over "intermittently".
- **No hedging.** "May potentially fail under certain conditions" says nothing. Say when it fails, or find out.

**The test before you post:** read the effect sentence to somebody who has never seen this code. If they cannot tell you whether it matters, it is still written for the compiler. Rewrite it.

**Layout is part of the answer.** A reviewer scans before they read, so the shape has to survive a three-second glance: verdict, then the facts row, then numbered work. Emoji mark sections and statuses, nothing else — never inside a sentence, never on a bullet, never more than one per heading. They help the eye find a section. They are not decoration.

```
# <what this PR does — one plain-language sentence, no more than fifteen words>

<one sentence more, only when the title alone leaves the reader guessing what it is for>

## ✅ Approve — <one sentence saying why>

`<fixed-point>` → `HEAD` · **<N>** commits · **<F>** files
🔨 build **passed** · 🧪 tests **passed** · 📐 tripwires **clear** · 🖥️ live check **passed** (<mode>) · 🔌 counterpart **read** (<name>@<version>) · 🎯 worst outcomes **<t> of <n> traced** · 🔬 verify **passed** at <sha> (V1 V2 V3)

---

## 🛠️ Change before merge · <n>

### 1. <plain-language title — what goes wrong, not what the code does>

`path:line` · blocks: <the Severity clause it meets> · <breaks a house rule | not what the PR says it does> · <new here | older than the branch>

- **What happens** — <who is doing what, and what they see — one sentence, no code words>
- **Why** — <the mechanism, one sentence — this is where the code words go>
- **Repro** — <the finding's `REPRO`, copied: the state and steps that set it off>
- **Fix** — <one sentence>
- **Decided** — <the choice made, plain words> ↳ *basis:* <the evidence, short> · *instead of* <the rejected option>
- **PR says** — "<the declaring sentence>" — <why it still stands>

### 2. <title>

…

---

## 🔭 Step back · <n>

One change of design would prevent what these entries describe. None of them holds up the merge.

- **<k>. <concept, plain words>** · runs <list> · <count> findings
  ↳ *so far:* <two or three of their titles>
  ↳ *ask:* <"Should …?": the redesign that would make this kind of fault impossible>

---

## ⚖️ Decided for you · <n>

Ruled fine as it is. Reply with the number to overrule one.

- **<k>. <title, a few words>** · `path:line` · <not this PR's> — <the decision, in plain words>
  ↳ *basis:* <the evidence, short> · *instead of* <the rejected option>
  ↳ *still goes wrong:* <the worst of it, and who meets it>

---

## 🤔 Needs your decision · <n>

Only you can make these calls.

- **<k>. <title, a few words>** · `path:line` · <not this PR's> — <the question, with its options, in plain words>
  ↳ *because* <irreversible | security | no evidence either way | every option leaves something that blocks | the profile says ask>

---

## 📝 Noted · <n>

None of it holds up the merge. Reply with a number to have it fixed.

- **<k>. <title, a few words>** · `path:line` — <what happens, plain words>
  ↳ *fix:* <one sentence>

---

## 📌 Worth its own PR · <n>

Pre-existing, and this change works without them. None of it blocks the merge.

- **<k>. <title, a few words>** · `path:line` — <what happens, plain words> — <who sees it, and when>
  ↳ *present since* <before this branch | commit>

---

🗂️ Discarded reasoning: `<path>` · noted by earlier runs: <n>, in `<the noted log's path>`
```

Rules for the shape:

- **The H1 is the intent brief's Goal**, in the author's terms, so a reader who has not opened the branch knows what they are asked to merge. Not a file list, a findings summary, or the description pasted back. Always a heading, never a blockquote, approve or not.
- **The verdict H2 sits directly under it and carries its own reason** after an em dash: `## ✅ Approve — …` or `## 🛑 Request changes — …`.
- **The facts row is two lines, never a paragraph.** Range and counts on the first, machine results on the second, separated by `·`. Include only the checks that ran — drop `🖥️ live check` when there was none, add the findings tally to it when step 6b ran (`🖥️ live check **passed** (staging), 2 of 3 findings reproduced`), and write `🧪 tests **not run**` or `📐 tripwires **not checked**` rather than leaving either out. `🔌 counterpart` appears only when step 4b had one: **read** when the verdicts that turn on it cite its source, **not read** when any of them rest on a mock or mirror instead — an Approve must not hide that. `🎯 worst outcomes` appears only when the backwards finder ran; when it traced fewer than all of them, **Not checked** names the rest. Outcomes the PR's own words leave open are counted apart: `**4 of 5 traced**, 1 left open by the PR`. `🔬 verify` appears only when code was fixed (the loop's verify): **passed** at the SHA it ran on, with the checks that ran, or **failed** with what broke — and an Approve that follows a fix without it is not an Approve, unless the fix only changed comments or docs. Mark a failure with ❌ and keep the same line.
- **Findings are H3 and numbered**, so `#2` is a thing a person can say in a reply.
- **No tables anywhere in the report.** Most of this is read in a terminal, where a markdown table wraps into rubble at the first long sentence. Labelled bullets say the same thing and survive any width.
- **The labelled bullets are the finding**, exactly as the template shows: `What happens`, `Why`, `Repro`, `Fix` always; `Repro` is the finding's `REPRO`, copied. `Decided` only when step 6c chose among real alternatives; `PR says` only when the PR declared the behaviour. No other labels, nothing outside the bullets.
- **Step back** lists each concept in the found log (SKILL.md **The PR's logs**) with findings from three runs or more, this run included, whatever their level, counting only runs after the one that holds its last answer: at most three, the ones with the most findings. A round of the loop that added a finding counts as a run. It also lists a cause in another system that this PR works around, once a finding or a decision rests on it: the *ask* is then whether to fix it there, once per PR. An unanswered **overlap** (SKILL.md step 1) goes first: its author, state and opening date take the place of the runs, *so far* is what both PRs do, and the *ask* is whether to stop, trim this PR, or go on. The *ask* is the one redesign that would have made those findings impossible, as a question. A redesign, a smaller scope, a fix in the other system or carrying on is the user's choice, and the section never moves the verdict.
- **Step back, Decided for you, Needs your decision, Noted and Worth its own PR are numbered with the findings**, continuing the count, so "overrule 4", "fix 6" or "fold 9" is a thing a person can say.
- **`not this PR's` in Decided for you and Needs your decision** appears only on an item decide.md marked so. A marked question also offers where a change would go: folded in here, or its own PR.
- ***still goes wrong*** is the decider's `COST`, on every decision that leaves a confirmed fault in the code: here, or at the end of a **Decided** bullet.
- **A Noted entry is two lines**: what happens, and the fix. Its Repro waits in the noted log. It is listed by the run that finds it, like a **Worth its own PR** one; later runs only count it, in the footer, which drops that part when the log held nothing before this run. That count is the entries step 3 read that are still in the log, in the loop's report too. A decided one adds `↳ *decided:* <decision>`.
- **Titles are plain language** — "The drag springs back half the time", not "Non-atomic reorder chain".
- **`---` between sections only**, never between findings.
- **The emoji vocabulary is closed**: the template's, 🛑 and ❌ as the rules above use them, plus 🔁 and 🔧 after the fix loop, ⚠️ on a `↳` line flagging an unproved fix, and 🏁 and ⚠️ in **Where it stands**. One per heading, none in a finding's sentences.

Omit any heading whose list is empty, and its rule with it. **Approve** when nothing Blocks: **Change before merge** is empty, and no **Needs your decision** item about this PR's own code would Block if the answer went the wrong way. A **Noted**, **Worth its own PR** or **Decided for you** list, however long, does not hold it back. Say what backs the approve in the same sentence — build green, tests green, nothing that blocks. That is a stronger statement than an empty list, and it is the honest one.

Nothing else goes in the report. No counts of what was dropped, no refuted claims, no observations without a consequence, no account of the method. The reader wants the verdict and the work.

A **Noted** or **Worth its own PR** entry clears the same bar as any other: name what breaks, name who meets it. Those sections are for defects the reading turned up, not a home for the observations the bar already rejected.

**If the repo's profile says no emoji, drop them and change nothing else.** The structure does the work; the markers only help the eye find it. Same headings, same bullets, same rules — plain `Approve` and `Request changes`, and `passed` / `failed` in the facts row.

##### Where it stands

**The report ends with this block, and so does each later message that says how something ended**: CI, or what an answer asked for. The end is what the user reads first, so somebody who reads nothing else knows what this run did, what it didn't check, and what is theirs to decide:

```
## 🏁 Where it stands

**✅ Approve.** CI is green on `<sha>`.

- **Pushed:** 6 fixes in 3 commits. The PR is still a draft.
- **PR description:** updated, where it said how the reads work.
- **⚠️ Not checked:** nobody has run the live check again since the last fix.

Still open:

- **1.** Change the design: one shared read returns the id and the data together, so no page can mix them up · one more round here
- **2.** Add the two missing tests for the read order
- **3.** Stop a large offline edit from overwriting a newer small one · older than this PR · new code in two files
- **4.** When the file is gone: **4a** say so and stop · **4b** make a new one
- **5–9.** Fix the rest of **Noted**

I'd take 1, 2 and 4a. 3 is bigger than the rest of this PR. Which do you want?
```

**What this run did** stands here and nowhere else in the message:

- **The branch**: pushed, or committed and not pushed, and why. Then whether the PR is a draft.
- **The PR**: its description updated, and where, read and still true, or left alone, and why. A comment that was posted.
- **Nothing changed** → one line that says so.
- **⚠️ Not checked**: whatever makes the verdict weaker than it sounds. A check that ran before the last change, an outcome nobody traced, a finding without a skeptic, a pass that was skipped. Nothing → no line.

**Still open** has a line for every choice this step asks about, and in later messages for each one that is left:

- **Each line stands alone**: what the user gets by picking it, clear to somebody who skipped the report.
- **The numbers are the report's.** A choice with no entry, like the push, takes the next free one. Several ways to settle one entry get letters.
- **A fix says what it adds to the PR** when that is more than a few lines. Read the code it touches first: the size is what the user weighs it by.
- **Past eight lines**, the **Noted** and **Worth its own PR** entries you don't recommend share one line per section.

**The last line** says in words which you would take, and why when it isn't obvious, and asks. A fix that doesn't block has to be small to be recommended. Work still running → it says what, and that nothing is needed from the user. Neither → it is the user's next step, like marking the PR ready.

**Reading the answer.** Numbers, letters, "fix 5", "fold 7, 9" and plain words all count, and a bare yes takes what the last line recommends, or the only line when it recommends nothing. A number without its letter means the recommended one. Can't tell which they mean → ask. One that comes while a round runs gets the round after it (loop.md L6).

- **Turned down, by number or by a plain no** → noted in the ledger, and later questions in this run leave it out. For a **Step back** entry it means carry on.
- **On a line of the block, and not mentioned** → the same, except a **Step back** entry, which stays open.
- **Needs your decision**, and a fix that broke something (loop.md L8, item 2), close only on an answer to their question. A plain no and silence leave them open.
