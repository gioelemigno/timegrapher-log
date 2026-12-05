import 'package:flutter_test/flutter_test.dart';
import 'package:timegrapher_log/domain/refresh_table.dart';
import 'package:timegrapher_log/domain/timing_engine.dart';

void main() {
  group('N=3 at 12 s (the default)', () {
    final e = TimingEngine(periodS: 12, fullUpdatesN: 3);

    test('t_last, cue, photo window and bar scale', () {
      expect(e.tLast, closeTo(54.4, 1e-9));
      expect(e.cueTime, closeTo(58.4, 1e-9)); // t_last + 4 s
      expect(e.windowStart, closeTo(54.4, 1e-9));
      expect(e.windowEnd, closeTo(66.6, 1e-9)); // the next refresh
      expect(e.barScale, closeTo(70.2, 1e-9)); // next refresh + 3.6 s
    });

    test('markers: three warm-up (grey), three full (green), one dashed', () {
      final s = e.at(0);
      expect(s.markers.map((m) => m.time).toList(), [
        4.7, 9.2, 17.6, 30.0, 42.4, 54.4, closeTo(66.6, 1e-9), //
      ]);
      expect(s.markers.map((m) => m.full).toList(), [
        false, false, false, true, true, true, true, //
      ]);
      expect(s.markers.where((m) => m.isNextAfterLast), hasLength(1));
      expect(s.markers.last.isNextAfterLast, isTrue);
      expect(s.markers.every((m) => !m.passed), isTrue);
    });

    test('markers turn from outlined to filled as time passes', () {
      final s = e.at(38);
      expect(s.markers.map((m) => m.passed).toList(), [
        true, true, true, true, false, false, false, //
      ]);
    });

    test('what the display shows, step by step', () {
      MeasureStage at(double t) => e.at(t).stage;
      expect(at(0), MeasureStage.warmUp);
      expect(at(12), MeasureStage.warmUp);
      expect(at(29.9), MeasureStage.warmUp);
      expect(at(30.0), MeasureStage.firstFull);
      expect(at(38), MeasureStage.firstFull);
      expect(at(42.4), MeasureStage.nextFull);
      expect(at(54.3), MeasureStage.nextFull);
      expect(at(54.4), MeasureStage.lastFull);
      expect(at(58.3), MeasureStage.lastFull);
      expect(at(58.4), MeasureStage.takePhoto);
      expect(at(66.6), MeasureStage.takePhoto);
      expect(at(66.7), MeasureStage.windowPassed);
    });

    test('full updates passed and the latest one', () {
      expect(e.at(20).fullUpdatesPassed, 0);
      expect(e.at(20).latestFullTime, isNull);
      expect(e.at(31).fullUpdatesPassed, 1);
      expect(e.at(31).latestFullTime, 30.0);
      expect(e.at(59).fullUpdatesPassed, 3);
      expect(e.at(59).latestFullTime, 54.4);
      expect(e.at(70).fullUpdatesPassed, 4); // the display refreshed again
    });

    test('photo window flags', () {
      expect(e.at(54.3).inWindow, isFalse);
      expect(e.at(54.4).inWindow, isTrue);
      expect(e.at(66.6).inWindow, isTrue);
      expect(e.at(66.7).inWindow, isFalse);
      expect(e.at(58.3).cueReached, isFalse);
      expect(e.at(58.4).cueReached, isTrue);
      expect(e.at(70).windowPassed, isTrue);
    });

    test('seconds to the cue and to the end of the window', () {
      expect(e.at(50).secondsToCue, closeTo(8.4, 1e-9));
      expect(e.at(60).secondsToCue, 0);
      expect(e.at(60).secondsToWindowEnd, closeTo(6.6, 1e-9));
    });
  });

  group('N=2 at 20 s', () {
    final e = TimingEngine(periodS: 20, fullUpdatesN: 2);

    test('t_last, cue and window', () {
      expect(e.tLast, closeTo(70.8, 1e-9)); // full updates start at the 5th
      expect(e.cueTime, closeTo(74.8, 1e-9));
      expect(e.windowEnd, closeTo(91.1, 1e-9)); // 70.8 + 20.3
      expect(e.barScale, closeTo(94.7, 1e-9));
    });

    test('warm-up markers are the first four, full ones follow', () {
      final s = e.at(0);
      expect(s.markers.map((m) => m.full).toList(), [
        false, false, false, false, true, true, true, //
      ]);
      expect(s.firstFullTime, closeTo(50.5, 1e-9));
    });

    test('the stage at the key moments', () {
      expect(e.at(49).stage, MeasureStage.warmUp);
      expect(e.at(50.5).stage, MeasureStage.firstFull);
      expect(e.at(70.8).stage, MeasureStage.lastFull);
      expect(e.at(75).stage, MeasureStage.takePhoto);
      expect(e.at(92).stage, MeasureStage.windowPassed);
    });
  });

  group('N=1 at 60 s', () {
    final e = TimingEngine(periodS: 60, fullUpdatesN: 1);

    test('t_last, cue and window', () {
      expect(e.tLast, closeTo(142.3, 1e-9)); // full updates start at the 7th
      expect(e.cueTime, closeTo(146.3, 1e-9));
      expect(e.windowEnd, closeTo(203.0, 1e-9));
    });

    test('with N=1 the first full update is also the last', () {
      expect(e.at(141).stage, MeasureStage.warmUp);
      // No separate "first full" stage: the cue is next.
      expect(e.at(142.3).stage, MeasureStage.lastFull);
      expect(e.at(146.3).stage, MeasureStage.takePhoto);
      expect(e.at(204).stage, MeasureStage.windowPassed);
    });

    test('markers: six warm-up, the full one, the dashed next one', () {
      final s = e.at(0);
      expect(s.markers, hasLength(8));
      expect(s.markers.where((m) => m.full), hasLength(2));
      expect(s.markers[6].full, isTrue);
      expect(s.markers[6].isNextAfterLast, isFalse);
      expect(s.markers[7].isNextAfterLast, isTrue);
    });
  });

  test('N=1 at 30 s uses the inferred row (to calibrate)', () {
    final e = TimingEngine(periodS: 30, fullUpdatesN: 1);
    expect(e.tLast, closeTo(81.1, 1e-9));
    expect(e.windowEnd, closeTo(111.6, 1e-9));
  });

  test('periods without a measured row fall back to the formula', () {
    final e = TimingEngine(periodS: 8, fullUpdatesN: 1);
    expect(e.tLast, closeTo(17.5, 1e-9)); // 4 + 4 + 8 plus 3 x 0.5
    expect(e.at(0).markers.where((m) => !m.full), hasLength(2));
  });

  test('an edited table is used', () {
    const edited = RefreshTable(
      overrides: {
        12: RefreshProfile(
          periodS: 12,
          times: [5.0, 10.0, 20.0, 31.0, 43.0, 55.0],
          step: 12.0,
          firstFull: 4,
        ),
      },
    );
    final e = TimingEngine(periodS: 12, fullUpdatesN: 3, table: edited);
    expect(e.tLast, closeTo(55.0, 1e-9));
    expect(e.windowEnd, closeTo(67.0, 1e-9));
  });

  test('N below 1 is rejected', () {
    expect(
      () => TimingEngine(periodS: 12, fullUpdatesN: 0),
      throwsArgumentError,
    );
  });

  group('time comes from stored timestamps', () {
    final e = TimingEngine(periodS: 12, fullUpdatesN: 3);
    final resetAt = DateTime.utc(2026, 11, 13, 8, 42, 0);

    test('elapsed seconds, with fractions', () {
      final now = resetAt.add(const Duration(seconds: 38, milliseconds: 500));
      expect(TimingEngine.elapsedSeconds(resetAt, now), closeTo(38.5, 1e-9));
    });

    test('Restart: a new reset time starts the count again', () {
      final firstReset = resetAt;
      final now = resetAt.add(const Duration(seconds: 45));
      expect(e.atTime(firstReset, now).stage, MeasureStage.nextFull);

      // The user resets the Weishi again at 45 s: t0 moves to "now".
      final secondReset = now;
      expect(e.atTime(secondReset, now).stage, MeasureStage.warmUp);
      expect(e.atTime(secondReset, now).elapsed, 0);
      final later = now.add(const Duration(seconds: 59));
      expect(e.atTime(secondReset, later).stage, MeasureStage.takePhoto);
    });

    test('Resume after the app was in the background: nothing was counted', () {
      // The app saw nothing between 5 s and 59 s.
      expect(
        e.atTime(resetAt, resetAt.add(const Duration(seconds: 5))).stage,
        MeasureStage.warmUp,
      );
      final back = resetAt.add(const Duration(seconds: 59));
      final s = e.atTime(resetAt, back);
      expect(s.stage, MeasureStage.takePhoto);
      expect(s.fullUpdatesPassed, 3);
      expect(s.inWindow, isTrue);
    });

    test('Resume after the window has passed says so', () {
      final back = resetAt.add(const Duration(minutes: 5));
      final s = e.atTime(resetAt, back);
      expect(s.stage, MeasureStage.windowPassed);
      expect(s.windowPassed, isTrue);
      expect(s.inWindow, isFalse);
    });

    test('a clock set back does not give a negative time', () {
      final before = resetAt.subtract(const Duration(seconds: 3));
      expect(TimingEngine.elapsedSeconds(resetAt, before), 0);
      expect(e.atTime(resetAt, before).stage, MeasureStage.warmUp);
    });
  });
}
