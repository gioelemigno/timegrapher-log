# How the app works (screen by screen)

Mock-ups of most screens are in `docs/design/mockups/` (PNG; some with their HTML source). The very first designs are in `docs/spec/original-design/`.

## 1. Navigation map

```
WatchLibraryScreen (home) ──⚙──► SettingsScreen ──► SequenceEditorScreen
   │  "Add a watch" ──► WatchEditScreen
   ▼ tap a watch
WatchScreen (details + sessions of that watch) ──✎──► WatchEditScreen
   │  "New session"                       │ tap a session
   ▼                                      ▼
SetupScreen ──Continue──► SessionScreen   SummaryScreen ──tap a row──► PositionDetailScreen
                           (stages, §3)       │  Export / Share   (edit by long press)
                                              │  "Start the 24 h reading" ──► SessionScreen (24 h reading)
```

## 2. Watch library and watch screen

- The library lists non-archived watches with small stats (sessions, last date) and a "24 h due" pill when a 24 h reading is waiting. A watch has: name, brand, serial, beat rate, lift angle, notes, photo.
- A watch that has sessions is **archived** (hidden, data kept) instead of deleted; a watch without sessions is deleted.
- The watch screen shows the watch details and its sessions, newest first. Badges: **Resume** (unfinished), **24 h due**, **24 h ✓** (done). Long press a session → delete (also deletes its 24 h reading, photos and the reminder).

## 3. Session flow

### 3.1 Setup (before a session exists)
Defaults come from Settings and can be changed for this session only; nothing here is remembered.
- **Positions** – the sequence of Settings, shown as chips; tap one to skip it in this session (struck through, the others renumber). At least one must stay.
- **Weishi settings** – beat rate (Auto or a number), lift angle (prefilled from Settings; if the watch has a lift angle and it differs, an amber warning with a "Use X° for this session" button), test period, updates to wait.
- **Timing** – settle time, rest after winding. **This session** – temperature, demagnetized, notes (prior information, e.g. "new mainspring").
- Continue creates the `Sessions` row and enters stage `mount` (if the mounting photo is on) or `wind`.

### 3.2 Stages (`SessionStage`; stored, so a killed app resumes)

| Stage | Screen | What happens | Leaves by |
|---|---|---|---|
| `mount` | `_MountView` | optional photo of the holder/movement (label burned on confirm); "Remounted? new photo" available later | Continue → `wind` |
| `wind` | `_WindView` | big **Start** sets `windAt`; every later screen shows time since wind; then a **rest** countdown (default 15 min, adjustable, skippable) with an end-of-rest reminder (notification + optional Clock-app timer); overrun is classified ok / late / expired | "Go to first position" → `place` |
| `place` | `_PlaceView` | position icon, name, caption, "Position k of n"; **Placed** stores `placedAt`; lateness since the position was shown is classified; optional remount / extra photo | Placed → `settle` |
| `settle` | `_SettleView` | countdown (default 30 s), **+10 s**, **Skip** | end → `reset` |
| `reset` | reset card | the user presses reset on the Weishi and taps **Reset done** at the same moment: that is time zero (`resetAt`) | Reset done → `measure` |
| `measure` | `_MeasureView` | progress bar from `TimingEngine`: warm-up markers (grey), full-update markers (green), next refresh (dashed), cue flag, shaded "photo OK" window; status text; **Restart** (new reset), **Skip to photo**; **beep + vibration at the cue** (`t_last + 4 s`) | photo → `reading` |
| `reading` | `_ReadingView` | in-app camera; photo staged, auto-rotated upright, user can Rotate/Retake; three numeric fields (rate s/day signed, amplitude °, beat error ms) and a note; photo outside the window is kept and flagged (`photoInWindow = false`); **Save · next: X** burns the label, commits the photo, writes values | → next position's `place`, or `finished` |
| `finished` | `_FinishedView` | "Session complete" (or "24 h reading complete"); buttons *Summary and export*, *Back to home* / *Back to summary* | – |

`SessionController.resume(id)` rebuilds the screen from the database and falls back to a safe earlier stage when data is missing.

### 3.3 Timing rules (domain/timing_engine.dart, refresh_table.dart)
- The Weishi's display, after each reset, refreshes after short windows first (about 4, 4, 8, 12, 20, 30, 60 s) and then at the chosen test period; only windows equal to the period are *full updates*. Measured refresh times per period are data in `refresh_table.dart` (editable overrides are stored in settings).
- The user chooses **N = full updates to wait**; `t_last` is the time of the N-th full update (12 s period, N = 3 → ≈ 54.4 s). **Cue = t_last + 4 s**; **photo window** = from `t_last` to the next refresh.
- All of it is a function of `now − resetAt`; nothing counts seconds.

### 3.4 Delay limits (domain/limits.dart, Settings → Delay limits)
Two tiers, never auto-discarding data: *late* (flagged) and *expired* (marked invalid). Rest overrun: 5 / 15 min. Placing a position: 2 / 5 min (stored as seconds). 24 h reading: flagged late after 120 min, never invalid.

## 4. 24 h reading

When the last position of the initial reading is saved, a reminder is scheduled for `windAt + 24 h` (exact alarm-clock notification, channel `recheck`). The summary shows a "24 H READING" card: due time and countdown, **Start the 24 h reading** (asks for confirmation if early), **Resume** if unfinished, a note if it was done late. Starting it creates (or reopens) a hidden linked session (see ARCHITECTURE.md) and enters the position flow at `place`, with the same positions and settings, no winding and no rest. When finished, the reminder is cancelled. Settings → "Test the 24 h reminder" fires the real notification after 10 s for checking the phone's alarm permissions.

## 5. Summary and detail

- **Summary** – watch + date, optional *invalid* banner, the 24 h card, the session **Comment** (diagnosis, editable; separate from the setup Notes), then one card per position: the position icon and, per reading, time since wind (small, with a 💬 mark if there is a comment), rate / amplitude / beat error with units and a photo thumbnail. The 24 h reading is the second line of the card. Tap a line → detail.
- **Detail** – measurements, comment and photo of one reading. **Long press** a block → menu ("Edit measurements" / "Edit comment") → inline edit with Done/Cancel. Tapping the photo opens it full screen.
- Comments are never shown in the summary table, only the 💬 mark.

## 6. Export (summary → Share… or Save to a folder…)

1. **What**: Markdown, Table (CSV), Full record (JSON), Photos, Everything.
2. **How** (save only): **Folder** or **ZIP**. Share has no second step: CSV/JSON are shared as the file, the others as a ZIP (Android cannot share a folder).
3. **Where**: Folder → the remembered destination (or the system folder picker, internal storage or SD card) and a new sub-folder `YYYY-MM-DD_HHMM_<watch>/` (a number is added if it exists). ZIP → the system "Save as" dialog.

Markdown layout: `summary.md` (watch, Weishi settings, session, readings, 24 h table, photos) + `media/` (`00_mounting.jpg`, `01_DD.jpg`, `01_DD_24h.jpg`, `…_extra`, `…_remount`, `watch.jpg`). CSV has one row per reading with a `reading` column (`initial`/`24h`); JSON has the full record and a `recheck24h` block. Beat rate Auto is written as `Auto` (CSV) / `"auto"` (JSON).

## 7. Settings (all values are defaults for new sessions)

- **Weishi**: test period, beat rate (Auto or number), lift angle (default 52°).
- **Procedure**: position sequence (editor: reorder, switch per position, presets Standard 6 / COSC 5 / 3 positions / Custom, add position), settle after placing, full updates to wait, rest after winding.
- **Delay limits**: rest and placing (late / invalid), 24 h reading late.
- **Rest reminder**: Clock-app timer switch, *Test the reminder*, *Test the 24 h reminder*.
- **Cues**: beep, vibration. **Photos**: mounting photo, extra photo per position, burn label. **Appearance**: System / Light / Dark.
