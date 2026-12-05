#!/usr/bin/env bash
# Runs the tests and prints a short verdict.
#   scripts/test.sh                      whole suite (about 1 minute)
#   scripts/test.sh test/export_test.dart            one file
#   scripts/test.sh test/export_test.dart --plain-name "Markdown"   one test
# The full output goes to /tmp/tg_test.log. Flutter's test run can take long on
# a slow machine: when an agent runs this, start it in the background and poll
# the log. NEVER stop it with a "pkill -f flutter_tester" typed in a command
# that itself contains that text (it kills your own shell).
. "$(dirname "$0")/env.sh"
cd "$TG_REPO"
LOG=/tmp/tg_test.log
timeout 900 flutter test "$@" > "$LOG" 2>&1
code=$?
grep -E "All tests passed|Some tests failed|\[E\]" "$LOG" | sort -u | tail -20
echo "(full log: $LOG, exit code $code)"
exit $code
