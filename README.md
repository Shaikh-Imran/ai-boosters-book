<div align="center">
  <img src="assets/icon-1.png" alt="s10i-claude-plugin-icon" width="360" />

  <h1>s10i-claude-plugins</h1>

  <p>
    <a href="./CHANGELOG.md"><img src="https://img.shields.io/badge/version-0.5.0-blue.svg" alt="Version" /></a>
    <a href="https://claude.ai/code"><img src="https://img.shields.io/badge/Claude_Code-Plugin-6B4FBB?logo=anthropic&logoColor=white" alt="Claude Code Plugin" /></a>
    <a href="./LICENSE"><img src="https://img.shields.io/badge/license-MIT-green.svg" alt="License: MIT" /></a>
    <a href="#available-plugins"><img src="https://img.shields.io/badge/plugins-6-orange.svg" alt="Plugins" /></a>
    <a href="#available-plugins"><img src="https://img.shields.io/badge/platform-macOS%20%7C%20Windows%20%7C%20Linux-lightgrey.svg" alt="Platform" /></a>
  </p>

  <p>
    <a href="https://claude.ai/code">Claude Code</a> plugins by <b>Imran Shaikh</b> (<a href="https://github.com/shaikh-imran">@Shaikh-Imran</a>).
  </p>
</div>

---

## Table of Contents

- [Adding this Marketplace](#adding-this-marketplace)
  - [Alternate way to Add this Marketplace](#alternate-way-to-add-this-marketplace)
- [Available Plugins](#available-plugins)
- [Plugin Details](#plugin-details)
  - [noti-toasti-mac](#noti-toasti-mac)
  - [noti-toasti-windows](#noti-toasti-windows)
  - [metero](#metero)
  - [namer-cr](#namer-cr)
  - [ai-no](#ai-no)
  - [build-bouncer](#build-bouncer)
- [Changelog](#changelog)
- [License](#license)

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

## Available Plugins

| Plugin | Description | Platform | Install |
|---|---|---|---|
| [`noti-toasti-mac`](./plugins/noti-toasti-mac) | Native macOS notifications with sound when Claude Code needs attention — shows agent name, project, and path | macOS | `/plugin install noti-toasti-mac@s10i-claude-plugins` |
| [`noti-toasti-windows`](./plugins/noti-toasti-windows) | Native Windows toast notifications with sound when Claude Code needs attention — supports WSL | Windows / WSL | `/plugin install noti-toasti-windows@s10i-claude-plugins` |
| [`metero`](./plugins/metero) | Live context meter above the prompt — tokens, cost, model, rate limits, and git branch with responsive layout | Any | `/plugin install metero@s10i-claude-plugins` |
| [`namer-cr`](./plugins/namer-cr) | Prompts for a session name (git-branch-aware) and chat color on startup | Any | `/plugin install namer-cr@s10i-claude-plugins` |
| [`ai-no`](./plugins/ai-no) | Removes AI writing patterns and corporate filler from text, rewriting it into direct, natural prose | Any | `/plugin install ai-no@s10i-claude-plugins` |
| [`build-bouncer`](./plugins/build-bouncer) | Runs build, test, restore, lint, and clean commands via a Haiku subagent with error-only output | Any | `/plugin install build-bouncer@s10i-claude-plugins` |

---

## Plugin Details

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
