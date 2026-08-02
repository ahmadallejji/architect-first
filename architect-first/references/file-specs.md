# File Specs

Loaded at Phase 5. What belongs in each context file, and what keeps it current.

Templates live in `templates/context-files/`. Templates are starting shapes, not forms to fill — delete any section the project does not need rather than writing "N/A".

**Universal frontmatter:**

```yaml
---
status: decided | living
read-when: <the specific trigger that should make someone open this file>
updated: YYYY-MM-DD
---
```

`read-when` is not decoration. It is how a future session decides whether to spend context on this file. Write a trigger, not a topic: "Before adding a module or changing what depends on what" — not "Architecture information".

---

## INDEX.md — decided, ≤60 lines

The router. First thing anything reads after `AGENTS.md`.

- One-line project identity
- Table: file | status | read this when
- The decided/living rule stated in two sentences
- Nothing else — no summaries, no architecture, no history

**Update trigger:** a file is added to or removed from `context/`.

---

## overview.md — decided

- **What this is** — two sentences, plainly
- **Why it exists** — who is worse off without it, what they do today instead
- **Who uses it** — roles, not "users"
- **In scope for v1** — bulleted
- **Explicitly not** — the three-plus things this will never do. Load-bearing; do not soften it.
- **Kill criteria** — what would make us stop building this
- **Current status** — one line, points at `progress.md` for detail

**Update trigger:** scope changes, or a non-goal becomes a goal. That second one always requires an entry in `decisions.md` too.

---

## architecture.md — decided, ≤300 lines

The most important `decided` file.

- **Components** — table: module | owns | may depend on | may never depend on
- **Dependency rules** — stated as hard directional constraints, one per line. `api → core`. `core ↛ api`. No ambiguity, no "generally".
- **Contracts** — for each boundary: what crosses it, the shape, what is guaranteed
- **Data flow** — the two or three main paths through the system, in text
- **Change-vector map** — the table from Phase 4:

| Change vector | Absorbing module | Why it does not ripple | Cost if wrong |
|---|---|---|---|

Every vector from the interview gets a row. A vector with an empty "absorbing module" cell is an open architectural hole — leave it visible rather than deleting the row.

- **Deliberately not decided** — what was left open on purpose, and what will force the decision

**Update trigger:** a module is added, removed, or renamed; a dependency direction changes; a new change vector appears. Every one of these needs an entry in `decisions.md` first.

---

## decisions.md — decided, append-only

The highest-value file for the problem this skill exists to solve. Descriptions say *what*; only this says *why*, and *what was rejected*.

One entry per decision, newest at top:

```markdown
## ADR-004 — Single Postgres database, no per-service databases
**Date:** 2026-07-31
**Status:** accepted

**Decision:** All services share one Postgres instance with schema-level separation.

**Why:** Team of two. Cross-service joins are needed for reporting on day one.
Operational cost of multiple databases is not affordable at this size.

**Rejected alternatives:**
- Database per service — correct at larger scale; costs us the reporting joins
  and one more thing to back up, for isolation we do not yet need.
- Shared database, shared schema — no boundary at all; the thing we are trying
  to avoid.

**Revisit when:** a service needs independent scaling, OR the team passes six
people, OR a compliance requirement demands data isolation.
```

**`Revisit when` is required.** A decision without a trigger to reconsider it becomes permanent by accident. That is how a two-person shortcut ends up in a fifty-person system.

**Update trigger:** any structural choice, any rejected alternative worth remembering, any objection triaged `resolved`.

---

## progress.md — living

- **Build order** — the vertical slices from Phase 6, in dependency order. Each: what it proves, done-criteria, which context file it validates.
- **Status per slice** — not started / in progress / done
- **Now** — one line: what is being worked on
- **Done log** — dated, one line each

Slices must be vertical: something that runs end to end. "Set up the database layer" is a layer and proves nothing. "A client can be created and appears in the list" is a slice.

**Update trigger:** a slice starts or finishes. This is the most frequently written file in `context/`.

---

## risks.md — living

Every objection the user did not resolve. Verbatim.

```markdown
## R-002 — No tenant column on `sessions`
**Raised:** 2026-07-31 (interview)
**Status:** accepted
**Risk:** When a second tenant is onboarded, session lookups return rows across
tenants. Discovered when a user reports seeing another company's data.
**User's reason (verbatim):** "We're single-tenant for at least a year and I'd
rather ship. I'll add it before the second client signs."
**Trigger to revisit:** second tenant onboarding begins.
```

**Record the user's own words.** Paraphrasing loses the reasoning, and the reasoning is the whole value in eight months when the thing happens.

**Update trigger:** an objection is accepted or rejected; a risk fires; a risk is resolved (mark it, do not delete it).

---

## session-primer.md — living, ≤40 lines HARD CAP

Read first by every new session. The cap is not negotiable — past 40 lines, sessions skim it, and a skimmed primer is worse than none.

- **Where we are** — one paragraph
- **Active slice** — what is being built right now, and its done-criteria
- **Last 3 decisions** — one line each, with ADR ids
- **Known landmines** — things that will bite someone who does not know: an unsafe file, a fragile migration, a service that must start first

**Update trigger:** at the end of any session with meaningful progress, and when a slice changes.

---

## Conditional files

### boundaries.md — decided
Emitted when `architecture.md` would exceed 300 lines. Takes the dependency matrix, the full contract list, and the "may never depend on" rules; `architecture.md` keeps the narrative and links here.

### data-model.md — decided
Entities and relationships; **write owner per entity** (the single module allowed to write it); source of truth on conflict; consistency requirements; tenancy/isolation strategy; retention and deletion; migration policy (who runs them, in what order, what is never done in production).

### code-standards.md — decided
Only project-specific rules. Do not restate general good practice — a language style guide already exists and nobody needs it copied here. Cover: naming, file organization and size limits, error-handling pattern, logging, imports and forbidden dependencies, formatting toolchain, review rules.

### ai-workflow.md — decided
Rules for coding agents in this repo. Read-before-coding list; files needing human approval; write-triggers for living logs; what is out of bounds (migrations, secrets, CI config, `decided` files); required verification before claiming done; how to handle "I need to break a boundary" — stop and ask, never route around it.

### ui-context.md — decided
Design language and where the tokens live; component conventions and where components go; state management pattern with the rule for local vs shared; forms and validation approach; loading/empty/error states — the standard treatment for each; accessibility floor; responsive strategy.

### testing.md — living
Strategy up front (what is tested, at what level, coverage expectation, what is deliberately untested and why), then an **evaluation log** appended over time: date, what was tested, result, what it revealed. The log is what makes this a context file rather than a policy document.

### backlog.md — living
Deferred improvements. Each: what, why deferred, what triggers doing it, rough cost. Not a feature wishlist — things known to be worth doing that were consciously postponed. Distinct from `risks.md`: a risk is something that might hurt; a backlog item is something that would help.

### errors.md — living
Incident and fix log. Each: date, symptom, root cause, fix, and **what would have prevented it**. That last field is the one that pays — patterns across entries reveal whether the architecture has a systemic weakness.

### integrations.md — decided
Per external service: what it does for us, auth method and where credentials live (never the credentials), rate limits, failure behavior — timeout, retry policy, fallback, what the user sees when it is down — and the replacement cost if it disappears.

### glossary.md — decided
Domain terms only. If a term means something specific here that it does not mean generally, it belongs. If the definition is obvious to anyone in the industry, it does not.

---

## Cross-file rules

**One fact, one file.** If the same statement appears in two files, one is a copy and will go stale. Link instead.

**Every `decided` change gets an ADR.** Editing `architecture.md` without an entry in `decisions.md` loses the reasoning and makes the next person re-derive it.

**Log a risk when it fires.** When something in `risks.md` actually happens, add it to `errors.md` and mark the risk. Two entries, one event, and the pattern becomes visible.

**Date everything.** Relative dates ("last week", "recently") are worthless in a file read six months later. Absolute dates only.
