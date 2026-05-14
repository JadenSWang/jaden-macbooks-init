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

## Day-to-day usage

Because `~/.Brewfile` is linked into this repo, `brew bundle` commands work from any directory:

```sh
brew bundle check --global      # are all listed packages installed?
brew bundle install --global    # install anything missing
brew bundle cleanup --global    # show installed packages NOT in Brewfile
brew bundle cleanup --global --force   # uninstall them
```

## Adding a new package

Install it normally with `brew install <foo>` or `brew install --cask <foo>`, then capture it:

```sh
brew bundle dump --global --force --describe
git -C ~/Code/jaden-macbooks-init add Brewfile
git -C ~/Code/jaden-macbooks-init commit -m "add <foo>"
git -C ~/Code/jaden-macbooks-init push
```

`--describe` adds the package description as a comment above each entry.
`--force` overwrites the existing Brewfile (which is the symlinked one in this repo).

## Structure

```
.
├── Brewfile       # source of truth for installed packages
├── bootstrap.sh   # one-shot installer for a fresh Mac
├── macos/         # (placeholder) system preference scripts via `defaults write`
└── README.md
```
