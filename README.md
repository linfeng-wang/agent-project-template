# agent-project-template

A starter for Python and ML projects that gives Claude Code and OpenAI Codex
the same instructions, the same skills and the same safety rules. Start a
project from it and both agents work the same way from the first prompt.

The template is built for remote sessions where the home directory is wiped
(a cloud VM, a cluster job). Everything a session needs is either committed
here or recreated by one script.

```mermaid
flowchart LR
  A["AGENTS.md<br>the only instructions file"] --> X[Codex]
  A -->|imported by| C[CLAUDE.md] --> Y[Claude Code]
  S[".agents/skills/"] --> X
  S -->|symlink in .claude/skills/| Y
  P[".claude/settings.json<br>permissions"] --> Y
```

## Why use it

- **One source of truth.** You write a rule once in `AGENTS.md`. `CLAUDE.md`
  only imports it, so the two agents never drift apart.
- **Safe defaults.** Claude Code is denied reading `.env` files, `rm -rf`
  and force pushes. Both agents are told to ask before they delete files,
  change dependencies or push.
- **Survives a wiped machine.** `scripts/bootstrap.sh` restores the Python
  environment, your global instructions and your agent logins.
- **Ready for experiments.** A config template and a `new-experiment` skill
  start each training run in the background with its own log.

## What is in the template

| Path | What it is for |
| :- | :- |
| `AGENTS.md` | The instructions for every agent: setup, commands, conventions, workflow rules. |
| `CLAUDE.md` | Imports `AGENTS.md` and holds the few rules that need Claude Code features. |
| `.agents/skills/new-experiment/` | A skill that creates `configs/<name>.yaml` and launches the run with `nohup`. |
| `.claude/skills/new-experiment` | A symlink to that skill, so Claude Code finds it. |
| `.claude/settings.json` | Claude Code permissions: what runs without a prompt and what is denied. |
| `.claude/rules/tests.md` | An example rule that Claude Code loads only when it works on `tests/`. |
| `scripts/bootstrap.sh` | Prepares a fresh session. Safe to run again and again. |
| `configs/template.yaml` | The starting point for every experiment config. |
| `docs/run-instruction.md` | How an agent writes `INSTRUCTION.md` in a run's folder before launch: the rules, the layout, and which sections to keep, drop and add for training from scratch, fine-tuning, a new architecture, design, prediction and data preparation. |
| `docs/INSTRUCTION.template.md` | The starting form: summary, decisions to check, warnings, then a numbered record with a Mermaid flowchart of the stages. |
| `src/my_project/`, `tests/` | A minimal package with a command-line entry point and smoke tests. |
| `pyproject.toml`, `uv.lock` | The uv project, with ruff and pytest configured. |
| `.env.example`, `.gitignore` | Variable names only, and ignore rules for secrets, data, checkpoints and logs. |

## Start a project from it

You need [uv](https://docs.astral.sh/uv/) (the bootstrap script installs it),
git, and Claude Code or Codex.

```bash
gh repo create my-new-project --private --clone \
  --template linfeng-wang/agent-project-template
```

Or click **Use this template** on GitHub.

Then, in the new repo:

1. **Rename the package** (`my_project` and `my-project`):

   ```bash
   NEW=cool_model
   git mv src/my_project "src/$NEW"
   git grep -l -e my_project -e my-project | xargs perl -pi \
     -e "s/my_project/$NEW/g; s/my-project/${NEW//_/-}/g"
   ```

2. **Fill in the TODOs** in `AGENTS.md`, `.env.example` and
   `configs/template.yaml`. Find them with `git grep -n TODO`.
3. **Bootstrap the session**: `bash scripts/bootstrap.sh`.
4. **Check that it works**: `uv run pytest` and `uv run ruff check .`.
5. **Replace this README** with one about your project.

## What the agents are told

`AGENTS.md` is short on purpose (under 150 lines). The rules that matter most:

- **Be honest about results.** Run the tests and the linter before saying a
  task is done, and report failures and skipped steps.
- **Make the smallest change** that solves the problem.
- **Ask first** before deleting files, changing dependencies, rewriting git
  history or pushing.
- **Never show secrets.** Refer to environment variables by name only.
- **Run training in the background** with `nohup`, and report the PID and the
  log path.
- **Draw a diagram instead of writing prose** where possible, always as a
  `mermaid` block, and write in short, plain sentences.
- **Do not mention people** on Notion pages.
- **Propose updates to `AGENTS.md`** when you correct the agent, so the next
  session and the other agent learn it too.

Change any of these to suit your project.

## Which file each tool reads

| File | Claude Code | Codex |
| :- | :- | :- |
| `AGENTS.md` | Yes, through the `@AGENTS.md` import in `CLAUDE.md` | Yes |
| `CLAUDE.md` | Yes | No |
| `.claude/settings.json` (permissions) | Yes | No |
| `.claude/rules/*.md` (path-scoped rules) | Yes | No |
| `.agents/skills/<name>/SKILL.md` | Yes, through the `.claude/skills/<name>` symlink | Yes |
| `~/.claude/CLAUDE.md` -> `~/dotfiles/AGENTS.md` | Yes (global) | No |
| `~/.codex/AGENTS.md` -> `~/dotfiles/AGENTS.md` | No | Yes (global) |

The template has no `CLAUDE.local.md` and no `AGENTS.override.md` on purpose.
Each one makes the two tools see different instructions, and a
`CLAUDE.local.md` also stops Claude Code from reading `AGENTS.md`.

Put a rule in `AGENTS.md` unless it needs a Claude Code feature. Codex does
not read `CLAUDE.md` or `.claude/`.

## The bootstrap script

Run `bash scripts/bootstrap.sh` at the start of every new VM or cluster
session. Each step checks before it acts, and the script ends with a list of
what is ready and what still needs you.

1. **Agent state** (only with `PERSIST_DIR`): keeps Claude Code and Codex
   logins, settings and history on a persistent disk.
2. **uv**: installs uv if it is missing, then runs `uv sync`.
3. **Global instructions**: links `~/dotfiles/AGENTS.md`, if you have one, as
   the global instructions of both agents.
4. **Plugin marketplace**: adds a Claude Code plugin marketplace.
5. **GitHub SSH**: checks that GitHub accepts your key, or prints the steps to
   create one.

| Variable | Effect |
| :- | :- |
| `PERSIST_DIR` | A persistent disk. Agent state goes to `$PERSIST_DIR/claude` and `$PERSIST_DIR/codex`. |
| `DOTFILES_DIR` | The repo that holds your global `AGENTS.md`. Default: `~/dotfiles`. |
| `PLUGIN_MARKETPLACE` | The marketplace to add, as `owner/repo`. The default is the author's private one, so set your own. |
| `SKIP_PLUGINS` | Set to `1` to skip the marketplace step. |

## Check that each tool sees the instructions

- **Claude Code**: start `claude` in the repo and run `/context`. `CLAUDE.md`
  and `AGENTS.md` are listed under Memory files, and `/new-experiment` is in
  the `/` menu.
- **Codex**: run
  `codex --ask-for-approval never "Summarize the current instructions."`. The
  answer describes this repo's `AGENTS.md`. Type `$` to see `new-experiment`
  in the skills list.

## Licence

[MIT](LICENSE)
