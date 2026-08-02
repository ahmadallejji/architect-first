---
status: decided
read-when: You are an AI agent about to write code in this repository.
updated: {{DATE}}
---

# AI workflow rules

Rules for coding agents working in this repo — Claude Code, Codex, Cursor, Copilot, Replit, any of them. These are constraints, not suggestions.

The contract that sends you here is `AGENTS.md` at the repository root. If you arrived via a pointer file (`CLAUDE.md`, `.github/copilot-instructions.md`, `replit.md`), `AGENTS.md` is still the source — those files carry no content of their own.

## Read before writing code

1. [session-primer.md](session-primer.md) — where things are
2. [architecture.md](architecture.md) — what may depend on what
3. [decisions.md](decisions.md) — whether this was already decided
4. {{ADDITIONAL}}

## Requires human approval

Never change these without asking:

- Any file marked `status: decided` in `context/`
- {{PROJECT_SPECIFIC}}

## Out of bounds

Never touch without an explicit instruction naming the file:

- Database migrations
- Secrets, `.env`, credential files
- CI/CD configuration
- Dependency versions
- {{PROJECT_SPECIFIC}}

## Write triggers

Update these as a normal part of work:

| When | Update |
|---|---|
| A slice starts or finishes | [progress.md](progress.md) |
| End of a session with real progress | [session-primer.md](session-primer.md) |
| A structural choice is made | [decisions.md](decisions.md) |
| A shortcut is knowingly accepted | [risks.md](risks.md) |
| Something breaks and gets fixed | errors.md |

## When a boundary is in the way

You will hit moments where the clean fix requires an import the rules forbid.

**Stop and ask.** Do not route around it with a shared util, a callback, an event, or a "temporary" direct import. Those workarounds are exactly how the architecture erodes, and each one looks reasonable in isolation.

Say: which boundary, what you need, and the two options — change the code, or change the rule with an ADR.

## Before claiming done

- {{VERIFICATION_STEP}}
- The change does not violate any dependency rule in [architecture.md](architecture.md)
- Living logs updated per the write triggers above

Report what you actually verified. If a test failed, say so with the output. If a step was skipped, say that.

## Scope

Do the work asked. If you find a real problem outside that scope, say it in a sentence and keep going — do not fix it silently, and do not expand the change.
