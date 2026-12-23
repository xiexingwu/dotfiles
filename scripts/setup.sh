#!/bin/bash
# Usage: setup.sh [--check]
# Link the core files under home/ into $HOME, then run one layer's setup:
# work/setup.sh on a work machine (~/.config/work exists), else personal/setup.sh.
# Safe to re-run. --check: change nothing, report anything not linked.
set -euo pipefail
cd "$(dirname "$0")/.."

status=0
bash scripts/link.sh ${1:-} home "$HOME" || status=1
if [[ -d work ]]; then
  bash work/setup.sh ${1:-} || status=1
elif [[ -d personal ]]; then
  bash personal/setup.sh ${1:-} || status=1
fi

notes=$HOME/zk-notes   # ZK_NOTEBOOK_DIR in zsh/.zshenv
if [[ ! -e $notes ]]; then
  echo "zk: $notes is missing. Run scripts/setup_zk.sh to link it to your notes folder,"
  echo "    or ignore this on machines without notes."
fi
exit $status
