#!/bin/bash
set -euo pipefail
: "${CERTIFICATE:?Missing secret DEVELOPER_ID_P12}"
: "${CERTIFICATE_PASSWORD:?Missing secret DEVELOPER_ID_P12_PASSWORD}"

keychain="$RUNNER_TEMP/signing.keychain-db"
certificate="$RUNNER_TEMP/certificate.p12"
password=$(uuidgen)
trap 'rm -f "$certificate"' EXIT

base64 --decode <<< "$CERTIFICATE" > "$certificate"
security create-keychain -p "$password" "$keychain"
security set-keychain-settings -lut 3600 "$keychain"
security unlock-keychain -p "$password" "$keychain"
security import "$certificate" -k "$keychain" -P "$CERTIFICATE_PASSWORD" -T /usr/bin/codesign
security set-key-partition-list -S apple-tool:,apple: -s -k "$password" "$keychain" > /dev/null
security list-keychains -d user -s "$keychain" login.keychain

identity=$(security find-identity -v -p codesigning "$keychain" | grep -o 'Developer ID Application: .*([A-Z0-9]*)' || true)
if [ -z "$identity" ]; then
  echo "DEVELOPER_ID_P12 has no valid Developer ID Application certificate" >&2
  exit 1
fi
team=${identity##*(}
echo "TEAM_ID=${team%)}" >> "$GITHUB_ENV"
