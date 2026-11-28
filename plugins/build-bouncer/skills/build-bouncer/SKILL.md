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

If the `build-bouncer` agent isn't available, run the build tool yourself with quiet flags so only errors appear in context:

1. **Errors only by default.** Drop info, progress bars, download logs, banners, timing, and success lines.
2. **Warnings stay hidden** unless the caller asked for them or the build fails because of warnings (`-Werror`, `TreatWarningsAsErrors`, `-D warnings`).
3. **Overrides and fallback.** If the user asks for `verbose`, `full log`, `show warnings`, `debug`, or passes custom flags, run with those instead. If a quiet flag isn't supported, run with default flags and filter errors.
4. **Exit code is the verdict.** Read `${PIPESTATUS[0]}` in bash (`$LASTEXITCODE` in PowerShell), never `grep`'s exit code. Cap output at 60 lines (`tail -n 60` or `head` when root cause is first).
5. **Use project wrappers** when present (`./gradlew`, `./mvnw`, or the lockfile's package manager) and don't edit build config.

Find the project type and read only the matching guide:

| Marker file | Guide |
|---|---|
| `package.json` | [node.md](../../references/node.md) |
| `*.csproj`, `*.sln`, `*.fsproj` | [dotnet.md](../../references/dotnet.md) |
| `pom.xml`, `build.gradle`, `build.gradle.kts` | [java.md](../../references/java.md) |
| `go.mod` | [go.md](../../references/go.md) |
| `Cargo.toml` | [rust.md](../../references/rust.md) |
| `pyproject.toml`, `requirements.txt`, `setup.py` | [python.md](../../references/python.md) |
| `Makefile`, `CMakeLists.txt` | [c-cpp.md](../../references/c-cpp.md) |

Report on success as `✅ <command> passed (<n>s)` and on failure as `❌ <command> failed (exit <code>)` followed by the error lines.