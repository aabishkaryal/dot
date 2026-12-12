# Startup timer: start the clock for interactive shells (stored as ZSH_INIT_MS at the end of .zshrc)
[[ -o interactive ]] && { zmodload zsh/datetime; typeset -gF _zsh_init_start=$EPOCHREALTIME }

# Keep path/fpath free of duplicates when the shell is re-exec'd.
typeset -gU path fpath

export EDITOR='nvim'
export GIT_EDITOR=nvim
export DOT="$HOME/repos/dot"
export NODE_OPTIONS="--max-old-space-size=4096"
export COLORTERM=truecolor
export DOTNET_CLI_TELEMETRY_OPTOUT=1

# Homebrew
export HOMEBREW_NO_AUTO_UPDATE=1
export LDFLAGS="-L/opt/homebrew/opt/libffi/lib"
export CPPFLAGS="-I/opt/homebrew/opt/libffi/include"
export PKG_CONFIG_PATH="/opt/homebrew/opt/libffi/lib/pkgconfig"

# Language toolchains
export GEM_HOME="$HOME/.gems"
export GOPATH="$HOME/.go"
export BUN_INSTALL="$HOME/.bun"
export ZVM_INSTALL="$HOME/.zvm/self"
export CARGO_NET_GIT_FETCH_WITH_CLI=true
path=(
  "$GEM_HOME/bin"
  "$BUN_INSTALL/bin"
  "$HOME/.zvm/bin" "$ZVM_INSTALL"
  $path
  "$GOPATH/bin"
  "$HOME/.scripts"
  "$HOME/.local/bin"
)

# grok (bin + completions)
if [[ -d "$HOME/.grok/bin" ]]; then
  path=("$HOME/.grok/bin" $path)
  fpath=("$HOME/.grok/completions/zsh" $fpath)
fi

# Local secrets/overrides (not tracked in git)
[[ -f "$HOME/.zshenv.local" ]] && source "$HOME/.zshenv.local"
[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"
