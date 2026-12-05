#!/usr/bin/env bash
# Formats the code (dart format is not on the PATH; flutter format works).
set -e
. "$(dirname "$0")/env.sh"
cd "$TG_REPO"
flutter format lib test
