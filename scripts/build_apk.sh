#!/usr/bin/env bash
# Builds a release APK and copies it to dist/timegrapher-log-<name>.apk
#   scripts/build_apk.sh m6
# The first Gradle build downloads a lot and can take 4 to 8 minutes; a first
# attempt sometimes fails on a network hiccup and a retry succeeds, so this
# retries up to 5 times with a 90 s pause. Run it in the background and poll
# /tmp/tg_build.log when you are an agent with a 10-minute command limit.
. "$(dirname "$0")/env.sh"
cd "$TG_REPO"
NAME="${1:?usage: scripts/build_apk.sh <name>, e.g. m6}"
mkdir -p dist
rm -f build/app/outputs/flutter-apk/app-release.apk
flutter pub get >/dev/null
for i in 1 2 3 4 5; do
  echo "build attempt $i"
  flutter build apk --release > /tmp/tg_build.log 2>&1 && break
  sleep 90
done
APK=build/app/outputs/flutter-apk/app-release.apk
if [ ! -f "$APK" ]; then echo "BUILD FAILED, see /tmp/tg_build.log"; tail -20 /tmp/tg_build.log; exit 1; fi
cp "$APK" "dist/timegrapher-log-$NAME.apk"
ls -l "dist/timegrapher-log-$NAME.apk"
md5sum "dist/timegrapher-log-$NAME.apk"
"$(dirname "$0")/check_permissions.sh" "dist/timegrapher-log-$NAME.apk"
