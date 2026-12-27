#!/bin/bash
set -euo pipefail

command -v brew >/dev/null || { echo 'Homebrew is required.' >&2; exit 1; }
brew install neofetch jesseduffield/lazygit/lazygit git-delta the_silver_searcher \
    ccat ripgrep fzf ncdu tldr neovim fd yarn shellcheck loc rainbarf git-flow
yarn global add diagnostic-languageserver
#flutter pub global activate dart_style

