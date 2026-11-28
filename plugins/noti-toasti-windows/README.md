# noti-toasti-windows

Native Windows toast notifications with sound when Claude Code needs your attention.

Works on both Windows and WSL.

## Preview

![noti-toasti-windows notification](../../assets/noti-toasti-windows-notification.png)

## Features

- 🔔 Windows 10/11 toast banners via WinRT `ToastNotificationManager`
- 🔊 Default Windows notification sound
- 🐧 WSL-compatible — auto-converts paths via `wslpath`
- 🏷️ Shows project name and session title in the notification header

## Requirements

- Windows 10/11 or WSL
- `powershell.exe` in PATH

## Install

```bash
/plugin marketplace add shaikh-imran/s10i-claude-plugins
/plugin install noti-toasti-windows@s10i-claude-plugins
```

Local:
```bash
/plugin install ./plugins/noti-toasti-windows
```

## How It Works

1. Claude Code fires the `Notification` hook when user input is needed.
2. The hook runs the PowerShell script, translating paths via `wslpath` if in WSL.
3. PowerShell reads the JSON payload from stdin, extracts project/session info.
4. Displays a native WinRT toast notification with sound.

## Other AI tools

`scripts/noti-toasti-windows.ps1` also accepts `-Harness antigravity|codex|cursor|opencode` (or auto-detects from the hook JSON payload on stdin) and emits the JSON stdout expected by each harness (`{"decision":"allow"}` for Antigravity `Stop`, `{}` for Codex/Cursor).

Ready-made configs live at the repo root:
- **Antigravity:** `.agents/hooks.json` (enable `noti-toasti-windows`) or copy this folder to `%USERPROFILE%\.gemini\config\plugins\noti-toasti-windows` (uses root `hooks.json`)
- **Codex:** `.codex/hooks.windows.json` (copy to `.codex/hooks.json` or `~/.codex/hooks.json`)
- **Cursor:** `.cursor/hooks.windows.json` (copy to `.cursor/hooks.json` or `~/.cursor/hooks.json`)
- **OpenCode:** `.opencode/plugins/noti-toasti.js` (`session.idle`, `session.error`, `permission.asked`)

## File Structure

```
noti-toasti-windows/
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
├── scripts/noti-toasti-windows.ps1
└── README.md
```

## License

MIT
