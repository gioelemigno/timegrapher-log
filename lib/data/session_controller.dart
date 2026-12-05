import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_info.dart';
import '../domain/clock.dart';
import '../domain/limits.dart';
import '../domain/positions.dart';
import '../domain/recheck.dart';
import '../domain/refresh_table.dart';
import '../domain/timing_engine.dart';
import '../services/clock_timer_service.dart';
import '../services/photo_service.dart';
import '../services/reminder_service.dart';
import 'database.dart';
import 'settings.dart';

final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// Where a session is. Setup happens before a session exists, so it is not a
/// stage. The stage is stored in the database, so a killed app resumes here.
enum SessionStage {
  mount,
  wind,
  place,
  settle,
  reset,
  measure,

  /// The photo of the display and the values read from it.
  reading,
  finished,
}

/// The values chosen on the setup screen (defaults come from Settings).
class SetupData {
  const SetupData({
    required this.watchName,
    this.watchId,
    this.beatRateBph,
    this.liftAngleDeg,
    this.temperatureC,
    this.demagnetized = false,
    this.notes = '',
    required this.periodS,
    required this.settleS,
    required this.fullUpdatesN,
    required this.restMin,
    required this.positions,
    this.table = const RefreshTable(),
    this.restLimits = DelayLimits.rest,
    this.placementLimits = DelayLimits.placement,
    this.mountPhoto = false,
  });

  final String watchName;

  /// The watch of the library the session belongs to.
  final int? watchId;
  final int? beatRateBph;
  final double? liftAngleDeg;
  final double? temperatureC;
  final bool demagnetized;
  final String notes;
  final int periodS;
  final int settleS;
  final int fullUpdatesN;
  final int restMin;

  /// The enabled positions, in order.
  final List<SeqEntry> positions;
  final RefreshTable table;

  /// Late limits: after the rest, and for placing each position.
  final DelayLimits restLimits;
  final DelayLimits placementLimits;

  /// Start with the mounting photo (before winding).
  final bool mountPhoto;

  SetupData copyWith({int? restMin}) => SetupData(
    watchName: watchName,
    watchId: watchId,
    beatRateBph: beatRateBph,
    liftAngleDeg: liftAngleDeg,
    temperatureC: temperatureC,
    demagnetized: demagnetized,
    notes: notes,
    periodS: periodS,
    settleS: settleS,
    fullUpdatesN: fullUpdatesN,
    restMin: restMin ?? this.restMin,
    positions: positions,
    table: table,
    restLimits: restLimits,
    placementLimits: placementLimits,
    mountPhoto: mountPhoto,
  );
}

/// What was recorded for the current position: the photo of the display
/// and the values read from it.
class Reading {
  const Reading({
    this.photoFile,
    this.originalFile,
    this.photoAt,
    this.photoInWindow,
    this.rateSd,
    this.amplitudeDeg,
    this.beatErrorMs,
    this.note = '',
  });

  final String? photoFile;
  final String? originalFile;
  final DateTime? photoAt;
  final bool? photoInWindow;
  final double? rateSd;
  final double? amplitudeDeg;
  final double? beatErrorMs;
  final String note;
}

/// An immutable picture of the running session. Every time is a stored
/// timestamp: screens work out countdowns from them, nothing is counted.
class SessionFlow {
  const SessionFlow({
    required this.id,
    required this.setup,
    required this.stage,
    required this.index,
    this.windAt,
    this.placedAt,
    this.settleEndAt,
    this.resetAt,
    this.placeShownAt,
    this.invalid = false,
    this.reading = const Reading(),
    this.mountPhotoFile,
    this.parentId,
  });

  final int id;
  final SetupData setup;
  final SessionStage stage;

  /// Index of the current position.
  final int index;
  final DateTime? windAt;
  final DateTime? placedAt;
  final DateTime? settleEndAt;
  final DateTime? resetAt;

  /// When this position was shown: the placement delay counts from here.
  final DateTime? placeShownAt;

  /// The session started too late (kept, flagged).
  final bool invalid;

  /// The photo and values of the current position.
  final Reading reading;

  /// The mounting photo of the session (file name), if one was taken.
  final String? mountPhotoFile;

  /// For the 24 h reading: the id of the initial session it belongs to.
  final int? parentId;
  bool get isRecheck => parentId != null;

  List<SeqEntry> get positions => setup.positions;
  SeqEntry get position => setup.positions[index];
  int get total => setup.positions.length;
  bool get hasNext => index + 1 < total;
  SeqEntry? get nextPosition => hasNext ? positions[index + 1] : null;

  /// When the rest after winding is over (null until the watch is wound).
  DateTime? get restEndsAt => windAt?.add(Duration(minutes: setup.restMin));

  TimingEngine get engine => TimingEngine(
    periodS: setup.periodS,
    fullUpdatesN: setup.fullUpdatesN,
    table: setup.table,
  );

  SessionFlow copyWith({
    SetupData? setup,
    SessionStage? stage,
    DateTime? windAt,
    DateTime? placedAt,
    DateTime? settleEndAt,
    DateTime? resetAt,
    bool? invalid,
    Reading? reading,
    String? mountPhotoFile,
  }) => SessionFlow(
    id: id,
    setup: setup ?? this.setup,
    stage: stage ?? this.stage,
    index: index,
    windAt: windAt ?? this.windAt,
    placedAt: placedAt ?? this.placedAt,
    settleEndAt: settleEndAt ?? this.settleEndAt,
    resetAt: resetAt ?? this.resetAt,
    placeShownAt: placeShownAt,
    invalid: invalid ?? this.invalid,
    reading: reading ?? this.reading,
    mountPhotoFile: mountPhotoFile ?? this.mountPhotoFile,
    parentId: parentId,
  );

  /// Moves to another position: its own times start empty.
  SessionFlow atPosition(
    int newIndex,
    SessionStage newStage, {
    DateTime? shownAt,
  }) => SessionFlow(
    id: id,
    setup: setup,
    stage: newStage,
    index: newIndex,
    windAt: windAt,
    placeShownAt: shownAt,
    invalid: invalid,
    mountPhotoFile: mountPhotoFile,
    parentId: parentId,
  );

  /// Seconds late after the rest ended (negative while resting).
  double? restDelayAt(DateTime now) {
    final end = restEndsAt;
    return end == null ? null : now.difference(end).inMicroseconds / 1e6;
  }
}

class SessionController extends Notifier<SessionFlow?> {
  AppDatabase get _db => ref.read(databaseProvider);
  Clock get _clock => ref.read(clockProvider);

  @override
  SessionFlow? build() => null;

  Future<void> _saveStage(SessionFlow f) =>
      (_db.update(_db.sessions)..where((t) => t.id.equals(f.id))).write(
        SessionsCompanion(
          stage: Value(f.stage.name),
          currentIndex: Value(f.index),
        ),
      );

  Future<void> _saveRecord(int id, int index, PositionRecordsCompanion c) =>
      (_db.update(_db.positionRecords)..where(
            (t) => t.sessionId.equals(id) & t.positionIndex.equals(index),
          ))
          .write(c);

  /// Creates the session and goes to the wind screen (or the mounting photo).
  Future<void> start(SetupData d) async {
    final now = _clock.now();
    final id = await _db
        .into(_db.sessions)
        .insert(
          SessionsCompanion.insert(
            periodS: d.periodS,
            settleS: d.settleS,
            fullUpdatesN: d.fullUpdatesN,
            restMin: d.restMin,
            restGraceS: Value(d.restLimits.graceS),
            restExpireS: Value(d.restLimits.expireS),
            posGraceS: Value(d.placementLimits.graceS),
            posExpireS: Value(d.placementLimits.expireS),
            positionsOrder: encodeSequence(d.positions),
            appVersion: appVersion,
            createdAt: now,
            watchName: Value(d.watchName.trim()),
            watchId: Value(d.watchId),
            beatRateBph: Value(d.beatRateBph),
            liftAngleDeg: Value(d.liftAngleDeg),
            temperatureC: Value(d.temperatureC),
            demagnetized: Value(d.demagnetized),
            notes: Value(d.notes),
            stage: Value(
              (d.mountPhoto ? SessionStage.mount : SessionStage.wind).name,
            ),
          ),
        );
    state = SessionFlow(
      id: id,
      setup: d,
      stage: d.mountPhoto ? SessionStage.mount : SessionStage.wind,
      index: 0,
    );
  }

  /// Reopens an unfinished session from the database.
  Future<void> resume(int sessionId) async {
    final s = await (_db.select(
      _db.sessions,
    )..where((t) => t.id.equals(sessionId))).getSingle();
    final rec =
        await (_db.select(_db.positionRecords)..where(
              (t) =>
                  t.sessionId.equals(sessionId) &
                  t.positionIndex.equals(s.currentIndex),
            ))
            .getSingleOrNull();
    final setup = SetupData(
      watchName: s.watchName,
      watchId: s.watchId,
      beatRateBph: s.beatRateBph,
      liftAngleDeg: s.liftAngleDeg,
      temperatureC: s.temperatureC,
      demagnetized: s.demagnetized,
      notes: s.notes,
      periodS: s.periodS,
      settleS: s.settleS,
      fullUpdatesN: s.fullUpdatesN,
      restMin: s.restMin,
      positions: decodeSequence(s.positionsOrder),
      table: ref.read(settingsProvider).refreshTable,
      restLimits: DelayLimits(
        graceS: s.restGraceS,
        expireS: s.restExpireS < s.restGraceS ? s.restGraceS : s.restExpireS,
      ),
      placementLimits: DelayLimits(
        graceS: s.posGraceS,
        expireS: s.posExpireS < s.posGraceS ? s.posGraceS : s.posExpireS,
      ),
    );
    var stage = SessionStage.values.firstWhere(
      (e) => e.name == s.stage,
      orElse: () => SessionStage.wind,
    );
    // A stage that needs the position's times but has none: start the
    // position again.
    final needsRecord =
        stage == SessionStage.settle ||
        stage == SessionStage.reset ||
        stage == SessionStage.measure ||
        stage == SessionStage.reading;
    if (needsRecord && rec == null) stage = SessionStage.place;
    if (stage == SessionStage.measure && rec?.resetAt == null) {
      stage = SessionStage.reset;
    }
    // The photo step needs the reset time and the photo time.
    if (stage == SessionStage.reading && rec?.photoAt == null) {
      stage = rec?.resetAt != null ? SessionStage.measure : SessionStage.place;
    }
    state = SessionFlow(
      id: sessionId,
      setup: setup,
      stage: stage,
      index: s.currentIndex,
      windAt: s.windAt,
      placedAt: rec?.placedAt,
      settleEndAt: rec?.settleEndAt,
      resetAt: rec?.resetAt,
      placeShownAt: s.placeShownAt,
      invalid: s.invalid,
      mountPhotoFile: s.mountPhotoFile,
      parentId: s.kind == 'recheck' ? s.linkedSessionId : null,
      reading: Reading(
        photoFile: rec?.photoFile,
        originalFile: rec?.originalPhotoFile,
        photoAt: rec?.photoAt,
        photoInWindow: rec?.photoInWindow,
        rateSd: rec?.rateSd,
        amplitudeDeg: rec?.amplitudeDeg,
        beatErrorMs: rec?.beatErrorMs,
        note: rec?.note ?? '',
      ),
    );
  }

  /// Starts (or reopens) the reading after 24 h of the finished session
  /// [parentId]: a hidden session with the same wind time, which goes straight
  /// to placing the first position. Never refused for being late: a late
  /// start is only flagged.
  Future<void> startRecheck(int parentId) async {
    final p = await (_db.select(
      _db.sessions,
    )..where((t) => t.id.equals(parentId))).getSingleOrNull();
    if (p == null || p.windAt == null) return;
    final existing =
        await (_db.select(_db.sessions)..where(
              (t) =>
                  t.linkedSessionId.equals(parentId) & t.kind.equals('recheck'),
            ))
            .getSingleOrNull();
    if (existing != null) {
      await resume(existing.id);
      return;
    }
    final now = _clock.now();
    final lateS = now.difference(recheckDue(p.windAt!)).inMicroseconds / 1e6;
    final late = lateS > ref.read(settingsProvider).recheckLateMin * 60;
    final id = await _db
        .into(_db.sessions)
        .insert(
          SessionsCompanion.insert(
            periodS: p.periodS,
            settleS: p.settleS,
            fullUpdatesN: p.fullUpdatesN,
            restMin: p.restMin,
            restGraceS: Value(p.restGraceS),
            restExpireS: Value(p.restExpireS),
            posGraceS: Value(p.posGraceS),
            posExpireS: Value(p.posExpireS),
            positionsOrder: p.positionsOrder,
            appVersion: appVersion,
            createdAt: now,
            watchName: Value(p.watchName),
            watchId: Value(p.watchId),
            beatRateBph: Value(p.beatRateBph),
            liftAngleDeg: Value(p.liftAngleDeg),
            temperatureC: Value(p.temperatureC),
            demagnetized: Value(p.demagnetized),
            notes: Value(p.notes),
            windAt: Value(p.windAt),
            stage: Value(SessionStage.place.name),
            placeShownAt: Value(now),
            linkedSessionId: Value(parentId),
            kind: const Value('recheck'),
            restDelayS: Value(lateS),
            restStatus: Value(late ? 'late' : 'ok'),
          ),
        );
    await resume(id);
  }

  /// Leaves the session screen. The session stays in the database.
  void close() => state = null;

  /// Deletes a session and its positions.
  Future<void> deleteSession(int id) async {
    final f = state;
    if (f != null && f.id == id) {
      state = null;
      await ref.read(reminderServiceProvider).cancelRestEnd();
      final delay = f.restDelayAt(_clock.now());
      await _dismissClockTimer(f.stage == SessionStage.wind &&
          delay != null &&
          delay < 0);
    }
    // Its 24 h reading goes with it.
    final children = await (_db.select(
      _db.sessions,
    )..where((t) => t.linkedSessionId.equals(id))).get();
    for (final c in children) {
      await (_db.delete(_db.sessions)..where((t) => t.id.equals(c.id))).go();
      await ref.read(photoStoreProvider).deleteSession(c.id);
    }
    await ref.read(reminderServiceProvider).cancelRecheck(id);
    await (_db.delete(_db.sessions)..where((t) => t.id.equals(id))).go();
    await ref.read(photoStoreProvider).deleteSession(id);
  }

  // Wind

  /// The "Start" button: the moment the watch was wound (`t_wind`).
  Future<void> startWind() async {
    final f = state;
    if (f == null || f.stage != SessionStage.wind || f.windAt != null) return;
    final now = _clock.now();
    state = f.copyWith(windAt: now);
    await (_db.update(_db.sessions)..where((t) => t.id.equals(f.id))).write(
      SessionsCompanion(windAt: Value(now)),
    );
    // The reminder works with the app closed and the screen off.
    final reminders = ref.read(reminderServiceProvider);
    final status = ref.read(reminderStatusProvider.notifier);
    status.set(null);
    await reminders.requestPermission();
    final at = state?.restEndsAt;
    if (at == null) return;
    final r = await reminders.scheduleRestEnd(
      at,
      body: 'Place the watch in the first position: '
          '${f.positions.first.name}.',
    );
    var text = r.ok
        ? 'Reminder set for ${_hhmm(at)} (${r.detail})'
        : 'Reminder NOT set: ${r.detail}';
    if (ref.read(settingsProvider).clockTimer) {
      final t = await ref.read(clockTimerServiceProvider).setTimer(
            at.difference(_clock.now()),
            label: 'Rest after winding',
          );
      text += t.ok
          ? '\nClock timer started.'
          : '\nClock timer NOT set: ${t.detail}';
    }
    status.set(text);
  }

  /// Removes the Clock app timer when the rest is cut short or restarted.
  Future<void> _dismissClockTimer(bool stillRunning) async {
    if (!stillRunning || !ref.read(settingsProvider).clockTimer) return;
    await ref.read(clockTimerServiceProvider).dismissTimer();
  }

  String _hhmm(DateTime t) {
    final l = t.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(l.hour)}:${two(l.minute)}';
  }

  /// Changes the rest after winding (only before Start).
  Future<void> setRestMin(int minutes) async {
    final f = state;
    if (f == null || f.stage != SessionStage.wind || f.windAt != null) return;
    state = f.copyWith(setup: f.setup.copyWith(restMin: minutes));
    await (_db.update(_db.sessions)..where((t) => t.id.equals(f.id))).write(
      SessionsCompanion(restMin: Value(minutes)),
    );
  }

  /// End of the rest (or skipping it): on to the first position. A rest that
  /// overran the expiry limit marks the session invalid (it is kept).
  Future<void> goToFirstPosition() async {
    final f = state;
    if (f == null || f.stage != SessionStage.wind || f.windAt == null) return;
    final now = _clock.now();
    final delay = f.restDelayAt(now) ?? 0;
    final status = f.setup.restLimits.statusFor(delay);
    final expired = status == DelayStatus.expired;
    final next = f
        .atPosition(0, SessionStage.place, shownAt: now)
        .copyWith(invalid: f.invalid || expired);
    state = next;
    await ref.read(reminderServiceProvider).cancelRestEnd();
    await _dismissClockTimer(delay < 0);
    await (_db.update(_db.sessions)..where((t) => t.id.equals(f.id))).write(
      SessionsCompanion(
        restDelayS: Value(delay < 0 ? 0 : delay),
        restStatus: Value(status.name),
        placeShownAt: Value(now),
        invalid: Value(next.invalid),
        invalidReason: expired
            ? const Value('Rest after winding overran the limit.')
            : const Value.absent(),
      ),
    );
    await _saveStage(next);
  }

  /// "Start over": the rest ran too long, so the watch is wound again. All
  /// readings so far are deleted and the session goes back to winding.
  Future<void> restartWind() async {
    final f = state;
    if (f == null || f.stage != SessionStage.wind || f.windAt == null) return;
    state = SessionFlow(
      id: f.id,
      setup: f.setup,
      stage: SessionStage.wind,
      index: 0,
    );
    await ref.read(reminderServiceProvider).cancelRestEnd();
    await (_db.delete(
      _db.positionRecords,
    )..where((t) => t.sessionId.equals(f.id))).go();
    await (_db.update(_db.sessions)..where((t) => t.id.equals(f.id))).write(
      const SessionsCompanion(
        windAt: Value(null),
        restDelayS: Value(null),
        restStatus: Value('ok'),
        invalid: Value(false),
        invalidReason: Value(''),
        placeShownAt: Value(null),
        stage: Value('wind'),
        currentIndex: Value(0),
      ),
    );
  }

  // Positions

  /// "Placed": starts the settle countdown.
  Future<void> placed() async {
    final f = state;
    if (f == null || f.stage != SessionStage.place) return;
    final now = _clock.now();
    final end = now.add(Duration(seconds: f.setup.settleS));
    final shown = f.placeShownAt;
    final delay = shown == null
        ? null
        : now.difference(shown).inMicroseconds / 1e6;
    final status = delay == null
        ? DelayStatus.ok
        : f.setup.placementLimits.statusFor(delay);
    state = f.copyWith(
      stage: SessionStage.settle,
      placedAt: now,
      settleEndAt: end,
    );
    await (_db.delete(_db.positionRecords)..where(
          (t) => t.sessionId.equals(f.id) & t.positionIndex.equals(f.index),
        ))
        .go();
    await _db
        .into(_db.positionRecords)
        .insert(
          PositionRecordsCompanion.insert(
            sessionId: f.id,
            positionIndex: f.index,
            positionCode: f.position.code,
            placedAt: Value(now),
            settleEndAt: Value(end),
            placeDelayS: Value(delay),
            delayStatus: Value(status.name),
          ),
        );
    await _saveStage(state!);
  }

  /// "+10 s" on the settle screen.
  Future<void> extendSettle([int seconds = 10]) async {
    final f = state;
    if (f == null || f.stage != SessionStage.settle) return;
    final end = (f.settleEndAt ?? _clock.now()).add(Duration(seconds: seconds));
    state = f.copyWith(settleEndAt: end);
    await _saveRecord(
      f.id,
      f.index,
      PositionRecordsCompanion(settleEndAt: Value(end)),
    );
  }

  /// The settle countdown reached zero, or "Skip". The measurement starts by
  /// itself at this moment: the user presses reset on the Weishi on the cue,
  /// with nothing to tap in the app.
  ///
  /// If the app only noticed the end long after it (it was closed or the
  /// phone was asleep), the user could not have reset on cue: the app then
  /// waits at the reset step for "Reset done".
  Future<void> endSettle() async {
    final f = state;
    if (f == null || f.stage != SessionStage.settle) return;
    final now = _clock.now();
    final target = f.settleEndAt ?? now;
    final end = now.isBefore(target) ? now : target;
    final away = now.difference(target) > const Duration(seconds: 3);
    if (away) {
      state = f.copyWith(stage: SessionStage.reset, settleEndAt: end);
      await _saveRecord(
        f.id,
        f.index,
        PositionRecordsCompanion(settleEndAt: Value(end)),
      );
    } else {
      state = f.copyWith(
        stage: SessionStage.measure,
        settleEndAt: end,
        resetAt: now,
      );
      await _saveRecord(
        f.id,
        f.index,
        PositionRecordsCompanion(
          settleEndAt: Value(end),
          resetAt: Value(now),
          secondsSinceWindAtReset: Value(
            f.windAt == null
                ? null
                : now.difference(f.windAt!).inMicroseconds / 1e6,
          ),
        ),
      );
    }
    await _saveStage(state!);
  }

  /// "Reset done": the user pressed reset on the Weishi at this moment, which
  /// is time zero of the measurement (`reset_at`).
  Future<void> resetDone() async {
    final f = state;
    if (f == null || f.stage != SessionStage.reset) return;
    final now = _clock.now();
    state = f.copyWith(stage: SessionStage.measure, resetAt: now);
    await _saveRecord(f.id, f.index, _resetValues(f, now));
    await _saveStage(state!);
  }

  /// "Restart": the Weishi was reset again, so t0 moves to now.
  Future<void> restart() async {
    final f = state;
    if (f == null || f.stage != SessionStage.measure) return;
    final now = _clock.now();
    state = f.copyWith(resetAt: now);
    await _saveRecord(f.id, f.index, _resetValues(f, now));
  }

  PositionRecordsCompanion _resetValues(SessionFlow f, DateTime now) =>
      PositionRecordsCompanion(
        resetAt: Value(now),
        secondsSinceWindAtReset: Value(
          f.windAt == null
              ? null
              : now.difference(f.windAt!).inMicroseconds / 1e6,
        ),
      );

  /// "Take photo" (with the picture from the camera) or "Continue without a
  /// photo". Records when the photo was taken (the shutter) and what the
  /// display showed, then goes to the values step. A photo can be retaken
  /// from the values step: the new picture replaces the old one.
  Future<void> takePhoto({CapturedPhoto? photo}) async {
    final f = state;
    if (f == null || f.resetAt == null) return;
    final retake = f.stage == SessionStage.reading;
    if (f.stage != SessionStage.measure && !(retake && photo?.jpeg != null)) {
      return;
    }
    final at = photo?.shutterAt ?? _clock.now();
    final elapsed = TimingEngine.elapsedSeconds(f.resetAt!, at);
    final snap = f.engine.at(elapsed);

    String? file;
    if (photo?.jpeg != null) {
      // Staged: upright, without label. The label comes when the values are
      // saved, after the person has checked (and maybe rotated) the picture.
      final store = ref.read(photoStoreProvider);
      file = await store.stage(
        jpeg: photo!.jpeg!,
        sessionId: f.id,
        baseName: photoBaseName(f.index, f.position.code, at),
      );
      if (retake) {
        final old = f.reading.photoFile;
        if (old != null && old != file) await store.delete(f.id, old);
      }
    }
    state = f.copyWith(
      stage: SessionStage.reading,
      reading: Reading(
        photoFile: file,
        photoAt: at,
        photoInWindow: snap.inWindow,
        rateSd: f.reading.rateSd,
        amplitudeDeg: f.reading.amplitudeDeg,
        beatErrorMs: f.reading.beatErrorMs,
        note: f.reading.note,
      ),
    );
    await _saveRecord(
      f.id,
      f.index,
      PositionRecordsCompanion(
        photoAt: Value(at),
        secondsSinceResetAtPhoto: Value(elapsed),
        nFullUpdatesBeforePhoto: Value(snap.fullUpdatesPassed),
        photoInWindow: Value(snap.inWindow),
        photoFile: Value(file),
        originalPhotoFile: const Value(null),
      ),
    );
    await _saveStage(state!);
  }

  /// "Save · next": stores the values read from the display and goes to the
  /// next position (or finishes). All values are optional.
  Future<void> saveValues({
    double? rateSd,
    double? amplitudeDeg,
    double? beatErrorMs,
    String note = '',
  }) async {
    final f = state;
    if (f == null || f.stage != SessionStage.reading) return;
    final now = _clock.now();
    // The picture is confirmed now: draw the label, keep only that file.
    String? finalPhoto = f.reading.photoFile;
    if (isPendingPhoto(finalPhoto)) {
      final at = f.reading.photoAt ?? now;
      final saved = await ref
          .read(photoStoreProvider)
          .commit(
            sessionId: f.id,
            stagedFile: finalPhoto!,
            baseName: pendingBase(finalPhoto),
            tag: '${f.position.code} · ${hhmmss(at, sep: ':')}',
            code: f.position.code,
            burn: ref.read(settingsProvider).burnLabel,
          );
      finalPhoto = saved.file;
    }
    final next = f.hasNext
        ? f.atPosition(f.index + 1, SessionStage.place, shownAt: now)
        : f.copyWith(stage: SessionStage.finished);
    state = next;
    await _saveRecord(
      f.id,
      f.index,
      PositionRecordsCompanion(
        photoFile: Value(finalPhoto),
        rateSd: Value(rateSd),
        amplitudeDeg: Value(amplitudeDeg),
        beatErrorMs: Value(beatErrorMs),
        note: Value(note.trim()),
      ),
    );
    await _saveStage(next);
    if (f.hasNext) {
      await (_db.update(_db.sessions)..where((t) => t.id.equals(f.id))).write(
        SessionsCompanion(placeShownAt: Value(now)),
      );
    } else if (f.isRecheck) {
      await ref.read(reminderServiceProvider).cancelRecheck(f.parentId!);
    } else if (f.windAt != null) {
      // The reading after 24 h: a reminder that works with the app closed.
      await ref
          .read(reminderServiceProvider)
          .scheduleRecheck(
            f.id,
            recheckDue(f.windAt!),
            body: '24 h reading of ${f.setup.watchName}: time to measure again.',
          );
    }
  }

  /// Turns the unconfirmed photo of the position by [quarterTurns] clockwise.
  Future<void> rotateReadingPhoto(int quarterTurns) async {
    final f = state;
    if (f == null || f.stage != SessionStage.reading) return;
    final file = f.reading.photoFile;
    if (!isPendingPhoto(file)) return;
    final turned = await ref
        .read(photoStoreProvider)
        .rotate(f.id, file!, quarterTurns);
    final now = state;
    if (now == null || now.id != f.id) return;
    state = now.copyWith(
      reading: Reading(
        photoFile: turned,
        photoAt: now.reading.photoAt,
        photoInWindow: now.reading.photoInWindow,
        rateSd: now.reading.rateSd,
        amplitudeDeg: now.reading.amplitudeDeg,
        beatErrorMs: now.reading.beatErrorMs,
        note: now.reading.note,
      ),
    );
    await _saveRecord(
      f.id,
      f.index,
      PositionRecordsCompanion(photoFile: Value(turned)),
    );
  }

  // Mounting photo

  /// Stores the mounting photo (a new one replaces the previous).
  Future<void> setMountPhoto(CapturedPhoto photo) async {
    final f = state;
    if (f == null || f.stage != SessionStage.mount || photo.jpeg == null) {
      return;
    }
    final store = ref.read(photoStoreProvider);
    final staged = await store.stage(
      jpeg: photo.jpeg!,
      sessionId: f.id,
      baseName: mountBaseName(photo.shutterAt),
    );
    final old = f.mountPhotoFile;
    if (old != null && old != staged) await store.delete(f.id, old);
    state = f.copyWith(mountPhotoFile: staged);
    await (_db.update(_db.sessions)..where((t) => t.id.equals(f.id))).write(
      SessionsCompanion(mountPhotoFile: Value(staged)),
    );
  }

  /// Turns the unconfirmed mounting photo by [quarterTurns] clockwise.
  Future<void> rotateMountPhoto(int quarterTurns) async {
    final f = state;
    if (f == null || f.stage != SessionStage.mount) return;
    final file = f.mountPhotoFile;
    if (!isPendingPhoto(file)) return;
    final turned = await ref
        .read(photoStoreProvider)
        .rotate(f.id, file!, quarterTurns);
    final now = state;
    if (now == null || now.id != f.id) return;
    state = now.copyWith(mountPhotoFile: turned);
    await (_db.update(_db.sessions)..where((t) => t.id.equals(f.id))).write(
      SessionsCompanion(mountPhotoFile: Value(turned)),
    );
  }

  /// "Continue" or "Skip" on the mounting photo screen.
  Future<void> finishMount() async {
    final f = state;
    if (f == null || f.stage != SessionStage.mount) return;
    var file = f.mountPhotoFile;
    if (isPendingPhoto(file)) {
      final base = pendingBase(file!);
      final saved = await ref
          .read(photoStoreProvider)
          .commit(
            sessionId: f.id,
            stagedFile: file,
            baseName: base,
            tag: 'MOUNT · ${timeOfBase(base)}',
            burn: ref.read(settingsProvider).burnLabel,
          );
      file = saved.file;
      await (_db.update(_db.sessions)..where((t) => t.id.equals(f.id))).write(
        SessionsCompanion(mountPhotoFile: Value(file)),
      );
    }
    state = f.copyWith(stage: SessionStage.wind, mountPhotoFile: file);
    await _saveStage(state!);
  }

  /// "Remounted? Take a new photo": an extra mounting photo, kept with the
  /// position it precedes.
  Future<void> addRemountPhoto(CapturedPhoto photo) async {
    final f = state;
    if (f == null || f.stage != SessionStage.place || photo.jpeg == null) {
      return;
    }
    final saved = await ref
        .read(photoStoreProvider)
        .save(
          jpeg: photo.jpeg!,
          sessionId: f.id,
          baseName: mountBaseName(photo.shutterAt),
          tag: 'MOUNT · ${hhmmss(photo.shutterAt, sep: ':')}',
          burn: ref.read(settingsProvider).burnLabel,
        );
    await _db
        .into(_db.extraPhotos)
        .insert(
          ExtraPhotosCompanion.insert(
            sessionId: f.id,
            positionIndex: Value(f.index),
            kind: 'remount',
            file: saved.file,
            originalFile: const Value(null),
            takenAt: photo.shutterAt,
          ),
        );
  }

  /// The optional second picture of a position (Settings: extra photo).
  Future<void> addExtraPhoto(CapturedPhoto photo) async {
    final f = state;
    if (f == null || f.stage != SessionStage.reading || photo.jpeg == null) {
      return;
    }
    final saved = await ref
        .read(photoStoreProvider)
        .save(
          jpeg: photo.jpeg!,
          sessionId: f.id,
          baseName:
              '${photoBaseName(f.index, f.position.code, photo.shutterAt)}_extra',
          tag: '${f.position.code} · ${hhmmss(photo.shutterAt, sep: ':')}',
          code: f.position.code,
          burn: ref.read(settingsProvider).burnLabel,
        );
    await _db
        .into(_db.extraPhotos)
        .insert(
          ExtraPhotosCompanion.insert(
            sessionId: f.id,
            positionIndex: Value(f.index),
            kind: 'extra',
            file: saved.file,
            originalFile: const Value(null),
            takenAt: photo.shutterAt,
          ),
        );
  }
}

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionFlow?>(SessionController.new);
