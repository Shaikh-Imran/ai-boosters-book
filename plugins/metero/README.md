# metero

Live context usage meter rendered above the Claude Code input prompt.

Shows token count, context window percentage, session cost in USD, model name, rate limit status, and git branch/changes — updated live mid-turn and adapted to your terminal width.

## Preview

**Wide terminal:**

![metero wide terminal](../../assets/metero-borader-size.png)

**Narrow terminal (responsive layout):**

![metero narrow terminal](../../assets/metero-smaller-window-size.png)

## Features

- 📊 Color-coded progress bar (green → yellow → red) based on context usage
- 🔄 Live mid-turn updates (polls every 2s while active + redraws on each model step)
- 🌿 Git branch and uncommitted change count (`main ±3`, or short SHA on detached HEAD)
- 🤖 Subagent view support — shows the active subagent's own usage when viewing its transcript
- 📐 Responsive layout — shrinks the bar (20 → 8 cells) and drops trailing segments on narrow terminals
- 💲 Session cost in USD
- 🔢 Token count with context window size
- 🏷️ Compact active model name (e.g. `sonnet-4.5`, `opus-4.5`)
- ⏱️ Rate limit percentage per limit kind
- ⚡ Vanilla TSX — no frameworks

## Install

```bash
/plugin marketplace add shaikh-imran/s10i-claude-plugins
/plugin install metero@s10i-claude-plugins
```

## How It Works

Hooks into `session.start`, `turn.start`, `turn.step`, `turn.complete`, and `ui.render` (`AbovePrompt`):

1. Reads session usage (`$.session.usage()`), model (`$.session.model()`), and git status (`git status --porcelain`, `git rev-parse`).
2. When viewing a subagent transcript, reads that subagent's own token count, context window, model, and cost.
3. Polls every 2 seconds while the main turn or any subagent is running, and redraws on every `turn.step`.
4. Computes context percentage, picks bar color, and fits the bar + segments to `bodyColumns` on a single line:
   `████████████░░░░░░░░ 62% · 12.4k/200k T · sonnet-4.5 · $0.45 · input 38% · main ±3`

## File Structure

```
metero/
├── .claude-plugin/plugin.json
├── hooks/
│   ├── hooks.json
│   └── register.tsx
├── types/index.d.ts
└── README.md
```

## License

MIT
