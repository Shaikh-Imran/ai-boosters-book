# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [0.7.1] - 2026-12-12

### Changed

- `ai-no` (`0.1.1`): tightened `plugins/ai-no/skills/ai-no/SKILL.md` (78 to 56 lines, 775 to 730 words) by merging overlapping `Scope`, `Principles`, `Process`, and `Score` sections, fixing the `Filter:` typo to `Filler:`, and removing repetitive fragment endings while keeping all pattern lists and the 35/50 scoring threshold

## [0.7.0] - 2026-12-12

### Added

- `spek-treck`: interactive orchestrator skill with six bundled subagents (`do-research`, `do-plan`, `do-validate-plan`, `do-implement`, `do-verify`, `do-review`) that moves a change from research through planning, validation, implementation, verification, and review with resumable state in `spek-treck/flow-log.md`
  - Registered across Claude Code (`.claude-plugin/marketplace.json`), Codex (`.agents/plugins/marketplace.json`), Cursor (`.cursor-plugin/marketplace.json`), Antigravity (`.agents/skills.json`), and OpenCode (`opencode.json`)

## [0.6.0] - 2026-11-28

### Added

- Multi-marketplace plugin architecture with no symlinks or duplicated `SKILL.md` files:
  - Open Agent Plugins 1.0 root `plugin.json` manifests for `ai-no`, `build-bouncer`, `noti-toasti-mac`, and `noti-toasti-windows`
  - OpenAI Codex marketplace (`.agents/plugins/marketplace.json`) and per-plugin `.codex-plugin/plugin.json` + `.codex-plugin/hooks.json`
  - Cursor marketplace (`.cursor-plugin/marketplace.json`) and per-plugin `.cursor-plugin/plugin.json` + `.cursor-plugin/hooks.json`
  - Antigravity skill discovery config (`.agents/skills.json`) and workspace hooks (`.agents/hooks.json`, plugin-root `hooks.json`)
  - OpenCode skill path config (`opencode.json`) and event plugin (`.opencode/plugins/noti-toasti.js`)
  - GitHub Copilot instructions (`.github/copilot-instructions.md`) and universal `AGENTS.md` at project root
- Multi-harness notification support in `noti-toasti-mac.sh` and `noti-toasti-windows.ps1` across Claude Code, Antigravity, Codex (`.codex/hooks.json`), Cursor (`.cursor/hooks.json`), and OpenCode

### Changed

- Renamed the marketplace to `ai-boosters-book`
- Updated `plugins/build-bouncer/skills/build-bouncer/SKILL.md` so non-Claude harnesses fall back directly to `../../references/*.md` when the `build-bouncer` subagent is unavailable
- Kept `metero` and `namer-cr` scoped to `.claude-plugin/marketplace.json` only

## [0.5.0] - 2026-11-28

### Added

- `build-bouncer` — skill and Haiku subagent that runs build, test, restore, lint, and clean commands with quiet flags and error-only output, keeping verbose logs out of the main context

## [0.4.0] - 2026-11-27

### Changed

- `metero` (`0.2.0`):
  - Added git branch and uncommitted change count indicator (`±N`, or short SHA on detached HEAD)
  - Added live mid-turn updates (2s polling while main turn or subagents are active, plus `turn.step` redraws) and subagent transcript view support
  - Improved responsive UI rendering across terminal widths (bar shrinks from 20 to 8 cells before dropping trailing segments, single-line `nowrap` layout, compact model names)

## [0.3.0] - 2026-11-12

### Added

- `ai-no` — skill to remove AI writing patterns and corporate filler from text, rewriting it into direct, natural prose

## [0.2.0] - 2026-11-10

### Added

- `metero` — live context meter above the prompt showing tokens, cost, model, and rate limits with a color-coded bar
- `namer-cr` — session naming and chat color picker on startup (git-branch-aware)

### Fixed 
- `noti-toasti-windows` notification delivery

## [0.1.0] - 2026-11-08

### Added

- `noti-toasti-mac` — native macOS Notification Center banners with sound for Claude Code events
- `noti-toasti-windows` — native Windows toast notifications with WSL support
- Initial project setup and marketplace configuration
