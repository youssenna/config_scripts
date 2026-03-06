#!/bin/bash
# =====================================================
# Terminal Setup — No sudo needed
# =====================================================
# Installs: Oh My Zsh, Powerlevel10k,
#           zsh-autosuggestions, zsh-syntax-highlighting,
#           fzf, diff-so-fancy, bat, Hack Nerd Font
# =====================================================
# REQUIREMENT: zsh must already be installed
# Check with: which zsh
# =====================================================

set -e

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RESET='\033[0m'

step() { echo -e "\n${CYAN}===> $1${RESET}"; }
ok()   { echo -e "${GREEN}  ✔  $1${RESET}"; }
warn() { echo -e "${YELLOW}  !  $1${RESET}"; }

mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"

# ── CHECK ZSH ─────────────────────────────────────────
step "Checking zsh"
if ! command -v zsh &>/dev/null; then
  echo "zsh is not installed. Ask your sysadmin: sudo apt install zsh"
  exit 1
fi
ok "zsh found: $(zsh --version)"

# ── 1. OH MY ZSH ──────────────────────────────────────
step "Installing Oh My Zsh"
if [ -d "$HOME/.oh-my-zsh" ]; then
  warn "already installed, skipping"
else
  RUNZSH=no CHSH=no sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
    "" --unattended
fi
ok "Oh My Zsh ready"

# ── 2. POWERLEVEL10K ──────────────────────────────────
step "Installing Powerlevel10k"
P10K_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
if [ -d "$P10K_DIR" ]; then
  warn "already installed, skipping"
else
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
fi

if grep -q 'ZSH_THEME=' "$HOME/.zshrc"; then
  sed -i 's|ZSH_THEME=".*"|ZSH_THEME="powerlevel10k/powerlevel10k"|' "$HOME/.zshrc"
else
  echo 'ZSH_THEME="powerlevel10k/powerlevel10k"' >> "$HOME/.zshrc"
fi
ok "Powerlevel10k ready"

# ── 3. ZSH-AUTOSUGGESTIONS ────────────────────────────
step "Installing zsh-autosuggestions"
AUTO_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions"
if [ -d "$AUTO_DIR" ]; then
  warn "already installed, skipping"
else
  git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$AUTO_DIR"
fi
ok "zsh-autosuggestions ready"

# ── 4. ZSH-SYNTAX-HIGHLIGHTING ────────────────────────
step "Installing zsh-syntax-highlighting"
SYNTAX_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting"
if [ -d "$SYNTAX_DIR" ]; then
  warn "already installed, skipping"
else
  git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting "$SYNTAX_DIR"
fi
ok "zsh-syntax-highlighting ready"

if ! grep -q "zsh-autosuggestions" "$HOME/.zshrc"; then
  sed -i 's/^plugins=(\(.*\))/plugins=(\1 zsh-autosuggestions zsh-syntax-highlighting)/' "$HOME/.zshrc"
  ok "Plugins added to .zshrc"
else
  warn "plugins already in .zshrc, skipping"
fi

# ── 5. DIFF-SO-FANCY ──────────────────────────────────
step "Installing diff-so-fancy"
if [ -x "$HOME/.local/bin/diff-so-fancy" ]; then
  warn "already installed, skipping"
else
  if curl -fsSL \
      "https://raw.githubusercontent.com/so-fancy/diff-so-fancy/master/diff-so-fancy" \
      -o "$HOME/.local/bin/diff-so-fancy" 2>/dev/null && \
      [ -s "$HOME/.local/bin/diff-so-fancy" ]; then
    chmod +x "$HOME/.local/bin/diff-so-fancy"
  else
    git clone --depth=1 https://github.com/so-fancy/diff-so-fancy.git \
      "$HOME/.local/diff-so-fancy-src"
    cp "$HOME/.local/diff-so-fancy-src/diff-so-fancy" "$HOME/.local/bin/diff-so-fancy"
    chmod +x "$HOME/.local/bin/diff-so-fancy"
  fi
fi
git config --global core.pager "diff-so-fancy | less --tabs=4 -RFX"
git config --global interactive.diffFilter "diff-so-fancy --patch"
git config --global color.ui true
ok "diff-so-fancy ready"

# ── 6. BAT ────────────────────────────────────────────
step "Installing bat"
if command -v bat &>/dev/null || [ -x "$HOME/.local/bin/bat" ]; then
  warn "already installed, skipping"
else
  BAT_VERSION=$(curl -fsSL https://api.github.com/repos/sharkdp/bat/releases/latest \
    | grep '"tag_name"' | sed 's/.*"v\([^"]*\)".*/\1/')
  [ -n "$BAT_VERSION" ] || BAT_VERSION="0.24.0"
  curl -fsSL \
    "https://github.com/sharkdp/bat/releases/download/v${BAT_VERSION}/bat-v${BAT_VERSION}-x86_64-unknown-linux-musl.tar.gz" \
    -o /tmp/bat.tar.gz
  tar -xzf /tmp/bat.tar.gz -C /tmp
  cp "/tmp/bat-v${BAT_VERSION}-x86_64-unknown-linux-musl/bat" "$HOME/.local/bin/bat"
  chmod +x "$HOME/.local/bin/bat"
  rm -rf /tmp/bat.tar.gz "/tmp/bat-v${BAT_VERSION}-x86_64-unknown-linux-musl"
fi
ok "bat ready"

# ── 7. FZF ────────────────────────────────────────────
step "Installing fzf"
if [ -d "$HOME/.fzf" ]; then
  warn "already installed, skipping"
else
  git clone --depth 1 https://github.com/junegunn/fzf.git "$HOME/.fzf"
  "$HOME/.fzf/install" --all --no-update-rc
fi
if ! grep -q "fzf.zsh" "$HOME/.zshrc"; then
  echo '[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh' >> "$HOME/.zshrc"
fi
ok "fzf ready"

# ── 8. HACK NERD FONT ─────────────────────────────────
step "Installing Hack Nerd Font"
FONT_DIR="$HOME/.local/share/fonts"
mkdir -p "$FONT_DIR"
if fc-list 2>/dev/null | grep -qi "hack nerd"; then
  warn "already installed, skipping"
else
  curl -fsSL \
    "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Hack.zip" \
    -o /tmp/Hack.zip
  unzip -o /tmp/Hack.zip -d "$FONT_DIR" "*.ttf" 2>/dev/null || true
  rm -f /tmp/Hack.zip
  fc-cache -f "$FONT_DIR" 2>/dev/null || true
fi
ok "Hack Nerd Font installed"

# ── PATH ──────────────────────────────────────────────
if ! grep -q '.local/bin' "$HOME/.zshrc"; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zshrc"
fi

# ── DONE ──────────────────────────────────────────────
echo ""
echo -e "${GREEN}============================================${RESET}"
echo -e "${GREEN}  All done!${RESET}"
echo -e "${GREEN}============================================${RESET}"
echo ""
echo "3 steps to finish:"
echo ""
echo "  1. Set font in Terminator:"
echo "     Right-click → Preferences → Profiles → General"
echo "     Uncheck 'Use system font' → click Font"
echo "     Search: 'Hack Nerd Font' → select it → size 12 → Close"
echo "     Then CLOSE and REOPEN Terminator"
echo ""
echo "  2. Open zsh and run the prompt wizard:"
echo "     zsh"
echo "     p10k configure"
echo ""
echo "  3. Make zsh your default shell:"
echo "     chsh -s \$(which zsh)"
echo ""
