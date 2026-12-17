#  ─────────────────────────────────────────────────────────────
#   fg · zsh configuration
#  ─────────────────────────────────────────────────────────────

# ═══ Environment ═════════════════════════════════════════════

export TERM="xterm-256color"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

export EDITOR="vim"
# Over SSH stay in the terminal; locally open VS Code.
if [[ -n $SSH_CONNECTION ]]; then
  export VISUAL="vim"
else
  export VISUAL="code"
fi

# ═══ Directories ═════════════════════════════════════════════

export DEV="$HOME/dev"
# Resolve this file's symlink so scripts and secrets follow the active checkout.
export DOTFILES="${${(%):-%x}:A:h}"
export SCRIPTS="$DOTFILES/scripts"
export WT="$DEV/worktrees"
export LOCAL_BIN="$HOME/.local/bin"
export BUN_INSTALL="$HOME/.bun"
export NVM_DIR="$HOME/.nvm"
# pnpm's default home differs per OS; Homebrew Ruby exists only on macOS.
if [[ $OSTYPE == darwin* ]]; then
  export PNPM_HOME="$HOME/Library/pnpm"
  export RUBY_DIR="/opt/homebrew/opt/ruby/bin"
else
  export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"
fi

# ═══ Path ════════════════════════════════════════════════════
# `typeset -U` keeps entries unique, so re-sourcing never duplicates.

typeset -U path PATH
path=(
  "$HOME/.opencode/bin"           # opencode
  "$HOME/.codeium/windsurf/bin"   # devin / windsurf
  "$PNPM_HOME"
  "$PNPM_HOME/bin"                # pnpm 10+ keeps its shims here
  "$SCRIPTS"
  "$BUN_INSTALL/bin"
  ${RUBY_DIR:+"$RUBY_DIR"}        # omitted when unset, never an empty entry
  "$LOCAL_BIN"
  $path
)
export PATH

# ═══ Secrets ═════════════════════════════════════════════════

if [[ -f "$DOTFILES/.env" ]]; then
  set -a
  source "$DOTFILES/.env"
  set +a
fi

# ═══ History ═════════════════════════════════════════════════
# /etc/zshrc caps SAVEHIST at 1000, which truncates ~/.zsh_history on exit.

HISTSIZE=50000
SAVEHIST=50000

# ═══ Oh My Zsh ═══════════════════════════════════════════════

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
plugins=(fzf)
if [[ -f "${ZSH_CUSTOM:-$ZSH/custom}/plugins/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh" ]]; then
  plugins+=(zsh-autosuggestions)
elif [[ -f "$ZSH/plugins/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh" ]]; then
  plugins+=(zsh-autosuggestions)
fi
[[ -f "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"

# ═══ Starship ════════════════════════════════════════════════

if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

# ═══ Completion ══════════════════════════════════════════════

[[ -s "$BUN_INSTALL/_bun" ]] && source "$BUN_INSTALL/_bun"

# ═══ Tools ═══════════════════════════════════════════════════

# Homebrew keeps nvm outside NVM_DIR; its loader links it there on first use.
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  source "$NVM_DIR/nvm.sh"
elif [[ -s "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/nvm/nvm.sh" ]]; then
  source "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/nvm/nvm.sh"
fi

# ═══ Aliases ═════════════════════════════════════════════════

# — editors —
alias v="vim"
alias vi="vim"

# — navigation & listing —
alias dot="(cd \$DOTFILES; \$EDITOR .)"
alias play="(cd \$DEV/scratch/playground; \$EDITOR .)"

# — dev —
alias p="pnpm"
alias run="node --run"
alias lg="lazygit"
alias t="tmux_switch_session"
alias s="scripts_run"
alias scr="scripts_run"

# — git —
alias b="git_switch_branch"
alias ga="git add"
alias gaa="git add ."
alias gc="git commit"
alias gcm="git commit -m"
alias gco="git checkout"
alias gcob="git checkout -b"
alias gp="git pull"
alias gps="git push"
alias gw="git worktree"
alias gwa="git worktree add"
alias wta="git worktree add"
alias gwr="git worktree remove"
alias gundo="git reset --soft HEAD~1"
alias grhu="git reset --hard @{u}"                 # reset hard to upstream branch
alias gl="git log --graph"
alias glf="git log -p -- "                         # log patch <filename>
alias com="git commit -m \"\$(date '+%Y-%m-%d-%H:%M:%S')\" --allow-empty; git push"

# — github —
alias repo="gh repo view --web"
alias pr="gh pr view --web || gh pr create --web"

# — system —
alias ff="fastfetch"
alias soz="source ~/.zshrc"
alias sot="tmux source ~/.tmux.conf"
alias zsh-startup="time zsh -i -c exit"
alias killall="pkill -u \$(whoami) node npm mongod redis redis-server minio Cypress Runner.Listener"
alias exif="exiftool -a -u -g1"

# — macOS only —
if [[ $OSTYPE == darwin* ]]; then
  alias sim="open /Applications/Xcode.app/Contents/Developer/Applications/Simulator.app"
  alias bb="brew_update_packages"
  alias bbb="brew_export_packages"
fi

# — Debian / Ubuntu install fd as fdfind —
if (( ! $+commands[fd] && $+commands[fdfind] )); then
  alias fd="fdfind"
fi

# ═══ Functions ═══════════════════════════════════════════════

# mkdir + cd into it
function dir() {
  mkdir "$1" && cd "$1" || return
}

# pick a project via fzf — prints its path relative to $DEV; an argument
# pre-fills the search
function _dev_pick() {
  local selected
  selected=$("$SCRIPTS/lib/dev_list_projects" \
    | fzf --delimiter=$'\t' --with-nth=1 --query="$1") || return
  [[ -n "$selected" ]] && print -r -- "${selected#*$'\t'}"
}

# cd into a project under $DEV — always picked in fzf, `d planfred` only
# pre-fills the search; `.` goes to $DEV
function d() {
  if [[ "$1" == "." ]]; then
    cd "$DEV"
    return
  fi
  local target
  target=$(_dev_pick "$1") || return
  cd "$DEV/$target"
}

# open a project under $DEV in $EDITOR — no arg picks one via fzf
function c() {
  if [[ -z "$1" ]]; then
    local target
    target=$(_dev_pick) || return
    $EDITOR "$DEV/$target"
  else
    $EDITOR "$1"
  fi
}

# browse files as a tree — `Q` leaves kraxl and changes into the folder under
# the cursor, `q` stays here
function k() {
  local dir
  dir=$(command kraxl "$@") || return
  [[ -z "$dir" ]] || cd "$dir"
}

# cd into a git worktree of the current repo — picks one via fzf
function wt() {
  local dir
  dir=$(git worktree list --porcelain \
    | awk '/^worktree /{p=$2} /^branch /{sub("refs/heads/","",$2); print p"\t"$2}' \
    | column -t \
    | fzf --height=40% --reverse --prompt="worktree> " \
    | awk '{print $1}')
  [[ -n "$dir" ]] && cd "$dir"
}

