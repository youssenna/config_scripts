#!/usr/bin/env bash

# ==============================================
# FULL TERMINAL RESET (NO SUDO REQUIRED)
# ==============================================

echo "⚠️  This will remove all custom terminal setup."
read -p "Are you sure? (y/n): " confirm

if [[ "$confirm" != "y" ]]; then
  echo "Aborted."
  exit 1
fi

echo "🧹 Removing Neovim..."
rm -rf ~/.nvim
rm -rf ~/.config/nvim
rm -rf ~/.local/share/nvim

echo "🧹 Removing Oh My Zsh..."
rm -rf ~/.oh-my-zsh

echo "🧹 Removing Zsh custom plugins & themes..."
rm -rf ~/.zshrc
rm -rf ~/.p10k.zsh

echo "🧹 Removing fzf..."
rm -rf ~/.fzf

echo "🧹 Removing local binaries..."
rm -rf ~/.local/bin/bat
rm -rf ~/.local/bin/diff-so-fancy

echo "🧹 Removing Nerd Fonts..."
rm -rf ~/.local/share/fonts/*Meslo*
fc-cache -fv > /dev/null 2>&1

echo ""
echo "✅ Reset complete."
echo "👉 Close and reopen terminal."
