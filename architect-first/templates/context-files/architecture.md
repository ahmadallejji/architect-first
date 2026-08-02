---
status: decided
read-when: Before adding a module, changing a dependency direction, or crossing a boundary.
updated: {{DATE}}
---

# Architecture

## Components

| Module | Owns | May depend on | May never depend on |
|---|---|---|---|
| {{MODULE}} | {{RESPONSIBILITY}} | {{ALLOWED}} | {{FORBIDDEN}} |

## Dependency rules

Hard directional constraints. No exceptions without an ADR.

```
{{A}} → {{B}}
{{B}} ↛ {{A}}
```

## Contracts

What crosses each boundary, and what is guaranteed about it.

### {{BOUNDARY_NAME}}
- **Crosses:** {{WHAT}}
- **Shape:** {{SHAPE}}
- **Guarantees:** {{GUARANTEES}}
- **On failure:** {{BEHAVIOR}}

## Data flow

### {{FLOW_NAME}}
{{STEP_BY_STEP}}

## Change-vector map

The things expected to change, and where each one lands. **A row with no absorbing module is an open hole — leave it visible.**

| Change vector | Absorbing module | Why it does not ripple | Cost if wrong |
|---|---|---|---|
| {{VECTOR}} | {{MODULE}} | {{ISOLATION_REASON}} | {{COST}} |

## Deliberately not decided

Left open on purpose.

| Open question | What will force the decision |
|---|---|
| {{QUESTION}} | {{TRIGGER}} |
