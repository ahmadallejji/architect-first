#!/usr/bin/env sh
# architect-first installer — copies the skill into one or more agent platform
# skill directories. POSIX sh, no dependencies.
#
#   ./install.sh --claude --cursor            # into ./ (current repo)
#   ./install.sh --all --user                 # into your home directory
#   ./install.sh --codex --project ~/work/api # into a specific repo
#
# See ./docs/PLATFORMS.md for what each path means and how to invoke the skill.

set -eu

SKILL_NAME="architect-first"
SRC="$(cd "$(dirname "$0")" && pwd)/$SKILL_NAME"

TARGETS=""
SCOPE="project"
ROOT="."
FORCE=0

die() { printf 'error: %s\n' "$1" >&2; exit 1; }

add_target() {
  case " $TARGETS " in
    *" $1 "*) ;;
    *) TARGETS="$TARGETS $1" ;;
  esac
}

usage() {
  cat <<'EOF'
architect-first installer

Usage:
  ./install.sh [platforms] [scope] [--force]

Platforms (pick one or more):
  --claude     Claude Code
  --codex      OpenAI Codex (CLI, IDE extension, ChatGPT app)
  --cursor     Cursor
  --copilot    GitHub Copilot (VS Code, CLI, cloud agent)
  --replit     Replit Agent
  --all        every platform above

Scope:
  --project [path]   install into a repo (default: current directory)
  --user             install into your home directory, available everywhere

Other:
  --force      overwrite an existing architect-first install
  -h, --help   this message

Install paths:

  platform   project scope              user scope
  --------   --------------------       ----------------------
  claude     .claude/skills/            ~/.claude/skills/
  codex      .agents/skills/            ~/.agents/skills/
  cursor     .cursor/skills/            ~/.cursor/skills/
  copilot    .github/skills/            ~/.copilot/skills/
  replit     .agents/skills/            (Workspace Settings > Customization)

Notes:
  - .agents/skills/ is read by Codex, Copilot AND Replit, so --codex often
    covers all three. Only Cursor needs its own copy.
  - Copilot also reads .claude/skills/, so --claude covers Copilot too.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --claude)  add_target claude ;;
    --codex)   add_target codex ;;
    --cursor)  add_target cursor ;;
    --copilot) add_target copilot ;;
    --replit)  add_target replit ;;
    --all)     add_target claude; add_target codex; add_target cursor
               add_target copilot; add_target replit ;;
    --user)    SCOPE="user" ;;
    --project)
      SCOPE="project"
      if [ $# -gt 1 ] && [ "${2#-}" = "$2" ]; then ROOT="$2"; shift; fi
      ;;
    --force)   FORCE=1 ;;
    -h|--help) usage; exit 0 ;;
    *)         die "unknown option: $1 (try --help)" ;;
  esac
  shift
done

[ -f "$SRC/SKILL.md" ] || die "cannot find $SRC/SKILL.md — run this from the repo root"

if [ -z "$TARGETS" ]; then
  usage
  exit 0
fi

if [ "$SCOPE" = "user" ]; then
  HOME_DIR="${HOME:-${USERPROFILE:-}}"
  [ -n "$HOME_DIR" ] || die "cannot determine home directory"
else
  [ -d "$ROOT" ] || die "no such directory: $ROOT"
fi

installed=0
for t in $TARGETS; do
  if [ "$SCOPE" = "user" ]; then
    case "$t" in
      claude)  base="$HOME_DIR/.claude/skills" ;;
      codex)   base="$HOME_DIR/.agents/skills" ;;
      cursor)  base="$HOME_DIR/.cursor/skills" ;;
      copilot) base="$HOME_DIR/.copilot/skills" ;;
      replit)
        printf 'skip  replit — no user-scope directory. Install with --project, or add the skill in Workspace Settings > Customization.\n'
        continue ;;
    esac
  else
    case "$t" in
      claude)  base="$ROOT/.claude/skills" ;;
      codex)   base="$ROOT/.agents/skills" ;;
      cursor)  base="$ROOT/.cursor/skills" ;;
      copilot) base="$ROOT/.github/skills" ;;
      replit)  base="$ROOT/.agents/skills" ;;
    esac
  fi

  dest="$base/$SKILL_NAME"

  if [ -e "$dest" ] && [ "$FORCE" -eq 0 ]; then
    printf 'skip  %-8s %s already exists (use --force to overwrite)\n' "$t" "$dest"
    continue
  fi

  mkdir -p "$base"
  rm -rf "$dest"
  cp -R "$SRC" "$dest"
  printf 'ok    %-8s %s\n' "$t" "$dest"
  installed=$((installed + 1))
done

if [ "$installed" -gt 0 ]; then
  cat <<'EOF'

Done. Restart your agent so it picks up the new skill, then:

  Claude Code   /architect-first
  Codex         /skills, or $architect-first
  Cursor        just describe the project — it triggers on the description
  Copilot       /architect-first in agent mode
  Replit        just describe the project

Or in any of them, describe what you are about to build and it will trigger.
EOF
fi
