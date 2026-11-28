# noti-toasti-mac

Native macOS Notification Center alerts with sound when Claude Code needs your attention.

Displays the agent name, working directory, and event reason in every notification.

## Preview

![noti-toasti-mac notification](../../assets/noti-toasti-mac-notification.png)

## Features

- 🔔 macOS banner notifications via JXA (`osascript`)
- 🔊 Configurable system sound (`Glass` default)
- 🧭 Shows agent name, project directory, and event reason
- ⚡ Zero dependencies — uses built-in macOS tools only

## Requirements

- macOS 10.10+
- Terminal notification permissions enabled in **System Settings > Notifications**

## Install

```bash
/plugin marketplace add shaikh-imran/s10i-claude-plugins
/plugin install noti-toasti-mac@s10i-claude-plugins
```

Local:
```bash
/plugin install ./plugins/noti-toasti-mac
```

## How It Works

1. Claude Code fires the `Notification` hook when user input is needed.
2. The hook runs `scripts/noti-toasti-mac.sh`.
3. The script reads the JSON payload from stdin, extracts context (agent name, project, session ID, message).
4. Calls `osascript` (JXA) to display a banner notification with sound.

**Notification format:**
- **Title:** `Claude Code [Agent Name]`
- **Subtitle:** Project directory name
- **Body:** Event reason + agent path

## Other AI tools

`scripts/noti-toasti-mac.sh` also accepts `--harness antigravity|codex|cursor|opencode` (or auto-detects from the hook JSON payload on stdin) and emits the JSON stdout expected by each harness (`{"decision":"allow"}` for Antigravity `Stop`, `{}` for Codex/Cursor). On WSL it delegates to `noti-toasti-windows.ps1`.

Ready-made configs live at the repo root:
- **Antigravity:** `.agents/hooks.json` or copy this folder to `~/.gemini/config/plugins/noti-toasti-mac` (uses root `hooks.json`)
- **Codex:** `.codex/hooks.json` (`Stop` and `PermissionRequest`)
- **Cursor:** `.cursor/hooks.json` (`stop`)
- **OpenCode:** `.opencode/plugins/noti-toasti.js` (`session.idle`, `session.error`, `permission.asked`)

## Configuration

Set in `~/.zshrc` or `~/.bashrc`:

| Variable | Default | Description |
|---|---|---|
| `NOTI_SOUND` / `CLAUDE_NOTI_SOUND` | `Glass` | System sound name (`Ping`, `Hero`, `Submarine`, `Blow`, `Bottle`, `Pop`, etc.) |
| `NOTI_AFPLAY` / `CLAUDE_NOTI_AFPLAY` | `0` | Set to `1` to also play audio via `/usr/bin/afplay` |

## File Structure

```
noti-toasti-mac/
├── .claude-plugin/plugin.json
├── .codex-plugin/
│   ├── hooks.json
│   └── plugin.json
├── .cursor-plugin/
│   ├── hooks.json
│   └── plugin.json
├── hooks/hooks.json
├── hooks.json
├── plugin.json
├── scripts/noti-toasti-mac.sh
└── README.md
```

## License

MIT
