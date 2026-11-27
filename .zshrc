#! /bin/zsh
# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
(( ${+commands[direnv]} )) && emulate zsh -c "$(direnv export zsh)"

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

(( ${+commands[direnv]} )) && emulate zsh -c "$(direnv hook zsh)"

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

zstyle ':omz:update' mode reminder
zstyle ':omz:update' frequency 13

COMPLETION_WAITING_DOTS="true"
DISABLE_LS_COLORS="true"

HIST_STAMPS="%T %d.%m.%y"
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000000
SAVEHIST=10000000
HISTORY_IGNORE="(ls|pwd|cd)*"

setopt EXTENDED_HISTORY
setopt HIST_IGNORE_SPACE
setopt HIST_NO_STORE
setopt SHARE_HISTORY
setopt INC_APPEND_HISTORY

# Source platform-specific config early (before oh-my-zsh) to ensure tools like tmux are in PATH
[[ -f "$HOME/.zshrc.$PLATFORM" ]] && source "$HOME/.zshrc.$PLATFORM"

# Common plugins (platform files add more)
plugins=(safe-paste z tmux)

source $ZSH/oh-my-zsh.sh

# Common aliases
alias reload="exec zsh"
alias vim="nvim"
alias vi="nvim"
alias oldvim="\vim"
alias oldvi="\vi"
alias lg="lazygit"
alias ldo="lazydocker"
alias docker-compose='docker compose'

[[ -f "$HOME/.functions" ]] && source "$HOME/.functions"
[[ -f "$HOME/.phil-services" ]] && source "$HOME/.phil-services"

# FZF
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# p10k
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# SDKMAN
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"

# Completions that call compinit themselves if it hasn't run yet, so they must
# come after oh-my-zsh
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
[[ -n "$HOMEBREW_PREFIX" ]] && source "$HOMEBREW_PREFIX/share/google-cloud-sdk/completion.zsh.inc" 2>/dev/null

# fnm (loaded last so its node takes PATH priority over Homebrew's node).
# --use-on-cd switches versions from .nvmrc/.node-version on cd.
(( ${+commands[fnm]} )) && eval "$(fnm env --use-on-cd --version-file-strategy=recursive --shell zsh)"

# Local overrides (not tracked in git)
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# Startup timer: store how long init took, in ms (`echo $ZSH_INIT_MS`).
if (( ${+_zsh_init_start} )); then
  ZSH_INIT_MS=${$(( (EPOCHREALTIME - _zsh_init_start) * 1000 ))%.*}
  unset _zsh_init_start
fi

# Kiro IDE terminal shell integration
[[ "$TERM_PROGRAM" == "kiro" ]] && . "$(kiro --locate-shell-integration-path zsh)"
