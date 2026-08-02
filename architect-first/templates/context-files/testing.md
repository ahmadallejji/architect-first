---
status: living
read-when: Before writing tests, or when deciding whether something needs one.
updated: {{DATE}}
---

# Testing

## Strategy

| Level | What it covers | Tool | When it runs |
|---|---|---|---|
| Unit | {{WHAT}} | {{TOOL}} | {{WHEN}} |
| Integration | {{WHAT}} | {{TOOL}} | {{WHEN}} |
| End-to-end | {{CRITICAL_FLOWS_ONLY}} | {{TOOL}} | {{WHEN}} |

## What must be tested

- {{THING}} — because {{CONSEQUENCE_IF_IT_BREAKS}}

## Deliberately not tested

Being explicit here is what keeps coverage honest.

| Not tested | Why | What we accept |
|---|---|---|

## Coverage expectation

{{TARGET_AND_WHAT_IT_APPLIES_TO}}

Coverage percentage is a smoke detector, not a goal. A tested module with no assertions about behavior passes coverage and catches nothing.

## Test conventions

- **Structure:** arrange / act / assert
- **Naming:** describe the behavior, not the function — `returns empty list when no records match`, not `test_get_records_2`
- **Fixtures:** {{WHERE_AND_HOW}}
- **What is mocked and what is real:** {{RULE}}

---

# Evaluation log

Append after each meaningful test run or QA pass. This is what makes the file worth reading later — a policy document alone is not context.

| Date | What was tested | Result | What it revealed |
|---|---|---|---|
