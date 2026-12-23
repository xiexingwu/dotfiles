# Core macOS packages for `make bootstrap` (scripts/bootstrap.sh). Fedora: packages-fedora.txt.
# Layers add their own: personal/Brewfile, work/Brewfile.
# Toolchains (rustup, uv, zvm) come from their own installers in the bootstrap script.

# Core: the shell and nvim rely on these
brew "neovim"
brew "tree-sitter-cli" # nvim-treesitter (main) builds parsers with it
brew "starship"
brew "zoxide"
brew "eza"
brew "fzf"
brew "ripgrep"
brew "fd"
brew "bat"
brew "git-delta"
brew "lazygit"
brew "jq"
brew "gh"
brew "zk"
brew "pnpm@10", link: true # keg-only; link so `pnpm` is on PATH

cask "claude-code@latest"

# macOS window management (aerospace starts borders)
tap "nikitabobko/tap"
tap "felixkratz/formulae"
cask "nikitabobko/tap/aerospace"
brew "felixkratz/formulae/borders"
