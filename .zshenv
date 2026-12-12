# Read by every zsh, including scripts and agent shells, so keep it static: no subprocesses.

# Skip /etc/zprofile and /etc/zshrc. They run path_helper and `locale` on every start;
# the parts that matter (PATH, LANG) are set here instead.
unsetopt GLOBAL_RCS

[[ -o interactive ]] && { zmodload zsh/datetime; typeset -gF _zsh_init_start=$EPOCHREALTIME }

[[ -z $LANG ]] && export LANG=en_US.UTF-8
export EDITOR=nvim
export GIT_EDITOR=nvim
export DOT="$HOME/repos/dot"
export NODE_OPTIONS="--max-old-space-size=4096"
export COLORTERM=truecolor
export DOTNET_CLI_TELEMETRY_OPTOUT=1

# Homebrew (static copy of `brew shellenv`)
export HOMEBREW_PREFIX=/opt/homebrew
export HOMEBREW_CELLAR=/opt/homebrew/Cellar
export HOMEBREW_REPOSITORY=/opt/homebrew
export HOMEBREW_NO_AUTO_UPDATE=1
export MANPATH="/opt/homebrew/share/man${MANPATH+:$MANPATH}:"
export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"

export GOPATH="$HOME/.go"
export FNM_DIR="$HOME/.local/share/fnm"
export SDKMAN_DIR="$HOME/.sdkman"
[[ -d $SDKMAN_DIR/candidates/java/current ]] && export JAVA_HOME="$SDKMAN_DIR/candidates/java/current"
export CARGO_NET_GIT_FETCH_WITH_CLI=true

# PATH, highest priority first. Includes what /etc/paths and /etc/paths.d would add.
# (N-/) drops entries that don't exist on this machine.
typeset -gU path fpath
path=(
  $HOME/.cargo/bin
  $HOME/.grok/bin
  $FNM_DIR/aliases/default/bin
  $SDKMAN_DIR/candidates/java/current/bin
  /opt/homebrew/bin /opt/homebrew/sbin
  /opt/homebrew/opt/libpq/bin
  /opt/homebrew/share/google-cloud-sdk/bin
  /usr/local/bin /System/Cryptexes/App/usr/bin /usr/bin /bin /usr/sbin /sbin
  /Library/Apple/usr/bin /usr/local/share/dotnet
  $HOME/.orbstack/bin
  $GOPATH/bin
  $HOME/.scripts
  $HOME/.local/bin
  $path
)
path=($^path(N-/))

[[ -f $HOME/.zshenv.local ]] && source $HOME/.zshenv.local
