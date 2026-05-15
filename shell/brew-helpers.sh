# Homebrew install + Brewfile auto-sync helpers.
# Sourced from ~/.zshrc by jaden-macbooks-init/bootstrap.sh.

binstall() {
  brew install "$@" && brew bundle dump --global --force --describe
}

bcask() {
  brew install --cask "$@" && brew bundle dump --global --force --describe
}
