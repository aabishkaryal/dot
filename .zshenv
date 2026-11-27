# Startup timer: start the clock for interactive shells (stored as ZSH_INIT_MS at the end of .zshrc)
[[ -o interactive ]] && { zmodload zsh/datetime; typeset -gF _zsh_init_start=$EPOCHREALTIME }

# Keep path/fpath free of duplicates. Without this, `exec zsh` re-prepends the
# same dirs; a changed fpath invalidates oh-my-zsh's compdump and forces a rebuild.
typeset -gU path fpath

# Platform detection
case "$(uname -s)" in
  Darwin) export PLATFORM="mac" ;;
  Linux)  export PLATFORM="linux" ;;
  *)      export PLATFORM="unknown" ;;
esac

# Editor
export EDITOR='nvim'
export GIT_EDITOR=nvim

# Node
export NODE_OPTIONS="--max-old-space-size=4096"

# Dotfiles directory
export DOT="$HOME/repos/dot"

# Gem
export GEM_HOME="$HOME/.gems"
export PATH="$GEM_HOME/bin:$PATH"

# Go (common — platform files add binary path)
export GOPATH="$HOME/.go"
export PATH="$PATH:$GOPATH/bin"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# zig
export ZVM_INSTALL="$HOME/.zvm/self"
export PATH="$HOME/.zvm/bin:$ZVM_INSTALL:$PATH"


# grok (bin + completions; oh-my-zsh runs compinit later)
if [[ -d "$HOME/.grok/bin" ]]; then
  export PATH="$HOME/.grok/bin:$PATH"
  fpath=("$HOME/.grok/completions/zsh" $fpath)
fi

# Cargo
export CARGO_NET_GIT_FETCH_WITH_CLI=true

# Personal scripts + local bin
export PATH="$PATH:$HOME/.scripts"
export PATH="$PATH:$HOME/.local/bin"

# Telemetry opt-out
export DOTNET_CLI_TELEMETRY_OPTOUT=1

# Truecolor
export COLORTERM=truecolor

# Shared tmux setting (autoname works everywhere)
export ZSH_TMUX_AUTONAME_SESSION=true

# Source platform-specific env
[[ -f "$HOME/.zshenv.$PLATFORM" ]] && source "$HOME/.zshenv.$PLATFORM"

# Source local secrets/overrides (not tracked in git)
[[ -f "$HOME/.zshenv.local" ]] && source "$HOME/.zshenv.local"

# Cargo
[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"
