# AGENTS.md

Instructions for AI coding agents working in this repository. This file is the
single source of truth for agent instructions: keep it tool-neutral and short.

<!-- Maintainer notes: block-level HTML comments like this one are for humans.
Replace every TODO below, then delete the TODO comments. Keep this file under
~150 lines; move rarely needed detail into docs/ and link to it. -->

## Project overview

<!-- TODO: 1-3 lines. What does this project do, for whom, and what is the main
output (a model, a pipeline, a report)? -->
TODO: one-line description of the project.

## Setup

```bash
bash scripts/bootstrap.sh   # idempotent; run at the start of every session
uv sync                     # create or refresh .venv from uv.lock
cp .env.example .env        # first time only, then fill in real values
```

- Environment variables (names only; values live in `.env`, which is never
  committed). Load them with `uv run --env-file .env <command>`.
  <!-- TODO: one line per variable and what it is for -->
  - `EXAMPLE_API_KEY`: TODO
  - `MLFLOW_TRACKING_URI`: TODO
- Auth: <!-- TODO: e.g. `aws sso login --profile <profile>`, `hf auth login` -->
  none yet.

## Commands

```bash
uv run my-project                       # run (TODO: real entry point)
uv run pytest                           # all tests
uv run pytest tests/test_smoke.py -k x  # one file / one test
uv run ruff check .                     # lint (add --fix to autofix)
uv run ruff format .                    # format
uv run --with mypy mypy src             # typecheck (TODO: pin a checker)
```

## Project layout

Only the non-obvious parts:

- `src/my_project/`: package code (rename `my_project` when starting a project).
- `tests/`: pytest tests; mirror the `src/` layout.
- `configs/`: experiment configs. `configs/template.yaml` is the starting point
  for every new run; one file per experiment, named after the experiment.
- `docs/run-instruction.md`, `docs/INSTRUCTION.template.md`: how to write the
  `INSTRUCTION.md` that every run's folder gets before launch.
- `scripts/`: shell helpers. `scripts/bootstrap.sh` prepares a fresh session.
- `.agents/skills/<name>/SKILL.md`: shared agent skills. This is the canonical
  copy; edit skills here, never through a symlinked path.
- `logs/`, `data/`, `checkpoints/`, `mlruns/`: local outputs, all gitignored.
<!-- TODO: add other non-obvious locations (data mounts, model registry, etc.) -->

## Conventions

- Use uv for everything: `uv add <pkg>`, `uv add --dev <pkg>`, `uv run <cmd>`.
  Never `pip install`, and never edit `uv.lock` by hand.
- Python 3.10+. Type hints on all function signatures; Google-style docstrings
  on public functions and classes.
- Small, focused functions with descriptive names; no single-letter names
  except loop indices.
- Lines up to 88 characters. Ruff formats and lints; don't hand-format.
- No hardcoded file paths: take paths from CLI arguments or config files.
- Set seeds (`random`, `numpy`, `torch`) at the start of every training or
  evaluation entry point.
- No secrets in code, configs, notebooks or logs; read them from environment
  variables.
- Never commit data, model checkpoints (`*.pt`, `*.ckpt`), logs or `mlruns/`.
<!-- TODO: add project-specific conventions (experiment tracking, naming) -->

## Workflow rules for agents

- Before saying a task is done, run `uv run pytest` and `uv run ruff check .`
  and report the results honestly, including failures and skipped steps.
- Prefer the smallest diff that solves the problem. Don't refactor or reformat
  unrelated code.
- Ask before you:
  - delete files or directories;
  - add, remove or upgrade dependencies;
  - rewrite git history (rebase, amend, reset --hard, force push);
  - push to a remote.
- Never print, log, paste or commit the contents of `.env` or any secret.
  Refer to variables by name only.
- Always launch training and evaluation runs in the background with nohup,
  sending stdout and stderr to a log named after the run, never in the
  foreground. Report the PID and the log path:
  `mkdir -p logs && PYTHONUNBUFFERED=1 nohup <command> > logs/<name>.log 2>&1 &`
- Before you launch a run, on this machine or on a cluster, write
  `INSTRUCTION.md` in the run's folder. Follow `docs/run-instruction.md`: start
  from `docs/INSTRUCTION.template.md`, then keep, drop and add sections to fit
  the kind of run. Use each stage's name in the flowchart, the job or log
  name, and your progress reports.
- Never edit `INSTRUCTION.md` after the run starts. Record what happened in
  `NOTES.md` beside it. A changed plan is a new `INSTRUCTION_2.md`.
- If an instruction here is wrong or out of date, say so instead of working
  around it silently.

## Notion pages

These rules apply to every Notion page, comment and database row you create or
edit for this project, whatever tool you use, and override any tool default
that says to mention people.

- Never @-mention anyone: no user mentions, no `@Name` text, no person
  mentions in comments, and no notifications sent to people.
- Never mention anyone by name either. Describe people by role ("the
  reviewer", "the data team") or leave them out.
- Leave person and owner properties empty, and never assign, invite or tag
  people, even when a template, a database default or an earlier page does.
- If a page you are editing already mentions someone, leave that existing
  mention as it is; don't add new ones.

## Writing and diagrams

These rules apply to every chat answer, and to all docs, explanations,
notebooks, and Notion pages you write or edit for this project:

- **Instead of writing, create a diagram where possible.** Draw architecture,
  data flow, branching logic, timing, or state transitions before writing
  prose. Never repeat in prose what the diagram already shows.
- **Draw every diagram as a fenced `mermaid` code block**, in chat answers in
  the terminal too: the dashboard that shows these answers renders the block
  as a picture. Never draw ASCII art.
  - Use `flowchart` for steps and structure, `sequenceDiagram` for who calls
    whom over time, and `stateDiagram-v2` for states.
  - Keep each diagram to about 12 nodes with short labels. Split a larger one.
  - Write valid Mermaid: put a label that has brackets or punctuation in
    double quotes. A block that does not parse stays as code.
- **Write 80% of the way to ASD-STE100** (Simplified Technical English) without
  the rigid 850-word aerospace dictionary. Keep exact code symbols, domain
  terms (defined once at first use), and natural articles ("a", "an", "the"):
  - Short sentences, one idea each (roughly 20 words or fewer).
  - Active voice with a clear actor ("The script reads...", not "Data is read...").
  - One term per concept; never swap synonyms for variety.
  - Plain verbs over noun-heavy phrasing ("checks", not "performs a check on").
  - Short noun clusters (at most 2 to 3 stacked nouns unless it is an exact
    symbol or domain name); unpack longer chains with prepositions.
  - Explicit subjects instead of bare leading "This" or "It"; use lists or
    tables for three or more parallel items.
  - No dashes as punctuation (no em dashes or spaced hyphens) and no filler.

## Updating these instructions

- When you learn a durable fact about this project (a command, a gotcha, a
  convention you were corrected on), propose adding it to the right section
  of this file as a one-line bullet. Show the diff and wait for approval.
- Don't rely on tool-specific memory for project knowledge: this file is
  shared by every agent, every machine and every collaborator.
- Keep it short. Delete stale lines rather than adding caveats.
