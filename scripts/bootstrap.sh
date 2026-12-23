#!/bin/bash
# Install the tools this config relies on. Safe to re-run: installed tools are skipped.
#   macOS:  Homebrew + Brewfile, then personal/Brewfile and work/Brewfile if present
#   Fedora: packages-fedora.txt, each tool from dnf, else cargo, else COPR
#   Then personal/bootstrap.sh and work/bootstrap.sh, if present (other distros)
# Toolchains (rustup, uv, zvm) use their own installers on both, with PATH edits
# turned off where the installer allows it: zsh/.zshenv already sets PATH.
set -uo pipefail
cd "$(dirname "$0")/.."

has() { command -v "$1" >/dev/null 2>&1; }
step() { printf '\n==> %s\n' "$*"; }
export PATH="$HOME/.cargo/bin:$HOME/.local/bin:$HOME/.zvm/bin:$PATH"

install_toolchains() {
  step "toolchains"
  has rustup || curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
  has uv || curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 sh
  has zvm || curl -fsSL https://www.zvm.app/install.sh | bash
}

macos() {
  if ! has brew; then
    step "Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
  step "brew bundle"
  brew bundle --file=Brewfile
  for f in personal/Brewfile work/Brewfile; do
    [[ -f $f ]] && { step "brew bundle ($f)"; brew bundle --file="$f"; }
  done
  install_toolchains
}

fedora() {
  # command dnf-package cargo-crate copr-repo, comments and blanks dropped
  local table
  table=$(grep -Ev '^\s*(#|$)' packages-fedora.txt)
  missing() { echo "$table" | while read -r cmd _; do [[ -n $cmd ]] && ! has "$cmd" && echo "$cmd"; done; }
  field() { echo "$table" | awk -v c="$1" -v f="$2" '$1 == c && $f != "-" { print $f }'; }

  step "dnf"
  local pkgs
  pkgs=$(for c in $(missing); do field "$c" 2; done)
  # --skip-unavailable: a package Fedora doesn't ship falls through to cargo/COPR
  [[ -n $pkgs ]] && sudo dnf install -y --skip-unavailable $pkgs

  install_toolchains

  step "cargo"
  for c in $(missing); do
    crate=$(field "$c" 3)
    [[ -n $crate ]] && cargo install --locked "$crate"
  done

  step "COPR"
  for c in $(missing); do
    repo=$(field "$c" 4)
    [[ -n $repo ]] && sudo dnf copr enable -y "$repo" && sudo dnf install -y "$(field "$c" 2)"
  done

  local left
  left=$(missing | tr '\n' ' ')
  [[ -n $left ]] && echo "!! not installed, do these by hand: $left"
}

case "$(uname -s)" in
  Darwin) macos ;;
  Linux)
    if has dnf; then fedora
    elif ! [[ -f personal/bootstrap.sh || -f work/bootstrap.sh ]]; then
      echo "only macOS and Fedora are supported" >&2; exit 1
    fi ;;
esac

# Layers: anything else a layer's machines need (e.g. tools on a distro without dnf).
for f in personal/bootstrap.sh work/bootstrap.sh; do
  [[ -f $f ]] && { step "$f"; bash "$f"; }
done

# Installers that ignore "don't touch PATH" may write to these, which zsh no longer
# reads (ZDOTDIR). Bash files are left alone: bash may still use them (e.g. a handoff to zsh).
for f in ~/.zshrc ~/.zprofile; do
  [[ -e $f ]] && echo "!! $f exists; zsh reads ~/.config/zsh instead. Move anything needed into zsh/.zshenv, then delete it."
done

cat <<'EOF'

Next (see README.md):
  install Rex from its website (manual download)
  make setup        # link the config and run the layer's setup
EOF
