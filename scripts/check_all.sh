#!/usr/bin/env bash
# The gate before any build is handed over: analyze, then the whole test suite.
set -e
D="$(dirname "$0")"
"$D/analyze.sh"
"$D/test.sh"
