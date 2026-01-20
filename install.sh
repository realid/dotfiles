#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

backup() {
  local f="$1"
  if [ -e "$HOME/$f" ] || [ -L "$HOME/$f" ]; then
    mv "$HOME/$f" "$HOME/${f}.bak.$(date +%Y%m%d%H%M%S)"
  fi
}

# 1) symlink configs
backup ".zshrc"
ln -sf "$DOTFILES_DIR/zshrc" "$HOME/.zshrc"

backup ".p10k.zsh"
ln -sf "$DOTFILES_DIR/p10k.zsh" "$HOME/.p10k.zsh"

# 2) oh-my-zsh
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  git clone https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
fi

# 3) powerlevel10k theme
if [ ! -d "$HOME/.oh-my-zsh/custom/themes/powerlevel10k" ]; then
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
    "$HOME/.oh-my-zsh/custom/themes/powerlevel10k"
fi

# 4) plugins
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

clone_plugin () {
  local name="$1"
  local url="$2"
  if [ ! -d "$ZSH_CUSTOM/plugins/$name" ]; then
    git clone --depth=1 "$url" "$ZSH_CUSTOM/plugins/$name"
  fi
}

clone_plugin "zsh-autosuggestions" "https://github.com/zsh-users/zsh-autosuggestions.git"
clone_plugin "zsh-syntax-highlighting" "https://github.com/zsh-users/zsh-syntax-highlighting.git"
clone_plugin "fzf-tab" "https://github.com/Aloxaf/fzf-tab.git"

echo "Done. Restart terminal or run: exec zsh -l"
echo "Tip: create ~/.zshrc.local for machine-specific conda/nvm/proxy settings."
