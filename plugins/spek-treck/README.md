# spek-treck

Interactive orchestrator skill with six bundled subagents that moves a change from research to reviewed, verified code. Picks the phase from your message, `spek-treck/plan.md`, and `spek-treck/flow-log.md`, runs the right subagent, relays the result, and asks with clickable options when a decision is needed.

## Features

- **Single entry point**: `/spek-treck:spek-treck` routes from your prompt, `plan.md`, and `flow-log.md`.
- **Interactive gates**: Open questions, next steps, and failures use pick-an-option prompts with the recommended choice first.
- **`auto` mode**: `/spek-treck:spek-treck auto <change>` runs `research` (when code/scope is unfamiliar) -> `plan` -> `implement` -> `verify` -> `review` and pauses only for decisions or blockers.
- **Scoped context**: Subagents read and write files under `<active-dir>/spek-treck/` and return short status replies, keeping build logs and diffs out of the main thread.
- **Retry loop**: Real build/test failures go back to `do-implement` up to 3 times; environmental blockers stop and ask you.
- **Fresh-eyes review**: `do-review` checks uncommitted changes and new files against `plan.md` for missed tasks, scope creep, broken decisions, and bugs, then writes a PR summary.
- **Resumable state**: `spek-treck/flow-log.md` tracks the current state line and subtask history across compactions and sessions.

## Install

Via marketplace:

```bash
/plugin marketplace add shaikh-imran/ai-boosters-book
/plugin install spek-treck@ai-boosters-book
```

Local installation:

```bash
/plugin install ./plugins/spek-treck
```

Run for one session without installing:

```bash
claude --plugin-dir /path/to/ai-boosters-book/plugins/spek-treck
```

Once installed, agents register as `spek-treck:do-plan`, `spek-treck:do-implement`, and so on. Remove duplicate copies from `~/.claude/agents/` if present.

## How it works

```text
research -> plan -> (answer) -> (validate) -> implement -> verify -> review -> report
                                              ^   errors   |
                                              └── findings ┘
```

All generated files live inside one `spek-treck/` folder in your active directory (or inside the folder you name). Add `spek-treck/` to your global gitignore.

| Phase | Agent | Writes inside `spek-treck/` |
| --- | --- | --- |
| `research` | `do-research` | `research.md`, `flow-log.md` |
| `plan` / `answer` / `update` / `checklist` / `fix plan` | `do-plan` | `plan.md`, `flow-log.md` |
| `validate` | `do-validate-plan` | `validation.md`, `flow-log.md` |
| `implement` / `fix` | `do-implement` | source, tests, `[x]` ticks in `plan.md`, `implement.md`, `flow-log.md` |
| `verify` | `do-verify` | `verify.md`, `flow-log.md` |
| `review` / `summarise` | `do-review` | `review.md`, `flow-log.md` |

`do-verify` reads commands from `plan.md` `## Verification`, then `CLAUDE.md`/`AGENTS.md`, or falls back to project marker detection (`dotnet`, Node, Python, Java, Go, Rust, Make).

### Commands

| Command | Action |
| --- | --- |
| `/spek-treck:spek-treck auto <change>` | Full flow, pausing only for decisions or blockers |
| `/spek-treck:spek-treck research <question>` | Writes `spek-treck/research.md`, then asks next step |
| `/spek-treck:spek-treck plan <change>` | Writes `spek-treck/plan.md` and batches open questions |
| `/spek-treck:spek-treck update` | Applies `#1...9` inline comments in `plan.md` |
| `/spek-treck:spek-treck validate` | Checks `plan.md` against code and offers fixes |
| `/spek-treck:spek-treck checklist` | Re-checks `[ ]`/`[x]` ticks against current code |
| `/spek-treck:spek-treck implement` | Implements tasks, runs verify/fix loop, then reviews |
| `/spek-treck:spek-treck verify` | Runs build and tests |
| `/spek-treck:spek-treck review` / `summarise` | Reviews diff and writes PR summary |
| `/spek-treck:spek-treck status` | Shows current state line and last 3 log rows |
| `/spek-treck:spek-treck report` | Prints summary of changes, verification, unchecked scope, and log path |

Plain change requests and follow-ups (`add X`, `next`, `implement it`, `check my edits`) route to the right phase automatically; direct change requests without an existing `research.md` or `flow-log.md` confirm whether to research first or jump to planning.

## File structure

```text
spek-treck/
├── .claude-plugin/
│   └── plugin.json
├── .codex-plugin/
│   └── plugin.json
├── .cursor-plugin/
│   └── plugin.json
├── agents/
│   ├── do-research.md
│   ├── do-plan.md
│   ├── do-validate-plan.md
│   ├── do-implement.md
│   ├── do-verify.md
│   └── do-review.md
├── skills/
│   └── spek-treck/
│       └── SKILL.md
├── plugin.json
└── README.md
```

## License

[MIT](../../LICENSE)
