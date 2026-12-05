#!/usr/bin/env bash
# Static analysis. Expected output: "No issues found!"
set -e
. "$(dirname "$0")/env.sh"
cd "$TG_REPO"
flutter pub get >/dev/null
flutter analyze
