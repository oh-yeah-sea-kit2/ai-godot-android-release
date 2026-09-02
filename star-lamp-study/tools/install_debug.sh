#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd "$script_dir/.." && pwd)"
adb_bin="${ADB_BIN:-adb}"
apk_path="$project_dir/build/android/star-lamp-study.apk"
screen_path="$project_dir/build/android/screen.png"
package_name="com.oh_yeah_sea_kit2.star_lamp_study"

if ! command -v "$adb_bin" >/dev/null 2>&1; then
  printf 'adb was not found: %s\n' "$adb_bin" >&2
  exit 1
fi

if [[ ! -f "$apk_path" ]]; then
  printf 'Debug APK was not found: %s\n' "$apk_path" >&2
  exit 1
fi

devices_output="$("$adb_bin" devices)"
printf '%s\n' "$devices_output"
device_serial="$(awk 'NR > 1 && $2 == "device" { print $1; exit }' <<< "$devices_output")"

if [[ -z "$device_serial" ]]; then
  printf 'No connected Android device or emulator was found.\n' >&2
  exit 1
fi

printf 'Installing on %s\n' "$device_serial"
"$adb_bin" -s "$device_serial" install -r "$apk_path"
"$adb_bin" -s "$device_serial" shell monkey -p "$package_name" 1
sleep 3
"$adb_bin" -s "$device_serial" exec-out screencap -p > "$screen_path"

if [[ ! -s "$screen_path" ]]; then
  printf 'Screen capture was not created: %s\n' "$screen_path" >&2
  exit 1
fi

printf 'Saved screen capture: %s\n' "$screen_path"
