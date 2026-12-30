#!/bin/bash
# Prints the section of CHANGELOG.md of the version given, without its title.
set -euo pipefail
changelog="${CHANGELOG:-$(dirname "$0")/../../CHANGELOG.md}"

section=$(awk -v version="$1" '
  /^## / { inside = ($2 == version); next }
  inside
' "$changelog")
if ! grep -q '[^[:space:]]' <<< "$section"; then
  echo "CHANGELOG.md needs a section \"## $1\" with the changes" >&2
  exit 1
fi
echo "$section"
