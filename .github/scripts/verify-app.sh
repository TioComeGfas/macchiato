#!/bin/bash
# Checks that an app can be distributed: valid signature, sandboxed and closed to debuggers.
set -euo pipefail
codesign --verify --deep --strict "$1"
entitlements=$(codesign -d --entitlements - --xml "$1" 2> /dev/null)
if ! grep -q 'com.apple.security.app-sandbox' <<< "$entitlements"; then
  echo "The app is not sandboxed" >&2
  exit 1
fi
if grep -q 'com.apple.security.get-task-allow' <<< "$entitlements"; then
  echo "The app is signed for debugging" >&2
  exit 1
fi
