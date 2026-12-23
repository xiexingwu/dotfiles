#!/bin/bash
# Usage: link.sh [--check] SRC DEST
# Symlink every file under SRC into DEST at the same relative path, so edits made
# through DEST land in the repo. Files are those git tracks or would track
# (untracked but not ignored), skipping any that aren't on disk (sparse checkout).
# An existing link is repointed; a real file in the way is moved aside to
# <file>.bak first.
# --check: change nothing; list files that aren't linked (exit 1 if any).
set -euo pipefail

check=0
if [[ ${1:-} == --check ]]; then check=1; shift; fi
[[ $# -eq 2 ]] || { echo "usage: $0 [--check] SRC DEST" >&2; exit 2; }
[[ -d $1 ]] || exit 0                       # layer without this folder: nothing to do
src=$(cd "$1" && pwd)
dest=$2

status=0
while IFS= read -r rel; do
  [[ -e $src/$rel ]] || continue
  target=$dest/$rel
  [[ -L $target && $(readlink "$target") == "$src/$rel" ]] && continue
  if (( check )); then
    echo "not linked: $target"
    status=1
    continue
  fi
  mkdir -p "$(dirname "$target")"
  if [[ -L $target ]]; then
    # A link to somewhere else (e.g. the other layer's copy): just repoint it.
    ln -sfnv "$src/$rel" "$target"
    continue
  fi
  if [[ -e $target ]]; then
    if [[ -e $target.bak || -L $target.bak ]]; then
      echo "!! skipped $target: $target.bak already exists" >&2
      status=1
      continue
    fi
    mv -v "$target" "$target.bak"
  fi
  ln -sv "$src/$rel" "$target"
done < <(cd "$src" && git ls-files --cached --others --exclude-standard -- . | sort -u)

exit $status
