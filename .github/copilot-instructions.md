# s10i Agent Plugins: Copilot Instructions

This repository provides cross-platform productivity skills for AI coding agents.

## Available skills

### ai-no

Remove AI writing patterns, corporate filler, and robotic phrasing from text. Rewrites prose (PRs, docs, emails, messages) to sound direct and human. Use when drafting, editing, or reviewing any prose. Read [plugins/ai-no/skills/ai-no/SKILL.md](../plugins/ai-no/skills/ai-no/SKILL.md) for the full ruleset.

### build-bouncer

Run build, test, restore, lint, or clean commands with quiet flags and error-only output. Supports npm/yarn/pnpm/bun, dotnet, Maven, Gradle, Go, Cargo, pip/pytest, and make/CMake. Read [plugins/build-bouncer/skills/build-bouncer/SKILL.md](../plugins/build-bouncer/skills/build-bouncer/SKILL.md) and its ecosystem guides under `plugins/build-bouncer/references/` for exact commands.

## Usage

Ask the agent to "use ai-no" for text cleanup, or "use build-bouncer" before any build/test/lint task.
