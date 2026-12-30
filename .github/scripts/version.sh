#!/bin/bash
# Prints the version of the app as x.y.z.build.
set -euo pipefail
project="$(dirname "$0")/../../Macchiato.xcodeproj/project.xcproj"

setting() {
  local values
  values=$(sed -nE "s/^ *\"$1\": \"([^\"]*)\".*/\1/p" "$project" | sort -u)
  if [ "$(wc -l <<< "$values")" -ne 1 ]; then
    echo "Every target must have the same $1. Found: ${values//$'\n'/, }" >&2
    return 1
  fi
  echo "$values"
}

marketing=$(setting MARKETING_VERSION)
build=$(setting CURRENT_PROJECT_VERSION)
version="$marketing.$build"
if [[ ! $version =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "The version must be x.y.z.build, not $version" >&2
  exit 1
fi
echo "$version"
