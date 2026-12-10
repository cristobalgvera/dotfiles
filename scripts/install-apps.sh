#!/bin/bash
function install_curl_apps {
  # Homebrew
  if ! [ -x "$(command -v brew)" ]; then
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/null
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi

  # Rust
  if ! [ -x "$(command -v rustc)" ]; then
    echo "Installing Rust..."
    /bin/bash -c "$(curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs)" </dev/null
  fi

  # Oh my Zsh
  if ! [ -e "$HOME/.oh-my-zsh" ]; then
    echo "Installing Oh my Zsh!..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  fi

  # mise-en-place
  if ! [ -x "$(command -v mise)" ]; then
    echo "Installing mise-en-place..."
    /bin/bash - c "$(curl https://mise.run | sh)"
  fi
}

function install_git_apps {
  # Load git submodules
  git submodule update --init --recursive

  install_mise_tools
  install_oh_my_zsh_plugins
}

function install_oh_my_zsh_plugins {
  local ZSH_PLUGIN_DIR="$HOME/.oh-my-zsh/custom/plugins"

  local FZF_TAB_DIR="$ZSH_PLUGIN_DIR/fzf-tab"
  if ! [ -e "$FZF_TAB_DIR" ]; then
    echo "Installing fzf-tab..."
    git clone https://github.com/Aloxaf/fzf-tab "${FZF_TAB_DIR}"
  fi

  local ZSH_AUTOSUGGESTIONS_DIR="$ZSH_PLUGIN_DIR/zsh-autosuggestions"
  if ! [ -e "$ZSH_AUTOSUGGESTIONS_DIR" ]; then
    echo "Installing zsh-autosuggestions..."
    git clone https://github.com/zsh-users/zsh-autosuggestions "${ZSH_AUTOSUGGESTIONS_DIR}"
  fi

  local FAST_SYNTAX_HIGHLIGHTING_DIR="$ZSH_PLUGIN_DIR/fast-syntax-highlighting"
  if ! [ -e "$FAST_SYNTAX_HIGHLIGHTING_DIR" ]; then
    echo "Installing fast-syntax-highlighting..."
    git clone https://github.com/zdharma-continuum/fast-syntax-highlighting.git "${FAST_SYNTAX_HIGHLIGHTING_DIR}"
  fi

  local ZSH_COMPLETIONS_DIR="$ZSH_PLUGIN_DIR/zsh-completions"
  if ! [ -e "$ZSH_COMPLETIONS_DIR" ]; then
    echo "Installing zsh-completions..."
    git clone https://github.com/zsh-users/zsh-completions "${ZSH_COMPLETIONS_DIR}"
  fi
}

function install_mise_tools {
  if command -v mise &>/dev/null; then
    mise install
  else
    echo "mise not found in PATH — skipping tool installation"
    return 1
  fi

  # INFO: NodeJS with Corepack
  corepack enable
  corepack prepare npm@latest --activate
  corepack prepare pnpm@latest --activate
}

function install_brew_apps {
  local base_path="$1"
  local install_cmd="$base_path/brew-install.sh"

  # Tap
  local taps=(
    buo/cask-upgrade
  )

  for tap in "${taps[@]}"; do
    /bin/bash -c "($install_cmd $tap tap)"
  done

  brew update

  # Formulae
  local formulaes=(
    fzf
    git
    starship
    jesseduffield/lazygit/lazygit
    jesseduffield/lazydocker/lazydocker
    git-delta
    eza
    zoxide
    bat
    commitizen
    coreutils
    curl
    ripgrep
    pngpaste
    tmux
    fd
    wakatime-cli
    docker
    docker-compose
    docker-buildx
    docker-credential-helper
    colima
    tuxedo
  )

  for formulae in "${formulaes[@]}"; do
    /bin/bash -c "($install_cmd $formulae)"
  done

  # Cask
  local casks=(
    raycast
    meetingbar
    monitorcontrol
    beekeeper-studio
    wezterm
  )

  for cask in "${casks[@]}"; do
    /bin/bash -c "($install_cmd $cask cask)"
  done
}

function install_apps {
  echo "Installing apps..."

  install_curl_apps
  install_brew_apps "$(dirname "$0")"
  install_git_apps
}

install_apps
