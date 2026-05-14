#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BREWFILE="$REPO_DIR/Brewfile"
GLOBAL_BREWFILE="$HOME/.Brewfile"

echo "==> Bootstrapping Mac from $REPO_DIR"

if ! xcode-select -p >/dev/null 2>&1; then
  echo "==> Installing Xcode Command Line Tools"
  xcode-select --install
  echo "Re-run this script after the Xcode CLT installer finishes."
  exit 0
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "==> Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
fi

if [[ -L "$GLOBAL_BREWFILE" && "$(readlink "$GLOBAL_BREWFILE")" == "$BREWFILE" ]]; then
  echo "==> ~/.Brewfile already linked to repo"
elif [[ -e "$GLOBAL_BREWFILE" ]]; then
  echo "==> Backing up existing ~/.Brewfile to ~/.Brewfile.backup"
  mv "$GLOBAL_BREWFILE" "$GLOBAL_BREWFILE.backup"
  ln -s "$BREWFILE" "$GLOBAL_BREWFILE"
else
  echo "==> Linking ~/.Brewfile -> $BREWFILE"
  ln -s "$BREWFILE" "$GLOBAL_BREWFILE"
fi

echo "==> Running brew bundle install"
brew bundle install --global

echo "==> Done."
