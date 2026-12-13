#!/usr/bin/env bash
# Builds {{NAME}}, replaces "/Applications/{{NAME}}.app", and launches it.
set -euo pipefail

cd "$(dirname "$0")/.."

./scripts/build.sh release

osascript -e 'quit app id "{{BUNDLE_ID}}"' 2>/dev/null || true
rm -rf "/Applications/{{NAME}}.app"
cp -R "build/{{NAME}}.app" "/Applications/{{NAME}}.app"

open "/Applications/{{NAME}}.app"
echo "✓ /Applications/{{NAME}}.app"
