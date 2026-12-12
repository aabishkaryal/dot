#! /bin/zsh
# Powerlevel10k instant prompt. Keep at the top; nothing above it may print output.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Homebrew (sets HOMEBREW_PREFIX and PATH)
eval "$(/opt/homebrew/bin/brew shellenv)"
fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000000
SAVEHIST=10000000
HISTORY_IGNORE="(ls|pwd|cd)*"
setopt EXTENDED_HISTORY HIST_IGNORE_SPACE HIST_NO_STORE SHARE_HISTORY INC_APPEND_HISTORY
setopt HIST_IGNORE_DUPS HIST_VERIFY

# Shell behaviour
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT INTERACTIVE_COMMENTS

# Completion: rebuild the cache at most once a day, otherwise load it as-is.
autoload -Uz compinit
() {
  setopt local_options extended_glob
  if [[ -n $HOME/.zcompdump(#qN.mh+24) || ! -f $HOME/.zcompdump ]]; then
    compinit
  else
    compinit -C
  fi
}
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z-_}={A-Za-z_-}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"

# Key bindings (emacs mode; up/down search history by what's already typed)
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char
bindkey '^X^E' edit-command-line

# Aliases
alias reload="exec zsh"
alias vim="nvim"
alias vi="nvim"
alias oldvim="\vim"
alias oldvi="\vi"
alias lg="lazygit"
alias docker-compose='docker compose'
alias grep='grep --color=auto'
alias rm="trash"
alias sed="gsed"
alias x86="arch -x86_64"
alias nq="networkquality"
alias disablesleep="sudo pmset -a disablesleep"
alias bnpm="/opt/homebrew/bin/npm"
alias ta="tmux attach -t"
alias tl="tmux list-sessions"
alias ts="tmux new-session -s"

[[ -f "$HOME/.functions" ]] && source "$HOME/.functions"

# Tools
export PATH="/opt/homebrew/opt/libpq/bin:$PATH" # keg-only psql
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'
[[ -f ~/.fzf.zsh ]] && source ~/.fzf.zsh
eval "$(zoxide init zsh)"
source "$HOMEBREW_PREFIX/share/google-cloud-sdk/path.zsh.inc" 2>/dev/null
source "$HOMEBREW_PREFIX/share/google-cloud-sdk/completion.zsh.inc" 2>/dev/null
[[ -s "$HOME/.bun/_bun" ]] && source "$HOME/.bun/_bun"
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"
# chruby: switches on .ruby-version; run `chruby 3.3` by hand when a project needs Ruby.
source "$HOMEBREW_PREFIX/opt/chruby/share/chruby/chruby.sh" 2>/dev/null
source "$HOMEBREW_PREFIX/opt/chruby/share/chruby/auto.sh" 2>/dev/null

# Prompt
source "$HOMEBREW_PREFIX/share/powerlevel10k/powerlevel10k.zsh-theme"
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# fnm last so its node wins over Homebrew's; switches versions from .nvmrc/.node-version on cd.
(( ${+commands[fnm]} )) && eval "$(fnm env --use-on-cd --version-file-strategy=recursive --shell zsh)"

# Local overrides (not tracked in git)
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# Startup timer: how long init took, in ms (`echo $ZSH_INIT_MS`).
if (( ${+_zsh_init_start} )); then
  ZSH_INIT_MS=${$(( (EPOCHREALTIME - _zsh_init_start) * 1000 ))%.*}
  unset _zsh_init_start
fi
