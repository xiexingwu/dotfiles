# Read by every zsh: interactive, scripts, `zsh -c`, editors, `ssh host cmd`.
# So PATH and environment live here, not in .zprofile (login shells only;
# Fedora's terminals don't start login shells) or .zshrc (interactive only).
# ~/.zshenv just sets ZDOTDIR to this directory and sources this file.

# Debian/Ubuntu's /etc/zsh/zshrc runs compinit before our .zshrc, dumping
# .zcompdump into this repo; use-omz runs compinit itself.
skip_global_compinit=1

export EDITOR=nvim
export ZK_NOTEBOOK_DIR=$HOME/zk-notes
export ZVM_INSTALL=$HOME/.zvm/self
if [[ $OSTYPE == darwin* ]]; then
  export PNPM_HOME=$HOME/Library/pnpm
else
  export PNPM_HOME=${XDG_DATA_HOME:-$HOME/.local/share}/pnpm
fi

# Homebrew, set by hand rather than `eval "$(brew shellenv)"` so that every
# `zsh -c` doesn't fork brew. Covers macOS (Apple silicon) and Linuxbrew.
if [[ -z $HOMEBREW_PREFIX ]]; then
  for _p in /opt/homebrew /home/linuxbrew/.linuxbrew; do
    [[ -x $_p/bin/brew ]] && { export HOMEBREW_PREFIX=$_p; break }
  done
  unset _p
fi

typeset -U path # keep the first copy of each dir

# Put our dirs in front of the system ones, keeping only dirs that exist (N-/).
# .zprofile calls this again on macOS, where /etc/zprofile's path_helper runs
# after this file and moves the system dirs back to the front.
_zsh_user_path() {
  path=(
    $HOME/.local/bin(N-/)
    $HOME/.cargo/bin(N-/)
    ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/opt/rustup/bin}(N-/) # brew's rustup is keg-only
    $PNPM_HOME(N-/)
    ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/bin}(N-/)
    ${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/sbin}(N-/)
    $path
    $HOME/.zvm/bin(N-/)
    $ZVM_INSTALL(N-/)
  )
}
_zsh_user_path

# Layers: environment from ~/.config/{personal,work}/zsh/env/, whichever exist.
# After the PATH above, so a layer can put its own dirs in front.
for _f in ${ZDOTDIR:h}/{personal,work}/zsh/env/*.zsh(N); do source $_f; done
unset _f

# antidote packages always install to linux-compatible path
export ANTIDOTE_HOME="$HOME/.cache/antidote"
