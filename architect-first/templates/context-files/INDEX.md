---
status: decided
read-when: First, before opening any other context file.
updated: {{DATE}}
---

# {{PROJECT_NAME}} — context index

{{ONE_LINE_IDENTITY}}

## Files

| File | Status | Read this when |
|---|---|---|
| [overview.md](overview.md) | decided | You need to know what this is, who it's for, and what it will never do |
| [architecture.md](architecture.md) | decided | Before adding a module, changing what depends on what, or crossing a boundary |
| [decisions.md](decisions.md) | decided | Before changing something structural — check whether it was already decided and why |
| [progress.md](progress.md) | living | Starting work — tells you what's done and what's next |
| [risks.md](risks.md) | living | Something broke, or you're about to accept a shortcut |
| [session-primer.md](session-primer.md) | living | Start of every session |
{{CONDITIONAL_ROWS}}

## The two statuses

**decided** — records choices made deliberately. Changing one of these files means changing the architecture: it needs human approval and a matching entry in [decisions.md](decisions.md). Never edit a decided file as a side effect of doing something else.

**living** — records what is happening. Updated as a normal part of work, no ceremony.
