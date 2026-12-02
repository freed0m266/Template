# Roadmap

> Status snapshot: `python3 scripts/generate_dashboard.py` renders a dark-mode Kanban board of
> these task files into a local, git-ignored `dashboard.html` — regenerate it whenever you want.
> A live board with drag-and-drop status changes (written back into the `.md` files) runs via
> `python3 scripts/generate_dashboard.py --serve`; clicking a card opens the full task in a modal.

Numbered task specs for the project. Each task is a self-contained markdown document with a
fixed structure (goal, context, scope, out-of-scope, done criteria, risks, references).

## How to use

Pick up a task with the `/task <number>` Claude command. It is a **user-level** command living in
`~/.claude/commands/task.md` — not checked into this repo, so a fresh clone does not get it. It will:

1. Read the task file and any referenced files for context.
2. Branch off `main` (naming `feature/<NN>-<short-slug>`).
3. Implement the scope, writing tests alongside the code.
4. Run `codex review --uncommitted` on the staged diff and apply legitimate findings.
5. Mark the task done with `**Status:** Done — YYYY-MM-DD` at the top.

Pass `--skip-review` to skip step 4 — useful for purely mechanical scaffolding tasks.

`/task` never commits — staging is intentional, you decide when to write the commit message.

## Conventions

Each task file follows this skeleton:

```markdown
# NN — Title

**Status:** Todo

**Priorita:** v1.0 · **Úsilí:** S/M/L · **Dopad:** Low/Medium/High

## Cíl

One paragraph: what success looks like.

## Kontext

What the implementer needs to know before writing code — relevant existing files,
prior decisions, constraints, gotchas.

## Scope

### 1. Sub-task name

Concrete steps with file paths.

### 2. Another sub-task

…

## Mimo scope

- Explicit non-goals. Kills "scope creep" debates.

## Hotovo když

- Checklist of objective done criteria.
- Build passes, tests green, manual verify done.

## Rizika

- Edge cases, things to watch for, fragile interactions.

## Reference

- File paths, external documentation links.
```

The `**Status:**`, `**Priorita:** · **Úsilí:** · **Dopad:**`, and `## Cíl` (or `## Souhrn`) lines are
load-bearing: `scripts/generate_dashboard.py` parses them to build the board. Keep their exact shape.

## Current tasks

1. [01 — Example task](01-example-task.md)
<!-- template-only:start -->
2. [02 — Bootstrap, hygiena a obecná pravidla v CLAUDE.md](02-bootstrap-hygiene-and-guide-rules.md)
3. [03 — Feature flagy v době generování](03-feature-flags.md)
4. [04 — Testovací infrastruktura a snapshoty na kanonických simulátorech](04-test-infrastructure-and-snapshots.md)
5. [05 — Navigace, toast a podoba featury](05-navigation-toast-and-feature-shape.md) — po 04
6. [06 — AppError a chyby jako alerty](06-app-error-and-alerts.md) — po 05
7. [07 — Kostra pro vydání: metadata, asc-config, privacy manifest](07-release-skeleton.md)
8. [08 — Anonymní analytika přes TelemetryDeck](08-analytics.md) — po 04 a 07
9. [09 — Nastavení a debug menu](09-settings-and-debug-menu.md) — po 03, 05 a 06
<!-- template-only:end -->
