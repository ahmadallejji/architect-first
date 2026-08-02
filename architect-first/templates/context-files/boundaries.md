---
status: decided
read-when: Before adding an import across modules, or introducing a new module.
updated: {{DATE}}
---

# Boundaries

Split out of [architecture.md](architecture.md) because this project has enough modules that the rules need their own file.

## Dependency matrix

Rows may depend on columns where marked ✓. Everything unmarked is forbidden.

| ↓ may depend on → | {{M1}} | {{M2}} | {{M3}} |
|---|:-:|:-:|:-:|
| **{{M1}}** | — | | |
| **{{M2}}** | ✓ | — | |
| **{{M3}}** | ✓ | ✓ | — |

## Rules

- {{MODULE}} may never import {{MODULE}} — {{REASON_AND_WHAT_BREAKS_IF_IT_DOES}}

## Shared code

Anything used by more than one module. Shared code is coupling in disguise — each entry needs a reason.

| What | Used by | Why it is shared rather than duplicated |
|---|---|---|

## Crossing a boundary

Every boundary crossing goes through a named contract, listed in [architecture.md](architecture.md). If you need something not in a contract:

1. Stop.
2. Ask whether the boundary is wrong, or the need is.
3. If the boundary changes, write an ADR first.

Never route around a boundary because it is inconvenient in the moment. That is the specific failure this file exists to prevent.
