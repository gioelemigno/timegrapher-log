import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timegrapher_log/data/database.dart';
import 'package:timegrapher_log/data/session_controller.dart';
import 'package:timegrapher_log/data/settings.dart';
import 'package:timegrapher_log/services/clock_timer_service.dart';
import 'package:timegrapher_log/services/photo_service.dart';
import 'package:timegrapher_log/services/reminder_service.dart';
import 'package:timegrapher_log/domain/limits.dart';
import 'package:timegrapher_log/domain/timing_engine.dart';

import 'helpers.dart';

void main() {
  final t0 = DateTime.utc(2026, 11, 13, 8, 0, 0);
  late AppDatabase db;
  late FakeClock clock;
  late SharedPreferences prefs;
  late ProviderContainer c;
  late FakeReminderService reminders;
  late FakeClockTimerService clockTimers;
  late FakePhotoStore photos;

  ProviderContainer makeContainer() => ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(clock),
      sharedPrefsProvider.overrideWithValue(prefs),
      reminderServiceProvider.overrideWithValue(reminders),
      clockTimerServiceProvider.overrideWithValue(clockTimers),
      photoStoreProvider.overrideWithValue(photos),
    ],
  );

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    clock = FakeClock(t0);
    reminders = FakeReminderService();
    clockTimers = FakeClockTimerService();
    photos = FakePhotoStore();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    c = makeContainer();
  });

  tearDown(() async {
    c.dispose();
    await db.close();
  });

  SessionController ctrl() => c.read(sessionControllerProvider.notifier);
  SessionFlow flow() => c.read(sessionControllerProvider)!;

  Future<PositionRecord> record(int sessionId, int index) =>
      (db.select(db.positionRecords)..where(
            (t) =>
                t.sessionId.equals(sessionId) & t.positionIndex.equals(index),
          ))
          .getSingle();

  Future<Session> session(int id) =>
      (db.select(db.sessions)..where((t) => t.id.equals(id))).getSingle();

  /// Wind, rest, place, settle: ends in the measure stage.
  Future<void> toMeasure() async {
    await ctrl().startWind();
    clock.advance(const Duration(minutes: 15));
    await ctrl().goToFirstPosition();
    await ctrl().placed();
    clock.advance(const Duration(seconds: 30));
    await ctrl().endSettle(); // the measurement starts by itself
  }

  group('start', () {
    test('creates the session for a watch of the library', () async {
      final wid = await db
          .into(db.watches)
          .insert(WatchesCompanion.insert(name: 'Seiko 7S26', createdAt: t0));
      await ctrl().start(sampleSetup(watchId: wid));
      expect(flow().stage, SessionStage.wind);
      expect(flow().index, 0);
      expect(flow().windAt, isNull);
      expect(flow().isRecheck, isFalse);

      final s = await session(flow().id);
      expect(s.watchId, wid);
      expect(s.kind, 'initial');
      expect(s.watchName, 'Seiko 7S26');
      expect(s.beatRateBph, 21600);
      expect(s.liftAngleDeg, 53);
      expect(s.demagnetized, isTrue);
      expect(s.periodS, 12);
      expect(s.fullUpdatesN, 3);
      expect(s.stage, 'wind');
      expect(s.appVersion, isNotEmpty);
    });
  });

  group('24 h reading', () {
    Future<int> finishInitial() async {
      await ctrl().start(sampleSetup(positions: 1));
      await toMeasure();
      clock.advance(const Duration(seconds: 59));
      await ctrl().takePhoto();
      await ctrl().saveValues(rateSd: 4);
      final id = flow().id;
      ctrl().close();
      return id;
    }

    Future<void> measureRecheck() async {
      await ctrl().placed();
      clock.advance(const Duration(seconds: 30));
      await ctrl().endSettle();
      clock.advance(const Duration(seconds: 59));
      await ctrl().takePhoto();
      await ctrl().saveValues(rateSd: 7);
    }

    test('finishing a session schedules the reminder 24 h after the wind',
        () async {
      final id = await finishInitial();
      final s = await session(id);
      expect(reminders.rechecks[id], s.windAt!.add(const Duration(hours: 24)));
    });

    test('the reading is a linked part of the session, on time', () async {
      final id = await finishInitial();
      clock.advance(const Duration(hours: 24));
      await ctrl().startRecheck(id);
      expect(flow().isRecheck, isTrue);
      expect(flow().parentId, id);
      expect(flow().stage, SessionStage.place);
      final child = await session(flow().id);
      expect(child.kind, 'recheck');
      expect(child.linkedSessionId, id);
      expect(child.windAt, (await session(id)).windAt);
      expect(child.restStatus, 'ok');

      await measureRecheck();
      expect(flow().stage, SessionStage.finished);
      expect((await record(flow().id, 0)).rateSd, 7);
      // The initial reading is untouched and the reminder is gone.
      expect((await record(id, 0)).rateSd, 4);
      expect(reminders.rechecks, isEmpty);
    });

    test('starting again resumes the same reading', () async {
      final id = await finishInitial();
      clock.advance(const Duration(hours: 24));
      await ctrl().startRecheck(id);
      final childId = flow().id;
      ctrl().close();
      await ctrl().startRecheck(id);
      expect(flow().id, childId);
      final all = await (db.select(
        db.sessions,
      )..where((t) => t.kind.equals('recheck'))).get();
      expect(all, hasLength(1));
    });

    test('a late reading is flagged, never discarded', () async {
      final id = await finishInitial();
      clock.advance(const Duration(hours: 24, minutes: 30));
      await ctrl().startRecheck(id);
      expect((await session(flow().id)).restStatus, 'ok');
      ctrl().close();
      await ctrl().deleteSession(id);

      final id2 = await finishInitial();
      clock.advance(const Duration(hours: 28));
      await ctrl().startRecheck(id2);
      final child = await session(flow().id);
      expect(child.restStatus, 'late');
      expect(child.restDelayS, closeTo(4 * 3600 - 0, 3600));
    });

    test('deleting the session deletes its 24 h reading too', () async {
      final id = await finishInitial();
      clock.advance(const Duration(hours: 24));
      await ctrl().startRecheck(id);
      await measureRecheck();
      ctrl().close();
      await ctrl().deleteSession(id);
      expect(await db.select(db.sessions).get(), isEmpty);
      expect(await db.select(db.positionRecords).get(), isEmpty);
      expect(reminders.rechecks, isEmpty);
    });
  });

  group('wind', () {
    test('Start sets t_wind once', () async {
      await ctrl().start(sampleSetup());
      await ctrl().startWind();
      final first = flow().windAt;
      expect(first, t0);
      clock.advance(const Duration(minutes: 1));
      await ctrl().startWind(); // a second tap changes nothing
      expect(flow().windAt, first);
      expect((await session(flow().id)).windAt, first);
      expect(flow().restEndsAt, t0.add(const Duration(minutes: 15)));
    });

    test('the rest can change only before Start', () async {
      await ctrl().start(sampleSetup());
      await ctrl().setRestMin(20);
      expect(flow().setup.restMin, 20);
      expect((await session(flow().id)).restMin, 20);
      await ctrl().startWind();
      await ctrl().setRestMin(5);
      expect(flow().setup.restMin, 20);
    });

    test('going to the first position needs Start first', () async {
      await ctrl().start(sampleSetup());
      await ctrl().goToFirstPosition();
      expect(flow().stage, SessionStage.wind);
      await ctrl().startWind();
      await ctrl().goToFirstPosition();
      expect(flow().stage, SessionStage.place);
    });
  });

  group('one position', () {
    test(
      'place, settle, reset, photo are all stored with their times',
      () async {
        await ctrl().start(sampleSetup());
        final id = flow().id;
        await toMeasure();

        expect(flow().stage, SessionStage.measure);
        var r = await record(id, 0);
        expect(r.positionCode, 'DD');
        expect(r.placedAt, t0.add(const Duration(minutes: 15)));
        expect(r.settleEndAt, t0.add(const Duration(minutes: 15, seconds: 30)));
        expect(r.resetAt, t0.add(const Duration(minutes: 15, seconds: 30)));
        // Seconds since the wind at the moment of the reset: 15 min 30 s.
        expect(r.secondsSinceWindAtReset, closeTo(930.0, 1e-6));
        expect(r.photoAt, isNull);

        clock.advance(const Duration(seconds: 59));
        await ctrl().takePhoto();

        r = await record(id, 0);
        expect(r.photoAt, t0.add(const Duration(minutes: 15, seconds: 89)));
        expect(r.secondsSinceResetAtPhoto, closeTo(59.0, 1e-6));
        expect(r.nFullUpdatesBeforePhoto, 3);
        expect(r.photoInWindow, isTrue);
        // No picture was given: only the timing is recorded.
        expect(r.rateSd, isNull);
        expect(r.photoFile, isNull);
        expect(flow().stage, SessionStage.reading);
        expect((await session(id)).stage, 'reading');

        // Saving the values goes on to the next position, with its own
        // empty times.
        await ctrl().saveValues();
        expect(flow().stage, SessionStage.place);
        expect(flow().index, 1);
        expect(flow().resetAt, isNull);
        final s = await session(id);
        expect(s.stage, 'place');
        expect(s.currentIndex, 1);
      },
    );

    test('the last position ends the session', () async {
      await ctrl().start(sampleSetup(positions: 1));
      await toMeasure();
      clock.advance(const Duration(seconds: 59));
      await ctrl().takePhoto();
      expect(flow().stage, SessionStage.reading);
      await ctrl().saveValues();
      expect(flow().stage, SessionStage.finished);
      expect((await session(flow().id)).stage, 'finished');
    });

    test('a photo too early or too late is flagged', () async {
      await ctrl().start(sampleSetup());
      final id = flow().id;
      await toMeasure();
      clock.advance(const Duration(seconds: 30)); // only 1 full update
      await ctrl().takePhoto();
      var r = await record(id, 0);
      expect(r.photoInWindow, isFalse);
      expect(r.nFullUpdatesBeforePhoto, 1);

      await ctrl().saveValues();
      await ctrl().placed();
      clock.advance(const Duration(seconds: 30));
      await ctrl().endSettle();
      clock.advance(const Duration(seconds: 80)); // past the next refresh
      await ctrl().takePhoto();
      r = await record(id, 1);
      expect(r.photoInWindow, isFalse);
      // Full updates at 30.0, 42.4, 54.4, 66.6 and 78.8 s.
      expect(r.nFullUpdatesBeforePhoto, 5);
      expect(r.secondsSinceResetAtPhoto, closeTo(80.0, 1e-6));
    });

    test(
      'a photo in the window (54.4 s to the next refresh) is not flagged',
      () async {
        await ctrl().start(sampleSetup());
        final id = flow().id;
        await toMeasure();
        clock.advance(const Duration(milliseconds: 54400));
        await ctrl().takePhoto();
        expect((await record(id, 0)).photoInWindow, isTrue);
      },
    );

    test('a second tap on Take photo does not skip a position', () async {
      await ctrl().start(sampleSetup());
      await toMeasure();
      clock.advance(const Duration(seconds: 59));
      await ctrl().takePhoto();
      await ctrl().takePhoto();
      expect(flow().index, 0);
      expect(flow().stage, SessionStage.reading);
      await ctrl().saveValues();
      await ctrl().saveValues();
      expect(flow().index, 1);
      expect(flow().stage, SessionStage.place);
    });

    test('steps out of order do nothing', () async {
      await ctrl().start(sampleSetup());
      await ctrl().placed();
      await ctrl().resetDone();
      await ctrl().takePhoto();
      expect(flow().stage, SessionStage.wind);
    });
  });

  group('settle', () {
    test('+10 s moves the end, Skip ends it now', () async {
      await ctrl().start(sampleSetup());
      final id = flow().id;
      await ctrl().startWind();
      await ctrl().goToFirstPosition();
      await ctrl().placed();
      final end = flow().settleEndAt!;
      expect(end, t0.add(const Duration(seconds: 30)));

      await ctrl().extendSettle();
      expect(flow().settleEndAt, end.add(const Duration(seconds: 10)));
      expect((await record(id, 0)).settleEndAt, flow().settleEndAt);

      clock.advance(const Duration(seconds: 12));
      await ctrl().endSettle(); // Skip: the measurement starts now
      expect(flow().stage, SessionStage.measure);
      expect(flow().resetAt, clock.now());
      expect(flow().settleEndAt, clock.now());
      expect((await record(id, 0)).settleEndAt, clock.now());
    });

    test('when the countdown ends the measurement starts by itself', () async {
      await ctrl().start(sampleSetup());
      final id = flow().id;
      await ctrl().startWind();
      await ctrl().goToFirstPosition();
      await ctrl().placed();
      clock.advance(const Duration(milliseconds: 30200));
      await ctrl().endSettle();
      expect(flow().stage, SessionStage.measure);
      expect(flow().settleEndAt, t0.add(const Duration(seconds: 30)));
      expect(flow().resetAt, clock.now());
      final r = await record(id, 0);
      expect(r.resetAt, clock.now());
      expect((await session(id)).stage, 'measure');
    });

    test('if the app noticed the end late, it waits for Reset done', () async {
      await ctrl().start(sampleSetup());
      await ctrl().startWind();
      await ctrl().goToFirstPosition();
      await ctrl().placed();
      clock.advance(const Duration(seconds: 45)); // the app was away
      await ctrl().endSettle();
      expect(flow().stage, SessionStage.reset);
      expect(flow().resetAt, isNull);
      expect(flow().settleEndAt, t0.add(const Duration(seconds: 30)));
      clock.advance(const Duration(seconds: 2));
      await ctrl().resetDone();
      expect(flow().stage, SessionStage.measure);
      expect(flow().resetAt, clock.now());
    });
  });

  group('Restart', () {
    test('moves t0 to now and the count starts again', () async {
      await ctrl().start(sampleSetup());
      final id = flow().id;
      await toMeasure();
      final firstReset = flow().resetAt!;

      clock.advance(const Duration(seconds: 45));
      var snap = flow().engine.atTime(flow().resetAt!, clock.now());
      expect(snap.stage, MeasureStage.nextFull);

      await ctrl().restart();
      expect(flow().resetAt, isNot(firstReset));
      expect(flow().resetAt, clock.now());
      snap = flow().engine.atTime(flow().resetAt!, clock.now());
      expect(snap.stage, MeasureStage.warmUp);
      expect(snap.elapsed, 0);

      final r = await record(id, 0);
      expect(r.resetAt, clock.now());
      expect(r.secondsSinceWindAtReset, closeTo(930.0 + 45, 1e-6));

      clock.advance(const Duration(seconds: 59));
      await ctrl().takePhoto();
      expect(
        (await record(id, 0)).secondsSinceResetAtPhoto,
        closeTo(59.0, 1e-6),
      );
    });
  });

  group('resume', () {
    test('after the app was killed in the middle of a measurement', () async {
      await ctrl().start(sampleSetup());
      final id = flow().id;
      await toMeasure();
      final resetAt = flow().resetAt!;

      // The process dies; a new one starts 40 s later.
      c.dispose();
      clock.advance(const Duration(seconds: 40));
      c = makeContainer();
      expect(c.read(sessionControllerProvider), isNull);
      await ctrl().resume(id);

      expect(flow().stage, SessionStage.measure);
      expect(flow().index, 0);
      expect(flow().resetAt!.isAtSameMomentAs(resetAt), isTrue);
      expect(flow().windAt, t0);
      final snap = flow().engine.atTime(flow().resetAt!, clock.now());
      expect(snap.elapsed, closeTo(40.0, 1e-6));
      expect(snap.stage, MeasureStage.firstFull);
    });

    test('after the photo window has passed it says so', () async {
      await ctrl().start(sampleSetup());
      final id = flow().id;
      await toMeasure();
      c.dispose();
      clock.advance(const Duration(minutes: 5));
      c = makeContainer();
      await ctrl().resume(id);
      final snap = flow().engine.atTime(flow().resetAt!, clock.now());
      expect(snap.stage, MeasureStage.windowPassed);
    });

    test('in the middle of the settle countdown', () async {
      await ctrl().start(sampleSetup());
      final id = flow().id;
      await ctrl().startWind();
      await ctrl().goToFirstPosition();
      await ctrl().placed();
      final end = flow().settleEndAt!;
      c.dispose();
      clock.advance(const Duration(seconds: 10));
      c = makeContainer();
      await ctrl().resume(id);
      expect(flow().stage, SessionStage.settle);
      expect(flow().settleEndAt!.isAtSameMomentAs(end), isTrue);
    });

    test('at the place stage of a later position', () async {
      await ctrl().start(sampleSetup());
      final id = flow().id;
      await toMeasure();
      clock.advance(const Duration(seconds: 59));
      await ctrl().takePhoto();
      await ctrl().saveValues();
      c.dispose();
      c = makeContainer();
      await ctrl().resume(id);
      expect(flow().stage, SessionStage.place);
      expect(flow().index, 1);
      expect(flow().position.code, 'DU');
      expect(flow().total, 3);
    });

    test('before the wind', () async {
      await ctrl().start(sampleSetup());
      final id = flow().id;
      c.dispose();
      c = makeContainer();
      await ctrl().resume(id);
      expect(flow().stage, SessionStage.wind);
      expect(flow().windAt, isNull);
    });
  });

  test('deleting a session removes its positions', () async {
    await ctrl().start(sampleSetup());
    final id = flow().id;
    await toMeasure();
    await ctrl().deleteSession(id);
    expect(c.read(sessionControllerProvider), isNull);
    expect(await db.select(db.sessions).get(), isEmpty);
    expect(await db.select(db.positionRecords).get(), isEmpty);
  });

  group('Clock app timer', () {
    test('Start sets a timer for the whole rest', () async {
      await ctrl().start(sampleSetup());
      await ctrl().startWind();
      expect(clockTimers.timers, [const Duration(minutes: 15)]);
      expect(c.read(reminderStatusProvider), contains('Clock timer started'));
    });

    test('it is dismissed when the rest is skipped, not when it ran out', () async {
      await ctrl().start(sampleSetup());
      await ctrl().startWind();
      clock.advance(const Duration(minutes: 2));
      await ctrl().goToFirstPosition();
      expect(clockTimers.dismissed, 1);

      await ctrl().start(sampleSetup());
      await ctrl().startWind();
      clock.advance(const Duration(minutes: 16));
      await ctrl().goToFirstPosition();
      expect(clockTimers.dismissed, 1);
    });

    test('it can be turned off in Settings', () async {
      c.read(settingsProvider.notifier).setClockTimer(false);
      await ctrl().start(sampleSetup());
      await ctrl().startWind();
      expect(clockTimers.timers, isEmpty);
      clock.advance(const Duration(minutes: 2));
      await ctrl().goToFirstPosition();
      expect(clockTimers.dismissed, 0);
    });
  });

  group('delay limits', () {
    Future<void> windAndWait(Duration afterRestEnds) async {
      await ctrl().start(sampleSetup());
      await ctrl().startWind();
      clock.advance(const Duration(minutes: 15) + afterRestEnds);
    }

    test('statusFor uses grace and expiry', () {
      const l = DelayLimits(graceS: 300, expireS: 900);
      expect(l.statusFor(-10), DelayStatus.ok);
      expect(l.statusFor(300), DelayStatus.ok);
      expect(l.statusFor(301), DelayStatus.late);
      expect(l.statusFor(900), DelayStatus.late);
      expect(l.statusFor(901), DelayStatus.expired);
    });

    test('limits are saved with the session and restored on resume', () async {
      final setup = SetupData(
        watchName: 'W',
        periodS: 12,
        settleS: 30,
        fullUpdatesN: 3,
        restMin: 15,
        positions: sampleSetup().positions,
        restLimits: const DelayLimits(graceS: 60, expireS: 600),
        placementLimits: const DelayLimits(graceS: 20, expireS: 90),
      );
      await ctrl().start(setup);
      final id = flow().id;
      final s = await session(id);
      expect([s.restGraceS, s.restExpireS, s.posGraceS, s.posExpireS],
          [60, 600, 20, 90]);
      ctrl().close();
      await ctrl().resume(id);
      expect(flow().setup.restLimits, const DelayLimits(graceS: 60, expireS: 600));
      expect(flow().setup.placementLimits, const DelayLimits(graceS: 20, expireS: 90));
    });

    test('on time: no flag, the reminder is scheduled then cancelled', () async {
      await ctrl().start(sampleSetup());
      await ctrl().startWind();
      expect(reminders.permissionAsked, 1);
      expect(reminders.scheduled, [t0.add(const Duration(minutes: 15))]);
      clock.advance(const Duration(minutes: 15));
      await ctrl().goToFirstPosition();
      expect(reminders.cancelled, 1);
      final s = await session(flow().id);
      expect(s.restStatus, 'ok');
      expect(s.invalid, isFalse);
      expect(s.restDelayS, 0);
      expect(s.placeShownAt, clock.now());
    });

    test('skipping the rest is not late', () async {
      await ctrl().start(sampleSetup());
      await ctrl().startWind();
      clock.advance(const Duration(minutes: 2));
      await ctrl().goToFirstPosition();
      final s = await session(flow().id);
      expect(s.restStatus, 'ok');
      expect(s.restDelayS, 0);
    });

    test('late but within expiry: flagged, not invalid', () async {
      await windAndWait(const Duration(minutes: 7));
      await ctrl().goToFirstPosition();
      final s = await session(flow().id);
      expect(s.restStatus, 'late');
      expect(s.restDelayS, 420);
      expect(s.invalid, isFalse);
      expect(flow().invalid, isFalse);
    });

    test('too late: kept as invalid, nothing is deleted', () async {
      await windAndWait(const Duration(minutes: 20));
      expect(flow().restDelayAt(clock.now()), 1200);
      await ctrl().goToFirstPosition();
      final s = await session(flow().id);
      expect(s.restStatus, 'expired');
      expect(s.invalid, isTrue);
      expect(s.invalidReason, isNotEmpty);
      expect(flow().invalid, isTrue);
      expect(flow().stage, SessionStage.place);
      // It stays invalid for the rest of the session and after a resume.
      final id = flow().id;
      ctrl().close();
      await ctrl().resume(id);
      expect(flow().invalid, isTrue);
    });

    test('start over winds again and clears the flags', () async {
      await windAndWait(const Duration(minutes: 20));
      final id = flow().id;
      await ctrl().restartWind();
      expect(flow().stage, SessionStage.wind);
      expect(flow().windAt, isNull);
      expect(reminders.cancelled, 1);
      var s = await session(id);
      expect(s.windAt, isNull);
      expect(s.invalid, isFalse);
      expect(s.restStatus, 'ok');

      await ctrl().startWind();
      expect(reminders.scheduled.length, 2);
      clock.advance(const Duration(minutes: 15));
      await ctrl().goToFirstPosition();
      s = await session(id);
      expect(s.invalid, isFalse);
      expect(s.restStatus, 'ok');
    });

    test('placement delay is stored per position', () async {
      await windAndWait(Duration.zero);
      await ctrl().goToFirstPosition();
      clock.advance(const Duration(seconds: 90));
      await ctrl().placed();
      var r = await record(flow().id, 0);
      expect(r.placeDelayS, 90);
      expect(r.delayStatus, 'ok');
      // Next position: shown after the photo; counted from that moment.
      clock.advance(const Duration(seconds: 30));
      await ctrl().endSettle();
      clock.advance(const Duration(seconds: 60));
      await ctrl().takePhoto();
      await ctrl().saveValues();
      final shown = clock.now();
      expect(flow().placeShownAt, shown);
      expect((await session(flow().id)).placeShownAt, shown);

      clock.advance(const Duration(seconds: 200));
      await ctrl().placed();
      r = await record(flow().id, 1);
      expect(r.placeDelayS, 200);
      expect(r.delayStatus, 'late');
    });

    test('a position placed too late is invalid, the session is not', () async {
      await windAndWait(Duration.zero);
      await ctrl().goToFirstPosition();
      clock.advance(const Duration(minutes: 10));
      await ctrl().placed();
      final r = await record(flow().id, 0);
      expect(r.delayStatus, 'expired');
      expect((await session(flow().id)).invalid, isFalse);
    });

    test('resume keeps the moment the position was shown', () async {
      await windAndWait(Duration.zero);
      await ctrl().goToFirstPosition();
      final shown = clock.now();
      final id = flow().id;
      ctrl().close();
      clock.advance(const Duration(minutes: 1));
      await ctrl().resume(id);
      expect(flow().stage, SessionStage.place);
      expect(flow().placeShownAt, shown);
    });

    test('deleting the session cancels the reminder', () async {
      await ctrl().start(sampleSetup());
      await ctrl().startWind();
      await ctrl().deleteSession(flow().id);
      expect(reminders.cancelled, 1);
    });
  });

  group('photos and values', () {
    String stamp(DateTime t) => hhmmss(t);

    Future<void> toMeasureAt() async {
      await ctrl().start(sampleSetup());
      await toMeasure();
    }

    test('a session can start with the mounting photo', () async {
      await ctrl().start(sampleSetup().copyWith());
      expect(flow().stage, SessionStage.wind);

      final setup = SetupData(
        watchName: 'W',
        periodS: 12,
        settleS: 30,
        fullUpdatesN: 3,
        restMin: 15,
        positions: sampleSetup().positions,
        mountPhoto: true,
      );
      await ctrl().start(setup);
      final id = flow().id;
      expect(flow().stage, SessionStage.mount);
      expect((await session(id)).stage, 'mount');

      final at = clock.now();
      await ctrl().setMountPhoto(CapturedPhoto(shutterAt: at, jpeg: tinyJpeg()));
      final name = '00_mount_${stamp(at)}_raw.jpg';
      expect(flow().mountPhotoFile, name);
      expect((await session(id)).mountPhotoFile, name);
      expect(photos.names(id), contains(name));

      // Retake: the new photo replaces the old one.
      clock.advance(const Duration(seconds: 5));
      final at2 = clock.now();
      await ctrl().setMountPhoto(CapturedPhoto(shutterAt: at2, jpeg: tinyJpeg()));
      final name2 = '00_mount_${stamp(at2)}_raw.jpg';
      expect(flow().mountPhotoFile, name2);
      expect(photos.names(id), contains(name2));
      expect(photos.names(id), isNot(contains(name)));

      // It resumes at the mounting photo, then goes on to winding.
      ctrl().close();
      await ctrl().resume(id);
      expect(flow().stage, SessionStage.mount);
      expect(flow().mountPhotoFile, name2);

      // Rotate, then continue: labeled and renamed, nothing else kept.
      await ctrl().rotateMountPhoto(3);
      final name3 = '00_mount_${stamp(at2)}_raw1.jpg';
      expect(flow().mountPhotoFile, name3);
      await ctrl().finishMount();
      final finalName = '00_mount_${stamp(at2)}.jpg';
      expect(flow().stage, SessionStage.wind);
      expect(flow().mountPhotoFile, finalName);
      expect((await session(id)).mountPhotoFile, finalName);
      expect((await session(id)).stage, 'wind');
      expect(photos.names(id), [finalName]);
      expect(photos.labels['00_mount_${stamp(at2)}'], startsWith('MOUNT · '));
    });

    test('the mounting photo can be skipped', () async {
      await ctrl().start(
        SetupData(
          watchName: 'W',
          periodS: 12,
          settleS: 30,
          fullUpdatesN: 3,
          restMin: 15,
          positions: sampleSetup().positions,
          mountPhoto: true,
        ),
      );
      await ctrl().finishMount();
      expect(flow().stage, SessionStage.wind);
      expect(flow().mountPhotoFile, isNull);
    });

    test('the picture is staged first, labeled and renamed when saved', () async {
      await toMeasureAt();
      final id = flow().id;
      final shutter = flow().resetAt!.add(const Duration(seconds: 59));
      clock.advance(const Duration(seconds: 61)); // the camera was slow
      await ctrl().takePhoto(
        photo: CapturedPhoto(shutterAt: shutter, jpeg: tinyJpeg()),
      );

      final base = '01_DD_${stamp(shutter)}';
      final r = await record(id, 0);
      expect(r.photoFile, '${base}_raw.jpg');
      expect(r.originalPhotoFile, isNull);
      expect(r.photoAt, shutter);
      expect(r.secondsSinceResetAtPhoto, closeTo(59.0, 1e-6));
      expect(r.photoInWindow, isTrue);
      expect(photos.names(id), ['${base}_raw.jpg']);
      expect(flow().stage, SessionStage.reading);
      expect(flow().reading.photoFile, '${base}_raw.jpg');
      expect(flow().reading.photoInWindow, isTrue);

      // Rotate it: a new staged file, still unlabeled.
      await ctrl().rotateReadingPhoto(1);
      expect(photos.rotations.single.$2, 1);
      expect(flow().reading.photoFile, '${base}_raw1.jpg');
      expect((await record(id, 0)).photoFile, '${base}_raw1.jpg');
      expect(photos.names(id), ['${base}_raw1.jpg']);
      expect(photos.labels, isEmpty);

      // Saving confirms it: labeled, renamed, nothing else kept.
      await ctrl().saveValues(rateSd: 1);
      expect((await record(id, 0)).photoFile, '$base.jpg');
      expect(photos.names(id), ['$base.jpg']);
      expect(photos.labels[base], 'DD · ${hhmmss(shutter, sep: ':')}');
    });

    test('with the label turned off the picture is kept without a label', () async {
      c.read(settingsProvider.notifier).setBurnLabel(false);
      await toMeasureAt();
      final id = flow().id;
      clock.advance(const Duration(seconds: 59));
      await ctrl().takePhoto(
        photo: CapturedPhoto(shutterAt: clock.now(), jpeg: tinyJpeg()),
      );
      await ctrl().saveValues();
      final r = await record(id, 0);
      expect(r.photoFile, isNotNull);
      expect(isPendingPhoto(r.photoFile), isFalse);
      expect(photos.names(id).length, 1);
      expect(photos.labels, isEmpty);
    });

    test('a photo outside the window is kept and flagged', () async {
      await toMeasureAt();
      final id = flow().id;
      clock.advance(const Duration(seconds: 20));
      await ctrl().takePhoto(
        photo: CapturedPhoto(shutterAt: clock.now(), jpeg: tinyJpeg()),
      );
      final r = await record(id, 0);
      expect(r.photoInWindow, isFalse);
      expect(r.photoFile, isNotNull);
      expect(flow().reading.photoInWindow, isFalse);
    });

    test('retaking replaces the picture and its timing, not the values', () async {
      await toMeasureAt();
      final id = flow().id;
      clock.advance(const Duration(seconds: 20));
      final first = clock.now();
      await ctrl().takePhoto(
        photo: CapturedPhoto(shutterAt: first, jpeg: tinyJpeg()),
      );
      final firstName = '01_DD_${stamp(first)}_raw.jpg';
      expect(photos.names(id), contains(firstName));

      clock.advance(const Duration(seconds: 40));
      final second = clock.now();
      await ctrl().takePhoto(
        photo: CapturedPhoto(shutterAt: second, jpeg: tinyJpeg()),
      );
      final secondName = '01_DD_${stamp(second)}_raw.jpg';
      expect(flow().stage, SessionStage.reading);
      expect(photos.names(id), contains(secondName));
      expect(photos.names(id), isNot(contains(firstName)));
      final r = await record(id, 0);
      expect(r.photoFile, secondName);
      expect(r.photoAt, second);
      expect(r.secondsSinceResetAtPhoto, closeTo(60.0, 1e-6));
      expect(r.photoInWindow, isTrue);
    });

    test('continuing without a photo does not replace a picture', () async {
      await toMeasureAt();
      clock.advance(const Duration(seconds: 59));
      await ctrl().takePhoto(
        photo: CapturedPhoto(shutterAt: clock.now(), jpeg: tinyJpeg()),
      );
      final file = flow().reading.photoFile;
      clock.advance(const Duration(seconds: 10));
      await ctrl().takePhoto(photo: CapturedPhoto(shutterAt: clock.now()));
      expect(flow().reading.photoFile, file);
    });

    test('values are saved, the session goes on and resumes', () async {
      await toMeasureAt();
      final id = flow().id;
      clock.advance(const Duration(seconds: 59));
      await ctrl().takePhoto(
        photo: CapturedPhoto(shutterAt: clock.now(), jpeg: tinyJpeg()),
      );

      // Closing the app on the values screen: it comes back there.
      ctrl().close();
      await ctrl().resume(id);
      expect(flow().stage, SessionStage.reading);
      expect(flow().reading.photoFile, isNotNull);
      expect(flow().reading.photoInWindow, isTrue);

      await ctrl().saveValues(
        rateSd: -2,
        amplitudeDeg: 263,
        beatErrorMs: 0.9,
        note: ' trace wavy ',
      );
      final r = await record(id, 0);
      expect(r.rateSd, -2);
      expect(r.amplitudeDeg, 263);
      expect(r.beatErrorMs, 0.9);
      expect(r.note, 'trace wavy');
      expect(flow().stage, SessionStage.place);
      expect(flow().index, 1);
      expect(flow().reading.photoFile, isNull);
    });

    test('values may be left empty', () async {
      await toMeasureAt();
      final id = flow().id;
      clock.advance(const Duration(seconds: 59));
      await ctrl().takePhoto();
      await ctrl().saveValues();
      final r = await record(id, 0);
      expect(r.rateSd, isNull);
      expect(r.amplitudeDeg, isNull);
      expect(r.beatErrorMs, isNull);
    });

    test('a new mounting photo during the session is kept with the position', () async {
      await ctrl().start(sampleSetup());
      final id = flow().id;
      await ctrl().startWind();
      await ctrl().goToFirstPosition();
      final at = clock.now();
      await ctrl().addRemountPhoto(CapturedPhoto(shutterAt: at, jpeg: tinyJpeg()));
      final rows = await db.select(db.extraPhotos).get();
      expect(rows.length, 1);
      expect(rows.single.kind, 'remount');
      expect(rows.single.positionIndex, 0);
      expect(rows.single.file, '00_mount_${stamp(at)}.jpg');
      expect(photos.names(id), contains(rows.single.file));
    });

    test('an extra photo of a position is stored', () async {
      await toMeasureAt();
      final id = flow().id;
      clock.advance(const Duration(seconds: 59));
      await ctrl().takePhoto();
      final at = clock.now();
      await ctrl().addExtraPhoto(CapturedPhoto(shutterAt: at, jpeg: tinyJpeg()));
      final rows = await db.select(db.extraPhotos).get();
      expect(rows.single.kind, 'extra');
      expect(rows.single.positionIndex, 0);
      expect(rows.single.file, '01_DD_${stamp(at)}_extra.jpg');
      expect(photos.names(id), contains(rows.single.file));
    });

    test('deleting a session deletes its photos', () async {
      await toMeasureAt();
      final id = flow().id;
      clock.advance(const Duration(seconds: 59));
      await ctrl().takePhoto(
        photo: CapturedPhoto(shutterAt: clock.now(), jpeg: tinyJpeg()),
      );
      expect(photos.names(id), isNotEmpty);
      await ctrl().deleteSession(id);
      expect(photos.deletedSessions, [id]);
      expect(photos.root.listSync().whereType<Directory>().where(
        (d) => d.path.endsWith('/$id'),
      ), isEmpty);
    });
  });
}
