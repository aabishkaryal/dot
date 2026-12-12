#!/bin/sh
# Set up a machine from this repo: base tools, shell, and config symlinks.
# Safe to re-run; each step skips what is already in place.
set -e

case "$(uname -s)" in
  Darwin) PLATFORM="mac" ;;
  Linux)  PLATFORM="linux" ;;
  *)      echo "Unsupported platform: $(uname -s)"; exit 1 ;;
esac

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

ask() {
  printf "%s (y/N): " "$1"
  read -r reply
  [ "$reply" = "y" ] || [ "$reply" = "Y" ]
}

echo "==> Git"
git config --global init.defaultBranch main
git config --global push.autoSetupRemote true
git config --global user.email "45176384+aabishkaryal@users.noreply.github.com"
git config --global user.name "Aabishkar Aryal"
git config --global url."ssh://git@github.com/".insteadOf "https://github.com/"

echo "==> Packages"
if [ "$PLATFORM" = "mac" ]; then
  if [ ! -x /opt/homebrew/bin/brew ]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  eval "$(/opt/homebrew/bin/brew shellenv)"
  brew install fnm neovim tmux fzf ripgrep fd lazygit gh tree-sitter-cli
  defaults write -g ApplePressAndHoldEnabled -bool false
else
  missing=""
  for pkg in zsh curl git tmux fzf ripgrep fd-find build-essential wget unzip; do
    dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed" || missing="$missing $pkg"
  done
  if [ -n "$missing" ] && ask "Install missing apt packages:$missing?"; then
    sudo apt-get update && sudo apt-get install -y $missing
  fi
  if ! command -v fnm >/dev/null 2>&1; then
    curl -fsSL https://fnm.vercel.app/install | bash -s -- --skip-shell
  fi
fi

echo "==> Shell"
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
fi
P10K_DIR="$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
[ -d "$P10K_DIR" ] || git clone --depth=1 https://github.com/romkatv/powerlevel10k "$P10K_DIR"

echo "==> Symlinks"
. "$DOTFILES_DIR/functions"
mkdir -p "$HOME/.config" "$HOME/.ssh" "$HOME/.local/bin"
create_symlink "$DOTFILES_DIR/.zprofile" "$HOME/.zprofile"
create_symlink "$DOTFILES_DIR/.zshenv" "$HOME/.zshenv"
create_symlink "$DOTFILES_DIR/.zshrc" "$HOME/.zshrc"
create_symlink "$DOTFILES_DIR/.zshenv.$PLATFORM" "$HOME/.zshenv.$PLATFORM"
create_symlink "$DOTFILES_DIR/.zshrc.$PLATFORM" "$HOME/.zshrc.$PLATFORM"
create_symlink "$DOTFILES_DIR/.p10k.zsh" "$HOME/.p10k.zsh"
create_symlink "$DOTFILES_DIR/functions" "$HOME/.functions"
create_symlink "$DOTFILES_DIR/scripts" "$HOME/.scripts"
create_symlink "$DOTFILES_DIR/.ssh/config" "$HOME/.ssh/config"
create_symlink "$DOTFILES_DIR/.claude" "$HOME/.claude"
create_symlink "$DOTFILES_DIR/.agents" "$HOME/.agents"
create_symlink "$DOTFILES_DIR/nvim" "$HOME/.config/nvim"
create_symlink "$DOTFILES_DIR/tmux" "$HOME/.config/tmux"
if [ "$PLATFORM" = "mac" ]; then
  create_symlink "$DOTFILES_DIR/cmux" "$HOME/.config/cmux"
  create_symlink "$DOTFILES_DIR/ghostty" "$HOME/.config/ghostty"
fi

TPM_DIR="$HOME/.config/tmux/plugins/tpm"
[ -d "$TPM_DIR" ] || git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"

echo "==> Local files (untracked)"
[ -f "$HOME/.zshenv.local" ] || cp "$DOTFILES_DIR/.zshenv.local.template" "$HOME/.zshenv.local"
touch "$HOME/.zshrc.local" "$HOME/.ssh/config.local"
chmod 600 "$HOME/.ssh/config.local"

echo
echo "Done. Next: put secrets in ~/.zshenv.local, personal SSH hosts in ~/.ssh/config.local,"
echo "then restart the shell (exec zsh)."
