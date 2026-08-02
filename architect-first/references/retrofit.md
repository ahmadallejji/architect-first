# Retrofit Mode

For an existing codebase with no `context/` folder. Replaces Phases 1–2. Phases 3–6 run mostly as normal, with the differences noted at the end.

## What is different

In `init`, you are validating a plan. Here the decisions were already made — some deliberately, most by accident — and the code is the only record.

Your job is to recover the architecture that **actually exists**, separate the intentional parts from the accidental ones, and surface where the code and the stated intent have diverged. That divergence list is the highest-value output of this mode. It is usually the thing that has been quietly causing the breakage.

**Do not scaffold.** No `git init`, no `.gitignore`, no module folders, no config. The project exists. You are adding `context/` and patching the repo's agent instruction file, nothing else.

---

## Step 1 — Read the code first, ask nothing yet

Do not open with questions. Every question you ask that the code could have answered spends the user's patience and signals you did not look.

Work outward from structure:

1. **Entry points and layout** — top-level directories, what runs, how it starts.
2. **Existing docs** — `README`, `AGENTS.md`, `CLAUDE.md`, `.github/copilot-instructions.md`, `.cursor/rules/`, `replit.md`, `docs/`, ADRs, comments at the top of core files. Note what they claim; you will check it against the code. Which of these exist also tells you which agent platforms the team uses — carry that to Phase 5.
3. **Dependency manifest** — the declared stack, and what is in it that nobody mentions.
4. **Module structure** — what the real modules are, by directory and by import graph. The import graph is the truth; the directory names are the intent.
5. **Data layer** — models, schema, migrations. Which entities exist, what writes them.
6. **Boundaries** — where does the code cross a process, a network, or a service? Where does it not, but the docs say it does?
7. **Tests** — what is covered tells you what the team considers fragile or important.
8. **Recent git history** — `git log --stat` over the last few months. **Files that change together are coupled**, whatever the architecture claims. This is the single most reliable brittleness signal available, and it is free.

For large repos, use `PARALLEL_EXPLORE` (`references/platform-adapters.md`) with specific assignments — one for module structure and imports, one for the data layer, one for entry points and integrations — rather than reading everything into this session. On hosts without parallel agents that degrades to sequential targeted reads in the order above; say plainly that coverage is narrower and name what you did not read.

---

## Step 2 — Write down what you found, before asking anything

Present the inferred picture and let the user correct it. This is far more efficient than interviewing, and it demonstrates you did the work.

```
Here's what the code says. Correct anything I got wrong.

MODULES (by import graph, not by folder name)
  <module> — owns <...>, imported by <...>, imports <...>

DEPENDENCY DIRECTIONS THAT ARE ENFORCED
  <A → B, never the reverse>

DEPENDENCY DIRECTIONS THAT ARE VIOLATED
  <A → B and B → A — a cycle between <x> and <y>>

DATA OWNERSHIP
  <entity> — written by <modules>. <flag any entity with more than one writer>

WHAT CHANGES TOGETHER (last 3 months of git history)
  <file/module> and <file/module> — changed together <N> times
  <this is the coupling that is actually costing you>

WHAT THE DOCS CLAIM THAT THE CODE DOES NOT DO
  <divergence>

QUESTIONS THE CODE CANNOT ANSWER
  <the small number of things you genuinely need a human for>
```

That last section should be short. If it is long, go read more code.

---

## Step 3 — Interview the gap only

Now run a reduced interview. Skip anything the code already answered. Concentrate on:

**Which decisions were deliberate?** For each significant structural choice, ask: chosen, or grown? This is the single most valuable question in retrofit mode, and nobody has ever been asked it about their own codebase. The answer determines whether it goes into `decisions.md` as a decision or into `risks.md` as accretion.

**Lens 4 — change vectors.** Mandatory, same as `init`. Now grounded in reality: what has actually broken when you added things? What is the next thing you know is coming?

**Lens 6 — boundaries.** Focus on the violations you found. For each cycle or shared write: was this intended, is it load-bearing now, what would it cost to unwind?

**Lens 1 — purpose, briefly.** Codebases drift from their original purpose. Confirm what it is now, not what it was.

**Lens 8 — failure**, if it runs in production.

Skip lens 9 (stack) except for pain — the stack is chosen and visible. Ask only what hurts about it and what they would change.

**Objection quota still applies.** Retrofit usually produces more objections than `init`, not fewer, because you can see the actual code instead of a plan. Use the git-history coupling data — "these two modules changed together in 14 of the last 20 commits, so they are one module wearing two names" is a strong, evidence-backed objection.

---

## Step 4 — Phases 3 through 6

**Phase 3 (skeptic review)** runs as normal. Add a section to the briefing: `## What the code does that the plan did not intend` — the divergences. Fresh eyes on a divergence list is where the real findings come from.

**Phase 4 (synthesis)** produces the architecture as it should be, with the current state marked. Every gap between them is either a decision to accept or a backlog item. Be explicit about which:

| Component | Should be | Is | Gap |
|---|---|---|---|

**Phase 5** — no scaffolding. Emit `context/` files, and **patch** the repo's existing agent instruction file rather than replacing it. Resolution order:

1. `AGENTS.md` exists → append the context contract there.
2. No `AGENTS.md` but `CLAUDE.md` exists → append there, and offer to add an `AGENTS.md` so the other platforms in the team's toolchain can read it too. Do not create one unasked.
3. Neither exists → create `AGENTS.md`, then offer pointers from `templates/pointers/` for whichever platforms the Step 1 doc scan showed evidence of.

Show the block to append and get approval. Never overwrite an existing instruction file — a repo that already has one has conventions in it you did not write.

**Phase 6** — the build order is remediation-ordered rather than feature-ordered: which gaps to close first, cheapest and highest-risk first.

---

## Retrofit-specific file content

**`decisions.md`** gets a note at the top:

> Reconstructed on <date> from an existing codebase. Entries marked `[inferred]` were reconstructed from the code and confirmed with the team; entries marked `[accidental]` describe how the code currently behaves without evidence of a deliberate choice.

Mark every entry as `[deliberate]`, `[inferred]`, or `[accidental]`. The `[accidental]` entries are the interesting ones — they are decisions the codebase is making that nobody made.

**`architecture.md`** gets a **Divergence** section:

```markdown
## Divergence — where the code and the intent disagree

| Intended | Actual | Since | Consequence | Deliberate? |
|---|---|---|---|---|
```

Do not remove this section once it exists. As gaps close, mark rows resolved. The history of what drifted is more useful than a clean file.

**`risks.md`** starts populated. Every violated boundary, every multi-writer entity, every undocumented coupling from git history is a real, already-live risk — not a hypothetical one. Record each with what it has already cost, if the user can say.

---

## What not to do

**Do not propose a rewrite.** You will see things you would have done differently. That is not what was asked, and a rewrite recommendation from something that read the code for twenty minutes has no credibility. Record the gap, size it, let the user decide.

**Do not document the code.** `context/` is not API documentation. If a fact is plainly visible in the code, the code is the better source. Record decisions, boundaries, and reasoning — the things the code cannot tell you.

**Do not treat existing docs as true.** They are claims. Check each against the code and record the divergence. Stale documentation that nobody flagged is a large part of why the project is in this state.

**Do not skip the git history step.** Files that change together are coupled regardless of what the architecture diagram says. It is the most honest coupling signal available and it takes one command.
