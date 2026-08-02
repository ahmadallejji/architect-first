# Emission Matrix

Loaded at Phase 1 (to classify) and Phase 5 (to decide what to write).

## The rule that matters most

**Never write a file that would contain only headings and placeholders.**

A `context/` folder with twelve files, eight of which say "TBD", trains everyone — human and agent — to stop reading it. Four real files beat twelve hollow ones. When the condition for a file is not met, do not create the file, and do not create a stub explaining why it does not exist.

If a project genuinely only warrants `INDEX.md`, `overview.md`, `architecture.md`, `decisions.md`, `progress.md`, and `risks.md` — that is a correct result, not a failure.

---

## Classification (Phase 1)

Determine these during Phase 1 and carry them to Phase 5. Most come free from the brief; ask only for what you cannot infer.

| Signal | Values | Drives |
|---|---|---|
| `module_count` | integer | `boundaries.md` |
| `has_persistence` | yes/no | `data-model.md` |
| `team_size` | 1 / small / large | `code-standards.md` |
| `mixed_language` | yes/no | `code-standards.md` |
| `will_publish` | yes/no | `code-standards.md` |
| `ai_writes_code` | yes/no | `ai-workflow.md` |
| `has_ui` | yes/no | `ui-context.md` |
| `throwaway` | yes/no | `testing.md` |
| `production` | yes/no | `errors.md` |
| `external_services` | integer | `integrations.md` |
| `domain_jargon` | yes/no | `glossary.md` |
| `tier` | quick/standard/deep | `backlog.md` |
| `agent_platforms` | multi-select | which files in `templates/pointers/` get emitted |

`ai_writes_code` is yes whenever Claude Code, Codex, Cursor, Copilot, Replit, or any coding agent will work in the repo. For most projects using this skill, that is yes.

`agent_platforms` is the one signal you usually cannot infer — ask it in Phase 1 as part of the classification round, and say why: it decides which pointer files land in the repo root. Multi-select; "just Claude Code" and "all of them" are both normal answers.

---

## Always emitted

These eight exist for every project at every tier. Each has real content by the time you reach Phase 5 — if one does not, the interview was incomplete, and that is a Phase 2 problem, not a reason to skip the file.

| File | Status | Contains |
|---|---|---|
| `AGENTS.md` (repo root) | decided | The context contract. Read-before-coding list, approval rules, write-triggers, stack, layout |
| `INDEX.md` | decided | Router: every file, what it is for, when to read it, decided vs living |
| `overview.md` | decided | What, why, for whom, non-goals, kill criteria |
| `architecture.md` | decided | Components, dependency rules, contracts, change-vector map |
| `decisions.md` | decided | ADR log — decision, why, rejected alternatives, revisit trigger |
| `progress.md` | living | Build order, slice status, what is done |
| `risks.md` | living | Accepted and rejected objections, verbatim, dated |
| `session-primer.md` | living | Where we are, active slice, last 3 decisions, known landmines |

---

## Conditional

Emit only when the condition holds.

| File | Status | Emit when | Why the threshold |
|---|---|---|---|
| `boundaries.md` | decided | `module_count > 6` OR multi-service | Below that, boundaries fit inside `architecture.md` and splitting them just makes two files nobody reads fully |
| `data-model.md` | decided | `has_persistence` | Data mistakes are the most expensive to reverse; if state survives a restart, this file earns its place |
| `code-standards.md` | decided | `team_size > 1` OR `mixed_language` OR `will_publish` | Solo single-language private projects get their conventions from the code itself; writing them down is ceremony |
| `ai-workflow.md` | decided | `ai_writes_code` | Rules for agents working in this repo — what to read first, what needs approval, what never to touch |
| `ui-context.md` | decided | `has_ui` | Design language, component conventions, state patterns, accessibility floor |
| `testing.md` | living | NOT `throwaway` | Strategy up front, evaluation log appended as it runs |
| `backlog.md` | living | `tier` is standard or deep | Quick-tier projects do not generate enough deferred work to need a file |
| `errors.md` | living | `production` | Incident and fix log. Nothing that never runs in front of a user needs one |
| `integrations.md` | decided | `external_services >= 2` | One integration is documented inside `architecture.md`; two or more need their own contracts, auth, and failure behavior |
| `glossary.md` | decided | `domain_jargon` | Domains with real vocabulary (finance, healthcare, logistics, gaming) — otherwise it fills with definitions of "user" |

---

## Platform pointers

Repo-root files, not `context/` files. Each is three lines pointing at `AGENTS.md`. Templates in `templates/pointers/`.

| File | Emit when `agent_platforms` includes | Why |
|---|---|---|
| `CLAUDE.md` | Claude Code | Claude Code does not read `AGENTS.md`. The pointer uses its `@AGENTS.md` import so the real contract loads. |
| `.github/copilot-instructions.md` | GitHub Copilot | Copilot reads `AGENTS.md` only when `chat.useAgentsMdFile` is on. The pointer works regardless of that setting. |
| `replit.md` | Replit | Replit Agent looks here first. |
| `.cursor/rules/context-contract.mdc` | Cursor, **and only if asked** | Cursor reads `AGENTS.md` natively. This is belt-and-braces; offer it, do not default to it. |

Codex needs nothing — it reads `AGENTS.md` directly.

**The rule that matters:** exactly one of these files contains the contract, and it is `AGENTS.md`. The rest point at it. Never write the contract into two files — the day someone edits one of them, the project has two architectures and no way to tell which is real.

---

## The decided / living split

Every context file's frontmatter carries `status`.

```yaml
---
status: decided
read-when: Before changing anything structural, or before adding a module.
---
```

**`decided`** — the file records choices that were made deliberately. Changing it means changing the architecture. It requires explicit human approval and a corresponding entry in `decisions.md`. An agent must never edit a `decided` file as a side effect of doing something else.

**`living`** — the file records what is happening. It is append-mostly and updated as a normal part of work, without ceremony.

This split is the mechanism that stops an agent from quietly rewriting `architecture.md` while "updating progress." Without it, the source of truth erodes one convenient edit at a time.

---

## Size caps

| File type | Cap | If exceeded |
|---|---|---|
| `INDEX.md` | 60 lines | It is a router, not a summary. Cut. |
| `decided` files | 300 lines | Split by topic, or the content is too detailed for a context file |
| `living` logs | 500 lines | Archive older entries to `context/archive/<file>-<year>.md` |
| `session-primer.md` | 40 lines | Hard cap. It is read first, every session. Anything longer stops being read. |

A `context/` folder that exceeds roughly 2,000 lines total has stopped being context and become documentation. Documentation is fine — it just does not get loaded, which defeats the purpose.

---

## What does not go in `context/`

- API documentation → generate it from code
- Long-form onboarding guides → `README.md` or a `docs/` folder
- Meeting notes, roadmaps, business plans
- Anything that duplicates what the code plainly states
- Anything that will be stale within a week and has no update trigger

The test: **would a future session be worse off without this file?** If the answer is "it would just have to read the code," the code is the better source and the file is a liability.
