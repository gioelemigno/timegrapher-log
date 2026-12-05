# Testing

Run from the repo root: `scripts/test.sh` (all) or `scripts/test.sh test/export_test.dart`. Current state: **145 tests pass, `flutter analyze` clean.** Always run the full suite before building an APK (`scripts/check_all.sh`).

## Test files
| File | Covers |
|---|---|
| `timing_engine_test.dart`, `refresh_table_test.dart` | pure timing maths: refresh table, `t_last`, cue, window, markers |
| `positions_test.dart` | position catalogue, sequences, presets |
| `database_test.dart` | Drift schema, migrations (v1→v5), queries |
| `session_controller_test.dart` | the state machine with fakes: every stage, resume, delays, 24 h group |
| `session_flow_test.dart` | widget flow of a whole session through the UI |
| `setup_test.dart` | New-session screen (positions chips, beat rate, lift warning, continue rules) and Settings rows incl. 24 h reminder test |
| `library_test.dart` | watch library / watch screen, archive vs delete |
| `export_test.dart` | Markdown/CSV/JSON/ZIP builders, export plans, export flow sheets, 24 h banner |
| `photo_service_test.dart` | JPEG pipeline: rotation, label, size |
| `manifest_test.dart` | permissions in the manifest (no INTERNET) |
| `app_test.dart` | app boots to the library |
| `helpers.dart` | shared fakes and builders |

## Fakes and helpers (`test/helpers.dart`, `export_test.dart`)
`FakeClock` (manual time), `FakeCueService`, `FakeReminderService` (records `rechecks` map), `FakeClockTimerService`, `FakePhotoStore`, `FakeSink` (export sink recording `folders`), `tinyJpeg()`, `sampleSetup({watchId})`.

## Techniques and gotchas
- Drift in-memory DB inside `tester.runAsync` (real async needed for SQLite).
- `go()` helper alternates `runAsync` short delays and `pump`s to let streams settle.
- Teardown: `pumpWidget(SizedBox())` then a few short runAsync/pump rounds, otherwise "pending timer" failures.
- After `enterText`, `pump()` once before tapping a button whose enabled state depends on the text.
- Snackbars in quick succession: `clearSnackBars()` first.
- Section labels are upper-cased in the UI (`SectionLabel`): match accordingly.
- Long lists: `scrollUntilVisible`, not `ensureVisible`.
- Tests that need a watch seed one and navigate `watch-<id>` → `new-session`.
- Run tests in the background to a log when the sandbox is slow.

## Not covered by automated tests (see MANUAL_TEST_CHECKLIST.md)
Real camera, sensor-based rotation, SAF folder writing, share sheet, notifications/alarms (incl. after reboot), beep/vibration.
