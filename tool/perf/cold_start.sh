#!/usr/bin/env bash
# Cold start of the installed QA app: `am start -W` TotalTime (Android's "time to initial display", what Play vitals
# reports as start-up time) over COLD_RUNS (default 10) force-stopped launches after one warm-up launch; prints every time and the median.
#   tool/perf/cold_start.sh <adb serial> [package] -> last line: "median <ms>"
set -uo pipefail
export PATH="/c/dev/android-sdk/platform-tools:$PATH" MSYS_NO_PATHCONV=1
dev=$1; pkg=${2:-com.pdfnova.app.qa}; runs=${COLD_RUNS:-10}
comp=$pkg/com.pdfnova.app.MainActivity
adb -s "$dev" shell am force-stop "$pkg"; adb -s "$dev" shell am start -W -n "$comp" >/dev/null; sleep 6
times=()
for _ in $(seq 1 "$runs"); do
  adb -s "$dev" shell am force-stop "$pkg"; sleep 2
  times+=("$(adb -s "$dev" shell am start -W -n "$comp" | tr -d '\r' | awk '/TotalTime/ {print $2}')"); sleep 4
done
adb -s "$dev" shell am force-stop "$pkg"
echo "cold start ms: ${times[*]}"
echo "median $(printf '%s\n' "${times[@]}" | sort -n | awk '{a[NR]=$1} END {print a[int((NR+1)/2)]}')"
