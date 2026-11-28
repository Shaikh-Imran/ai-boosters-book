# s10i Agent Plugins

Cross-platform productivity skills and notification hooks for AI coding agents.

## Marketplace structure

This repository shares a single set of plugins under `plugins/` without symlinks or duplicated skill files:

- `.claude-plugin/marketplace.json`: Claude Code marketplace catalog
- `.agents/plugins/marketplace.json`: OpenAI Codex marketplace catalog (portable plugins only)
- `.cursor-plugin/marketplace.json`: Cursor marketplace catalog (portable plugins only)
- `.agents/skills.json`: Antigravity skill discovery pointing to `plugins/*/skills`
- `opencode.json`: OpenCode skill discovery pointing to `plugins/*/skills`

Each portable plugin includes an Open Agent Plugins 1.0 manifest (`plugin.json`) plus harness overrides (`.claude-plugin/plugin.json`, `.codex-plugin/plugin.json`, `.cursor-plugin/plugin.json`) and shared instructions under `skills/`.

## Available skills

The shared skills follow the [Agent Skills](https://agentskills.io) open standard:

### ai-no

Location: [SKILL.md](./plugins/ai-no/skills/ai-no/SKILL.md)

Removes AI writing patterns, corporate filler, and robotic phrasing from text. Rewrites prose (PRs, docs, emails, messages) to sound direct and human while keeping every fact, code block, and identifier intact.

**Usage:** Ask the agent to "use ai-no" or "clean up this text with ai-no" when drafting or reviewing any prose.

### build-bouncer

Location: [SKILL.md](./plugins/build-bouncer/skills/build-bouncer/SKILL.md)

Runs build, test, restore, lint, and clean commands with quiet flags and error-only output. Supports npm/yarn/pnpm/bun, dotnet, Maven, Gradle, Go, Cargo, pip/pytest, and make/CMake. Keeps verbose info, progress bars, and download logs out of context.

**Usage:** Ask the agent to "use build-bouncer to run the tests" or "build with build-bouncer" before any build/test/lint task.

## Notification hooks

`noti-toasti-mac` and `noti-toasti-windows` include hook configurations for Claude Code (`hooks/hooks.json`), Antigravity (`.agents/hooks.json` and plugin-root `hooks.json`), Codex (`.codex/hooks.json` and `.codex-plugin/hooks.json`), Cursor (`.cursor/hooks.json` and `.cursor-plugin/hooks.json`), and OpenCode (`.opencode/plugins/noti-toasti.js`).

## Platform-specific plugins (Claude Code only)

The following plugins require Claude Code's TSX UI runtime and are excluded from cross-platform catalogs:

- **namer-cr**: session naming and chat color picker on startup (`$.ui.ask`, `$.command.run`)
- **metero**: live context meter above the prompt (`ui.render`)

Install these via Claude Code: `/plugin install <name>@s10i-claude-plugins`

## Build & test

This is a plugin collection repo with no build step. Verify by checking that all `SKILL.md` files have valid YAML frontmatter (`name` and `description` fields), all JSON configs parse cleanly, no symlinks exist, and hook scripts exit `0` with valid JSON stdout for each harness.
