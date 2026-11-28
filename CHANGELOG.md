# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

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
