# Backlog and open points

## Remaining milestone M5
- Polish and accessibility pass (contrast, font scaling, screen-reader labels).
- Launcher icon (currently the Flutter default).
- README build steps + manual checklist are done in this repo; keep them up to date.
- There is no `assets/` folder: position icons are drawn in code (`CustomPainter`); SVG sources are in `docs/spec/original-design/icons-svg/`.

## Brief items not implemented
- Summary figures: mean rate, delta between positions, amplitude drop.
- Localisation (i18n/ARB): strings are hard-coded in English.
- Per-watch position sequence (sequence is global).
- A "Setup" card on the summary screen.
- Tapping the 24 h notification opens the summary (currently opens the app).
- A "reminder set for …" line / warning on the finished screen (offered, not requested).

## Unverified on a real device (honest caveats)
- Saving to a user-picked folder (SAF) on internal storage and SD card.
- Reminder delivery after reboot / battery optimisation.
- Sensor-based photo orientation for non-landscape poses.
- Refresh table row for 30 s is inferred (marked "to calibrate"); 2/4/8 s defaults are placeholders.

## Ideas
- Mirror data to a user-chosen folder, or a file-based store (discussed, deferred).
- Environment automation: `setup.sh`, a Dockerfile, GitHub Actions to build the APK.
- Split-per-ABI release to reduce APK size; a real release keystore.
- Drop the legacy `WatchDefaults` table in a future migration.
