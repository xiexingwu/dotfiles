# Oh My Zsh's lib/directories.zsh aliases l/ll to ls, and an alias beats a function
unalias l ll 2>/dev/null
if (( $+commands[eza] )); then
  function l(){
      eza -l --group-directories-first -h --git $*
  }
else
  alias l="ls -lh"
fi
alias ll="l -a"

# git
function git-prune-branches(){
    git fetch -p && git branch -vv | awk '/: gone]/{print $1}' | xargs git branch -D
}
alias g="git"
alias gw="git worktree"

alias lg="lazygit"
# neovim
alias v="nvim"
# zk
alias s="zk edit -t scratch -m scratch"

# AI
alias claudej="CLAUDE_CONFIG_DIR=$HOME/.claude-jessie claude"
