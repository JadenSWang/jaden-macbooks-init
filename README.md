# jaden-macbooks-init

Reproducible Mac setup driven by a Homebrew [`Brewfile`](./Brewfile).

## First-time setup on a new Mac

```sh
git clone git@github.com:JadenSWang/jaden-macbooks-init.git ~/Code/jaden-macbooks-init
cd ~/Code/jaden-macbooks-init
./bootstrap.sh
```

`bootstrap.sh` will:

1. Install Xcode Command Line Tools (if missing)
2. Install Homebrew (if missing)
3. Symlink `Brewfile` to `~/.Brewfile` so `brew bundle --global` works from anywhere
4. Run `brew bundle install --global` to install everything in the Brewfile
5. Source `shell/brew-helpers.sh` from `~/.zshrc` (idempotent) for the `binstall` / `bcask` helpers

## Day-to-day usage

Because `~/.Brewfile` is linked into this repo, `brew bundle` commands work from any directory:

```sh
brew bundle check --global      # are all listed packages installed?
brew bundle install --global    # install anything missing
brew bundle cleanup --global    # show installed packages NOT in Brewfile
brew bundle cleanup --global --force   # uninstall them
```

## Adding a new package

After `bootstrap.sh` has run, two helper functions are available in your shell:

```sh
binstall <formula>   # brew install + brew bundle dump
bcask <cask>         # brew install --cask + brew bundle dump
```

So adding Slack is just:

```sh
bcask slack
git -C ~/Code/jaden-macbooks-init commit -am "add slack" && git -C ~/Code/jaden-macbooks-init push
```

Or, without the helpers:

```sh
brew install --cask slack
brew bundle dump --global --force --describe
git -C ~/Code/jaden-macbooks-init commit -am "add slack" && git -C ~/Code/jaden-macbooks-init push
```

`--describe` adds the package description as a comment above each entry.
`--force` overwrites the existing Brewfile (which is the symlinked one in this repo).

## Structure

```
.
├── Brewfile             # source of truth for installed packages
├── bootstrap.sh         # one-shot installer for a fresh Mac
├── shell/
│   └── brew-helpers.sh  # binstall / bcask: install + auto-dump Brewfile
├── macos/               # (placeholder) system preference scripts via `defaults write`
└── README.md
```
