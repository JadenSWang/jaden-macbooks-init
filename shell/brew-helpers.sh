# Homebrew install + Brewfile auto-sync helpers.
# Sourced from ~/.zshrc by jaden-macbooks-init/bootstrap.sh.

binstall() {
  brew install "$@" && brew bundle dump --global --force --describe
}

bcask() {
  brew install --cask "$@" && brew bundle dump --global --force --describe
}

# Print your SSH public key (and copy it to the clipboard).
showssh() {
  local k
  for k in ~/.ssh/id_ed25519.pub ~/.ssh/id_ecdsa.pub ~/.ssh/id_rsa.pub ~/.ssh/*.pub(N); do
    [[ -f "$k" ]] || continue
    cat "$k"
    pbcopy < "$k" 2>/dev/null && echo "(copied $k to clipboard)" >&2
    return 0
  done
  echo "No SSH public key in ~/.ssh. Make one: ssh-keygen -t ed25519" >&2
  return 1
}
