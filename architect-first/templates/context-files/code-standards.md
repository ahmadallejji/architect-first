---
status: decided
read-when: Before writing code in this repo, or when reviewing someone else's.
updated: {{DATE}}
---

# Code standards

**Project-specific rules only.** General language style guides already exist and copying one here helps nobody. If a rule would apply to every project in this language, leave it out.

## Naming

| Thing | Convention | Example |
|---|---|---|

## File organization

- **Where things go:** {{RULE}}
- **Max file length:** {{N}} lines — past that, split
- **Max function length:** {{N}} lines
- **One {{X}} per file:** {{yes/no}}

## Error handling

**The pattern:** {{DESCRIBE_IT_ONCE_CONCRETELY}}

- Never: {{ANTI_PATTERN}}
- Errors crossing a module boundary: {{HOW_THEY_ARE_TRANSLATED}}
- What gets logged vs. what gets shown to a user: {{RULE}}

## Logging

| Level | Use for |
|---|---|

Never log: {{SECRETS_PII_TOKENS_ETC}}

## Imports and dependencies

- Import style: {{RULE}}
- Adding a new third-party dependency requires: {{PROCESS}}
- Forbidden dependencies: {{LIST_AND_WHY}}

## Toolchain

| Purpose | Tool | Command |
|---|---|---|
| Format | {{TOOL}} | {{CMD}} |
| Lint | {{TOOL}} | {{CMD}} |
| Test | {{TOOL}} | {{CMD}} |

Formatting is not a review topic — the formatter decides.

## Review rules

- {{RULE}}
