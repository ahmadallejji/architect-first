---
status: living
read-when: Something broke — check whether it has happened before.
updated: {{DATE}}
---

# Errors and fixes

One entry per incident. The last field is the one that pays: patterns across entries reveal whether the architecture has a systemic weakness rather than a run of bad luck.

---

## E-001 — {{SHORT_TITLE}}

**Date:** {{DATE}}
**Symptom:** {{WHAT_WAS_OBSERVED_NOT_WHAT_YOU_ASSUMED}}
**Root cause:** {{THE_ACTUAL_CAUSE}}
**Fix:** {{WHAT_CHANGED}}
**Would have prevented it:** {{THE_TEST_BOUNDARY_OR_CHECK_THAT_WOULD_HAVE_CAUGHT_IT}}
**Related risk:** {{R-NNN, if this was a recorded risk firing — or "none recorded"}}

---

## Patterns

Reviewed periodically. When three entries share a cause, that is an architecture finding, not three bugs.

| Pattern | Entries | What it suggests |
|---|---|---|
