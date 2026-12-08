# Login shells only. Environment and PATH belong in .zshenv.

# macOS: /etc/zprofile (path_helper) ran after .zshenv and moved the system dirs
# ahead of ours, so put ours back in front.
[[ $OSTYPE == darwin* ]] && _zsh_user_path
