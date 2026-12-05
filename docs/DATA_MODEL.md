# Data model

Database: SQLite through Drift, file `timegrapher_log.sqlite` in the app documents folder (opened by `drift_flutter`). `build.yaml` makes Drift store DateTimes as ISO text (millisecond precision). **Schema version 5.** Photos are files, not blobs.

## Tables (`lib/data/database.dart`)

### `Watches`
`id`, `name`, `brand`, `serial`, `beatRateBph?`, `liftAngleDeg?`, `notes`, `photoFile?`, `archived`, `createdAt`. Watch photo file lives in the photo folder of pseudo-session `-watchId`.

### `Sessions` (one row per initial reading AND one per 24 h reading)
- Identity: `id`, `watchId?` → Watches, `watchName` (copy of the name at session time), `kind` (`initial` | `recheck`), `linkedSessionId?` (for `recheck`: the parent session id), `createdAt`, `appVersion`.
- Setup: `beatRateBph?` (**null = Auto**, the Weishi setting), `liftAngleDeg?` (the Weishi setting used), `temperatureC?`, `demagnetized`, `notes` (prior info), `periodS` (test period), `settleS`, `fullUpdatesN`, `restMin`, `positionsOrder` (JSON list of the sequence entries used).
- Progress: `stage` (a `SessionStage` name or `setup`), `currentIndex`, `placeShownAt?`, `windAt?` (a 24 h reading copies the parent's), `mountPhotoFile?`.
- Limits and lateness: `restGraceS`, `restExpireS`, `posGraceS`, `posExpireS` (copied from settings at start); `restDelayS?`, `restStatus` (`ok`/`late`/`expired`; for a 24 h reading: lateness against the due time, flagged late after `recheckLateMin`).
- Result flags: `invalid`, `invalidReason`; `diagnosis` (the session comment).

### `PositionRecords` (one per position per session)
`id`, `sessionId`, `positionIndex`, `positionCode`, `placedAt?`, `settleEndAt?`, `resetAt?`, `photoAt?`, `secondsSinceWindAtReset?`, `secondsSinceResetAtPhoto?`, `nFullUpdatesBeforePhoto?`, `photoInWindow?`, `rateSd?`, `amplitudeDeg?`, `beatErrorMs?`, `photoFile?`, `originalPhotoFile?` (unused since 4.2: only the labelled photo is kept), `note`, `placeDelayS?`, `delayStatus`.

### `ExtraPhotos`
`id`, `sessionId`, `positionIndex?`, `kind` (`remount` | `extra`), `file`, `originalFile?`, `takenAt`. Both kinds belong to the position they were taken at.

### `WatchDefaults` – legacy (per-watch-name defaults of the first design). Kept in the schema, no longer written; safe to drop in a future migration.

## Migrations (`AppDatabase.migration`)
- v1 → v2: extra columns (limits, lateness, validity).
- v2 → v3: `ExtraPhotos`.
- v3 → v4: `Sessions.diagnosis`.
- v4 → v5: `Watches`, `Sessions.watchId/kind`; one watch is created for each distinct (trimmed) old watch name (`Unnamed watch` for empty) and the sessions are linked to it.
Rule: change tables → bump `schemaVersion` → add a migration step → `scripts/codegen.sh` → add/adjust `test/database_test.dart`.

## Derived providers
`sessionsProvider` (all sessions incl. 24 h readings, newest first), `rechecksProvider` (parentId → recheck session), `watchesProvider` (non-archived, by name), `watchesAnyProvider` (including archived), `bundleProvider(sessionId)` in the summary (live query of session, positions, extras, linked reading, watch).

## Files on disk
`<app documents>/photos/<sessionId>/`: `01_DD_<hhmmss>.jpg` (labelled final), `00_mount_<hhmmss>.jpg`, staged `…_raw.jpg` / `…_raw1.jpg` while pending. Everything is JPEG, long side ≤ 2560 px, quality 92, EXIF cleared and orientation baked in.

## Settings (SharedPreferences keys)
`sequence` (JSON), `periodS`, `beatRateBph` (absent = Auto), `liftAngleDeg`, `settleS`, `fullUpdatesN`, `restMin`, `beep`, `vibration`, `clockTimer`, `mountingPhoto`, `extraPhoto`, `burnLabel`, `themeMode`, `refreshOverrides` (JSON), rest/placement limits, `recheckLateMin` (default 120), `exportFolderUri` + `exportFolderLabel` (remembered export destination). Defaults: period 12 s, lift 52°, settle 30 s, N = 3, rest 15 min, beep/vibration on, Clock timer on, mounting photo on, extra photo off, burn label on, system theme.
