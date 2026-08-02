---
status: decided
read-when: Before building or changing any user-facing screen or component.
updated: {{DATE}}
---

# UI context

## Design language

{{TWO_SENTENCES_ON_HOW_THIS_SHOULD_FEEL}}

| Token type | Where it lives | Never do this instead |
|---|---|---|
| Color | {{PATH}} | Hard-code a hex value |
| Spacing | {{PATH}} | Arbitrary pixel values |
| Typography | {{PATH}} | Inline font sizes |

## Components

- **Where they live:** {{PATH}}
- **When to make a new one:** {{RULE}}
- **When to extend an existing one:** {{RULE}}
- **Naming:** {{CONVENTION}}

## State

| Kind of state | Where it lives | Rule |
|---|---|---|
| Local to one component | {{APPROACH}} | Default — start here |
| Shared across a screen | {{APPROACH}} | {{WHEN}} |
| Server data | {{APPROACH}} | {{WHEN}} |
| Global | {{APPROACH}} | Needs a reason |

## Forms and validation

- **Approach:** {{LIBRARY_OR_PATTERN}}
- **Where validation rules live:** {{PATH}} — shared with the backend? {{yes/no}}
- **Error display:** {{RULE}}

## The four states

Every view that loads data handles all four. This is not optional.

| State | Standard treatment |
|---|---|
| Loading | {{TREATMENT}} |
| Empty | {{TREATMENT}} |
| Error | {{TREATMENT}} |
| Success | — |

## Accessibility floor

Minimum bar for anything shipped:

- Keyboard reachable and operable
- Visible focus state
- Contrast at least {{RATIO}}
- Labels on every input
- {{PROJECT_SPECIFIC}}

## Responsive

- **Breakpoints:** {{LIST}}
- **Approach:** {{mobile-first / desktop-first}}
- **What changes at each breakpoint:** {{RULE}}
