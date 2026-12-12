<div align="center">
  <img src="assets/ai-booster-book-icon.png" alt="ai-boosters-book-icon" width="360" />

  <h1>ai-boosters-book</h1>

  <p>
    <a href="./CHANGELOG.md"><img src="https://img.shields.io/badge/version-0.7.1-blue.svg" alt="Version" /></a>
    <a href="https://claude.ai/code"><img src="https://img.shields.io/badge/Claude_Code-Plugin-6B4FBB?logo=anthropic&logoColor=white" alt="Claude Code Plugin" /></a>
    <a href="https://antigravity.google"><img src="https://img.shields.io/badge/Antigravity-Skill-4285F4?logo=google&logoColor=white" alt="Antigravity Skill" /></a>
    <a href="https://agentskills.io"><img src="https://img.shields.io/badge/Agent_Skills-Standard-00B4D8" alt="Agent Skills Standard" /></a>
    <a href="./LICENSE"><img src="https://img.shields.io/badge/license-MIT-green.svg" alt="License: MIT" /></a>
    <a href="#available-plugins"><img src="https://img.shields.io/badge/plugins-7-orange.svg" alt="Plugins" /></a>
    <a href="#available-plugins"><img src="https://img.shields.io/badge/platform-macOS%20%7C%20Windows%20%7C%20Linux-lightgrey.svg" alt="Platform" /></a>
  </p>

  <p>
    Productivity plugins and skills for AI coding agents by <b>Imran Shaikh</b> (<a href="https://github.com/shaikh-imran">@Shaikh-Imran</a>).
  </p>
  <p>
    Works with <a href="https://claude.ai/code">Claude Code</a>, <a href="https://antigravity.google">Antigravity</a>, <a href="https://github.com/openai/codex">Codex</a>, <a href="https://opencode.ai">OpenCode</a>, <a href="https://cursor.com">Cursor</a>, <a href="https://github.com/features/copilot">Copilot</a>, and other tools that support the <a href="https://agentskills.io">Agent Skills</a> standard.
  </p>
</div>

---

## Table of contents

- [Available plugins](#available-plugins)
- [Plugin details](#plugin-details)
  - [noti-toasti-mac](#noti-toasti-mac)
  - [noti-toasti-windows](#noti-toasti-windows)
  - [metero](#metero)
  - [namer-cr](#namer-cr)
  - [ai-no](#ai-no)
  - [build-bouncer](#build-bouncer)
  - [spek-treck](#spek-treck)
- [Installation](#installation)
  - [Claude Code](#claude-code)
  - [Antigravity](#antigravity)
  - [OpenAI Codex](#openai-codex)
  - [OpenCode](#opencode)
  - [Cursor](#cursor)
  - [Other agents](#other-agents)
- [Notification hooks across harnesses](#notification-hooks-across-harnesses)
- [Marketplace and plugin layout](#marketplace-and-plugin-layout)
- [Changelog](#changelog)
- [License](#license)

---

## Available plugins

| Plugin | Description | Supported Agents | Platform |
|---|---|---|---|
| [`noti-toasti-mac`](./plugins/noti-toasti-mac) | Sends macOS notifications with sound, agent name, project, and path when the agent needs attention | Claude Code, Antigravity, Codex\*, Cursor\*, OpenCode\* | macOS |
| [`noti-toasti-windows`](./plugins/noti-toasti-windows) | Sends Windows toast notifications with sound when the agent needs attention (supports WSL) | Claude Code, Antigravity, Codex\*, Cursor\*, OpenCode\* | Windows / WSL |
| [`metero`](./plugins/metero) | Shows tokens, cost, model, rate limits, and git branch in a live bar above the prompt and adjusts to terminal width | Claude Code | Any |
| [`namer-cr`](./plugins/namer-cr) | Prompts for a session name and chat color on startup, with suggestions from the git branch | Claude Code | Any |
| [`ai-no`](./plugins/ai-no) | Removes AI writing patterns and filler from prose without changing facts, tone, or code | Claude Code, Antigravity, Codex\*, Cursor\*, OpenCode\*, Copilot\*, Agent Skills\* | Any |
| [`build-bouncer`](./plugins/build-bouncer) | Runs build, test, restore, lint, and clean commands with quiet flags and error-only output (uses a Haiku subagent in Claude Code) | Claude Code, Antigravity, Codex\*, Cursor\*, OpenCode\*, Copilot\*, Agent Skills\* | Any |
| [`spek-treck`](./plugins/spek-treck) | Interactive orchestrator with six bundled subagents that moves a change from research to reviewed, verified code | Claude Code, Antigravity, Codex\*, Cursor\*, OpenCode\*, Copilot\*, Agent Skills\* | Any |

> \* Agents marked with an asterisk have not been tested yet.

---

## Plugin details

### [noti-toasti-mac](./plugins/noti-toasti-mac)

Sends native macOS Notification Center banners with sound when the agent needs user input or triggers a notification. Each alert includes the agent name, working directory, and project name. It uses built-in `osascript` (JXA) and requires no external dependencies.

![noti-toasti-mac notification](./assets/noti-toasti-mac-notification.png)

```bash
/plugin install noti-toasti-mac@ai-boosters-book
```

See [noti-toasti-mac docs](./plugins/noti-toasti-mac/README.md).

**Supported agents:** Claude Code, Antigravity, Codex\*, Cursor\*, OpenCode\*

### [noti-toasti-windows](./plugins/noti-toasti-windows)

Sends native Windows toast banners with sound when the agent needs user input or triggers a notification. It calls WinRT `ToastNotificationManager` from PowerShell, detects WSL, and converts paths with `wslpath`.

![noti-toasti-windows notification](./assets/noti-toasti-windows-notification.png)

```bash
/plugin install noti-toasti-windows@ai-boosters-book
```

See [noti-toasti-windows docs](./plugins/noti-toasti-windows/README.md).

**Supported agents:** Claude Code, Antigravity, Codex\*, Cursor\*, OpenCode\*

### [metero](./plugins/metero)

Metero draws a live context usage bar above the input prompt. The bar shows the token count, context window percentage, session cost in USD, active model, rate limit status, and current git branch with uncommitted change count. Its color shifts from green to yellow to red as the context fills. It updates mid-turn (including when you view subagents) and adjusts to terminal width.

Wide terminal:

![metero wide terminal](./assets/metero-borader-size.png)

Narrow terminal (responsive layout):

![metero narrow terminal](./assets/metero-smaller-window-size.png)

```bash
/plugin install metero@ai-boosters-book
```

See [metero docs](./plugins/metero/README.md).

**Supported agents:** Claude Code

### [namer-cr](./plugins/namer-cr)

At startup, namer-cr asks you to name the session and pick a chat color. It suggests names from the git branch and folder name, and runs without blocking the session.

Session name prompt:

![namer-cr session name prompt](./assets/namer-cr-session-name-option.png)

Chat color prompt:

![namer-cr chat color prompt](./assets/namer-cr-session-color-option.png)

```bash
/plugin install namer-cr@ai-boosters-book
```

See [namer-cr docs](./plugins/namer-cr/README.md).

**Supported agents:** Claude Code

### [ai-no](./plugins/ai-no)

This skill removes AI writing patterns and filler from text. It rewrites PRs, documentation, emails, and messages into direct prose while keeping the facts, code, and identifiers intact.

```bash
/plugin install ai-no@ai-boosters-book
```

See [ai-no docs](./plugins/ai-no/README.md) and [SKILL.md](./plugins/ai-no/skills/ai-no/SKILL.md).

**Supported agents:** Claude Code, Antigravity, Codex\*, Cursor\*, OpenCode\*, Copilot\*, Agent Skills\*

### [build-bouncer](./plugins/build-bouncer)

build-bouncer runs build, test, restore, lint, and clean commands (`npm`/`yarn`/`pnpm`/`bun`, `dotnet`, Maven, Gradle, Go, Cargo, `pip`/`pytest`, `make`/CMake) with quiet flags and error-only output (in a Haiku subagent on Claude Code) so verbose build and progress logs stay out of your main context.

```bash
/plugin install build-bouncer@ai-boosters-book
```

See [build-bouncer docs](./plugins/build-bouncer/README.md) and [SKILL.md](./plugins/build-bouncer/skills/build-bouncer/SKILL.md).

**Supported agents:** Claude Code, Antigravity, Codex\*, Cursor\*, OpenCode\*, Copilot\*, Agent Skills\*

### [spek-treck](./plugins/spek-treck)

`spek-treck` orchestrates a change from research through planning, validation, implementation, verification, and review using six bundled subagents (`do-research`, `do-plan`, `do-validate-plan`, `do-implement`, `do-verify`, `do-review`). It stores phase outputs and a resumable `flow-log.md` under `spek-treck/`, supports `auto` mode, retries failed builds up to 3 times, and asks pick-an-option questions when a decision is needed.

```bash
/plugin install spek-treck@ai-boosters-book
```

See [spek-treck docs](./plugins/spek-treck/README.md) and [SKILL.md](./plugins/spek-treck/skills/spek-treck/SKILL.md).

**Supported agents:** Claude Code, Antigravity, Codex\*, Cursor\*, OpenCode\*, Copilot\*, Agent Skills\*

---

## Installation

### Claude Code

Add the marketplace directly from GitHub:

```bash
/plugin marketplace add shaikh-imran/ai-boosters-book
```

Or clone the repo and add it from a local path if you want to edit the plugins or work behind a firewall:

```bash
git clone https://github.com/shaikh-imran/ai-boosters-book.git
```

```bash
/plugin marketplace add /path/to/ai-boosters-book
```

Then install any of the 7 plugins:

```bash
/plugin install <plugin-name>@ai-boosters-book
```

### Antigravity

Antigravity loads skills from `plugins/ai-no/skills`, `plugins/build-bouncer/skills`, and `plugins/spek-treck/skills` through `.agents/skills.json`, and runs workspace `Stop` notifications through `.agents/hooks.json`.

```bash
git clone https://github.com/shaikh-imran/ai-boosters-book.git
cd ai-boosters-book
```

On native Windows (without bash), set `"noti-toasti-mac": { "enabled": false }` and `"noti-toasti-windows": { "enabled": true }` in `.agents/hooks.json`.

To install globally:

```bash
# Skills
cp -r plugins/ai-no/skills/ai-no ~/.gemini/config/skills/ai-no
mkdir -p ~/.gemini/config/plugins/build-bouncer
cp -r plugins/build-bouncer/{plugin.json,skills,references} ~/.gemini/config/plugins/build-bouncer/
mkdir -p ~/.gemini/config/plugins/spek-treck
cp -r plugins/spek-treck/{plugin.json,skills,agents} ~/.gemini/config/plugins/spek-treck/

# Notification plugin (macOS)
cp -r plugins/noti-toasti-mac ~/.gemini/config/plugins/noti-toasti-mac

# Notification plugin (Windows: copy plugins/noti-toasti-windows to %USERPROFILE%\.gemini\config\plugins\noti-toasti-windows)
```

### OpenAI Codex

Codex reads the repo catalog from `.agents/plugins/marketplace.json` and each plugin's `.codex-plugin/plugin.json`, and loads workspace hooks from `.codex/hooks.json` (`Stop`, `PermissionRequest`). Run `/hooks` in Codex to trust project hooks.

On native Windows without bash, copy `.codex/hooks.windows.json` over `.codex/hooks.json`.

To install skills globally:

```bash
cp -r plugins/ai-no/skills/ai-no ~/.codex/skills/ai-no
cp -r plugins/build-bouncer/skills/build-bouncer ~/.codex/skills/build-bouncer
mkdir -p ~/.codex/references && cp -r plugins/build-bouncer/references/* ~/.codex/references/
cp -r plugins/spek-treck/skills/spek-treck ~/.codex/skills/spek-treck
mkdir -p ~/.codex/agents && cp -r plugins/spek-treck/agents/* ~/.codex/agents/
```

For global Codex notifications, copy `plugins/noti-toasti-mac/scripts/noti-toasti-mac.sh` (or `noti-toasti-windows.ps1`) and point `~/.codex/hooks.json` to it with `--harness codex`.

### OpenCode

OpenCode reads skills from `plugins/*/skills` through `opencode.json` and notification hooks from `.opencode/plugins/noti-toasti.js`, which detects macOS, Windows, and WSL.

To install globally:

```bash
cp -r plugins/ai-no/skills/ai-no ~/.config/opencode/skills/ai-no
cp -r plugins/build-bouncer/skills/build-bouncer ~/.config/opencode/skills/build-bouncer
mkdir -p ~/.config/opencode/references && cp -r plugins/build-bouncer/references/* ~/.config/opencode/references/
cp -r plugins/spek-treck/skills/spek-treck ~/.config/opencode/skills/spek-treck
mkdir -p ~/.config/opencode/agents && cp -r plugins/spek-treck/agents/* ~/.config/opencode/agents/
mkdir -p ~/.config/opencode/plugins
cp .opencode/plugins/noti-toasti.js ~/.config/opencode/plugins/noti-toasti.js
```

### Cursor

Cursor reads plugins from `.cursor-plugin/marketplace.json` and each plugin's `.cursor-plugin/plugin.json`. It loads project instructions from `AGENTS.md` and turn completion notifications from `.cursor/hooks.json`. On native Windows without bash, copy `.cursor/hooks.windows.json` over `.cursor/hooks.json`.

### Other agents

**Usable for:** GitHub Copilot, Gemini CLI, and any other tool that supports the [Agent Skills](https://agentskills.io) standard (`SKILL.md`).

- **GitHub Copilot**: Reads `.github/copilot-instructions.md` in this repository, which points to `plugins/ai-no/skills/ai-no/SKILL.md` and `plugins/build-bouncer/skills/build-bouncer/SKILL.md`.
- **All other Agent Skills tools (including Gemini CLI)**: Point your tool's skill discovery path at `plugins/ai-no/skills`, `plugins/build-bouncer/skills`, and `plugins/spek-treck/skills`, or copy `plugins/ai-no/`, `plugins/build-bouncer/`, and `plugins/spek-treck/` into your tool's skills/plugins directory.

---

## Notification hooks across harnesses

`noti-toasti-mac` and `noti-toasti-windows` include hook configs for Claude Code, Antigravity, Codex, Cursor, and OpenCode. `noti-toasti-mac.sh` shows `osascript` banners on macOS and calls `noti-toasti-windows.ps1` on WSL.

| Harness | Config file | Hooked events | Notes |
|---|---|---|---|
| Claude Code | `plugins/noti-toasti-*/hooks/hooks.json` | `Notification` | Installed with `/plugin install` |
| Antigravity | `.agents/hooks.json` or `plugins/noti-toasti-*/hooks.json` | `Stop` | Enable `noti-toasti-windows` in `.agents/hooks.json` on native Windows |
| OpenAI Codex | `.codex/hooks.json` and `.codex-plugin/hooks.json` | `Stop`, `PermissionRequest` | Copy `.codex/hooks.windows.json` over `.codex/hooks.json` on native Windows; approve with `/hooks` |
| Cursor | `.cursor/hooks.json` and `.cursor-plugin/hooks.json` | `stop` | Copy `.cursor/hooks.windows.json` over `.cursor/hooks.json` on native Windows |
| OpenCode | `.opencode/plugins/noti-toasti.js` | `session.idle`, `session.error`, `permission.asked` | Detects macOS, Windows, and WSL |

---

## Marketplace and plugin layout

Shared plugins live under `plugins/` with no symlinks or duplicated `SKILL.md` files. Each tool's catalog or config points into `plugins/`:

```text
ai-boosters-book/
├── .claude-plugin/marketplace.json     # Claude Code catalog (all 7 plugins)
├── .agents/plugins/marketplace.json    # OpenAI Codex catalog (portable plugins)
├── .agents/skills.json                 # Antigravity skill paths -> plugins/*/skills
├── .cursor-plugin/marketplace.json     # Cursor catalog (portable plugins)
├── opencode.json                       # OpenCode skill paths -> plugins/*/skills
├── AGENTS.md                           # Universal agent instructions
└── plugins/<name>/                     # ai-no, build-bouncer, spek-treck, noti-toasti-{mac,windows}
    ├── plugin.json                     # Open Agent Plugins 1.0 manifest (portable)
    ├── .claude-plugin/plugin.json      # Claude Code overrides (hooks, commands)
    ├── .codex-plugin/plugin.json       # Codex overrides (skills, hooks, UI)
    ├── .cursor-plugin/plugin.json      # Cursor overrides (skills, hooks, category)
    └── skills/<name>/SKILL.md          # Single shared skill instructions
```

`namer-cr` and `metero` require Claude Code's TSX UI API (`$.ui.ask`, `ui.render`), so only `.claude-plugin/marketplace.json` lists them.

---

## Changelog

See [CHANGELOG.md](./CHANGELOG.md).

---

## License

[MIT License](./LICENSE)
