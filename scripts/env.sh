#!/usr/bin/env bash
# Source this file (". scripts/env.sh") before running Flutter commands.
# It sets the variables the original build machine used. Override the two
# paths below if your Flutter SDK or Android SDK live elsewhere.
export FLUTTER_HOME="${FLUTTER_HOME:-/home/claude/flutter}"
export ANDROID_HOME="${ANDROID_HOME:-/home/claude/android-sdk}"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$FLUTTER_HOME/bin:$PATH:$ANDROID_HOME/cmdline-tools/latest/bin"
# Silences interactive prompts and telemetry; required in unattended runs.
export CI=true
# JDK 21 was used (the project compiles for Java 17).
if [ -z "${JAVA_HOME:-}" ] && [ -d /usr/lib/jvm/java-21-openjdk-amd64 ]; then
  export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
fi
# Directory of the repository (the parent of scripts/).
export TG_REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
