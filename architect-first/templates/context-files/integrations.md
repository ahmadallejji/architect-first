---
status: decided
read-when: Before calling an external service, or when one is failing.
updated: {{DATE}}
---

# Integrations

One section per external service.

**Never put credentials in this file.** Record where they live, not what they are.

---

## {{SERVICE_NAME}}

**What it does for us:** {{PURPOSE}}

**Owned by module:** {{THE_ONE_MODULE_THAT_TALKS_TO_IT}}

**Auth:** {{METHOD}} — credentials in {{WHERE — env var name, secret manager path}}

**Endpoints used:** {{LIST}}

**Rate limits:** {{LIMITS_AND_HOW_WE_STAY_UNDER_THEM}}

### Failure behavior

| Situation | What we do | What the user sees |
|---|---|---|
| Timeout | {{ACTION}} | {{UX}} |
| 4xx | {{ACTION}} | {{UX}} |
| 5xx | {{ACTION}} | {{UX}} |
| Rate limited | {{ACTION}} | {{UX}} |
| Fully down | {{ACTION}} | {{UX}} |

**Retry policy:** {{ATTEMPTS_BACKOFF_AND_WHAT_IS_NEVER_RETRIED}}

**Idempotency:** {{HOW_DUPLICATE_CALLS_ARE_HANDLED}}

### Replacement

**If this service disappears or triples in price:** {{WHAT_IT_WOULD_TAKE_TO_SWAP}}

**Alternatives considered:** {{LIST}}

**Lock-in level:** low / medium / high — {{WHY}}
