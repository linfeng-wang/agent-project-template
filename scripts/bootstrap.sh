#!/usr/bin/env bash
# Prepare a fresh (possibly ephemeral) session for this project.
#
# Idempotent: every step checks before it acts, so rerun it at the start of
# every session.
#
#   bash scripts/bootstrap.sh
#
# Optional environment variables:
#   PERSIST_DIR   Persistent disk. When set, Claude Code and Codex keep their
#                 state (auth, settings, history) there instead of in $HOME.
#   DOTFILES_DIR  Repo holding your global AGENTS.md (default: ~/dotfiles).
#   PLUGIN_MARKETPLACE  Claude Code plugin marketplace to add, as owner/repo.
#                 The default is the author's own; set yours.
#   SKIP_PLUGINS  Set to 1 to skip adding the Claude Code plugin marketplace.

set -uo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
PLUGIN_MARKETPLACE="${PLUGIN_MARKETPLACE:-linfeng-wang/work_skills}"

ready=()
manual=()

step() { printf '\n==> %s\n' "$*"; }
info() { printf '    %s\n' "$*"; }

# Point symlink $2 at $1. Never replaces a regular file.
link_file() {
  local target="$1" link="$2"
  mkdir -p "$(dirname "$link")"
  if [[ -L "$link" && "$(readlink "$link")" == "$target" ]]; then
    info "already linked: $link -> $target"
  elif [[ -e "$link" && ! -L "$link" ]]; then
    info "skipped: $link is a regular file; move it aside and rerun"
    manual+=("Move $link aside, then rerun to link it to $target")
    return 1
  else
    ln -sfn "$target" "$link"
    info "linked: $link -> $target"
  fi
}

# 1. Persistent agent state. Runs first so the steps below use these paths.
if [[ -n "${PERSIST_DIR:-}" ]]; then
  step "Agent state on persistent disk ($PERSIST_DIR)"
  export CLAUDE_CONFIG_DIR="$PERSIST_DIR/claude"
  export CODEX_HOME="$PERSIST_DIR/codex"
  mkdir -p "$CLAUDE_CONFIG_DIR" "$CODEX_HOME"
  env_file="$PERSIST_DIR/agent-env.sh"
  cat > "$env_file" <<EOF
# Written by scripts/bootstrap.sh: keep Claude Code and Codex state on disk.
export CLAUDE_CONFIG_DIR="$CLAUDE_CONFIG_DIR"
export CODEX_HOME="$CODEX_HOME"
EOF
  info "CLAUDE_CONFIG_DIR=$CLAUDE_CONFIG_DIR"
  info "CODEX_HOME=$CODEX_HOME"
  info "wrote $env_file"
  for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    [[ "$rc" == "$HOME/.zshrc" && ! -e "$rc" ]] && continue
    if ! grep -qF "$env_file" "$rc" 2>/dev/null; then
      printf '\n# Added by bootstrap.sh\n[ -f "%s" ] && . "%s"\n' \
        "$env_file" "$env_file" >> "$rc"
      info "added a line to $rc that sources it"
    fi
  done
  ready+=("Claude Code and Codex state under $PERSIST_DIR")
  manual+=("Run 'source $env_file' (or open a new shell) before claude/codex")
fi

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
CODEX_DIR="${CODEX_HOME:-$HOME/.codex}"

# 2. uv and the project environment.
step "uv"
export PATH="$HOME/.local/bin:$PATH"
if command -v uv >/dev/null 2>&1; then
  info "found $(uv --version)"
else
  info "installing uv from https://astral.sh/uv"
  if curl -LsSf https://astral.sh/uv/install.sh | sh; then
    info "installed $(uv --version)"
  else
    manual+=("Install uv: https://docs.astral.sh/uv/getting-started/")
  fi
fi
if [[ -f "$REPO_ROOT/pyproject.toml" ]] && command -v uv >/dev/null 2>&1; then
  if (cd "$REPO_ROOT" && uv sync); then
    ready+=("Python environment synced (.venv)")
  else
    manual+=("uv sync failed; see the output above")
  fi
fi
if [[ -f "$REPO_ROOT/.env.example" && ! -f "$REPO_ROOT/.env" ]]; then
  manual+=("cp .env.example .env, then fill in real values")
fi

# 3. Global agent instructions from dotfiles.
step "Global agent instructions"
if [[ -f "$DOTFILES_DIR/AGENTS.md" ]]; then
  linked=0
  link_file "$DOTFILES_DIR/AGENTS.md" "$CLAUDE_DIR/CLAUDE.md" && linked=$((linked + 1))
  link_file "$DOTFILES_DIR/AGENTS.md" "$CODEX_DIR/AGENTS.md" && linked=$((linked + 1))
  [[ $linked -eq 2 ]] && ready+=("Global instructions linked from $DOTFILES_DIR")
else
  info "no $DOTFILES_DIR/AGENTS.md; to share personal instructions everywhere:"
  info "  git clone git@github.com:<you>/dotfiles.git $DOTFILES_DIR"
  info "  put your personal, tool-neutral rules in $DOTFILES_DIR/AGENTS.md"
  info "  rerun this script"
  manual+=("Optional: set up $DOTFILES_DIR/AGENTS.md for global instructions")
fi

# 4. Claude Code plugin marketplace (skipped quietly without the claude CLI).
if [[ "${SKIP_PLUGINS:-0}" != "1" ]] && command -v claude >/dev/null 2>&1; then
  step "Claude Code plugin marketplace"
  if claude plugin marketplace list 2>/dev/null | grep -qF "$PLUGIN_MARKETPLACE"
  then
    info "already added: $PLUGIN_MARKETPLACE"
    ready+=("Plugin marketplace $PLUGIN_MARKETPLACE")
  elif claude plugin marketplace add "$PLUGIN_MARKETPLACE"; then
    ready+=("Plugin marketplace $PLUGIN_MARKETPLACE")
  else
    manual+=("claude plugin marketplace add $PLUGIN_MARKETPLACE failed")
  fi
fi

# 5. GitHub SSH access.
step "GitHub SSH"
key_file=""
for candidate in "$HOME/.ssh/id_ed25519" "$HOME/.ssh/id_ecdsa" "$HOME/.ssh/id_rsa"; do
  if [[ -f "$candidate" ]]; then
    key_file="$candidate"
    break
  fi
done
if [[ -n "$key_file" ]] || ssh-add -l >/dev/null 2>&1; then
  ssh_output="$(ssh -T -o BatchMode=yes -o ConnectTimeout=10 \
    -o StrictHostKeyChecking=accept-new git@github.com 2>&1 || true)"
  if grep -q "successfully authenticated" <<<"$ssh_output"; then
    info "authenticated with GitHub"
    ready+=("GitHub SSH access")
  else
    info "a key exists but GitHub did not accept it:"
    info "  ${ssh_output:-no response}"
    manual+=("Add ${key_file:-your key}.pub at https://github.com/settings/keys")
  fi
else
  info "no SSH key found. To create one and add it to GitHub:"
  info "  ssh-keygen -t ed25519 -C \"your_email@example.com\" -f ~/.ssh/id_ed25519"
  info "  cat ~/.ssh/id_ed25519.pub   # copy this line"
  info "  open https://github.com/settings/ssh/new, paste it, save"
  info "  ssh -T git@github.com       # should greet you by username"
  info "On a wiped VM, prefer agent forwarding (ssh -A) over a new key each time."
  manual+=("Create a GitHub SSH key (steps above)")
fi

# Summary.
step "Summary"
if [[ ${#ready[@]} -gt 0 ]]; then
  echo "Ready:"
  for item in "${ready[@]}"; do echo "  [x] $item"; done
fi
if [[ ${#manual[@]} -gt 0 ]]; then
  echo "Still needs you:"
  for item in "${manual[@]}"; do echo "  [ ] $item"; done
else
  echo "Nothing left to do by hand."
fi
