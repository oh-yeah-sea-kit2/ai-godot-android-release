#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
project_dir="$(cd "$script_dir/.." && pwd)"
chrome_bin="${CHROME_BIN:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
source_html="$project_dir/assets/icon/icon_source.html"
source_dir="$project_dir/assets/icon/source"
chrome_profile_dir="$(mktemp -d "${TMPDIR:-/tmp}/star-lamp-icons.XXXXXX")"

cleanup() {
  rm -rf "$chrome_profile_dir"
}

trap cleanup EXIT

if [[ ! -f "$source_html" ]]; then
  printf 'Icon source was not found: %s\n' "$source_html" >&2
  exit 1
fi

render_with_chrome() {
  local mode="$1"
  local size="$2"
  local output="$3"

  if ! "$chrome_bin" \
    --headless=new \
    --disable-gpu \
    --no-first-run \
    --no-default-browser-check \
    --user-data-dir="$chrome_profile_dir" \
    --hide-scrollbars \
    --default-background-color=00000000 \
    --screenshot="$output" \
    --window-size="${size},${size}" \
    "file://${source_html}?mode=${mode}"; then
    return 1
  fi

  [[ -s "$output" ]]
}

render_with_magick() {
  local source="$1"
  local output="$2"

  magick -background none "$source" "$output"
  [[ -s "$output" ]]
}

main_icon="$project_dir/assets/icon/icon_512.png"
adaptive_fg="$project_dir/assets/icon/adaptive_fg_432.png"
adaptive_bg="$project_dir/assets/icon/adaptive_bg_432.png"

if [[ -x "$chrome_bin" ]] && render_with_chrome main 512 "$main_icon"; then
  render_with_chrome foreground 432 "$adaptive_fg"
  render_with_chrome background 432 "$adaptive_bg"
  printf 'Rendered icons with headless Google Chrome.\n'
else
  if ! command -v magick >/dev/null 2>&1; then
    printf 'Headless Google Chrome failed and ImageMagick (magick) is not available.\n' >&2
    exit 1
  fi

  printf 'Headless Google Chrome was unavailable; rendering the same SVG sources with ImageMagick.\n' >&2
  render_with_magick "$source_dir/icon_main.svg" "$main_icon"
  render_with_magick "$source_dir/adaptive_foreground.svg" "$adaptive_fg"
  render_with_magick "$source_dir/adaptive_background.svg" "$adaptive_bg"
  printf 'Rendered icons with the SVG fallback.\n'
fi

for output in "$main_icon" "$adaptive_fg" "$adaptive_bg"; do
  if [[ ! -s "$output" ]]; then
    printf 'Icon render did not create a PNG: %s\n' "$output" >&2
    exit 1
  fi
done

sips -g pixelWidth -g pixelHeight \
  "$main_icon" \
  "$adaptive_fg" \
  "$adaptive_bg"
