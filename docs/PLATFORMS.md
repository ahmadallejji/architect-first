# Platforms

Where `architect-first` installs on each agent, how to invoke it, and what differs.

Verified August 2026. Vendor paths change — if something here is stale, the vendor docs linked at the bottom win, and a PR fixing this file is welcome.

---

## The paths

| Platform | Project scope | User scope | Invoke |
|---|---|---|---|
| **Claude Code** | `.claude/skills/architect-first/` | `~/.claude/skills/` | `/architect-first` |
| **Codex** (CLI, IDE ext, ChatGPT app) | `.agents/skills/architect-first/` | `~/.agents/skills/` | `/skills`, or `$architect-first` |
| **Cursor** | `.cursor/skills/architect-first/` | `~/.cursor/skills/` | auto, on the description |
| **GitHub Copilot** (VS Code, CLI, cloud agent) | `.github/skills/architect-first/` | `~/.copilot/skills/` | `/architect-first` in agent mode |
| **Replit Agent** | `.agents/skills/architect-first/` | Workspace Settings → Customization | auto, on the description |

### Overlaps worth exploiting

- **`.agents/skills/` is read by Codex, Copilot, and Replit.** One directory, three platforms. `./install.sh --codex` is often all a repo needs.
- **Copilot also reads `.claude/skills/` and `.agents/skills/`.** A Claude Code install covers Copilot for free.
- **Only Cursor requires its own copy.** It does not read the other directories.

So the maximal-coverage two-flag install is:

```sh
./install.sh --claude --cursor     # covers Claude Code, Copilot, and Cursor
./install.sh --codex --cursor      # covers Codex, Copilot, Replit, and Cursor
```

### The folder name is load-bearing

The skill directory must be named `architect-first`, matching `name:` in the SKILL.md frontmatter. Copilot **silently fails to load** a skill whose folder name doesn't match — no error, it just never appears. Don't rename it.

---

## Per-platform notes

### Claude Code

The reference implementation. Everything works: `AskUserQuestion` for batched questions, a `general-purpose` subagent for the Phase 3 skeptic review, parallel `Explore` agents in `retrofit` mode, and the optional hooks in `templates/hooks.claude-code.json`.

Claude Code does **not** read `AGENTS.md`, so the skill emits a `CLAUDE.md` pointer containing `@AGENTS.md`. The `@`-import pulls the real contract in at session start.

### Codex

Reads `AGENTS.md` directly — no pointer file needed.

Codex scans `.agents/skills` in every directory from your working directory up to the repository root, so a skill checked in at the repo root is available from any subfolder. Personal skills go in `~/.agents/skills/`.

Codex loads each skill's name, description, and file path at startup, and pulls the full `SKILL.md` only when it selects the skill. With many skills installed it shortens descriptions to fit a budget — `architect-first`'s description leads with its trigger condition for this reason.

### Cursor

Reads `AGENTS.md` directly. The skill offers an optional `.cursor/rules/context-contract.mdc` pointer, but it's belt-and-braces — decline it unless you want the pointer always in context rather than loaded on demand.

Cursor has a hooks system, but its schema differs from Claude Code's. The skill will mention hooks exist and decline to generate config it can't verify.

Skills are discovered by `description`, so invoke by describing what you're building rather than looking for a slash command.

### GitHub Copilot

Reads three project locations — `.github/skills/`, `.claude/skills/`, `.agents/skills/` — and three personal ones — `~/.copilot/skills/`, `~/.claude/skills/`, `~/.agents/skills/`. Any of them works.

`AGENTS.md` is read only when the `chat.useAgentsMdFile` setting is enabled, so the skill emits `.github/copilot-instructions.md` as a pointer, which works either way.

In a monorepo, enable `chat.useCustomizationsInParentRepositories` to pick up skills from the parent repository root. Extra skill directories can be added via `chat.agentSkillsLocations`.

### Replit

Skills live in the project's `.agents/skills/` directory; Agent reads every skill's name and description each chat and loads the body when it's relevant. Custom Instructions (Workspace Settings → Customization) are the always-on layer and apply across projects.

Replit reads `AGENTS.md`, and the skill also emits a `replit.md` pointer since that's where Agent looks first.

---

## What degrades where

| Capability | Claude Code | Codex | Cursor | Copilot | Replit |
|---|---|---|---|---|---|
| Batched questions with recommendations | native tool | prose | prose | prose | prose |
| Phase 3 skeptic review | subagent | subagent | handoff | handoff | handoff |
| Parallel codebase reads (`retrofit`) | yes | yes | sequential | sequential | sequential |
| Hooks | included | none | different schema | none | none |

**Only the skeptic review is a real loss**, and only if you skip it.

That phase exists because after thirty messages of cooperative conversation, the agent has accumulated agreement bias — and no amount of "be critical" instruction fixes that. What fixes it is a context that hasn't been in the conversation. A subagent is one way to get that. A new chat window is another, and it works identically.

So on Cursor, Copilot, and Replit the skill writes a self-contained briefing to `.architect-first-review.md`, then asks you to:

1. Open a new chat in the same project
2. Paste: `Read .architect-first-review.md and follow the review prompt at the bottom.`
3. Paste the five sections it returns back into the original chat

Two minutes. If you decline, the skill records it in `context/risks.md` as an accepted risk and continues — it will not write its own findings and present them as a review.

The prose fallback for questions is a formatting difference, not a capability loss. Same recommendation, same named risk, same options, rendered as a numbered list instead of a picker.

---

## Sources

- [Agent Skills open standard](https://agentskills.io) · [spec repo](https://github.com/agentskills/agentskills)
- [AGENTS.md convention](https://agents.md)
- [Codex — Build skills](https://developers.openai.com/codex/skills)
- [VS Code — Use Agent Skills](https://code.visualstudio.com/docs/agent-customization/agent-skills)
- [Replit — Custom skills and instructions](https://replit.com/blog/custom-skills)
- [Cursor docs](https://docs.cursor.com)
