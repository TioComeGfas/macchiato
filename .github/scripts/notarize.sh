#!/bin/bash
set -euo pipefail
app="$1"
: "${NOTARY_KEY:?Missing secret NOTARY_KEY}"
: "${NOTARY_KEY_ID:?Missing secret NOTARY_KEY_ID}"
: "${NOTARY_ISSUER_ID:?Missing secret NOTARY_ISSUER_ID}"

folder=$(mktemp -d)
trap 'rm -rf "$folder"' EXIT
printf '%s\n' "$NOTARY_KEY" > "$folder/key.p8"
credentials=(--key "$folder/key.p8" --key-id "$NOTARY_KEY_ID" --issuer "$NOTARY_ISSUER_ID")

ditto -c -k --keepParent "$app" "$folder/app.zip"
xcrun notarytool submit "$folder/app.zip" "${credentials[@]}" --wait --timeout 20m --output-format json > "$folder/result.json" || true
status=$(plutil -extract status raw "$folder/result.json" || true)
if [ "$status" != "Accepted" ]; then
  cat "$folder/result.json" >&2
  id=$(plutil -extract id raw "$folder/result.json") && xcrun notarytool log "$id" "${credentials[@]}" >&2
  exit 1
fi

xcrun stapler staple "$app"
spctl --assess --type execute --verbose "$app"
