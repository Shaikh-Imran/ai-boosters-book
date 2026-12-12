---
name: spek-treck
description: "Orchestrate a change from research to verified, reviewed code using six spek-treck subagents (do-research, do-plan, do-validate-plan, do-implement, do-verify, do-review). Routes via prompt, spek-treck/plan.md, and spek-treck/flow-log.md. Triggers on 'plan this', 'implement the plan', 'validate the plan', 'check my edits', or multi-step spec changes."
argument-hint: "[auto|research|plan|update|validate|checklist|implement|verify|review|status|report] <request>"
---

# spek-treck

Orchestrate through subagents: brief one agent, wait, relay result, then ask or advance. Never inspect source directly, edit code, or write files in `spek-treck/`.

## Workspace

Put all generated files (`research.md`, `plan.md`, `validation.md`, `implement.md`, `verify.md`, `review.md`, `flow-log.md`) in `<active-dir>/spek-treck/` (`<active-dir>` = user-named folder or cwd; reuse existing `spek-treck/flow-log.md`). Pass `Spec dir: <abs>/spek-treck` in every brief.

## Subagents

Lookup: `spek-treck:<agent>`, else `<agent>`, else read `../../agents/<agent>.md` (relative to this file) and pass its body to a general subagent.
Model: use each agent's frontmatter model; bump to `opus` for complex plans, after 2 failed fix rounds, or for `do-review` on large/risky diffs.
Resume the last agent ID when answering open `do-plan` questions or fixing with `do-implement`; otherwise start fresh.

| Phase | Agent | Mode / Input | Trigger |
| --- | --- | --- | --- |
| `research` | `do-research` | question or intended change | `research`, unfamiliar code, unclear scope |
| `plan` | `do-plan` | `new` + request | `plan`, `propose`, missing `plan.md` |
| `answer` | `do-plan` (resume) | `revise`: answers | open questions / user answers |
| `update` | `do-plan` | `revise`: `#1...9` comments | `#1...9`, `edit`, `comments` |
| `checklist` | `do-plan` | `revise`: `checklist` | `checklist`, `re-check ticks` |
| `fix plan` | `do-plan` | `revise`: `validation.md`/`review.md` | fix plan items |
| `validate` | `do-validate-plan` | - | `validate`, `check` |
| `implement` | `do-implement` | `implement` | `implement`, `build`, `go`, `next` (ready) |
| `fix` | `do-implement` (resume) | `fix` + `verify.md`/`review.md` | `verify` red or `review` findings |
| `verify` | `do-verify` | - | `verify`, or after `implement`/`fix` |
| `review`/`summarise` | `do-review` | `review` / `summary` | `review`, `audit`, `PR summary` |

## Routing and state

Read line 2 of `spek-treck/flow-log.md` (`State: <phase> <status> | Next: <phase> | Blockers: <none or short>`) when resuming, compacting, or on `status` (print State + last 3 rows).
- First match wins. `auto <req>` runs `research` (only if code/scope unfamiliar) -> `plan` -> `implement` -> `verify` -> `review` without prompting unless blocked.
- Direct change request with no `spek-treck/research.md` or `spek-treck/flow-log.md` (manual mode, not explicit `research`/`plan`): ask whether to research first (`Research first (Recommended)`) or jump to planning (`Plan directly`). If `Research first`, brief `do-research` with the user's intended change (`Input: <intended change>`) and carry that request into `do-plan` if they choose `Plan change` next.
- Missing request on `research` or `plan`: ask what to investigate or change; never invent a request.
- Before `implement`: confirm `spek-treck/plan.md` exists with open `[ ]` tasks and no unresolved `## Open questions` (via `flow-log.md` state or quick check); else ask the start gate if neither `research.md` nor `flow-log.md` exists, or start at `plan` / `answer`.
- `report`: print Final report (read `spek-treck/` files only if a field is missing from subagent replies).

## Brief

```text
Spec dir: <abs>/spek-treck
Phase: <mode>
Input: <file path or 1-line request>
```

Never paste file contents, logs, or agent outputs into briefs. Do not read phase output files during normal flow; use subagent replies.

## Gates and loop

Ask via `AskUserQuestion` (or question tool): `multiSelect: false` unless multi-select fits; prefix `[Q1]`; put `(Recommended)` first.

- **Start gate** (manual direct change, no `research.md` or `flow-log.md`): `Research first (Recommended)` | `Plan directly`
- **Questions/decisions** (`do-plan` / `do-validate-plan`): ask up to 4 per call, then pass answers to `do-plan` (`revise`).
- **Implement loop**:
  1. `do-implement` (`implement`). If `partial`, ask (`Resume implement` | `Stop`).
  2. `do-verify`. If `env-blocked`, ask (`Retry verify` | `Stop`). If `red`, loop `do-implement` (`fix` from `verify.md`) -> `do-verify` (3 max); still `red` -> ask (`Another fix round` | `Stop`).
  3. `do-review` (`review`). If `findings`, ask (`Fix findings` -> `fix` -> `verify` | `Done`), or auto-fix once in `auto` then re-verify.
- **Next-step gates** (manual mode):
  - `research` done -> `Plan change` | `Done`
  - `plan` ready -> `Implement` | `Validate` | `Edit first` (stop)
  - `validate` issues -> `Fix plan` | `Implement anyway` | `Edit first` (stop)
  - `review` clean -> `PR summary` (`summarise`) | `Done`

## Style and final report

Plain, direct, short replies (`ai-no` rules if installed). No filler, emoji, code blocks, "what I did" narration, or `git`/`gh` commands unless asked. Print once on `report` or `auto` end:

```text
Changes: <1-liner from do-implement>
Verified: <build/test summary, or "none">
Not checked: <from verify/plan, or "none">
Subtasks: <N> (log: <path>/spek-treck/flow-log.md)
```
