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

SUDOERS_FILE="/etc/sudoers.d/$USER-nopasswd"
if sudo -n test -f "$SUDOERS_FILE" 2>/dev/null; then
  echo "==> Passwordless sudo already configured"
else
  echo "==> Configuring passwordless sudo for $USER (will prompt once)"
  TMP_SUDOERS="$(mktemp)"
  printf '%s ALL=(ALL) NOPASSWD: ALL\n' "$USER" > "$TMP_SUDOERS"
  if sudo visudo -cf "$TMP_SUDOERS" >/dev/null; then
    sudo install -m 0440 -o root -g wheel "$TMP_SUDOERS" "$SUDOERS_FILE"
  else
    echo "Generated sudoers file failed validation; skipping"
  fi
  rm -f "$TMP_SUDOERS"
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

# Yosei isn't in homebrew-cask yet (PR #308675). Install from the official DMG until it merges.
if [[ ! -d /Applications/Yosei.app ]] && ! brew info --cask yosei >/dev/null 2>&1; then
  echo "==> Installing Yosei from yosei.app"
  TMP_DMG="$(mktemp -d)/Yosei.dmg"
  curl -fsSL -o "$TMP_DMG" https://yosei.app/mac/Yosei.dmg
  MNT="$(hdiutil attach -nobrowse -readonly "$TMP_DMG" | awk -F'\t' '/\/Volumes\//{print $NF}')"
  cp -R "$MNT/Yosei.app" /Applications/
  hdiutil detach "$MNT" -quiet
fi

ZSHRC="$HOME/.zshrc"
SHELL_HELPERS="$REPO_DIR/shell/brew-helpers.sh"
MARKER="# jaden-macbooks-init: shell helpers"

if [[ -f "$ZSHRC" ]] && grep -qF "$MARKER" "$ZSHRC"; then
  echo "==> Shell helpers already sourced from ~/.zshrc"
else
  echo "==> Adding shell helpers to ~/.zshrc"
  {
    echo ""
    echo "$MARKER"
    echo "[ -f \"$SHELL_HELPERS\" ] && source \"$SHELL_HELPERS\""
  } >> "$ZSHRC"
fi

echo "==> Done."
