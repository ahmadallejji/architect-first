---
status: decided
read-when: Before adding an entity, changing a schema, or writing to something you did not create.
updated: {{DATE}}
---

# Data model

## Entities

| Entity | Represents | Key fields | Write owner |
|---|---|---|---|
| {{ENTITY}} | {{WHAT}} | {{FIELDS}} | {{THE_ONE_MODULE_ALLOWED_TO_WRITE_IT}} |

**Write owner is a single module.** Two modules writing the same entity is where silent corruption comes from — if a table needs two writers, that is a design question, not a note.

## Relationships

{{TEXT_DIAGRAM}}

## Source of truth

When two systems disagree about the same fact:

| Fact | Authoritative source | Others are |
|---|---|---|
| {{FACT}} | {{SYSTEM}} | cache / derived / eventually consistent |

## Consistency

| Operation | Must be immediate | Can be eventual |
|---|---|---|
| {{OPERATION}} | {{WHY}} | |

## Isolation / tenancy

{{STRATEGY}}

**Every table that is queried per-tenant carries the tenant key.** List any that do not, and why:

| Table | Has tenant key | If not, why |
|---|:-:|---|

## Retention

| Entity | Kept for | Deleted by | Soft or hard |
|---|---|---|---|

## Migrations

- **Who runs them:** {{WHO}}
- **Order guarantees:** {{ORDER}}
- **Never done in production:** {{FORBIDDEN_OPERATIONS}}
- **Rollback approach:** {{HOW}}
