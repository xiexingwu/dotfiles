#!/bin/bash
# Link ~/zk-notes (ZK_NOTEBOOK_DIR in zsh/.zshenv) to the folder that holds your
# notes, usually in a synced drive. Asks for the folder; safe to re-run.
set -euo pipefail

notes=$HOME/zk-notes
if [[ -L $notes ]]; then
  echo "$notes already links to $(readlink "$notes")"
  exit 0
elif [[ -e $notes ]]; then
  echo "$notes already exists (a real folder, not a link); leaving it alone."
  exit 0
fi

cat <<'EOF'
Where are your zk notes? Enter the folder to link ~/zk-notes to, for example:
  personal Mac:  ~/Library/CloudStorage/Dropbox/<notes folder>
  work Mac:      ~/Library/CloudStorage/OneDrive-<org>/<notes folder>
Leave empty to skip (e.g. on the RDE).
EOF
read -r -e -p "> " target
if [[ -z $target ]]; then
  echo "skipped"
  exit 0
fi
target=${target/#\~/$HOME}
if [[ ! -d $target ]]; then
  echo "$target is not a folder" >&2
  exit 1
fi
ln -s "$target" "$notes"
echo "linked $notes -> $target"
