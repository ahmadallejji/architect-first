# Platform Adapters

Loaded at Phase 1, before anything else. Read it once, then stop thinking about platforms.

This skill runs on Claude Code, Codex, Cursor, GitHub Copilot, and Replit. Those agents do not share a tool vocabulary. Rather than write five versions of every phase, the phases name **four capabilities** — `ASK`, `FRESH_REVIEW`, `PARALLEL_EXPLORE`, `SCRATCH` — and this file binds each one to whatever the host actually provides.

---

## Step 0 — Identify the host

You almost always know already. If you genuinely do not, look for the signal rather than asking:

| Signal | Host |
|---|---|
| An `AskUserQuestion` tool exists | Claude Code |
| Skills were listed with file paths; `$name` mentions work | Codex |
| A `.cursor/` directory in the workspace, or Cursor-specific rules loaded | Cursor |
| A `.github/skills/` install path, or VS Code chat context | GitHub Copilot |
| A Replit workspace | Replit |

If you still cannot tell, **assume the minimal host** — the fallback column of every table below. The fallbacks work everywhere, including on Claude Code. Being wrong in that direction costs a little convenience; being wrong the other way means calling a tool that does not exist.

Do not announce the detection. Nobody needs a paragraph about which IDE they are sitting in.

---

## `ASK` — a batched question with your recommendation

Used throughout Phase 1, Phase 2, Phase 3 triage, and `sync` mode. This is the most frequent capability in the skill.

**The shape is the requirement, not the tool.** Every `ASK` carries: your recommendation first and marked `(Rec)`, two to four options, the risk you see, and an honest exit. Hard rule 4 — *every question ships with your own recommendation and the risk you see* — holds identically on all five platforms.

| Host | Binding |
|---|---|
| Claude Code | `AskUserQuestion`. Recommendation as the leading option, label suffixed `(Rec)`. Up to 4 questions per call. |
| Everything else | Numbered options in prose. Same content, same ordering, same `(Rec)` marker. |

**Fallback format** — use this exact shape, it reads cleanly in any chat window:

```
Auth approach. I'd put auth behind an interface from day one — you mentioned
enterprise clients, and enterprise means SSO inside a year. If auth is scattered
across handlers, adding SAML is a rewrite instead of an adapter.

  1. Interface from day one  (Rec) — one adapter to add SSO later
  2. Direct calls to the user table — faster now, rewrite later
  3. Buy it (Auth0/Clerk/WorkOS) — no auth code at all, monthly cost

Or tell me something else.
```

Batch related questions into one message — three numbered blocks in a single turn, not three turns. A wall of separate questions is the "form" failure mode that `references/interview.md` exists to prevent.

Never ask a bare question on any platform.

---

## `FRESH_REVIEW` — the Phase 3 skeptic

**This is the most important adapter in the file.** Get it wrong and Phase 3 becomes theater.

Phase 3 exists because by that point you have been in a cooperative conversation for thirty-plus messages and have agreed with things. The reviewer's entire value is that it has *no* history with this person. A self-review from inside the same context is not a weaker version of this — it is worthless, because the bias it exists to defeat is already loaded.

So: **`FRESH_REVIEW` means a context that has not seen the interview.** If you cannot get one, say so and log it. Never simulate one.

| Host | Binding |
|---|---|
| Claude Code | Dispatch one `general-purpose` subagent. Pass the briefing file path and the skeptic prompt from `references/adversarial-review.md` verbatim. |
| Codex | Same pattern via a sub-agent, or a fresh session pointed at the briefing file. |
| Cursor / Copilot / Replit | Human-in-the-loop handoff — see below. |

### The handoff (Cursor, Copilot, Replit)

These hosts cannot spawn a clean-context agent from inside the conversation. A human can, in about thirty seconds.

1. Write the briefing per `adversarial-review.md` Step 1, and **append the full skeptic prompt to the bottom of the same file** so the fresh chat is self-contained. Nothing to paste but one line.
2. Say exactly this, as one block:

```
Phase 3 needs a reviewer that hasn't seen this conversation — that's the whole
point of it, and I can't be that reviewer from in here.

I've written everything to .architect-first-review.md.

  1. Open a new chat in this same project
  2. Paste: Read .architect-first-review.md and follow the review prompt at the bottom.
  3. Paste its five sections back here and I'll triage them with you

Takes about two minutes. It routinely finds things I stopped noticing thirty
messages ago.
```

3. When they paste the findings back, triage them exactly as `adversarial-review.md` Step 3 describes. Do not pre-filter, including findings you already considered and dismissed.

### If the user declines the handoff

Legitimate — it costs them a context switch. But it is a real reduction in what this skill delivers, so it gets recorded like any other accepted risk:

> `context/risks.md` — "Skeptic review declined on <date>. Architecture was reviewed by one context only, which carries the agreement bias Phase 3 exists to defeat. User's reason: <verbatim>."

Then continue to Phase 4.

**Never** write findings yourself and present them as a review. An invented review is worse than a skipped one: it produces a `risks.md` that future sessions will trust.

---

## `PARALLEL_EXPLORE` — reading an existing codebase

Used only in `retrofit` mode, Step 1.

| Host | Binding |
|---|---|
| Claude Code | Dispatch `Explore` agents in parallel with specific assignments — one for module structure and the import graph, one for the data layer, one for entry points and integrations. |
| Codex | Sub-agents if available; otherwise the fallback. |
| Everything else | Sequential targeted reads. |

**Fallback:** work the priority order in `retrofit.md` Step 1 — entry points and layout, existing docs, dependency manifest, module structure and imports, data layer, boundaries, tests, git history — and stop at the point where you can fill in the Step 2 template. You do not need to read the whole repo; you need to answer eight specific questions.

Do not skip the git-history step under any host. `git log --stat` over the last few months is one command, and files that change together are the most honest coupling signal available.

When running the fallback on a large repo, say plainly that coverage is narrower than a parallel sweep and name what you did not read. An unstated gap in retrofit becomes a confident wrong entry in `architecture.md`.

---

## `SCRATCH` — temporary working files

The briefing file, and anything else that should not survive the session.

| Host | Binding |
|---|---|
| Claude Code | The session scratchpad directory, if one is provided. |
| Everything else | `.architect-first-review.md` at the target path. |

On the fallback path: if you are creating a `.gitignore` in this run, add `.architect-first-*` to it. Delete the file once Phase 3 triage is complete — **except** when the review ran as a human handoff and the user may want to re-open it; in that case ask before deleting.

---

## Hooks — Claude Code only

`templates/hooks.claude-code.json` uses Claude Code's hook schema. It works nowhere else.

| Host | Reality |
|---|---|
| Claude Code | Offer the hooks per `scaffold.md` Step 10. Opt-in, off by default. |
| Cursor | Has a hooks system with a different schema. Mention it exists; do not generate config for it. |
| Codex / Copilot / Replit | No equivalent. Do not offer. |

Say "no hook equivalent on this platform — the write-triggers in `AGENTS.md` are the mechanism instead" rather than inventing configuration. A config file for a system that will not read it is worse than nothing: it looks like coverage.

---

## What does not change per platform

Everything that matters, which is the point of keeping this file short:

- The ten lenses and the objection quality bar
- The objection quota, and the resolved / accepted / rejected triage
- The emission matrix, the decided/living split, and the size caps
- The skeptic prompt itself — it is plain prose and needs no adaptation
- The eight hard rules in `SKILL.md`

If you find yourself wanting to relax a hard rule because "this platform is different" — it is not. The rules are about the conversation, and the conversation is the same everywhere.
