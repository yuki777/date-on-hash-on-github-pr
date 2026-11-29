#!/usr/bin/env bash
# Build the Chrome Web Store package: dist/date-on-hash-on-github-pr-<version>.zip
# The zip holds only the files the extension loads, at the zip root.
# Prints the zip path on stdout.
set -euo pipefail

cd "$(dirname "$0")/.."

version=$(jq -r .version manifest.json)
out="dist/date-on-hash-on-github-pr-${version}.zip"

files=(
  manifest.json
  content.js
  content.css
  icons/icon16.png
  icons/icon32.png
  icons/icon48.png
  icons/icon128.png
)

mkdir -p dist
rm -f "$out"
zip -q -X "$out" "${files[@]}"
echo "$out"
