# Prompt: build the "Timegrapher Session Log" Android app (Flutter)

You are building a small, offline Android app with Flutter. Read this whole document and the files in `design/` before writing code. Where this document says **decided**, implement it as written. Where it says **to calibrate** or **open**, make it configurable and do not hard-code a guess.

## 1. Purpose

The owner repairs mechanical watches. After servicing a watch, he checks it on a Weishi 1000 timegrapher in several positions. The app guides him through that measurement session step by step, keeps the timing for him, takes a photo of the timegrapher display for each position, logs everything, and prints a summary he can export.

The app is a **guide and a logbook**. It does not talk to the timegrapher. It never reads the display automatically (no OCR in this version). The user types the three headline numbers if he wants them in the summary.

Single user, single phone, **no network, no account, no backend, no analytics**. The app must work in airplane mode and must not request the INTERNET permission.

## 2. Instrument facts the timing depends on

The Weishi 1000 has a "test period" setting: 2, 4, 8, 12, 20, 30 or 60 s. The display shows, in one row: rate (s/d), amplitude (°), beat error (ms) and the beat rate setting (bph). Below that row it shows four small numbers (see 2.3).

### 2.1 Warm-up ramp (measured by the owner, confirmed)

After a **start or reset** of the timegrapher, the top row does not refresh at the chosen period straight away. It refreshes after shorter windows first, in this order: about 4, 4, 8, 12, 20, 30, 60 s, stopping at the chosen period, then it repeats the period. **The ramp restarts at every reset.** The early values are shorter averages and are noisier. Only updates whose window equals the chosen period are "full" updates.

Measured refresh times, in seconds after the reset (the owner tapped a stopwatch at each refresh, so about ±0.5 s; the first four refreshes are averaged over the three runs, because they do not depend on the period):

| Period | Refresh times |
|---|---|
| 12 s | 4.7, 9.2, 17.6, 30.0, 42.4, 54.4, then about +12.2 each (full updates start at the 4th) |
| 20 s | 4.7, 9.2, 17.6, 30.0, 50.5, 70.8, then about +20.3 each (full updates start at the 5th) |
| 60 s | 4.7, 9.2, 17.6, 30.0, 50.3, 81.1, 142.3, next expected about 203 (full updates start at the 7th) |
| 30 s | inferred from the 60 s run: 4.7, 9.2, 17.6, 30.0, 50.3, 81.1, then about +30.5 each (full updates start at the 6th; **to calibrate**) |

Fallback formula for any period P in {4, 8, 12, 20, 30, 60}: windows = [4, 4, 8, 12, 20, 30, 60] cut at P and then repeating P; refresh time k = sum of the first k windows + 0.5 s × k. Use the table above as the default data, and the formula only where the table has no entry. The user must be able to **edit** the table per period (a "calibration" screen can come later; store it as data from the start).

### 2.2 Full updates and the photo cue (decided)

- The user chooses "**full updates to wait**" N (setting, integer ≥ 1). The app converts it to seconds: `t_last` = time of the N-th full update.
- Defaults of N by period: 12 s → 3, 20 s → 2, 30 s → 1, 60 s → 1. Examples: period 12, N=3 → `t_last` ≈ 54.4 s.
- **Photo cue** = `t_last` + 4 s. At the cue the app beeps and vibrates (only here, nowhere else).
- **Photo window** = from `t_last` until the next refresh (`t_last` + period + about 0.4 s). Inside this window the display shows the same values. The progress bar highlights it ("photo OK").
- Bar scale: 0 to (next refresh + 3.6 s).
- If the user takes the photo outside the window, save it anyway but flag it in the log (`photo_in_window = false`).

### 2.3 The small row (open)

The four small numbers under the headline row are rate samples. The owner observed (by video) that a new one appears on the right every **about 8 s**, independent of the test period. How they are computed is **not known yet** (last 8 s block, running average, or a snapshot). So: **do not interpret or compute with them.** They are kept only inside the photo. Describe them in the UI as "recent rate samples, about 8 s apart".

## 3. Tech stack (decided unless marked)

- Flutter (current stable), Dart 3, Android only for now (do not break iOS compilation needlessly).
- State management: Riverpod (**open**, you may propose an alternative if you explain why).
- Storage: local SQLite via Drift (or an equivalent typed local DB). Photos as files in app storage.
- Camera: the `camera` package with an in-app preview. Burn the position label into the saved image (section 6.8).
- Keep screen awake during a session (`wakelock_plus`). Audio beep and vibration at the cue only (setting toggles). Voice (TTS) announcing position names is a setting, **off by default**.
- Export: CSV + photos + a `session.json`, to a folder the user can open (use the share sheet and/or SAF; do not require broad storage permissions).
- i18n-ready (ARB files). Ship in **English**; Italian can be added later.
- Theme: dark is the primary design; light must exist. Follow the system setting by default, with a manual System / Light / Dark switch in Settings. Colour tokens are in section 8.

## 4. Session flow (decided)

States, in order. The images in `design/` show each screen. `flow.png` has screens 1 to 8, `screen5.png` and `screen6.png` give more detail, `settings.png` shows Settings and the sequence editor.

1. **Setup.** Fields: watch (free text), beat rate chips (18000, 21600, 28800, 36000 bph), lift angle (°), temperature (°C), demagnetized (switch), notes. Shows the position sequence as numbered chips (edited in Settings), the Weishi period, settle time, updates to wait (with the derived seconds), rest after winding. Defaults come from Settings and can be overridden per session.
2. **Mounting photo** (optional, can be turned off in Settings). The user photographs the holder, the movement and the microphone contact. The photo is stored with the session and shown in the summary. A "Remounted? Take a new photo" action is available during the session.
3. **Wind.** Big Start button. Tapping it sets `t_wind`. Every later screen shows "Since wind hh:mm:ss". Optional rest before the first position (default 15 min, skippable).
4. **Place.** Progress "Position k of n", the position icon (large), the position name and a short caption. Button "Placed". Sets `placed_at`.
5. **Settle.** Countdown ring, default 30 s, buttons "+10 s" and "Skip". Shows the small position icon and the step chips (1 Settle, 2 Reset, 3 Measure).
6. **Reset and measure.** First a card tells the user to press reset on the Weishi and tap "Reset done" **at the same moment**. That tap is time zero (`reset_at`). Then the bar and the elapsed time run (details in section 5). Buttons: "Restart" (the user reset the Weishi again, so t0 moves) and "Skip to photo" (warns that only warm-up values will be on screen).
7. **Photo and values.** In-app camera, label burned in. Three numeric fields: rate (s/d, signed), amplitude (°), beat error (ms). A note field. Values are optional but strongly encouraged. Button "Save · next: <position>".
8. **Summary and export.** Table per position: minutes since wind, rate, amplitude, beat error, photo thumbnail. Three figures: mean rate, delta (max rate minus min rate), amplitude drop (section 7). Buttons: "Export CSV + photos" and "Schedule 24 h recheck". No explanatory text under the figures. **Open:** the mockup shows the amplitude drop in orange as a warning, but the owner has not decided whether to keep it. Implement the three figures in a neutral colour by default, with an optional warning threshold for the amplitude drop in Settings (default: none), so the orange can be switched on later.

Positions 4 to 7 repeat for each enabled position. The session is persisted after every step, so a crash or a killed app resumes where it was.

**24 h recheck.** Schedules a local notification for 24 h after `t_wind`. Tapping it starts a shortened session linked to the original (default positions: DU plus one vertical position, editable). The summary can show the original and the recheck side by side.

## 5. Timing engine (decided, write unit tests)

- Use a monotonic clock (`Stopwatch`) for all durations and store the wall-clock time for the log. Never count ticks.
- Compute everything from stored timestamps, so the timers stay correct if the screen locks or the app goes to the background. On resume, recompute.
- Pure Dart class, no Flutter imports, with these inputs: period, N, the refresh-time table, `reset_at`, current time. Outputs: elapsed, list of refresh times with state (future / passed, warm-up / full), `t_last`, cue time, photo window, bar scale, and the current "what the display shows" message.
- Messages shown in the status card on screen 6: warm-up averages (before the first full update), "first full <P> s average (at <t> s)", "full <P> s average, photo OK until about <t> s" at the cue.
- Bar markers: warm-up markers are grey, full-update markers are green; passed markers are filled, future ones are outlined; a dashed marker for the next refresh after `t_last`; an orange flag for the cue; a shaded band "photo OK". See `screen6.png`.
- Edge cases: tapping "Restart"; period changed mid-session (applies from the next position); "Skip to photo"; app killed during measurement (resume at the right elapsed time; if the window is already past, say so and offer Restart).

## 6. Details

### 6.1 Settings screen (see `settings.png`)

Procedure: position sequence (opens the editor), Weishi period, settle after placing, full updates to wait (shows the derived seconds), rest after winding. Cues: beep, vibration, voice. Photos: mounting photo (on), extra photo per position (off), burn label into photos (on). Appearance: System / Light / Dark. All values are defaults for new sessions.

### 6.2 Position sequence editor

Drag to reorder, a switch per position to skip it, a preset row (Standard 6, COSC 5, 3 positions, Custom), "+ Add position" (e.g. 45° dial up), and "Save as default for: this watch / all watches". **Default order: DD, DU, CD, CU, CL, CR.** The preset contents are data, to be confirmed by the owner: Standard 6 = all six; COSC 5 = all except CR; 3 positions = DD, DU, CD.

### 6.3 Positions and icons

Codes and names: DD dial down, DU dial up, CD crown down, CU crown up, CL crown left, CR crown right. Left and right are defined **with the dial facing the user and the table below**. The icons are in `design/icons-svg/` (SVG, 120×120 viewBox, dark-theme colours) and the drawing code is in `design/html/icons.js`. Port them to Flutter (flutter_svg or a CustomPainter) and **make the colours themeable**: white (ink) for the case outline and the hands, green (accent) for the crown, grey for the table line, card colour for the case fill.

- DU and DD: side profile of the case lying flat on the table line, crown on the right in green. White hands as two bars on a short post: DU above the case, DD below it. The minute hand (long, pointing right) and the hour hand (short, pointing left) are drawn at different heights; in DU the minute hand is the lower one, in DD the minute hand is the one next to the case. Keep exactly what the SVGs show.
- CD, CU, CL, CR: front view with a 12 marker (small triangle), hands, green crown, table line. The dial is rotated: CR 0°, CD 90°, CL 180°, CU 270° clockwise. For CD the watch rests on its crown.
- Sizes: large on the Place screen, about half size on the Settle screen (same scale for horizontal and vertical icons, ground line aligned), small in the sequence editor rows.

### 6.4 Persistence and history

Keep past sessions in a list (watch, date, positions done). Open a past session to see its summary again, export it again, or delete it. No comparison between sessions in this version.

### 6.5 Per-watch defaults

Remember lift angle, beat rate, position sequence and notes per watch name; suggest them when the same watch name is typed again.

### 6.6 Permissions

Camera. Notifications (only for the 24 h recheck and an optional cue when the app is in the background). No location, no contacts, no network.

### 6.7 Accessibility and use at the bench

Touch targets at least 48 dp. The main action of each screen is reachable with one thumb. Large numbers for the timers. High contrast. Respect the system font scale.

### 6.8 Photo label

Burn into the saved image: the position code in a white rounded box at the bottom right (large), and a small dark tag with "<code> · hh:mm:ss" at the bottom left. Keep the unlabeled original in app storage as well. File name: `<nn>_<code>_<hhmmss>.jpg`, e.g. `01_DD_084310.jpg`; the mounting photo is `00_mount_<hhmmss>.jpg`.

## 7. Data and export

### 7.1 Per-position record

`session_id, position_index, position_code, placed_at, settle_end_at, reset_at, photo_at, seconds_since_wind_at_reset, seconds_since_reset_at_photo, n_full_updates_before_photo, photo_in_window, rate_sd, amplitude_deg, beat_error_ms, photo_file, note`

### 7.2 Per-session record

`session_id, watch, beat_rate_bph, lift_angle_deg, temperature_c, demagnetized, notes, period_s, settle_s, full_updates_n, wind_at, rest_min, mount_photo_file, positions_order, app_version`

### 7.3 Summary formulas

- Mean rate = mean of `rate_sd` over the positions that have a value.
- Delta = max(`rate_sd`) − min(`rate_sd`).
- Amplitude drop = mean amplitude of the horizontal positions (DU, DD) minus mean amplitude of the vertical ones (CD, CU, CL, CR). Show it only if both groups have values.

### 7.4 Export

A folder `<watch>_<yyyy-mm-dd_hhmm>/` with `session.csv` (one row per position, columns from 7.1, session fields repeated in the first columns), `session.json` (both records), and all photos. UTF-8, decimal point, comma-separated, ISO 8601 timestamps with the UTC offset. Offer the share sheet and "Save to folder".

## 8. Visual design

Material 3 look, Roboto (or the system font). Colour tokens:

| Token | Dark | Light |
|---|---|---|
| background | `#0B0F0E` | `#ECE8DF` |
| surface | `#141A18` | `#FBF9F4` |
| card | `#1E2623` | `#F1EDE3` |
| ink | `#E6EBE8` | `#1D2623` |
| muted | `#8F9A95` | `#6B746F` |
| accent | `#5FBF9F` | `#1F5C4D` |
| accent container | `#23403A` | `#D3E6DF` |
| on accent | `#0B1F18` | `#FFFFFF` |
| warning | `#E0954A` | `#B5651D` |
| line | `#2D3834` | `#D9D3C5` |

Match the layout of the images in `design/`. The HTML sources of the mockups (`design/html/`) are the reference for spacing and sizes. When the images and this text disagree, ask the owner.

## 9. Out of scope (do not build)

OCR of the display, any link to the timegrapher, cloud sync, accounts, comparison between sessions, iOS release, charts of the trace.

## 10. Deliverables and milestones

Work in these milestones and stop after each one so the owner can test on his phone.

1. Project skeleton, theme (dark and light), navigation, Settings and the sequence editor with the icons, local database, data model.
2. Session flow without the camera: Setup, Wind, Place, Settle, Reset and measure, with the timing engine and its unit tests (use the table in 2.1; include tests for N=3 at 12 s, N=2 at 20 s, N=1 at 60 s, Restart, resume after background).
3. Camera, mounting photo, label burn-in, photo and values screen, persistence and resume.
4. Summary, history, export (CSV, JSON, photos).
5. 24 h recheck, polish, accessibility pass, a short README with build and install steps (including how to build a debug and a release APK).

Quality bar: no analyzer warnings, the timing engine covered by unit tests, widget tests for the main flow, and a manual test script (a checklist of 10 to 15 steps) in the README. Commit in small steps with clear messages.

## 11. Ask the owner before you start

1. App name and package id.
2. Preferred state management and any package restrictions.
3. Where he wants exports saved by default.

Do not assume answers; propose defaults and wait for the reply.
