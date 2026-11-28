---
name: build-bouncer
description: Run build, test, restore, lint, or clean commands (npm/yarn/pnpm/bun, dotnet, Maven, Gradle, Go, Cargo, pip/pytest, make/CMake) with error-only output. Use whenever you are about to build, test, or clean a project, so info and progress logs stay out of context.
---

# Build Bouncer

Don't run the build command yourself. Start the `build-bouncer` subagent with the Agent tool (`subagent_type: "build-bouncer:build-bouncer"`). It runs on Haiku, uses quiet flags, and returns only a ✅ line or a ❌ line with the errors.

Put these in the prompt:

- the task: build, test, restore, lint, clean, or the exact command
- the project path
- any overrides: if the user or caller asks for info logs, another log level (`verbose`, `debug`, `full log`, `show warnings`), or provides custom flags, pass them through so the subagent runs with those instead of error-only defaults

Relay its report as is. If the build failed, diagnose and fix from the error lines it returned. Start the agent again to re-run.

If the `build-bouncer` agent isn't available, run the command yourself with the tool's quiet flag (eg: `-q`, `--silent`, `-v q`) and report only errors and the exit code—unless the user/caller requested another log level or custom flags, or the quiet flags aren't supported (in which case run with the default or given flags).