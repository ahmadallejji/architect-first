# architect-first

An agent skill that architects a project **before** it gets built — and pushes back instead of agreeing with you.

Runs on **Claude Code, Codex, Cursor, GitHub Copilot, and Replit.**

---

## The problem

Two problems, actually.

**One:** projects break every time a feature is added. Not because the code is bad, but because nobody decided out loud which module owns what, which direction dependencies run, and where change was expected to land. Those decisions get made implicitly, by whoever touches the file first.

**Two:** the normal workflow — paste your project idea into Claude Code, hit plan mode — gives you a planner that *agrees with you*. It asks clarifying questions. It doesn't ask hard ones. Bad architecture gets planned instead of caught, and you find out in month six.

## What this does

Replaces that plan-mode step. You describe a project; the skill interviews you like a senior engineer who has cleaned up after three systems that failed this exact way — stress-testing your claims, offering its own recommendations, naming the specific ways your design breaks.

Then it creates the project folder: `AGENTS.md` at the root pointing into a `context/` folder that becomes the durable source of truth every future session reads.

```
your-project/
├── AGENTS.md              # context contract — read this first, this needs approval
├── CLAUDE.md              # 3-line pointer at AGENTS.md (only if you use Claude Code)
├── README.md
├── .gitignore
├── src/
│   ├── core/README.md     # owns X, may depend on Y, may never depend on Z
│   └── api/README.md
└── context/
    ├── INDEX.md           # router
    ├── overview.md        # what, why, non-goals, kill criteria
    ├── architecture.md    # modules, dependency rules, change-vector map
    ├── decisions.md       # ADRs — with rejected alternatives
    ├── progress.md        # build order, vertical slices
    ├── risks.md           # objections you overrode, in your own words
    └── session-primer.md  # what a fresh session reads first
```

Only the files your project actually needs. No UI? No `ui-context.md`. Never runs in production? No `errors.md`. **A folder of half-empty templates trains everyone to stop reading it.**

The contract lives in exactly one file. `AGENTS.md` is the [open convention](https://agents.md) that Codex, Cursor, Copilot, and Replit read natively; the per-platform files it emits alongside it (`CLAUDE.md`, `.github/copilot-instructions.md`, `replit.md`) are three lines each and carry no content of their own. Two copies of a contract means two architectures the first time someone edits one.

---

## Install

```sh
git clone https://github.com/ahmadallejji/architect-first
cd architect-first
./install.sh --claude          # or --codex --cursor --copilot --replit --all
```

Windows:

```powershell
git clone https://github.com/ahmadallejji/architect-first
cd architect-first
.\install.ps1 -Claude
```

Add `--user` / `-User` to install once for every project instead of into the current repo. Run with no flags to print the path table and exit.

No dependencies. No Python, no Node, no build step. It is markdown.

### Where it goes, and how to run it

| Platform | Project install | User install | Invoke with |
|---|---|---|---|
| **Claude Code** | `.claude/skills/` | `~/.claude/skills/` | `/architect-first` |
| **Codex** | `.agents/skills/` | `~/.agents/skills/` | `/skills`, or `$architect-first` |
| **Cursor** | `.cursor/skills/` | `~/.cursor/skills/` | auto — describe the project |
| **GitHub Copilot** | `.github/skills/` | `~/.copilot/skills/` | `/architect-first` in agent mode |
| **Replit** | `.agents/skills/` | Workspace Settings → Customization | auto — describe the project |

On every platform you can also just describe what you're about to build; the skill triggers on its own description.

Two shortcuts worth knowing: `.agents/skills/` is read by **Codex, Copilot, and Replit**, so one directory covers three. And Copilot also reads `.claude/skills/`, so a Claude Code install covers it for free. Only Cursor insists on its own copy.

**Manual install:** copy the inner `architect-first/` folder into any path in the table. The folder name must stay `architect-first` — it has to match the `name:` in the frontmatter or Copilot silently drops it.

Full per-platform detail, including caveats: [docs/PLATFORMS.md](docs/PLATFORMS.md).

---

## Use

```
/architect-first
```
…then describe your project. Or just describe it — the skill triggers on its own when you're starting something.

**Three modes:**

| Mode | For |
|---|---|
| `init` | A new project. Full interview, then scaffolds the folder. *Default.* |
| `retrofit` | An existing codebase. Reads the code first, then interviews the gap between what you meant and what you built. |
| `sync` | Drift check. Has the code moved away from what `context/` says? Also works as a pre-merge review. |

**Three depths, picked at the start:**

| Tier | Questions | For |
|---|---|---|
| `quick` | ~8 | Small tools, weekend projects |
| `standard` | ~18 | Real products, anything with a database |
| `deep` | ~30+ | Multi-service platforms, anything a team maintains for years |

---

## How it avoids being a yes-man

Telling a model "be skeptical" produces two turns of pushback and then a return to agreeing. So it isn't an instruction here — it's a set of mechanisms:

**Objections must be falsifiable.** A finding only counts if it names a specific trigger and a specific consequence. "Consider scalability" is banned outright. This is:

> "Your `sessions` table has no tenant column. The first time you onboard a second client, every session lookup returns rows from both tenants — and you find out when a user reports seeing another company's data."

**An objection quota gates each phase.** 3 / 5 / 8 concrete objections by tier, before the skill is allowed to propose an architecture.

**A fresh context red-teams the result.** After the interview, a reviewer with no memory of the conversation reports contradictions, unstated assumptions, and the three most likely reasons this needs rework in six months. It has never agreed with you about anything — that's the point. On Claude Code and Codex that's a subagent; elsewhere it's a two-minute handoff to a new chat window, which works just as well because the value is the empty context, not the automation.

**Overriding an objection doesn't delete it.** It goes into `risks.md` verbatim, with your own reason, dated. In eight months when the thing happens, that file is the difference between "nobody saw this coming" and "we chose this, here's why."

**It never picks your stack.** It interrogates the one you picked: what it locks you into, the exit cost, what breaks at 10x, whether your team knows it.

---

## The part that actually prevents breakage

Everything above is setup for one table.

The interview asks you to name the 8–10 things most likely to change in the next 6–12 months — a new integration, a second client type, the auth provider, pricing, the team growing. Then every one of them gets a row:

| Change vector | Absorbing module | Why it does not ripple | Cost if wrong |
|---|---|---|---|
| Add WhatsApp alongside email | `notifications` | Channels sit behind one interface; order flow never names a channel | Low — one adapter |
| Second tenant | `core/tenancy` | Tenant key on every queried table, enforced at the repository | High if deferred — schema migration under load |

**A vector with an empty "absorbing module" cell is an architectural hole you found for free**, before it cost anything. That row stays visible in `architecture.md` until it's filled.

---

## Why the docs don't rot

Most generated documentation is written once and abandoned. Four things fight that:

1. **Every file declares `status: decided` or `living`.** `decided` files need human approval and an ADR to change — an agent can't quietly rewrite the architecture while "updating progress." `living` files are append-mostly and updated as normal work.
2. **Every file declares `read-when:`** — a trigger, not a topic. Future sessions can decide whether to spend context on it.
3. **The generated `AGENTS.md` carries the contract** — which files to read before coding, which need approval, what to update and when. Without this, `context/` is decoration.
4. **`sync` mode finds drift** — modules in code but not in `architecture.md`, imports that violate a stated rule, risks whose trigger already fired. It proposes; it never auto-writes to a `decided` file. Letting a violation quietly become the new rule is exactly how architecture erodes.

Optional hooks are included, **off by default**, Claude Code only. They're genuinely useful and genuinely capable of being annoying — plenty of teams should skip them.

---

## What it doesn't do

- **Doesn't write code.** It stops at architecture and a build order, then hands off to `/plan`, plan mode, or whatever you use. The point is that building starts in a *fresh* session that reads `AGENTS.md` → `context/`, not one full of interview transcript.
- **Doesn't produce a ticket-level task list.** Vertical slices with done-criteria, in dependency order. Your planner takes it from there.
- **Doesn't choose your stack.**
- **Doesn't propose a rewrite in `retrofit` mode.** It records the gap and sizes it. You decide.

---

## What differs between platforms

Three things degrade outside Claude Code and Codex. Everything else — the lenses, the objection bar, the quota, the emission matrix, the decided/living split — is identical everywhere.

| | Claude Code | Codex | Cursor / Copilot / Replit |
|---|---|---|---|
| **Skeptic review** | subagent | subagent | copy-paste handoff to a new chat |
| **Hooks** | included, opt-in | none exist | none exist (Cursor's use a different schema) |
| **`retrofit` code reading** | parallel agents | parallel agents | sequential, and it says so |

The skeptic review is the one that matters, and the handoff is deliberately not automated away: what makes that phase work is a context that hasn't been in the conversation, and a new chat window is exactly that. The skill writes a self-contained briefing file, you paste one line into a fresh chat, and you paste the findings back. If you skip it, that gets logged in `risks.md` as an accepted risk — the skill will not write its own findings and call them a review.

How each capability binds to each host lives in `references/platform-adapters.md`.

---

## Structure

```
architect-first/                     # repo
├── README.md
├── install.sh / install.ps1
├── docs/PLATFORMS.md                # per-platform paths, invocation, caveats
└── architect-first/                 # the skill — this is what gets copied
    ├── SKILL.md                     # phases, hard rules
    ├── references/
    │   ├── platform-adapters.md     # ASK / FRESH_REVIEW / PARALLEL_EXPLORE / SCRATCH
    │   ├── interview.md             # the 10 lenses + objection quality bar
    │   ├── adversarial-review.md    # the skeptic prompt
    │   ├── emission-matrix.md       # which files get written, and when not to
    │   ├── file-specs.md            # what belongs in each file
    │   ├── scaffold.md              # folder creation, stack-declared config
    │   ├── retrofit.md
    │   └── sync.md
    └── templates/
        ├── context-files/           # 17 templates
        ├── pointers/                # thin per-platform stubs
        ├── project-agents-md.md
        └── hooks.claude-code.json
```

Reference files load on demand, not up front — the skill stays cheap until it needs the detail.

---

## Notes

Works on any stack, any OS, in any repo. Nothing writes an absolute path; everything is relative to the project you point it at.

Adapt it. The lenses in `references/interview.md` are the opinionated part — if your domain has a failure mode that keeps biting you, add a lens for it. That's the file to edit.

MIT licensed. Built on the [Agent Skills](https://agentskills.io) open standard.
