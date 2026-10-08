#!/usr/bin/env bash
# swap.sh before|after : puts the baseline (pre-round-6-perf) or my current versions of the perf-relevant lib files in place.
set -e
S=/c/Users/NazGouL/AppData/Local/Temp/claude/F--claude/abd076c3-a40e-4874-8cde-340314780a22/scratchpad/r6/perf
cd /c/claude/paperly
FILES="lib/core/files/document_repository.dart lib/core/design_system/decor.dart lib/features/home/home_screen.dart lib/app/app.dart lib/features/viewer/pdf_viewer_screen.dart lib/app/bootstrap.dart lib/core/design_system/surfaces.dart lib/features/files/document_thumbnail.dart lib/core/files/temporary_file_manager.dart"
if [ "$1" = before ]; then
  for f in $FILES; do mkdir -p $S/mine/$(dirname $f); cp $f $S/mine/$f; done
  rm -rf $S/orig/lib; tar xf $S/orig/lib_baseline.tar -C $S/orig lib
  for f in $FILES; do cp $S/orig/$f $f; done
  echo "baseline in place"
else
  for f in $FILES; do cp $S/mine/$f $f; done
  echo "mine in place"
fi
