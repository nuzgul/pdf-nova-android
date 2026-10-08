#!/usr/bin/env bash
# Snapshot an app route and compare it with its Stitch reference.
# Usage: tool/snap.sh <name> <route> <reference.png> [height=2600] [extra env, e.g. SNAP_PRO=1]
# Writes test/tool/snap_<name>.png and <scratch>/cmp_<name>_N.png sheets (reference left, app right).
set -u
cd "$(dirname "$0")/.."
name=$1 route=$2 ref=$3 height=${4:-2600}
shift 4 2>/dev/null || shift $#
export PATH="/c/dev/flutter/bin:$PATH"
env SNAP="$name" SNAP_ROUTE="$route" SNAP_H="$height" "$@" flutter test test/tool/snapshot_test.dart --update-goldens --timeout 120s 2>&1 | grep -E "overflowed|Exception|passed|failed" | head -5
out="${SNAP_CMP_DIR:-/c/Users/NazGouL/AppData/Local/Temp/claude/F--claude/abd076c3-a40e-4874-8cde-340314780a22/scratchpad}"
PYTHONUTF8=1 python tool/stitch_compare.py "$ref" "test/tool/snap_$name.png" "$out/cmp_$name" 900
