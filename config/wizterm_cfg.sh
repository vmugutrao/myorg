#!/bin/bash

set -e

echo "🚀 Installing developer terminal setup..."

# ------------------------------------------------
# Homebrew
# ------------------------------------------------
if ! command -v brew &>/dev/null; then
  echo "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  if [[ $(uname -m) == "arm64" ]]; then
    echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
    eval "$(/opt/homebrew/bin/brew shellenv)"
  else
    echo 'eval "$(/usr/local/bin/brew shellenv)"' >> ~/.zprofile
    eval "$(/usr/local/bin/brew shellenv)"
  fi
fi

brew update

# ------------------------------------------------
# Packages
# ------------------------------------------------
brew install git wget curl fzf zoxide eza tmux neovim

brew install --cask wezterm
brew install --cask font-meslo-lg-nerd-font

# ------------------------------------------------
# Oh My Zsh
# ------------------------------------------------
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# ------------------------------------------------
# Powerlevel10k
# ------------------------------------------------
if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k" ]; then
  git clone --depth=1 \
  https://github.com/romkatv/powerlevel10k.git \
  ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k
fi

# ------------------------------------------------
# ZSH Plugins
# ------------------------------------------------
git clone https://github.com/zsh-users/zsh-autosuggestions \
${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions 2>/dev/null || true

git clone https://github.com/zsh-users/zsh-syntax-highlighting \
${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting 2>/dev/null || true

# ------------------------------------------------
# .zshrc
# ------------------------------------------------
cat > ~/.zshrc <<'EOF'
export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

alias ls="eza --icons=auto"
alias ll="eza -la --icons=auto"
alias lt="eza --tree --icons=auto"

eval "$(zoxide init zsh --cmd cd)"
source <(fzf --zsh)

export EDITOR=nvim
EOF

# ------------------------------------------------
# Powerlevel10k Config
# ------------------------------------------------
cat > ~/.p10k.zsh <<'EOF'
typeset -g POWERLEVEL9K_MODE=nerdfont-complete
typeset -g POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(
  dir
  vcs
)

typeset -g POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(
  status
  command_execution_time
  background_jobs
  time
)

typeset -g POWERLEVEL9K_PROMPT_ON_NEWLINE=true
EOF

grep -q "source ~/.p10k.zsh" ~/.zshrc || \
echo '[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh' >> ~/.zshrc

# ------------------------------------------------
# WezTerm
# ------------------------------------------------
mkdir -p ~/.config/wezterm

cat > ~/.config/wezterm/wezterm.lua <<'EOF'
local wezterm = require("wezterm")

return {
  font = wezterm.font("MesloLGS Nerd Font"),
  font_size = 14.0,

  color_scheme = "Catppuccin Mocha",

  window_background_opacity = 0.90,
  macos_window_background_blur = 30,

  hide_tab_bar_if_only_one_tab = true,

  window_padding = {
    left = 10,
    right = 10,
    top = 10,
    bottom = 10,
  },

  native_macos_fullscreen_mode = true,

  window_decorations = "RESIZE",

  enable_scroll_bar = false,

  default_cursor_style = "BlinkingBar",

  use_fancy_tab_bar = false,
}
EOF

# ------------------------------------------------
# TMUX
# ------------------------------------------------
cat > ~/.tmux.conf <<'EOF'
set -g mouse on
set -g history-limit 50000

unbind C-b
set-option -g prefix C-a
bind-key C-a send-prefix

setw -g mode-keys vi
set -g base-index 1

bind | split-window -h
bind - split-window -v

bind h select-pane -L
bind j select-pane -D
bind k select-pane -U
bind l select-pane -R
EOF

# ------------------------------------------------
# Default Shell
# ------------------------------------------------
chsh -s $(which zsh)

echo ""
echo "✅ Setup Complete!"
echo ""
echo "Restart terminal or run:"
echo "source ~/.zshrc"
echo ""
echo "Launch WezTerm from Applications."