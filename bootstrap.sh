#!/usr/bin/env bash
# System dependencies for this config. Plugins, LSP servers, formatters and
# DAP adapters install themselves on first launch -- this only covers what
# Neovim cannot install for itself.
set -euo pipefail

command -v brew >/dev/null || {
  echo "install homebrew first: https://brew.sh" >&2
  exit 1
}

xcode-select -p >/dev/null 2>&1 || xcode-select --install

# neovim + pickers/git integration + node (backs prettierd, vtsls, bashls, js-debug)
brew install neovim git ripgrep fd lazygit node

# Optional language toolchains -- uncomment what you need on this machine.
# brew install openjdk          # java (jdtls finds any JDK automatically)
# brew install coursier/formulas/coursier && cs setup   # scala/metals
# brew install ghcup            # haskell/hls

echo
echo "done -- launch 'nvim' and let it install plugins, then check :checkhealth"
