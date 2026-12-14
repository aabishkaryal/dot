# Setting up a new Mac

Steps to rebuild this setup on a fresh Mac. They're written to be followed by hand or handed to an
agent. Every step is safe to repeat.

## 1. Homebrew and base tools

```sh
xcode-select --install
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"

brew install zoxide fzf fnm neovim tree-sitter-cli tmux ripgrep fd lazygit gh gnu-sed trash libpq
```

The shell expects all of these: `sed` and `rm` are aliased to `gsed` and `trash`, `z` needs
zoxide, and Ctrl-R needs fzf. Paths are hard-coded to `/opt/homebrew` (Apple silicon).

Optional, loaded only when you first use them: SDKMAN (`sdk`, Java), `chruby` (Homebrew), and the
Google Cloud SDK (`gcloud`). They add nothing to shell startup.

## 2. Git and the repo

Add an SSH key to GitHub first, then:

```sh
git config --global init.defaultBranch main
git config --global push.autoSetupRemote true
git config --global user.name "Aabishkar Aryal"
git config --global user.email "45176384+aabishkaryal@users.noreply.github.com"
git config --global url."ssh://git@github.com/".insteadOf "https://github.com/"

git clone git@github.com:aabishkaryal/dot.git ~/repos/dot
gh auth login   # stores the token in the Keychain; don't export GH_TOKEN
```

## 3. Symlinks

Move any existing file out of the way first (for example `mv ~/.zshrc ~/.zshrc.backup`), or use
`~/repos/dot/scripts/create-symlink SOURCE TARGET`, which does the backup for you.

```sh
D=~/repos/dot
mkdir -p ~/.config ~/.ssh ~/.local/bin
ln -sfn $D/.zshenv     ~/.zshenv
ln -sfn $D/.zshrc      ~/.zshrc
ln -sfn $D/functions   ~/.functions
ln -sfn $D/scripts     ~/.scripts
ln -sfn $D/.ssh/config ~/.ssh/config
ln -sfn $D/.claude     ~/.claude
ln -sfn $D/.agents     ~/.agents
mkdir -p ~/.codex ~/.kiro/steering   # one set of instructions for every agent
ln -sfn $D/.claude/CLAUDE.md ~/.codex/AGENTS.md
ln -sfn $D/.claude/CLAUDE.md ~/.kiro/steering/AGENTS.md
ln -sfn $D/nvim        ~/.config/nvim
ln -sfn $D/tmux        ~/.config/tmux
ln -sfn $D/cmux        ~/.config/cmux
ln -sfn $D/ghostty     ~/.config/ghostty
```

## 4. Local, untracked files

```sh
cp ~/repos/dot/.zshenv.local.template ~/.zshenv.local
touch ~/.zshrc.local ~/.ssh/config.local && chmod 600 ~/.ssh/config.local
```

- Secrets go in the Keychain (`secret-set <name>`) and are read with `$(secret <name>)` inside the
  function that needs them, never exported at startup.
- Personal SSH hosts go in `~/.ssh/config.local`.
- `z` pins (`zpin name dir`) are saved to `~/.config/zsh/pins.zsh`.

## 5. Finish

```sh
fnm install --lts && fnm default lts-latest
defaults write -g ApplePressAndHoldEnabled -bool false   # key repeat instead of accent popup
exec zsh
nvim --headless "+Lazy! install" +qa                      # plugins; Treesitter parsers follow on first launch
```

## Check it worked

- A new terminal shows the prompt (folder, git branch, `❯`) with no errors.
- `zsh -i -c exit` prints nothing.
- `z <part of a folder name>` jumps to it after you've visited it once.
- `nvim --headless +qa` prints nothing.
- `ssh -G github.com | grep hostname` shows `ssh.github.com`.
