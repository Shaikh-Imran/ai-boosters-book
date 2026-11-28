# build-bouncer

Run build, test, restore, lint, or clean commands via a dedicated Haiku subagent with error-only output — keeping verbose info, progress bars, and download logs out of your main context.

## Features

- 🔇 **Error-only output**: Uses each tool's quiet flags and filters out info, progress, banners, and timing lines.
- 🧠 **Saves main context**: Delegates command execution to the `build-bouncer:build-bouncer` subagent running on Haiku.
- 📊 **Reliable pass/fail verdict**: Checks the actual command exit code (`PIPESTATUS[0]` / `$LASTEXITCODE`) rather than guessing from filtered text, and caps long errors to 60 lines.
- 🎛️ **Caller overrides**: Supports `"verbose"`, `"full log"`, `"show warnings"`, `"debug"`, or custom flags whenever you need full output.
- 🛠️ **Multi-ecosystem**: Supports Node (`npm`/`yarn`/`pnpm`/`bun`), `.NET`, Java (`Maven`/`Gradle` wrappers), `Go`, `Cargo`, `Python` (`pip`/`pytest`), and `C/C++` (`make`/`CMake`).

## Install

Via marketplace:

```bash
/plugin marketplace add shaikh-imran/s10i-claude-plugins
/plugin install build-bouncer@s10i-claude-plugins
```

Local installation:

```bash
/plugin install ./plugins/build-bouncer
```

## How It Works

When Claude is about to build, test, restore, lint, or clean a project, the `build-bouncer` skill delegates the command to the `build-bouncer` subagent with the task, project path, and any overrides.

### Report Format

On success, it returns a single line:

```text
✅ <command> passed (<n>s)
```

On failure, it returns the command, exit code, and only the relevant error lines:

```text
❌ <command> failed (exit <code>)
<error lines>
```

## File Structure

```text
build-bouncer/
├── .claude-plugin/
│   └── plugin.json
├── .codex-plugin/
│   └── plugin.json
├── .cursor-plugin/
│   └── plugin.json
├── agents/
│   └── build-bouncer.md
├── plugin.json
├── references/
│   ├── c-cpp.md
│   ├── dotnet.md
│   ├── go.md
│   ├── java.md
│   ├── node.md
│   ├── python.md
│   └── rust.md
├── skills/
│   └── build-bouncer/
│       └── SKILL.md
└── README.md
```

## License

[MIT](../../LICENSE)
