#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: %s [debug|aab] [godot_bin]\n' "${0##*/}" >&2
}

if [[ $# -gt 2 ]]; then
  usage
  exit 2
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd "$script_dir/.." && pwd)"
default_godot="$HOME/Applications/Godot_4.7.2.app/Contents/MacOS/Godot"
mode="${1:-debug}"
godot_bin="${2:-${GODOT_BIN:-$default_godot}}"

if [[ ! -x "$godot_bin" ]]; then
  printf 'Godot executable was not found: %s\n' "$godot_bin" >&2
  exit 1
fi

case "$mode" in
  debug)
    preset="Android"
    export_flag="--export-debug"
    output="$project_dir/build/android/star-lamp-study.apk"
    export GODOT_ANDROID_KEYSTORE_DEBUG_PATH="${GODOT_ANDROID_KEYSTORE_DEBUG_PATH:-$HOME/Library/Application Support/Godot/keystores/debug.keystore}"
    export GODOT_ANDROID_KEYSTORE_DEBUG_USER="${GODOT_ANDROID_KEYSTORE_DEBUG_USER:-androiddebugkey}"
    export GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD="${GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD:-android}"

    if [[ ! -f "$GODOT_ANDROID_KEYSTORE_DEBUG_PATH" ]]; then
      printf 'Debug keystore was not found: %s\n' "$GODOT_ANDROID_KEYSTORE_DEBUG_PATH" >&2
      exit 1
    fi
    ;;
  aab)
    preset="Android AAB"
    export_flag="--export-release"
    output="$project_dir/build/android/star-lamp-study.aab"

    missing=()
    for variable in \
      GODOT_ANDROID_KEYSTORE_RELEASE_PATH \
      GODOT_ANDROID_KEYSTORE_RELEASE_USER \
      GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD; do
      if [[ -z "${!variable:-}" ]]; then
        missing+=("$variable")
      fi
    done

    if (( ${#missing[@]} > 0 )); then
      printf 'A release AAB requires these environment variables: %s\n' "${missing[*]}" >&2
      exit 2
    fi
    ;;
  *)
    usage
    exit 2
    ;;
esac

mkdir -p "$(dirname "$output")"

if "$godot_bin" --headless --path "$project_dir" "$export_flag" "$preset" "$output"; then
  :
else
  printf 'Godot export failed; the Godot error above is unchanged.\n' >&2
  exit 1
fi

if [[ ! -s "$output" ]]; then
  printf 'Godot exited successfully but did not create an export: %s\n' "$output" >&2
  exit 1
fi

bytes="$(wc -c < "$output" | tr -d '[:space:]')"
printf 'Exported %s (%s bytes)\n' "$output" "$bytes"
