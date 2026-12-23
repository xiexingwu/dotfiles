#!/bin/bash
# Usage: personal/setup.sh [--check]   (run by scripts/setup.sh on personal machines)
# Links personal/home/ into $HOME, and the whole-app configs in personal/config/
# (aerospace, borders, kanata, linearmouse, gh) into ~/.config, where the apps look.
set -euo pipefail
cd "$(dirname "$0")"
config=$(cd .. && pwd)

status=0
bash "$config/scripts/link.sh" ${1:-} home "$HOME" || status=1
bash "$config/scripts/link.sh" ${1:-} config "$config" || status=1
exit $status
