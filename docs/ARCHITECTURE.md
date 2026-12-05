# Architecture

## 1. The idea in one paragraph

A **pure-Dart timing engine** says what the Weishi display shows at a given number of seconds after its reset. A **session controller** (a Riverpod `Notifier`) is a persisted state machine: it moves a session through stages (mount → wind → place → settle → reset → measure → reading → finished), writes every step to SQLite through **Drift**, and exposes an immutable `SessionFlow` snapshot. **Screens** only read that snapshot and call controller methods; they compute countdowns from stored timestamps with `TickBuilder`. Everything that touches the phone (camera files, beep/vibration, notifications, Clock app, share/save dialogs, accelerometer) is behind an **interface**, so tests inject fakes.

```
 ui/ (screens, widgets)  ──reads/calls──►  data/session_controller.dart  ──►  data/database.dart (Drift/SQLite)
        │                                         │  ▲                            data/settings.dart (SharedPreferences)
        │                                         ▼  │
        └─────────────► services/* (interfaces + Device* implementations)      domain/* (pure Dart, no Flutter)
```

Layers and rules:

| Layer | Folder | May import | Notes |
|---|---|---|---|
| domain | `lib/domain` | only Dart + `data/database.dart` types (export/markdown) | pure logic, 100 % unit-testable |
| data | `lib/data` | domain | database, settings, session controller |
| services | `lib/services` | domain, data | one interface + one `Device…` implementation each, exposed by a Riverpod `Provider` |
| ui | `lib/ui`, `lib/theme` | everything above | no business logic beyond view state |

## 2. Dependency injection and tests

Each service has a provider (`cueServiceProvider`, `reminderServiceProvider`, `clockTimerServiceProvider`, `photoStoreProvider`, `exportSinkProvider`, `databaseProvider`, `sharedPrefsProvider`, `clockProvider`). Tests override them in a `ProviderScope` with the fakes of `test/helpers.dart` (`FakeClock`, `FakeCueService`, `FakeReminderService`, `FakeClockTimerService`, `FakePhotoStore`) and an in-memory database (`NativeDatabase.memory()`). `clockProvider` is the only source of "now" in the controller, which is what makes the timing deterministic in tests.

## 3. File map

### `lib/` root
- `main.dart` – `runApp(ProviderScope(...))` with SharedPreferences loaded before the first frame.
- `app.dart` – `MaterialApp`, theme mode from settings, `home: WatchLibraryScreen()`.
- `app_info.dart` – version string stored with each session (`appVersion`).

### `lib/domain/` (pure logic)
- `timing_engine.dart` – `TimingEngine`, `TimingSnapshot`, `RefreshMarker`, `MeasureStage` (warmUp, firstFull, nextFull, lastFull, takePhoto, windowPassed). Stateless: input is seconds since the Weishi reset, output is the display state, the markers, the photo **cue time** and the **photo window**.
- `refresh_table.dart` – `RefreshProfile`/`RefreshTable`: the measured refresh times of the Weishi display per test period, user overrides stored as JSON; `tLast(n)` = time of the n-th full update.
- `positions.dart` – the six positions (`DD` dial down, `DU` dial up, `CD` crown down, `CU` crown up, `CL` crown left, `CR` crown right), `SeqEntry`, presets, JSON encode/decode of a sequence (`decodeSequence`).
- `limits.dart` – `DelayLimits` (grace/expire seconds) and `DelayStatus` (`ok`, `late`, `expired`). Defaults: rest 5/15 min, placing a position 2/5 min.
- `recheck.dart` – `recheckDelay = 24 h`, `recheckDue(windAt)`.
- `clock.dart` – `Clock` interface, `SystemClock`.
- `export_format.dart` – `ExportBundle` (session + positions + extras + the linked 24 h session + the watch), `buildCsv`, `buildJson`, `minutesSinceWind`, file-name helpers.
- `markdown_export.dart` – `buildMarkdown(bundle)` → `summary.md` text + list of media files with their names (`01_DD.jpg`, `01_DD_24h.jpg`, `00_mounting.jpg`, …); `markdownFolderName`.

### `lib/data/`
- `database.dart` – Drift tables (`Watches`, `Sessions`, `PositionRecords`, `ExtraPhotos`, legacy `WatchDefaults`), `AppDatabase` (schema v5 + migrations), stream providers (`sessionsProvider`, `rechecksProvider`, `watchesProvider`, `watchesAnyProvider`), small update helpers (`updatePositionValues`, `updatePositionNote`, `updateSessionDiagnosis`). `database.g.dart` is generated (committed; regenerate with `scripts/codegen.sh`).
- `settings.dart` – `AppSettings` + `SettingsNotifier` over SharedPreferences (keys in DATA_MODEL.md).
- `session_controller.dart` – the heart: `SessionStage`, `SetupData`, `Reading`, `SessionFlow`, `SessionController` with `start`, `resume`, `startRecheck`, `deleteSession`, `startWind`, `setRestMin`, `goToFirstPosition`, `restartWind`, `placed`, `extendSettle`, `endSettle`, `resetDone`, `restart`, `takePhoto`, `saveValues`, `rotateReadingPhoto`, `setMountPhoto`, `rotateMountPhoto`, `finishMount`, `addRemountPhoto`, `addExtraPhoto`, `close`. Each method checks the current stage, updates the snapshot, writes the DB, and calls the services (cues, reminder, Clock timer, photos).

### `lib/services/` (each: interface, `Device…` implementation, provider)
- `cue_service.dart` – beep (audioplayers) and vibration (vibration plugin), screen wake-lock (wakelock_plus).
- `reminder_service.dart` – exact "alarm clock" notifications (flutter_local_notifications + timezone): end of rest (id 1) and the 24 h reading (id 1000 + sessionId, channel `recheck`); `requestPermission`, `scheduleRestEnd`, `cancelRestEnd`, `scheduleRecheck`, `cancelRecheck`.
- `clock_timer_service.dart` – asks the phone's Clock app to start a countdown timer (intent `SET_TIMER`).
- `photo_service.dart` – `PhotoStore` (stage / rotate / commit / save / resolve / delete / deleteSession), `DevicePhotoStore` (files under `<app documents>/photos/<sessionId>/`), `burnLabel` (position + time drawn on the image), `rotateJpeg`, `uprightPhoto`, `quarterTurnsFromGravity`; runs image work in isolates.
- `orientation_service.dart` – `OrientationTracker`: accelerometer (sensors_plus), smoothed, answers "how many quarter turns is the phone held".
- `export_service.dart` – `ExportKind` (markdown, csv, json, photos, all), `ExportPlan`/`PlanEntry` (what an export contains), `ExportService` (`plan`, `zip`, `singleFile`), `ExportSink` (share sheet, Save-as dialog, folder picker + write into a chosen folder via the Storage Access Framework), `ExportFolder` + `exportFolderProvider` (remembered destination).

### `lib/theme/`
- `app_theme.dart`, `tg_colors.dart` – Material 3 light/dark themes, a `TgColors` extension (`context.tg`: ink, muted, accent, accentContainer, card, line, warning…).

### `lib/ui/` (screens and widgets)
- Navigation: `watch_library_screen.dart` (home) → `watch_screen.dart` → `setup_screen.dart` → `session_screen.dart` → `summary_screen.dart` → `position_detail_screen.dart`; `settings_screen.dart` → `sequence_editor_screen.dart`.
- `watch_library_screen.dart` – list of watches with stats; `WatchEditScreen` (name, brand, serial, beat rate, lift angle, notes, photo; archive/delete).
- `watch_screen.dart` – one watch: details and its sessions (badges *24 h due* / *24 h ✓* / *Resume*), "New session".
- `setup_screen.dart` – per-session choices (positions to skip, Weishi beat rate and lift angle with mismatch warning, test period, updates, settle, rest, temperature, demagnetized, notes).
- `session_screen.dart` – one widget per stage: `_MountView`, `_WindView` (+ rest stepper), `_PlaceView`, `_SettleView`, `_MeasureView` (timing bar, cue, photo window), `_ReadingView` (photo + three values), `_FinishedView`; `StageScaffold` shared frame.
- `camera_screen.dart` – in-app camera, orientation-aware shooting, `captureConfirmed(...)` loop, `PhotoConfirmPage` (Rotate / Retake / Use photo).
- `photo_view.dart` – `PhotoView`, `RotatablePhoto` (Rotate chips only while the photo is still pending).
- `summary_screen.dart` – result table (initial reading and 24 h reading per position), 24 h banner, session comment, export entry points; `bundleProvider` live-queries everything the summary needs.
- `position_detail_screen.dart` – measurements, comment and photo of one reading.
- `edit_blocks.dart` – inline editing pattern: long press → bottom menu → edit → Done/Cancel (`TextBlock`, `MeasurementsBlock`).
- `export_flow.dart` – what → how (folder/ZIP) → where.
- `pickers.dart` – period sheet, number dialog, beat-rate sheet, lift-angle dialog.
- `timing_widgets.dart`, `tick_builder.dart`, `position_icon.dart` (icons drawn with `CustomPainter`; SVG originals in `docs/spec/original-design/icons-svg`), `format.dart`, `common.dart` (app bar, section label, setting rows, spinner helper).

## 4. Key mechanisms

**Timing** – see APP_FLOW.md §4. `TimingEngine.snapshot(elapsed)` is called every tick by the measure view; the elapsed time is `now − resetAt`. Cue (beep + vibration) = `t_last + 4 s` (`TimingEngine.cueDelayS`), photo window = from `t_last` (the wanted full update appears) until the next display refresh.

**Persistence and resume** – `SessionStage` and all timestamps are stored. `SessionController.resume(id)` rebuilds a `SessionFlow` and corrects impossible states (e.g. stage `measure` without a reset time falls back to `reset`).

**Delay limits** – lateness of the rest and of placing each position is stored as seconds + status (`ok`/`late`/`expired`). `expired` marks the position or session invalid but never deletes data.

**24 h reading** – a hidden *linked session* (`Sessions.kind = 'recheck'`, `linkedSessionId = parent id`, same `windAt`). It reuses the whole position flow starting at `place`. The UI presents it as part of the parent; exports merge it (CSV `reading` column, JSON `recheck24h`, Markdown 24 h table, `photos/…_24h`).

**Photos** – shot → rotated upright from the accelerometer → staged as `<base>_raw.jpg` → user may Rotate/Retake → on confirm the label is burned and the final `<base>.jpg` replaces it; the staged file is deleted (only the labelled photo is kept). `isPendingPhoto`/`pendingBase` identify staged files. Watch photos are stored under pseudo-session `-watchId`.

**Export** – `ExportService.plan(bundle, kind)` produces an `ExportPlan` (entries with text or a source file). The sink writes it as a real folder (SAF), as one ZIP (`flutter_file_dialog` Save-as) or shares it.

**Reminders** – alarm-clock-mode notifications survive Doze and the app being closed. The receivers are declared in `AndroidManifest.xml` (guarded by `test/manifest_test.dart`). Code shrinking is off in the release build because it can break them.
