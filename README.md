# Timegrapher Log

An **offline Android app** (Flutter) that guides the owner through checking a mechanical watch on a **Weishi 1000** timegrapher and keeps a logbook of the results.

The Weishi 1000 has no memory and a display that refreshes on its own schedule. The app does the bookkeeping around it: it tells you when to wind, how long to rest, which position to put the watch in, when the display shows the reading you want (so you can photograph it), and it stores the photo and the three values (rate, amplitude, beat error) per position, per session, per watch. It also handles the second reading, 24 hours after winding. Everything can be exported (Markdown, CSV, JSON, photos).

- Package: `com.example.timegrapher_log` (single module, Android only)
- Stack: Flutter 3.47.9 (Dart 3.13.7), Riverpod 3, Drift 2 (SQLite), Material 3
- No network permission, no accounts, no cloud: all data stays on the phone
- Status: M1 to M5e done (see [docs/CHANGELOG.md](docs/CHANGELOG.md)); polish, accessibility, launcher icon and a final README remain ([docs/BACKLOG.md](docs/BACKLOG.md))

## Start here

| If you want to… | Read |
|---|---|
| Set up a machine that can build the app | [docs/ENVIRONMENT.md](docs/ENVIRONMENT.md) |
| Build an APK, run the tests | "Quick start" below, then [docs/TESTING.md](docs/TESTING.md) |
| Understand what the app does, screen by screen | [docs/APP_FLOW.md](docs/APP_FLOW.md) |
| Understand how the code is organised | [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) |
| Know what is stored and how it is migrated | [docs/DATA_MODEL.md](docs/DATA_MODEL.md) |
| Know why things are the way they are | [docs/DECISIONS.md](docs/DECISIONS.md) |
| Know what is left to do | [docs/BACKLOG.md](docs/BACKLOG.md) |
| Test the app by hand on a phone | [docs/MANUAL_TEST_CHECKLIST.md](docs/MANUAL_TEST_CHECKLIST.md) |
| Read the original brief and designs | [docs/spec/](docs/spec/) |

## Quick start

Prerequisite: a working Flutter + Android SDK environment (see ENVIRONMENT.md; the original machine used `/home/claude/flutter` and `/home/claude/android-sdk`, overridable with the `FLUTTER_HOME` and `ANDROID_HOME` variables).

```bash
git clone <this repo> timegrapher_log && cd timegrapher_log
scripts/analyze.sh          # flutter pub get + flutter analyze  → "No issues found!"
scripts/test.sh             # the whole suite (about 1 minute)    → "All tests passed!"
scripts/build_apk.sh m6     # release APK → dist/timegrapher-log-m6.apk (4–8 min the first time)
```

`scripts/check_all.sh` runs analyze + tests; it is the gate before handing over any build. The APK is signed with the Android debug key and is meant for sideloading.

## Repository layout

```
lib/                 the app (see ARCHITECTURE.md)
  domain/            pure Dart: timing engine, refresh table, positions, limits, export formats
  data/              Drift database, settings, the session controller (the state machine)
  services/          device access behind interfaces: photos, cues, reminders, export, orientation
  theme/, ui/        Material 3 theme and all screens
test/                unit, controller, widget and flow tests (see TESTING.md)
android/             Android project (manifest, Gradle, launcher icons)
scripts/             env.sh, analyze, test, build_apk, codegen, format, check_permissions
docs/                documentation, original brief and design files, mock-ups
pubspec.yaml/.lock   dependencies (the lock file pins every version: keep it)
build.yaml           Drift code-generation option (DateTimes stored as text)
```

## Rules that must not be broken

1. **Offline.** Never add the `INTERNET` permission. `scripts/check_permissions.sh` fails if it appears; `test/manifest_test.dart` guards it too.
2. **Wall-clock timing.** Nothing in the app counts seconds. Every duration is `now − a stored timestamp`, so a killed or backgrounded app resumes correctly.
3. **Every state change is persisted** (stage + timestamps) before the UI moves on.
4. **Services sit behind interfaces** so tests run without a phone (fakes in `test/helpers.dart`).
5. After editing Drift tables: bump `schemaVersion`, write a migration, run `scripts/codegen.sh`.
6. Before handing over a build: `scripts/check_all.sh`, then `scripts/build_apk.sh <name>`.
