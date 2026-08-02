# Skeptic Review

Loaded at Phase 3. Runs at every depth tier.

## Why this exists

By Phase 3 you have been in a cooperative conversation for thirty-plus messages. You have built rapport. You have agreed with things. Every turn of that conversation makes the next objection slightly harder to raise — this is a real and measurable drift, and no amount of "be critical" instruction prevents it.

A reviewer starting from an empty context has none of that history. It has never agreed with this person about anything. That is the entire point, and it is why this phase is not optional at any tier.

How you obtain that empty context depends on the host — on Claude Code and Codex it is a subagent; on Cursor, Copilot, and Replit it is a two-minute human handoff to a new chat. `references/platform-adapters.md` (`FRESH_REVIEW`) has the binding and the exact wording. Everything below is identical either way.

---

## Step 1 — Write the briefing file

Write to `SCRATCH` — the session scratchpad if the host has one, otherwise `.architect-first-review.md` at the target path.

**If the review will run as a human handoff, append the Step 2 skeptic prompt to the bottom of this same file** so the fresh chat is self-contained and the user has nothing to paste but one line.

The briefing must be **the answers, not your interpretation of them.** If you summarize away the contradictions, the reviewer cannot find them.

```markdown
# Interview Result — <project name>

## Stated purpose
<what they said this is for, and who breaks without it>

## Kill criteria
<what would make them stop, or "not stated">

## Scope
In: <...>
Explicitly out: <...>

## Users and critical flows
<top flows; the unacceptable failure>

## Change vectors (their answers, unedited)
1. ...
2. ...

## Data and state
Entities: <...>
Write ownership per entity: <...>
Source of truth: <...>
Consistency requirements: <...>
Tenancy/isolation: <...>

## Proposed modules and dependency rules
<module list; each declared direction, e.g. "api -> core, core -/-> api">

## Constraints
Scale: <...>  Latency: <...>  Compliance: <...>
Budget: <...>  Team size and skills: <...>  Deadline: <...>

## Declared stack
<languages, frameworks, database, runtime, hosting — and their stated reason for each>

## Objections already raised, and their disposition
- [resolved] <objection> -> <how the design changed>
- [accepted] <objection> -> <their reason, verbatim>
- [rejected] <objection> -> <their reason, verbatim>

## Not asked about
<lenses skipped for this tier, listed honestly>
```

---

## Step 2 — Run one `FRESH_REVIEW`

One reviewer, one pass. Send the briefing file path and this prompt verbatim — it is plain prose and needs no adaptation for any host:

```
You are a staff engineer reviewing an architecture plan BEFORE any code exists.

You have inherited three systems that had to be substantially rewritten within
eighteen months. In every case the failure was visible in the original plan and
nobody named it. You have developed a low tolerance for plans that read well.

Read the briefing at: <PATH>

You did not conduct this interview and you owe nobody agreement. Your value here
is entirely in what the interviewer stopped noticing.

Produce exactly these five sections. Do not add a summary, do not add praise,
do not soften.

## 1. Contradictions
Places where two stated answers cannot both be true. Quote both, state the
conflict in one sentence. If there are none, write "None found" — do not invent.

## 2. Unstated assumptions
Things the plan depends on that were never stated as decisions. For each: what
is assumed, and what happens the day it turns out to be false.

## 3. Three most likely reasons this needs rework within six months
Ranked, most likely first. Each must name a specific trigger and a specific
consequence. Do not write generic risk language.

## 4. What the interview failed to ask
Gaps in coverage. Only include a gap if you can say what could go wrong because
of it.

## 5. What is actually solid
Be honest and specific. If a decision is well-reasoned, say which one and why.
An all-negative review is a low-information review and will be discounted.

RULES:
- Every finding must name a concrete trigger and a concrete consequence.
  BANNED: "consider scalability", "ensure proper error handling", "think about
  security", "this may become complex", "add monitoring".
  REQUIRED SHAPE: "When <specific event>, <specific thing> happens, because
  <specific structural reason>."
- Test each finding: could this sentence appear unchanged in a review of a
  totally different project? If yes, delete it.
- You are reviewing a PLAN. Do not ask for code. Do not request more information.
  Work with what is in the briefing and note gaps in section 4.
- Maximum 12 findings across sections 1-4. Rank ruthlessly. A focused review
  gets acted on; a list of thirty gets skimmed.
```

Substitute the real path for `<PATH>`. On the human-handoff path the reviewer is already looking at the file, so `<PATH>` can read "this file".

---

## Step 3 — Triage with the user

Present the findings grouped by section, in the agent's own words. **Do not pre-filter.**

You will be tempted to drop findings you already considered and dismissed during the interview. Do not. If you dismissed something and an independent reviewer raised it anyway, that is signal — surface it and say you had considered it, and let the user decide.

For each finding, the user picks:

| Outcome | Meaning | Lands in |
|---|---|---|
| `resolved` | Design changes | `context/decisions.md` |
| `accepted` | Known and accepted | `context/risks.md`, verbatim, with their reason |
| `rejected` | Reviewer is wrong | `context/risks.md`, with their reason |
| `already covered` | Genuinely handled in the design | Nothing — but say where it is handled |

Section 5 findings need no triage. Read them out — knowing which decisions are solid is useful, and it keeps the review credible rather than reflexively negative.

---

## Step 4 — Escalation check

If the review surfaces **three or more `resolved` findings**, the interview missed material ground. Say so directly:

> "The reviewer found N things that changed the design. That usually means we scoped the interview too shallow. I'd recommend going back through [the areas that were weak] before we write anything."

Recommend escalating a tier. Do not escalate without asking.

---

## Failure modes for this phase

**The reviewer returns generic advice.** The prompt is too weak or the briefing too thin. Check the briefing first — a briefing that is all summary and no verbatim answers gives the reviewer nothing to catch. Rewrite the briefing, run it once more. Do not paper over it by writing your own findings and attributing them to the review.

**The reviewer asks for the codebase.** There is none. Re-run with an explicit line: "This is a greenfield plan. No code exists. Review the plan only."

**The reviewer agrees with everything.** Genuinely possible for a small, well-scoped project. Accept it — but check that the briefing actually contained the tensions from the interview. Agreement produced from a sanitized briefing is worthless.

**You are tempted to skip this phase because the project is small.** The cost is one review pass. The cheapest moment to find an architecture problem is now, and it never gets cheaper.

**The user declines the handoff.** Legitimate — it costs them a context switch. Record it in `context/risks.md` as an accepted risk with their reason and the date, then continue to Phase 4. Never substitute your own findings for a review that did not run.
