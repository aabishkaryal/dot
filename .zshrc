#! /bin/zsh
# Interactive shell. Budget: about 1 ms on top of zsh itself. No subprocesses at startup;
# anything slow is cached, deferred to first use, or run in the background.

# History
# HISTFILE is set in _after_first_prompt below, so zsh doesn't read the file before the prompt.
HISTSIZE=10000000
SAVEHIST=10000000
HISTORY_IGNORE="(ls|pwd|cd|clear|exit)(| *)"
# One copy of each command keeps the file small; the history file load is the biggest startup cost.
setopt EXTENDED_HISTORY HIST_IGNORE_SPACE HIST_IGNORE_ALL_DUPS HIST_SAVE_NO_DUPS HIST_NO_STORE HIST_VERIFY
setopt SHARE_HISTORY INC_APPEND_HISTORY

setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT INTERACTIVE_COMMENTS COMBINING_CHARS
disable log

fpath=(
  /opt/homebrew/share/zsh/site-functions
  $HOME/.orbstack/shell/completions/zsh
  $HOME/.grok/completions/zsh
  $fpath
)

# Source a file through a compiled copy in ~/.cache/zsh, refreshed when the original changes.
_cached_source() {
  local src=$1 f=$HOME/.cache/zsh/${1:t}
  if [[ ! -s $f || $f -ot $src ]]; then
    mkdir -p ${f:h} && cp $src $f && zcompile -R -- $f.zwc $f
  fi
  source $f
}

# Completion: loaded on the first Tab press, not at startup. zstyle lives here too because
# its module (zsh/zutil) alone takes ~6 ms to load on macOS's zsh.
_lazy_complete() {
  setopt local_options extended_glob
  zstyle ':completion:*' menu select
  zstyle ':completion:*' matcher-list 'm:{a-zA-Z-_}={A-Za-z_-}' 'r:|=*' 'l:|=* r:|=*'
  zstyle ':completion:*' use-cache on
  zstyle ':completion:*' cache-path $HOME/.cache/zsh
  autoload -Uz compinit
  local dump=$HOME/.zcompdump
  if [[ -f $dump && -z $dump(#qN.mh+24) ]]; then
    compinit -C -d $dump
  else
    compinit -d $dump && zcompile -R -- $dump.zwc $dump
  fi
  source /opt/homebrew/share/google-cloud-sdk/completion.zsh.inc 2>/dev/null
  bindkey '^I' expand-or-complete
  zle expand-or-complete
}
zle -N _lazy_complete

# Keys: emacs mode; up/down search history by what's already typed.
bindkey -e
bindkey '^I' _lazy_complete
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line
bindkey '^[[A' up-line-or-beginning-search '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search '^[OB' down-line-or-beginning-search
bindkey '^[[1;5C' forward-word '^[[1;5D' backward-word
bindkey '^[[H' beginning-of-line '^[[F' end-of-line '^[[3~' delete-char
bindkey '^X^E' edit-command-line

export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'

# Work that can wait until the prompt is on screen: reading the history file (~3 ms) and fzf's
# key bindings (Ctrl-R history, Ctrl-T files, Alt-C dirs). zle-line-init runs after the first
# prompt is drawn but before any key is read, so typed-ahead input still sees all of it.
_after_first_prompt() {
  HISTFILE=$HOME/.zsh_history
  fc -R
  _cached_source /opt/homebrew/opt/fzf/shell/key-bindings.zsh
}
if [[ -o zle && -z $ZSH_EXECUTION_STRING ]]; then
  _first_line_init() { zle -D zle-line-init; _after_first_prompt }
  zle -N zle-line-init _first_line_init
else
  HISTFILE=$HOME/.zsh_history   # no line editor (e.g. zsh -i -c): key bindings are pointless
fi

# z: jump to folders. zoxide keeps the frecency database; this replaces its shell wrapper,
# which ran two processes synchronously on every cd.
#   z <name>         pinned folder if <name> is a pin, else zoxide's best match
#   zi [words]       pick interactively
#   zpin <name> [dir]  pin a name to a folder (default: current); also works as ~name
#   zunpin <name>    remove a pin
#   zforget [dir]    drop a folder from zoxide's ranking (default: current)
ZPINS=$HOME/.config/zsh/pins.zsh
[[ -f $ZPINS ]] && source $ZPINS
_z_track() { zoxide add -- $PWD &! }
chpwd_functions+=(_z_track)
z() {
  if (( $# == 0 )); then cd ~
  elif (( $# == 1 )) && [[ $1 == - || -d $1 ]]; then cd $1
  elif (( $# == 1 )) && [[ -n ${nameddirs[$1]} ]]; then cd ${nameddirs[$1]}
  else
    local dir
    dir=$(zoxide query --exclude $PWD -- "$@") && cd $dir
  fi
}
zi() { local dir; dir=$(zoxide query --interactive -- "$@") && cd $dir }
zpin() {
  [[ -n $1 ]] || { print -r -- "usage: zpin <name> [dir]"; return 1 }
  local dir=${2:-$PWD}; dir=${dir:A}
  [[ -d $dir ]] || { print -r -- "zpin: not a directory: $dir"; return 1 }
  mkdir -p ${ZPINS:h}
  { [[ -f $ZPINS ]] && grep -v "^hash -d ${(q)1}=" $ZPINS; print -r -- "hash -d ${(q)1}=${(q)dir}" } >| $ZPINS.tmp
  mv $ZPINS.tmp $ZPINS && hash -d $1=$dir && print -r -- "~$1 → $dir"
}
zunpin() {
  [[ -f $ZPINS ]] || return 0
  grep -v "^hash -d ${(q)1}=" $ZPINS >| $ZPINS.tmp; mv $ZPINS.tmp $ZPINS
  unhash -d $1 2>/dev/null; print -r -- "unpinned $1"
}
zforget() { zoxide remove -- ${${1:-$PWD}:A} }

# Aliases
alias reload="exec zsh"
alias vim="nvim" vi="nvim" oldvim="\vim" oldvi="\vi"
alias lg="lazygit"
alias docker-compose="docker compose"
alias grep="grep --color=auto"
alias rm="trash"
alias sed="gsed"
alias x86="arch -x86_64"
alias nq="networkquality"
alias disablesleep="sudo pmset -a disablesleep"
alias bnpm="/opt/homebrew/bin/npm"
alias ta="tmux attach -t" tl="tmux list-sessions" ts="tmux new-session -s"

source $HOME/.functions

# SDKMAN and chruby load on first use (java itself is already on PATH via .zshenv).
sdk() {
  unfunction sdk
  source $SDKMAN_DIR/bin/sdkman-init.sh && sdk "$@"
}
chruby() {
  unfunction chruby
  source /opt/homebrew/opt/chruby/share/chruby/chruby.sh && chruby "$@"
}

# fnm: the default Node is on PATH already (.zshenv). On cd, look for the nearest
# .nvmrc/.node-version in zsh itself and only call fnm when that file changes, instead of
# running fnm on every cd. Outside a Node project the current version stays, as before.
typeset -g _fnm_file
_fnm_switch() {
  local d=$PWD f=
  while true; do
    if [[ -f $d/.nvmrc ]]; then f=$d/.nvmrc; break; fi
    if [[ -f $d/.node-version ]]; then f=$d/.node-version; break; fi
    [[ $d == / ]] && return
    d=${d:h}
  done
  [[ $f == $_fnm_file ]] && return
  _fnm_file=$f
  [[ -n $FNM_MULTISHELL_PATH ]] || eval "$(fnm env --version-file-strategy=recursive --shell zsh)"
  fnm use --silent-if-unchanged
}
chpwd_functions+=(_fnm_switch)
_fnm_switch

# Prompt, modelled on the old Powerlevel10k "lean" look:
#    ~/dir  branch* ·········· ✘1 4s ✦1  3.12.1 v  22.24.0 v user@host
#   ❯
# Nothing here starts a process: the git branch is read from .git/HEAD, dirty/ahead/behind come
# from a background git call, and Python/Node versions are read from the binaries' install paths.
typeset -g _p_branch _p_gitdir _p_state _p_fd _p_t0 _p_ec=0 _p_took _p_nl _p_rt _p_rt_key _p_ssh
[[ -n $SSH_CONNECTION ]] && _p_ssh=' %F{180}%n@%m%f'
# Nerd Font icons: Apple, git branch, Python, Node.
typeset -g _p_i_os=$'\uf179' _p_i_git=$'\uf126' _p_i_py=$'\ue73c' _p_i_node=$'\ue718'

_p_find_branch() {
  _p_branch= _p_gitdir=
  local d=$PWD g head
  while true; do
    if [[ -e $d/.git ]]; then
      g=$d/.git
      if [[ -f $g ]]; then read -r g < $g; g=${g#gitdir: }; [[ $g == /* ]] || g=$d/$g; fi
      read -r head < $g/HEAD 2>/dev/null
      if [[ $head == ref:* ]]; then _p_branch=${head#ref: refs/heads/}; else _p_branch=${head[1,7]}; fi
      _p_gitdir=$d
      return
    fi
    [[ $d == / ]] && return
    d=${d:h}
  done
}

_p_git_done() {
  local fd=$1 line dirty= ab=
  while read -r -u $fd line; do
    case $line in
      '# branch.ab '*) local a=${${line#\# branch.ab +}%% *} b=${line##*-}
                       (( a )) && ab+=" ⇡$a"; (( b )) && ab+=" ⇣$b" ;;
      '#'*) ;;
      *) dirty='*' ;;
    esac
  done
  zle -F $fd; exec {fd}<&-; _p_fd=
  _p_state="$dirty$ab"
  _p_build && zle reset-prompt
}

_p_git_start() {
  if [[ -n $_p_fd ]]; then zle -F $_p_fd 2>/dev/null; exec {_p_fd}<&-; _p_fd=; fi
  [[ -z $_p_gitdir ]] && return
  exec {_p_fd}< <(git -C $_p_gitdir --no-optional-locks status --porcelain=v2 --branch -unormal 2>/dev/null)
  zle -F $_p_fd _p_git_done
}

_p_which() {
  local d
  for d in $path; do [[ -x $d/$1 && ! -d $d/$1 ]] && { REPLY=$d/$1; return 0 }; done
  return 1
}
# Version of binary $1: read from its install path (…/v22.24.0/…, …/cpython-3.12.1-…/…);
# if the path has none (Apple's python3), ask the binary once and cache the answer on disk.
_p_version() {
  setopt local_options extended_glob
  local c bin=$1 cache
  for c in ${(s:/:)bin}; do
    [[ $c == (#b)(|*[^0-9.])([0-9]##.[0-9]##.[0-9]##)(|[^0-9]*) ]] && { REPLY=$match[2]; return 0 }
  done
  cache=$HOME/.cache/zsh/version${bin//\//_}
  if [[ -s $cache && ! $cache -ot $bin ]]; then read -r REPLY < $cache
  else REPLY=$($bin --version 2>&1); REPLY=${${REPLY##* }#v}; mkdir -p ${cache:h}; print -r -- $REPLY >| $cache
  fi
  [[ -n $REPLY ]]
}
# Python and Node: version plus v (virtualenv / fnm) or s (system / Homebrew).
# Recomputed only when PATH changes (venv activate, fnm switch, ...).
_p_runtimes() {
  [[ $PATH == $_p_rt_key ]] && return
  _p_rt_key=$PATH _p_rt=
  local REPLY kind
  if _p_which python3; then
    kind=s; [[ -n $VIRTUAL_ENV ]] && kind=v
    _p_version ${REPLY:A} && _p_rt+=" %F{37}$_p_i_py $REPLY $kind%f"
  fi
  if _p_which node; then
    kind=s; [[ $REPLY == $FNM_DIR/* || $REPLY == */fnm_multishells/* ]] && kind=v
    _p_version ${REPLY:A} && _p_rt+=" %F{70}$_p_i_node $REPLY $kind%f"
  fi
}

# Assemble PROMPT from the pieces, padding line 1 with dots to the terminal width.
_p_build() {
  setopt local_options extended_glob
  local dir=${(%):-%~} git= err= jobs=${(%):-%(1j. %F{70}✦%j%f.)}
  [[ -n $_p_branch ]] && git=" %F{${${_p_state:+178}:-76}}$_p_i_git ${_p_branch//\%/%%}${_p_state}%f"
  (( _p_ec )) && err=" %F{160}✘$_p_ec%f"
  local left="$_p_i_os %F{31}${dir//\%/%%}%f$git" right="${err}${_p_took}${jobs}${_p_rt}${_p_ssh}"
  local lw=${(m)#${${(%)left}//$'\e'\[[0-9;]#m}} rw=${(m)#${${(%)right}//$'\e'\[[0-9;]#m}}
  local -i fill=$(( COLUMNS - lw - rw - 1 ))
  local line1=$left
  (( fill > 1 )) && line1+=" %F{244}${(l:fill-1::·:)}%f$right"
  PROMPT="$_p_nl$line1"$'\n''%(?.%F{76}.%F{196})❯%f '
}

_p_preexec() { _p_t0=$EPOCHREALTIME }

_p_precmd() {
  _p_ec=$?
  _p_took=
  if [[ -n $_p_t0 ]]; then
    local -i s=$(( EPOCHREALTIME - _p_t0 ))
    if (( s >= 60 )); then _p_took=" %F{101}$(( s / 60 ))m$(( s % 60 ))s%f"
    elif (( s >= 3 )); then _p_took=" %F{101}${s}s%f"
    fi
    _p_t0=
  fi
  local old=$_p_gitdir
  _p_find_branch
  [[ $_p_gitdir != $old ]] && _p_state=
  _p_runtimes
  _p_build
  _p_git_start
  _p_nl=$'\n'
}

# Re-pad line 1 when the window is resized.
TRAPWINCH() { _p_build; zle && zle reset-prompt }

# Transient prompt: once a command runs, its prompt collapses to just ❯.
_p_line_finish() {
  PROMPT='%(?.%F{76}.%F{196})❯%f '
  zle reset-prompt
}
zle -N zle-line-finish _p_line_finish

preexec_functions+=(_p_preexec)
precmd_functions=(_p_precmd $precmd_functions)

[[ -f $HOME/.zshrc.local ]] && source $HOME/.zshrc.local

# Keep compiled copies of the startup files fresh (two stat calls each when nothing changed).
for _f in $HOME/.zshenv $HOME/.zshrc $HOME/.functions $HOME/.zshrc.local; do
  [[ -f $_f && ( ! -f $_f.zwc || $_f -nt $_f.zwc ) ]] && zcompile -R -- $_f.zwc $_f
done
unset _f

if (( ${+_zsh_init_start} )); then
  typeset -gF 2 ZSH_INIT_MS=$(( (EPOCHREALTIME - _zsh_init_start) * 1000 ))
  unset _zsh_init_start
fi
