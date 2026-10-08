#!/usr/bin/env bash
# Adds strings (an s_*.py module for add_strings.py) and regenerates l10n under a lock, so several workers can add
# strings at the same time without clobbering the .arb files or the generated code.
# Usage: bash tool/l10n_add_locked.sh <path to s_x.py>
set -e
SP="/c/Users/NazGouL/AppData/Local/Temp/claude/F--claude/abd076c3-a40e-4874-8cde-340314780a22/scratchpad"
LOCK="$SP/l10n.lock"
for i in $(seq 1 240); do
  if mkdir "$LOCK" 2>/dev/null; then
    trap 'rmdir "$LOCK"' EXIT
    export PATH="/c/dev/flutter/bin:$PATH"
    cd /c/claude/paperly
    PYTHONUTF8=1 python "$SP/add_strings.py" "$1"
    flutter gen-l10n
    exit 0
  fi
  sleep 5
done
echo "l10n lock busy for 20 minutes" >&2
exit 1
