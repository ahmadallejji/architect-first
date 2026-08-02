<#
.SYNOPSIS
architect-first installer — copies the skill into one or more agent platform
skill directories.

.EXAMPLE
.\install.ps1 -Claude -Cursor
Install into the current repo for Claude Code and Cursor.

.EXAMPLE
.\install.ps1 -All -User
Install into your user profile, available in every project.

.EXAMPLE
.\install.ps1 -Codex -Project C:\work\api
Install into a specific repo.

.NOTES
See docs\PLATFORMS.md for what each path means and how to invoke the skill.
#>

[CmdletBinding()]
param(
    [switch]$Claude,
    [switch]$Codex,
    [switch]$Cursor,
    [switch]$Copilot,
    [switch]$Replit,
    [switch]$All,
    [switch]$User,
    [string]$Project = ".",
    [switch]$Force,
    [switch]$Help
)

$ErrorActionPreference = "Stop"
$SkillName = "architect-first"
$Src = Join-Path $PSScriptRoot $SkillName

function Show-Usage {
    Write-Host @'
architect-first installer

Usage:
  .\install.ps1 [platforms] [scope] [-Force]

Platforms (pick one or more):
  -Claude     Claude Code
  -Codex      OpenAI Codex (CLI, IDE extension, ChatGPT app)
  -Cursor     Cursor
  -Copilot    GitHub Copilot (VS Code, CLI, cloud agent)
  -Replit     Replit Agent
  -All        every platform above

Scope:
  -Project <path>   install into a repo (default: current directory)
  -User             install into your user profile, available everywhere

Other:
  -Force      overwrite an existing architect-first install
  -Help       this message

Install paths:

  platform   project scope         user scope
  --------   -------------------   --------------------------
  claude     .claude\skills\       %USERPROFILE%\.claude\skills\
  codex      .agents\skills\       %USERPROFILE%\.agents\skills\
  cursor     .cursor\skills\       %USERPROFILE%\.cursor\skills\
  copilot    .github\skills\       %USERPROFILE%\.copilot\skills\
  replit     .agents\skills\       (Workspace Settings > Customization)

Notes:
  - .agents\skills\ is read by Codex, Copilot AND Replit, so -Codex often
    covers all three. Only Cursor needs its own copy.
  - Copilot also reads .claude\skills\, so -Claude covers Copilot too.
'@
}

if ($Help) { Show-Usage; exit 0 }

if (-not (Test-Path (Join-Path $Src "SKILL.md"))) {
    Write-Error "cannot find $Src\SKILL.md - run this from the repo root"
}

$targets = @()
if ($All) { $targets = @("claude", "codex", "cursor", "copilot", "replit") }
else {
    if ($Claude)  { $targets += "claude" }
    if ($Codex)   { $targets += "codex" }
    if ($Cursor)  { $targets += "cursor" }
    if ($Copilot) { $targets += "copilot" }
    if ($Replit)  { $targets += "replit" }
}

if ($targets.Count -eq 0) { Show-Usage; exit 0 }

if ($User) {
    # $HOME is a read-only automatic variable in PowerShell - do not assign to it.
    $userHome = $env:USERPROFILE
    if (-not $userHome) { $userHome = $HOME }
    if (-not $userHome) { Write-Error "cannot determine home directory" }
} else {
    if (-not (Test-Path $Project)) { Write-Error "no such directory: $Project" }
    $root = (Resolve-Path $Project).Path
}

$installed = 0
foreach ($t in ($targets | Select-Object -Unique)) {
    if ($User) {
        if ($t -eq "replit") {
            Write-Host "skip  replit   - no user-scope directory. Install with -Project, or add the skill in Workspace Settings > Customization."
            continue
        }
        $base = switch ($t) {
            "claude"  { Join-Path $userHome ".claude\skills" }
            "codex"   { Join-Path $userHome ".agents\skills" }
            "cursor"  { Join-Path $userHome ".cursor\skills" }
            "copilot" { Join-Path $userHome ".copilot\skills" }
        }
    } else {
        $base = switch ($t) {
            "claude"  { Join-Path $root ".claude\skills" }
            "codex"   { Join-Path $root ".agents\skills" }
            "cursor"  { Join-Path $root ".cursor\skills" }
            "copilot" { Join-Path $root ".github\skills" }
            "replit"  { Join-Path $root ".agents\skills" }
        }
    }

    $dest = Join-Path $base $SkillName

    if ((Test-Path $dest) -and (-not $Force)) {
        Write-Host ("skip  {0,-8} {1} already exists (use -Force to overwrite)" -f $t, $dest)
        continue
    }

    New-Item -ItemType Directory -Force -Path $base | Out-Null
    if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
    Copy-Item -Recurse $Src $dest
    Write-Host ("ok    {0,-8} {1}" -f $t, $dest)
    $installed++
}

if ($installed -gt 0) {
    Write-Host @'

Done. Restart your agent so it picks up the new skill, then:

  Claude Code   /architect-first
  Codex         /skills, or $architect-first
  Cursor        just describe the project - it triggers on the description
  Copilot       /architect-first in agent mode
  Replit        just describe the project

Or in any of them, describe what you are about to build and it will trigger.
'@
}
