# Interactive shells. Environment and PATH live in .zshenv.

# History stays in $HOME: with ZDOTDIR set, zsh would otherwise write it into
# this repo. Set the sizes here too: Fedora has no /etc/zshrc, so SAVEHIST would be 0.
HISTFILE=$HOME/.zsh_history
HISTSIZE=10000
SAVEHIST=10000

ZSH_CACHE_DIR=${XDG_CACHE_HOME:-$HOME/.cache}/zsh # also used by use-omz
fpath=(${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/share/zsh/site-functions}(N-/) $fpath)
zstyle ':omz:update' mode disabled # `antidote update` updates Oh My Zsh

disable -p '#' # disable # for pattern matching

# antidote: cloned on first run, so a new machine only needs git.
# The compiled plugin file goes in the cache, not the repo. Plugins: .zsh_plugins.txt
_antidote=${XDG_DATA_HOME:-$HOME/.local/share}/antidote
[[ -d $_antidote ]] || git clone --depth=1 -q https://github.com/mattmc3/antidote.git $_antidote
source $_antidote/antidote.zsh
antidote load $ZDOTDIR/.zsh_plugins.txt $ZSH_CACHE_DIR/zsh_plugins.zsh
unset _antidote

for _f in $ZDOTDIR/conf.d/*.zsh(N); do source $_f; done
unset _f

# completion colors match `ls`
[[ -z $LS_COLORS ]] || zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# A missing tool skips its line instead of erroring at every prompt.
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
(( $+commands[starship] )) && eval "$(starship init zsh)"

# Layers: interactive setup from ~/.config/{personal,work}/zsh/rc/, whichever exist.
for _f in ${ZDOTDIR:h}/{personal,work}/zsh/rc/*.zsh(N); do source $_f; done
unset _f

# Machine-specific settings and secrets: not tracked.
if [[ -r $ZDOTDIR/local.zsh ]]; then source $ZDOTDIR/local.zsh; fi
