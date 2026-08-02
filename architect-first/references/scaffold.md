# Scaffold

Loaded at Phase 5. How to create the project folder.

## The governing rule

**Everything written here comes from what the user declared in the interview. Nothing comes from your preferences.**

You captured the stack in lens 9 — languages, frameworks, database, package manager, runtime versions, hosting. The `.gitignore`, the starter config, and the folder skeleton are derived from those answers and from nowhere else.

If the stack is unknown, incomplete, or the user has not decided: **write the minimal generic set and say so out loud.** Do not fill the gap with a guess. A `.gitignore` for a framework they did not choose is worse than no `.gitignore` — it silently signals a decision nobody made.

---

## Step 1 — Confirm the file list

Before creating anything, print every path you are about to write and get a yes.

```
About to create at <target path>:

  .git/                     (git init)
  .gitignore                (<stack> patterns)
  README.md
  AGENTS.md                 (context contract — the real one)
  CLAUDE.md                 (3-line pointer to AGENTS.md)
  context/
    INDEX.md
    overview.md
    architecture.md
    decisions.md
    progress.md
    risks.md
    session-primer.md
    data-model.md
    ai-workflow.md
  src/
    core/README.md
    api/README.md
    integrations/README.md
  <starter config files, named individually>

Not creating (conditions not met): boundaries.md, ui-context.md,
code-standards.md, errors.md, integrations.md, glossary.md, backlog.md

Proceed?
```

Naming what you are *not* creating matters as much as what you are. It shows the emission matrix was applied deliberately rather than files being forgotten.

---

## Step 2 — Target folder

- If the folder does not exist, create it.
- **If the folder exists and is not empty, stop and ask.** Never write into a non-empty directory without explicit confirmation — you may be about to overwrite someone's work.
- If a `.git` directory already exists, skip `git init` and say so.

Use the path the user confirmed in Phase 1. Do not invent a location, do not "helpfully" nest it inside a folder you think is tidier.

---

## Step 3 — git init

```
git init
```

Then check whether the environment has a default branch configured. If the created branch is not what the user's team uses, mention it — do not silently rename.

Do not make an initial commit. The user has not seen the files yet. Leave everything staged-able and let them review first. Mention that as the suggested next step.

---

## Step 4 — .gitignore

Built from the declared stack. Always include, regardless of stack:

```
# Environment
.env
.env.*
!.env.example

# OS
.DS_Store
Thumbs.db

# Editor
.vscode/
.idea/
*.swp
```

Then append the patterns for the declared stack — dependency directories, build output, caches, compiled artifacts, virtual environments, lock files if the team's convention excludes them.

**Do not add patterns for tools that were not mentioned.** A `.gitignore` listing four frameworks the project does not use tells the next reader nothing about this project.

**Never ignore `context/`.** It is a first-class tracked artifact — that is the entire point. If a teammate's global gitignore might catch it, say so.

---

## Step 5 — README.md

Short, for humans arriving at the repo. Not a substitute for `context/`.

```markdown
# <project name>

<the two-sentence "what this is" from overview.md>

## Status
<one line — points at context/progress.md>

## Getting started
<install and run commands for the declared stack; if unknown, write
"TBD — stack not finalized" rather than guessing commands>

## Architecture
See [context/INDEX.md](context/INDEX.md) — the source of truth for this project.

## Working on this
Read [AGENTS.md](AGENTS.md) before making changes. It defines which files must
be read first and which require approval to change.
```

Do not write installation commands you have not confirmed. A wrong `npm install` in a Python project is the first thing a new contributor hits.

---

## Step 6 — Starter config

Only for what the user declared, and only files that are genuinely near-empty scaffolding:

| Declared | Reasonable to create |
|---|---|
| Node/TypeScript | `package.json` (name, private, scripts placeholder), `tsconfig.json` if TS declared |
| Python | `pyproject.toml` or `requirements.txt` — whichever they named |
| Go | `go.mod` with the module path they gave |
| Rust | `Cargo.toml` |
| Any + Docker declared | `Dockerfile`, `docker-compose.yml` — only if they said Docker |
| Any + env vars needed | `.env.example` with variable **names only**, never values |

**Rules:**
- Never add dependencies they did not name. An empty dependency list is honest; a guessed one is a decision you made for them.
- Never pin versions they did not specify.
- `.env.example` gets names and a comment per variable. Never a real value, never a plausible-looking fake that someone might commit.
- If unsure whether a config file is wanted, ask. One extra question beats a file they have to delete.

---

## Step 7 — Module skeleton

Create the directory for each module in `architecture.md`, each containing a `README.md`:

```markdown
# <module name>

**Owns:** <one line — what this module is responsible for>

**May depend on:** <modules, or "nothing">

**May never depend on:** <modules>

**Contract:** <what this module exposes to others>
```

This is the cheapest boundary enforcement available. When someone is about to add an import that violates the rule, the rule is sitting in the folder they are working in — not three files away in `context/`.

Use the module names and dependency directions from `architecture.md` exactly. If they conflict, `architecture.md` wins and you have a bug to fix.

Do not create source files. No `index.ts`, no `__init__.py`, no `main.go`. The skill stops before code.

---

## Step 8 — AGENTS.md, then the platform pointers

This is the file that makes everything else work — without it, future sessions never load `context/` and the folder is decoration.

### 8a — Write `AGENTS.md`

From `templates/project-agents-md.md`. Fill in from the interview: project identity, declared stack, run commands (only if confirmed), module tree, and the context contract.

`AGENTS.md` is the [open convention](https://agents.md) read natively by Codex, Cursor, Copilot, Replit, Gemini CLI, Zed, Aider, and others. One file, one contract.

If the target repo already has an `AGENTS.md` or a `CLAUDE.md`, **do not overwrite** — show the block to append and ask.

### 8b — Offer the pointers

Claude Code does not read `AGENTS.md`; Copilot and Replit prefer their own filenames. Each of those gets a three-line file pointing at the real one. Emit only for the platforms named in `agent_platforms` (Phase 1 classification), using `templates/pointers/`:

| Platform | File |
|---|---|
| Claude Code | `CLAUDE.md` |
| GitHub Copilot | `.github/copilot-instructions.md` |
| Replit | `replit.md` |
| Cursor | `.cursor/rules/context-contract.mdc` — optional, offer it; Cursor reads `AGENTS.md` natively |
| Codex | nothing — reads `AGENTS.md` directly |

**Never write the contract into more than one file.** Two copies means two architectures the first time someone edits one, and no way to tell which is real. The pointers are pointers.

If a pointer file already exists in the repo, append the pointer line rather than replacing it, and show the diff.

---

## Step 9 — context/ files

Per `emission-matrix.md` and `file-specs.md`. Templates in `templates/context-files/`.

Fill them with real content from the interview. **A template section with nothing real to put in it gets deleted, not filled with a placeholder.**

---

## Step 10 — Hooks offer

**Claude Code only.** Skip this step entirely on other hosts — see `references/platform-adapters.md`.

Optional, off by default, never installed without an explicit yes.

> "I can add two hooks that keep the living logs current: one reminds you to update `progress.md` and `session-primer.md` when a session ends, and one flags edits that touch module boundaries without a corresponding entry in `decisions.md`. They go in `.claude/settings.json`. They're genuinely useful and also genuinely capable of being annoying — plenty of teams skip them. Want them?"

If yes: read `templates/hooks.claude-code.json`, merge into `.claude/settings.json` — **merge, never overwrite**, that file may already have content — and show the diff before writing.

If the repo is shared, note that `.claude/settings.json` is committed and affects teammates, while `.claude/settings.local.json` is personal. Let them choose.

On Codex, Copilot, and Replit there is no hook equivalent — say so plainly and point at the write-triggers table in `AGENTS.md` as the mechanism instead. Cursor has hooks with a different schema; mention they exist, but do not generate config for them. A config file for a system that will not read it looks like coverage and is not.

---

## Step 11 — Report

```
Created at <path>:
  AGENTS.md — the context contract
  <pointers, if any> — CLAUDE.md, .github/copilot-instructions.md, replit.md
  <N> context files (<list>)
  <M> module folders
  git initialized, <K> files staged-able

Not created: <files whose conditions were not met>

Next: review the files, then commit. Start building in a fresh session —
it will read AGENTS.md, follow it into context/, and pick up slice 1 from
context/progress.md.
```

Then stop. Do not begin implementing.

---

## Cross-platform notes

- Write paths with forward slashes in all generated content. They work everywhere, including on Windows.
- Never write an absolute path into a generated file. Everything relative to the project root.
- Do not assume a shell. If you must run a command, `git init` is the only one required, and it is the same everywhere.
- Do not create files whose names differ only by case — case-insensitive filesystems will collide them.
