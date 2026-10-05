#!/usr/bin/env bash
# Upload an APK to the owner's Google Drive (folder "PDF NOVA") and print its Drive link.
# Uses the rclone remote "gdrive" (scope drive.file: rclone only sees files it uploaded). rclone verifies the MD5.
# Usage: tool/upload_apk.sh dist/PDF NOVA-1.0.0-cloud-arm64.apk
set -euo pipefail
apk="${1:?usage: tool/upload_apk.sh path/to/app.apk}"
rclone="${RCLONE:-$HOME/.local/bin/rclone.exe}"
name="$(basename "${apk%.apk}")-$(date +%F-%H%M).apk"
"$rclone" copyto "$apk" "gdrive:PDF NOVA/$name"
id=$("$rclone" lsjson "gdrive:PDF NOVA/$name" | grep -o '"ID":"[^"]*"' | cut -d'"' -f4)
echo "$name → https://drive.google.com/file/d/$id/view"
