#!/usr/bin/env bash
# Lists the permissions of an APK. There must be NO android.permission.INTERNET:
# the app is offline by design. Expected today: CAMERA, VIBRATE,
# POST_NOTIFICATIONS, USE_EXACT_ALARM, SCHEDULE_EXACT_ALARM (max SDK 32),
# RECEIVE_BOOT_COMPLETED, SET_ALARM.
. "$(dirname "$0")/env.sh"
APK="${1:?usage: scripts/check_permissions.sh <apk>}"
apkanalyzer manifest permissions "$APK" 2>/dev/null | grep -v "^Picked up"
if apkanalyzer manifest permissions "$APK" 2>/dev/null | grep -q "android.permission.INTERNET"; then
  echo "WARNING: INTERNET permission present"; exit 1
fi
