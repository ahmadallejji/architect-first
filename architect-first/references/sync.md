# Sync Mode

For a project that already has `context/`. Replaces all phases.

Two uses:

1. **Periodic drift check** — the code has moved; has `context/` kept up?
2. **Pre-merge review** — does this change violate a recorded decision?

Both produce a report. **Sync never auto-writes to a `decided` file.** It proposes; a human approves.

---

## The rule

`decided` files are only changed by a human decision, recorded in `decisions.md`. If sync could edit them, the source of truth would follow the code instead of constraining it — which is exactly the failure this whole skill exists to prevent.

Sync may write directly to `living` files (`progress.md`, `session-primer.md`) when the change is purely factual — a slice is finished, a date is stale. Even then, say what you changed.

---

## Step 1 — Read the recorded state

- `context/INDEX.md` — what should exist
- `context/architecture.md` — modules, dependency rules, contracts, change-vector map
- `context/decisions.md` — every ADR, especially `Revisit when` triggers
- `context/risks.md` — open risks and their triggers
- `context/progress.md` — what was supposed to be built
- `context/boundaries.md`, `data-model.md` if present

Note the most recent `updated:` date across the files. That is your comparison point.

---

## Step 2 — Read the actual state

Scoped to the mode:

**Drift check** — everything since the last update date:
```
git log --oneline --since=<date>
git diff --stat <commit-at-that-date>..HEAD
```

**Pre-merge review** — just the change:
```
git diff <base>...HEAD
```

Then look for, in this order:

1. **New modules** — directories or packages that exist in code but not in `architecture.md`
2. **Removed or renamed modules** — listed in `architecture.md`, absent from code
3. **Dependency violations** — imports that contradict a stated direction. This is the highest-value check. Grep for imports of forbidden modules inside each module's source.
4. **New external dependencies** — added to the manifest without a corresponding ADR
5. **New writers** — a module writing an entity that `data-model.md` assigns to a different owner
6. **Schema changes** — migrations that alter entities described in `data-model.md`
7. **Fired risks** — anything in `risks.md` whose trigger condition has now occurred
8. **Triggered revisits** — any ADR whose `Revisit when` condition is now true
9. **Stale progress** — slices marked not-started that are visibly built, or in-progress for months
10. **Coupling drift** — files that change together but live in modules declared independent

---

## Step 3 — Report

Ordered by severity. Every finding names the file and the evidence.

```markdown
# Sync report — <date>
Comparing context/ (last updated <date>) against <N> commits.

## VIOLATIONS — code contradicts a decided file
1. `src/core/billing.py` imports `src/api/serializers.py`.
   architecture.md states: `core ↛ api`. Introduced in <sha> on <date>.
   → Fix the import, or change the rule with an ADR. Not both silently.

## UNRECORDED — exists in code, absent from context/
1. Module `notifications/` — 14 files, added <date>, not in architecture.md.
   → Add to architecture.md, assign a dependency direction, write an ADR.

## FIRED — a recorded risk or revisit trigger has occurred
1. R-002 "no tenant column on sessions" — trigger was "second tenant onboarded".
   `tenants` table now holds 3 rows.
   → The risk is live. Resolve it or re-accept it with a new date.
2. ADR-004 "single shared database" — revisit trigger was "team passes six".
   → Worth revisiting, or push the trigger out deliberately.

## STALE — context/ describes something no longer true
1. progress.md slice 3 marked "not started"; the endpoints exist and have tests.

## DRIFT — coupling that contradicts the declared structure
1. `core/orders` and `integrations/whatsapp` changed together in 9 of the last
   12 commits. architecture.md declares them independent.
   → Either the boundary is wrong, or something is leaking across it.

## CLEAN
<what was checked and found consistent — say this, it makes the report trustworthy>
```

---

## Step 4 — Propose, do not apply

For each finding, offer the fix and wait:

- **Violations** — two honest options: fix the code, or change the rule with an ADR. Never let a violation quietly become the new rule by updating the doc to match. That is how architecture erodes, and it always looks reasonable at the time.
- **Unrecorded** — draft the `architecture.md` addition and the ADR; show both; let the user approve.
- **Fired** — resolve the risk, or re-accept it with a fresh date and reason. Re-accepting is legitimate; letting it sit silently is not.
- **Stale** — offer to update the `living` file. Apply on approval.
- **Drift** — no automatic fix. It is evidence, and the conversation it starts is the value.

Batch approvals with `ASK` (`references/platform-adapters.md`). Do not walk through fifteen findings one at a time.

---

## Step 5 — Update the stamp

After approved changes are applied, update `updated:` in the touched files and add a line to `session-primer.md`:

```
Last sync: <date> — <N> violations, <N> unrecorded, <N> resolved.
```

---

## Pre-merge use

For a PR or branch, run steps 1–3 scoped to the diff and report only the VIOLATIONS and UNRECORDED sections. Verdict:

- **Blocking** — a dependency violation, an unrecorded module, or a schema change contradicting `data-model.md`
- **Non-blocking** — stale progress, drift signals, fired triggers

Keep it short. A pre-merge report longer than the diff will not be read.

---

## Failure modes

**No git history.** Fall back to comparing `context/` against the current file tree. You lose the coupling signal, which is the most interesting one — say so rather than reporting a clean result.

**`context/` was never updated after the first write.** Common. The report will be long. Do not dump forty findings — present the top ten by severity, say how many remain, and offer to work through the rest in batches.

**Sync becomes a rubber stamp.** If every run resolves violations by editing the doc to match the code, the architecture is not constraining anything. Say this plainly when you notice it — three consecutive syncs that only relax rules is a real finding about how the team is working, and it is worth naming.
