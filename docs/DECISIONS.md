# Product decisions (confirmed with the user)

Do not reverse these without asking.

**Photos**: only the final labelled photo is kept (no original). The photo is auto-rotated upright from the sensor; a manual Rotate button is the fallback. The label (position, watch…) is burned in on confirm (option in Settings). Photos outside the valid window are kept and flagged, never discarded.
**Summary**: rows are tappable → detail; long press → edit menu with inline Done/Cancel; the table shows only a 💬 mark for comments. The session comment is the *diagnosis* and is separate from the setup *notes* (prior information). No session label.
**Watch library** is the home window. A session = initial reading + optional 24 h reading (a hidden linked session). 24 h reminder: yes (notification at `windAt + 24 h`). A late reading is flagged, never discarded.
**Backward compatibility** with old data is not needed (the app is pre-release).
**Weishi settings group** in Settings: Test period, Beat rate (Auto or a number), Lift angle (default 52°). They are *defaults*: the New-session screen starts from them, can change them for that session only, and resets them each session (the Weishi has no memory). A warning shows if the session's lift angle differs from the watch's. Watch information (beat rate, lift) is not edited in the New-session screen.
**Positions**: the sequence is global (Settings); in a session the user taps chips to skip positions.
**Voice cue** removed. Beep + vibration only.
**Export**: Markdown folder (summary.md + `media/`), CSV, JSON, photos, everything. Flow: What → How (folder / ZIP) → Where. Folder saving is real (no ZIP needed); ZIP is optional. Share sends a file or a ZIP.
**Offline**: no INTERNET permission, ever.
**Deferred on purpose**: "filesystem as database" / app data in a user-chosen folder (user: "not now, maybe in the future").
