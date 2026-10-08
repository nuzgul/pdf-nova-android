#!/usr/bin/env bash
# flutter test with retry while another worker's test holds build/native_assets/windows/pdfium.dll. Log: $LOG (default r6/ft.log)
export PATH="/c/dev/flutter/bin:/c/dev/android-sdk/platform-tools:$PATH"
cd /c/claude/paperly
LOG=${LOG:-/c/Users/NazGouL/AppData/Local/Temp/claude/F--claude/abd076c3-a40e-4874-8cde-340314780a22/scratchpad/r6/ft.log}
for i in $(seq 1 40); do
  flutter test "$@" > "$LOG" 2>&1; rc=$?
  grep -q "failed to delete file" "$LOG" || break
  sleep 20
done
grep -E "\[E\]|Expected:|Actual:|Reason:|Which:|All tests passed|Some tests failed|Error:" "$LOG" | head -40
tail -2 "$LOG"
exit $rc
