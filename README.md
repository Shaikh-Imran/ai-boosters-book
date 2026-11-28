<div align="center">
  <img src="assets/icon-1.png" alt="s10i-claude-plugin-icon" width="360" />

  <h1>s10i-claude-plugins</h1>

  <p>
    <a href="./CHANGELOG.md"><img src="https://img.shields.io/badge/version-0.6.0-blue.svg" alt="Version" /></a>
    <a href="https://claude.ai/code"><img src="https://img.shields.io/badge/Claude_Code-Plugin-6B4FBB?logo=anthropic&logoColor=white" alt="Claude Code Plugin" /></a>
    <a href="https://antigravity.google"><img src="https://img.shields.io/badge/Antigravity-Skill-4285F4?logo=google&logoColor=white" alt="Antigravity Skill" /></a>
    <a href="https://agentskills.io"><img src="https://img.shields.io/badge/Agent_Skills-Standard-00B4D8" alt="Agent Skills Standard" /></a>
    <a href="./LICENSE"><img src="https://img.shields.io/badge/license-MIT-green.svg" alt="License: MIT" /></a>
    <a href="#available-plugins"><img src="https://img.shields.io/badge/plugins-6-orange.svg" alt="Plugins" /></a>
    <a href="#available-plugins"><img src="https://img.shields.io/badge/platform-macOS%20%7C%20Windows%20%7C%20Linux-lightgrey.svg" alt="Platform" /></a>
  </p>

  <p>
    Productivity plugins and skills for AI coding agents by <b>Imran Shaikh</b> (<a href="https://github.com/shaikh-imran">@Shaikh-Imran</a>).
  </p>
  <p>
    Works with <a href="https://claude.ai/code">Claude Code</a> · <a href="https://antigravity.google">Antigravity</a> · <a href="https://github.com/openai/codex">Codex</a> · <a href="https://opencode.ai">OpenCode</a> · <a href="https://cursor.com">Cursor</a> · <a href="https://github.com/features/copilot">Copilot</a> and any tool supporting the <a href="https://agentskills.io">Agent Skills</a> standard.
  </p>
</div>

---

## Table of Contents

- [Cross-platform skills (all tools)](#cross-platform-skills)
- [Notification hooks across harnesses](#notification-hooks-across-harnesses)
- [Adding this Marketplace (Claude Code)](#adding-this-marketplace)
  - [Alternate way to Add this Marketplace](#alternate-way-to-add-this-marketplace)
- [Using with other AI tools](#using-with-other-ai-tools)
- [Available Plugins (Claude Code)](#available-plugins-claude-code)
- [Plugin Details (Claude Code)](#plugin-details-claude-code)
  - [noti-toasti-mac](#noti-toasti-mac)
  - [noti-toasti-windows](#noti-toasti-windows)
  - [metero](#metero)
  - [namer-cr](#namer-cr)
  - [ai-no](#ai-no)
  - [build-bouncer](#build-bouncer)
- [Changelog](#changelog)
- [License](#license)

---

## Cross-platform skills

These skills follow the [Agent Skills](https://agentskills.io) open standard and work in **any** tool that discovers `SKILL.md` files, including Antigravity, Claude Code, Codex, OpenCode, Cursor, Copilot, and others.

| Skill | Description | Location |
|---|---|---|
| [`ai-no`](./plugins/ai-no/skills/ai-no/SKILL.md) | Removes AI writing patterns and corporate filler from text, rewriting it into direct, natural prose | `plugins/ai-no/skills/ai-no/` |
| [`build-bouncer`](./plugins/build-bouncer/skills/build-bouncer/SKILL.md) | Runs build, test, lint, and clean commands with quiet flags and error-only output across 7 ecosystems | `plugins/build-bouncer/skills/build-bouncer/` |

### Marketplace and plugin layout

Every shared plugin lives once under `plugins/` with no symlinks or duplicated `SKILL.md` files. Platform catalogs and discovery configs point directly into `plugins/`:

```text
s10i-claude-plugins/
├── .claude-plugin/marketplace.json     # Claude Code catalog (all 6 plugins)
├── .agents/plugins/marketplace.json    # OpenAI Codex catalog (portable plugins)
├── .agents/skills.json                 # Antigravity skill paths -> plugins/*/skills
├── .cursor-plugin/marketplace.json     # Cursor catalog (portable plugins)
├── opencode.json                       # OpenCode skill paths -> plugins/*/skills
├── AGENTS.md                           # Universal agent instructions
└── plugins/<name>/                     # ai-no, build-bouncer, noti-toasti-{mac,windows}
    ├── plugin.json                     # Open Agent Plugins 1.0 manifest (portable)
    ├── .claude-plugin/plugin.json      # Claude Code overrides (hooks, commands)
    ├── .codex-plugin/plugin.json       # Codex overrides (skills, hooks, UI)
    ├── .cursor-plugin/plugin.json      # Cursor overrides (skills, hooks, category)
    └── skills/<name>/SKILL.md          # Single shared skill instructions
```

`namer-cr` and `metero` rely on Claude Code's TSX UI API (`$.ui.ask`, `ui.render`) and remain listed only in `.claude-plugin/marketplace.json`.

---

## Notification hooks across harnesses

`noti-toasti-mac` and `noti-toasti-windows` include hook configs for Antigravity, Codex, Cursor, and OpenCode alongside Claude Code. `noti-toasti-mac.sh` sends `osascript` banners on macOS and delegates to `noti-toasti-windows.ps1` on WSL.

| Harness | Config file | Event(s) hooked | Notes |
|---|---|---|---|
| **Claude Code** | `plugins/noti-toasti-*/hooks/hooks.json` | `Notification` | Installed via `/plugin install` |
| **Antigravity** | `.agents/hooks.json` or `plugins/noti-toasti-*/hooks.json` | `Stop` | Enable `noti-toasti-windows` in `.agents/hooks.json` on native Windows |
| **OpenAI Codex** | `.codex/hooks.json` and `.codex-plugin/hooks.json` | `Stop`, `PermissionRequest` | Copy `.codex/hooks.windows.json` over `.codex/hooks.json` on native Windows; approve via `/hooks` |
| **Cursor** | `.cursor/hooks.json` and `.cursor-plugin/hooks.json` | `stop` | Copy `.cursor/hooks.windows.json` over `.cursor/hooks.json` on native Windows |
| **OpenCode** | `.opencode/plugins/noti-toasti.js` | `session.idle`, `session.error`, `permission.asked` | Auto-detects macOS, Windows, and WSL |

> **Claude Code only:** `namer-cr` and `metero` require Claude Code's TSX UI API (`$.ui.ask`, `ui.render`) and are excluded from cross-platform catalogs.

---

## Adding this Marketplace

```bash
/plugin marketplace add shaikh-imran/s10i-claude-plugins
```

### Alternate way to Add this Marketplace

Clone and Add via Local Path. This can be useful if you want to make changes to the plugins or if you are behind a firewall.

```bash
git clone https://github.com/shaikh-imran/s10i-claude-plugins.git
```

```bash
/plugin marketplace add /path/to/s10i-claude-plugins
```

---

## Using with other AI tools

### Antigravity / Gemini CLI

Skills load directly from `plugins/ai-no/skills` and `plugins/build-bouncer/skills` via `.agents/skills.json`, and workspace `Stop` notifications run via `.agents/hooks.json`.

```bash
git clone https://github.com/shaikh-imran/s10i-claude-plugins.git
cd s10i-claude-plugins
```

On native Windows (without bash), set `"noti-toasti-mac": { "enabled": false }` and `"noti-toasti-windows": { "enabled": true }` in `.agents/hooks.json`.

To install globally for all workspaces:

```bash
# Skills
cp -r plugins/ai-no/skills/ai-no ~/.gemini/config/skills/ai-no
mkdir -p ~/.gemini/config/plugins/build-bouncer
cp -r plugins/build-bouncer/{plugin.json,skills,references} ~/.gemini/config/plugins/build-bouncer/

# Notification plugin (macOS)
cp -r plugins/noti-toasti-mac ~/.gemini/config/plugins/noti-toasti-mac

# Notification plugin (Windows: copy plugins/noti-toasti-windows to %USERPROFILE%\.gemini\config\plugins\noti-toasti-windows)
```

### OpenAI Codex

Codex discovers the repo catalog via `.agents/plugins/marketplace.json` (using each plugin's `.codex-plugin/plugin.json`) and workspace hooks via `.codex/hooks.json` (`Stop`, `PermissionRequest`). Run `/hooks` in Codex to trust project hooks.

On native Windows without bash, copy `.codex/hooks.windows.json` over `.codex/hooks.json`.

To install skills globally:

```bash
cp -r plugins/ai-no/skills/ai-no ~/.codex/skills/ai-no
cp -r plugins/build-bouncer/skills/build-bouncer ~/.codex/skills/build-bouncer
mkdir -p ~/.codex/references && cp -r plugins/build-bouncer/references/* ~/.codex/references/
```

For global Codex notifications, copy `plugins/noti-toasti-mac/scripts/noti-toasti-mac.sh` (or `noti-toasti-windows.ps1`) and point `~/.codex/hooks.json` at its path with `--harness codex`.

### OpenCode

OpenCode reads skills directly from `plugins/*/skills` via `opencode.json` and notification hooks from `.opencode/plugins/noti-toasti.js` (auto-detects macOS, Windows, and WSL).

To install globally:

```bash
cp -r plugins/ai-no/skills/ai-no ~/.config/opencode/skills/ai-no
cp -r plugins/build-bouncer/skills/build-bouncer ~/.config/opencode/skills/build-bouncer
mkdir -p ~/.config/opencode/references && cp -r plugins/build-bouncer/references/* ~/.config/opencode/references/
mkdir -p ~/.config/opencode/plugins
cp .opencode/plugins/noti-toasti.js ~/.config/opencode/plugins/noti-toasti.js
```

### Cursor

Cursor discovers plugins from `.cursor-plugin/marketplace.json` (using each plugin's `.cursor-plugin/plugin.json`), project instructions from `AGENTS.md`, and turn completion notifications from `.cursor/hooks.json`. On native Windows without bash, copy `.cursor/hooks.windows.json` over `.cursor/hooks.json`.

### GitHub Copilot

Copilot reads `.github/copilot-instructions.md`, which points to `plugins/ai-no/skills/ai-no/SKILL.md` and `plugins/build-bouncer/skills/build-bouncer/SKILL.md`.

### Any other Agent Skills-compatible tool

Point the tool's skill discovery path at `plugins/ai-no/skills` and `plugins/build-bouncer/skills` (or copy the `plugins/<name>/` directory).

---

## Available Plugins (Claude Code)

These plugins use Claude Code's plugin system (hooks, mods, subagents). For cross-platform skills usable in any tool, see [Cross-platform skills](#cross-platform-skills) above.

| Plugin | Description | Platform | Install |
|---|---|---|---|
| [`noti-toasti-mac`](./plugins/noti-toasti-mac) | Native macOS notifications with sound when Claude Code needs attention — shows agent name, project, and path | macOS | `/plugin install noti-toasti-mac@s10i-claude-plugins` |
| [`noti-toasti-windows`](./plugins/noti-toasti-windows) | Native Windows toast notifications with sound when Claude Code needs attention — supports WSL | Windows / WSL | `/plugin install noti-toasti-windows@s10i-claude-plugins` |
| [`metero`](./plugins/metero) | Live context meter above the prompt — tokens, cost, model, rate limits, and git branch with responsive layout | Any | `/plugin install metero@s10i-claude-plugins` |
| [`namer-cr`](./plugins/namer-cr) | Prompts for a session name (git-branch-aware) and chat color on startup | Any | `/plugin install namer-cr@s10i-claude-plugins` |
| [`ai-no`](./plugins/ai-no) | Removes AI writing patterns and corporate filler from text, rewriting it into direct, natural prose | Any | `/plugin install ai-no@s10i-claude-plugins` |
| [`build-bouncer`](./plugins/build-bouncer) | Runs build, test, restore, lint, and clean commands via a Haiku subagent with error-only output | Any | `/plugin install build-bouncer@s10i-claude-plugins` |

---

## Plugin Details (Claude Code)

### [noti-toasti-mac](./plugins/noti-toasti-mac)

Fires native macOS Notification Center banners with sound whenever Claude Code needs user input or triggers a notification. Includes agent name, working directory, and project name in every alert. Zero external dependencies — uses built-in `osascript` (JXA).

![noti-toasti-mac notification](./assets/noti-toasti-mac-notification.png)

```bash
/plugin install noti-toasti-mac@s10i-claude-plugins
```

→ [Docs](./plugins/noti-toasti-mac/README.md)

### [noti-toasti-windows](./plugins/noti-toasti-windows)

Fires native Windows toast banners with sound whenever Claude Code needs user input or triggers a notification. Uses WinRT `ToastNotificationManager` via PowerShell. Auto-detects WSL and converts paths with `wslpath`.

![noti-toasti-windows notification](./assets/noti-toasti-windows-notification.png)

```bash
/plugin install noti-toasti-windows@s10i-claude-plugins
```

→ [Docs](./plugins/noti-toasti-windows/README.md)

### [metero](./plugins/metero)

Renders a live context usage bar above the input prompt. Shows token count, context window percentage, session cost in USD, active model, rate limit status, and current git branch with uncommitted change count. Color shifts green → yellow → red as context fills. Updates live mid-turn (and when viewing subagents) and adapts cleanly to different terminal widths.

**Wide terminal:**

![metero wide terminal](./assets/metero-borader-size.png)

**Narrow terminal (responsive layout):**

![metero narrow terminal](./assets/metero-smaller-window-size.png)

```bash
/plugin install metero@s10i-claude-plugins
```

→ [Docs](./plugins/metero/README.md)

### [namer-cr](./plugins/namer-cr)

On startup, prompts you to name the session and pick a chat color. Suggests names from the git branch and folder name. Non-blocking — runs after session start.

**Session name prompt:**

![namer-cr session name prompt](./assets/namer-cr-session-name-option.png)

**Chat color prompt:**

![namer-cr chat color prompt](./assets/namer-cr-session-color-option.png)

```bash
/plugin install namer-cr@s10i-claude-plugins
```

→ [Docs](./plugins/namer-cr/README.md)

### [ai-no](./plugins/ai-no)

A skill that Removes AI writing patterns, empty corporate buzzwords, and robotic phrasing from text. Rewrites prose (PRs, documentation, emails, messages) to sound direct and human while preserving all factual content, code, and identifiers.

```bash
/plugin install ai-no@s10i-claude-plugins
```

→ [Docs](./plugins/ai-no/README.md)

### [build-bouncer](./plugins/build-bouncer)

Delegates build, test, restore, lint, and clean commands (`npm`/`yarn`/`pnpm`/`bun`, `dotnet`, Maven, Gradle, Go, Cargo, `pip`/`pytest`, `make`/CMake) to a dedicated Haiku subagent with quiet flags and error-only output, keeping verbose info and progress logs out of your main context.

```bash
/plugin install build-bouncer@s10i-claude-plugins
```

→ [Docs](./plugins/build-bouncer/README.md)

---

## Changelog
[Changelog](./CHANGELOG.md)

---

## License

[MIT License](./LICENSE)
