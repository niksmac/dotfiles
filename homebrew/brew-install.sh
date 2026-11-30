#!/bin/bash

# Disable analytics before doing anything else
brew analytics off

# Function to install a package if not already installed
install_if_not_present() {
  if ! brew list "$1" &>/dev/null; then
    echo "Installing $1..."
    brew install "$1"
  else
    echo "$1 is already installed, skipping."
  fi
}

# Function to install a cask if not already installed
install_cask_if_not_present() {
  if ! brew list --cask "$1" &>/dev/null; then
    echo "Installing cask $1..."
    brew install --cask "$1"
  else
    echo "Cask $1 is already installed, skipping."
  fi
}

# Common packages for all platforms
COMMON_PACKAGES=(
  git
  tmux
  vim
  node
  tree
  yt-dlp
  ripgrep
  fd
  bat
  zsh
  zplug
  fnm
  biome
  ffmpeg
  imagemagick
  opencode
  wrk
  exiftool
  pwgen
  fzf
  jq
  gh
  cloudflared
  the_silver_searcher
  unzip
)

# macOS specific packages
MACOS_PACKAGES=(
  coreutils
  grc
  git-flow-avh
)

# Linux specific packages (clipboard helpers; macOS has pbcopy built in)
LINUX_PACKAGES=(
  wl-clipboard
  xclip
)

# macOS cask apps
MACOS_CASKS=(
  iterm2
  firefox
  discord
  keepingyouawake
)

if [ "$(uname)" = "Darwin" ]; then
  echo "Installing macOS packages..."

  for pkg in "${COMMON_PACKAGES[@]}" "${MACOS_PACKAGES[@]}"; do
    install_if_not_present "$pkg"
  done

  for cask in "${MACOS_CASKS[@]}"; do
    install_cask_if_not_present "$cask"
  done

elif [ "$(uname)" = "Linux" ]; then
  echo "Installing Linux packages..."

  for pkg in "${COMMON_PACKAGES[@]}" "${LINUX_PACKAGES[@]}"; do
    install_if_not_present "$pkg"
  done
fi

exit 0
