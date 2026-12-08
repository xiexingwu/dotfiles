# zsh config lives in ~/.config/zsh (the dotfiles repo). This is the only zsh
# file in $HOME; nested shells read $ZDOTDIR/.zshenv directly.
export ZDOTDIR="$HOME/.config/zsh"
source "$ZDOTDIR/.zshenv"
