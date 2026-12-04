#!/usr/bin/env bash
# Set up a new Mac from this repo:
#   git clone https://github.com/dahalprastut/dotfiles ~/dotfiles && ~/dotfiles/install.sh
# Safe to run again: every step skips what is already done.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="$HOME/.config"

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$1"; }

# 1. Homebrew
step "Homebrew"
if ! command -v brew >/dev/null 2>&1; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
else
  echo "already installed"
fi

# 2. Programs and apps from the Brewfile
step "brew bundle"
brew bundle --file="$DOTFILES/Brewfile"

# 3. Symlink configs into ~/.config
#    An existing real folder/file is moved aside to <name>.backup first, never deleted.
link() {
  local src="$1" dest="$2"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "ok       $dest"
    return
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mv "$dest" "$dest.backup.$(date +%Y%m%d%H%M%S)"
    echo "backed up existing $dest"
  fi
  ln -s "$src" "$dest"
  echo "linked   $dest -> $src"
}

step "Config symlinks"
mkdir -p "$CONFIG"
link "$DOTFILES/nvim" "$CONFIG/nvim"
link "$DOTFILES/tmux" "$CONFIG/tmux"
link "$DOTFILES/ghostty" "$CONFIG/ghostty"        # Cmd+S = tmux prefix
link "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"        # loads nvm, PATH
link "$DOTFILES/zsh/.zprofile" "$HOME/.zprofile"  # puts Homebrew on PATH

# 4. nvm + Node LTS
#    PROFILE=/dev/null stops the nvm installer from editing ~/.zshrc;
#    the nvm lines are already in zsh/.zshrc.
step "nvm + Node"
NVM_VERSION="v0.41.0"
export NVM_DIR="$HOME/.nvm"
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_VERSION/install.sh" | PROFILE=/dev/null bash
fi
set +u  # nvm.sh is not written for `set -u`
. "$NVM_DIR/nvm.sh"
nvm install --lts
nvm alias default 'lts/*'
set -u

# 5. tmux plugin manager + plugins
step "tmux plugins"
TPM="$HOME/.tmux/plugins/tpm"
if [ ! -d "$TPM" ]; then
  git clone --depth 1 https://github.com/tmux-plugins/tpm "$TPM"
fi
"$TPM/bin/install_plugins"

# 6. Neovim plugins (vim.pack installs them on first start)
step "Neovim plugins"
nvim --headless "+qa" || echo "Open nvim once to finish installing plugins."

step "Done"
cat <<'EOF'
Next steps:
  - Restart your terminal.
  - Log in to GitHub:  gh auth login
  - Set your git name/email:  git config --global user.name "..." / user.email "..."
EOF
