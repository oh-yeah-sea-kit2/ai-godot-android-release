#!/usr/bin/env bash
set -euo pipefail

keystore_dir="$HOME/.godot-keystores"
keystore_path="$keystore_dir/star_lamp_study.keystore"
keytool_bin="${KEYTOOL_BIN:-keytool}"

if [[ -e "$keystore_path" ]]; then
  printf 'Release keystore already exists and was not modified: %s\n' "$keystore_path"
  printf 'Keep this key safe: losing it prevents future updates to this app.\n'
  exit 0
fi

if [[ -z "${KEYSTORE_PASS:-}" ]]; then
  printf 'Set KEYSTORE_PASS before creating the release keystore.\n' >&2
  exit 2
fi

if ! command -v "$keytool_bin" >/dev/null 2>&1; then
  printf 'keytool was not found: %s\n' "$keytool_bin" >&2
  exit 1
fi

umask 077
mkdir -p "$keystore_dir"
chmod 700 "$keystore_dir"

"$keytool_bin" -genkeypair -v \
  -keystore "$keystore_path" \
  -alias star_lamp_study \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -storepass "$KEYSTORE_PASS" \
  -keypass "$KEYSTORE_PASS" \
  -dname "CN=Star Lamp Study, OU=Apps, O=OYSK2, L=Tokyo, ST=Tokyo, C=JP"

printf 'Created release keystore outside the repository: %s\n' "$keystore_path"
printf 'Keep this key safe: losing it prevents future updates to this app.\n'
