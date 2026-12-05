#!/usr/bin/env bash
# Regenerates lib/data/database.g.dart. Run it after ANY change to the Drift
# tables in lib/data/database.dart (and bump schemaVersion + add a migration).
set -e
. "$(dirname "$0")/env.sh"
cd "$TG_REPO"
flutter pub get >/dev/null
dart run build_runner build --delete-conflicting-outputs
