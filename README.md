# agent-project-template

A Python/ML project starter that works the same way with Claude Code and
OpenAI Codex. It uses uv, and it's built for ephemeral remote sessions where
the home directory is wiped: everything a session needs is either committed
here or recreated by `scripts/bootstrap.sh`.

Design in one line: `AGENTS.md` is the only instructions file. `CLAUDE.md`
just imports it, and skills live once in `.agents/skills/` with a symlink for
Claude Code.

## Use it as a GitHub template

1. Push this repo to GitHub, then open **Settings** and tick
   **Template repository**.
2. Start each new project from it:

   ```bash
   gh repo create my-new-project --private --clone \
     --template linfeng-wang/agent-project-template
   ```

   (or click **Use this template** on GitHub).

## First five minutes

1. **Rename the package** (`my_project` / `my-project`):

   ```bash
   NEW=cool_model
   git mv src/my_project "src/$NEW"
   git grep -l -e my_project -e my-project | xargs perl -pi \
     -e "s/my_project/$NEW/g; s/my-project/${NEW//_/-}/g"
   ```

2. **Fill in the TODOs** in `AGENTS.md`, `.env.example` and
   `configs/template.yaml`: `git grep -n TODO`.
3. **Bootstrap the session**: `bash scripts/bootstrap.sh` (rerun it at the
   start of every new VM or cluster session; set `PERSIST_DIR` to keep agent
   logins on a persistent disk).
4. **Check that it works**: `uv run pytest` and `uv run ruff check .`.
5. **Replace this README** with one about your project.

## Which file each tool reads

| File | Claude Code | Codex |
| :- | :- | :- |
| `AGENTS.md` | Yes, through the `@AGENTS.md` import in `CLAUDE.md` | Yes |
| `CLAUDE.md` | Yes | No |
| `.claude/settings.json` (permissions) | Yes | No |
| `.claude/rules/*.md` (path-scoped rules) | Yes | No |
| `.agents/skills/<name>/SKILL.md` | Yes, via the `.claude/skills/<name>` symlink | Yes |
| `~/.claude/CLAUDE.md` -> `~/dotfiles/AGENTS.md` | Yes (global) | No |
| `~/.codex/AGENTS.md` -> `~/dotfiles/AGENTS.md` | No | Yes (global) |

With `PERSIST_DIR` set, the two global files live in `$CLAUDE_CONFIG_DIR` and
`$CODEX_HOME` instead of `~/.claude` and `~/.codex`.

Deliberately absent: `CLAUDE.local.md` and `AGENTS.override.md`. Each one
makes the two tools see different instructions (and a `CLAUDE.local.md` also
stops Claude Code from reading `AGENTS.md` on its own).

## Check that each tool sees the instructions

- **Claude Code**: start `claude` in the repo, run `/context` and look for
  `CLAUDE.md` and `AGENTS.md` under Memory files. `/new-experiment` should
  appear in the `/` menu.
- **Codex**: `codex --ask-for-approval never "Summarize the current instructions."`
  should describe this repo's `AGENTS.md`. Type `$` in Codex to see
  `new-experiment` in the skills list.
