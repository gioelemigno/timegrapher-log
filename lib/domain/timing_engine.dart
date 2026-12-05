/// Timing engine for one measurement (sections 2.2 and 5 of the brief).
///
/// Pure Dart, no Flutter. It is stateless: give it the number of seconds since
/// the Weishi reset and it says what the display shows, where the markers are,
/// when to beep and when the photo is valid. Because nothing is counted, a
/// restart (a new reset time) or a resume after the app was in the background
/// is just a new call with a new elapsed time.
library;

import 'dart:math' as math;

import 'refresh_table.dart';

/// What the Weishi display shows at a given moment.
enum MeasureStage {
  /// Shorter warm-up averages, noisier than the chosen period.
  warmUp,

  /// The first full-period average has just appeared.
  firstFull,

  /// A later full update, but not yet the one the user waits for.
  nextFull,

  /// The wanted full update is on screen; the photo cue is still ahead.
  lastFull,

  /// From the cue until the next refresh: take the photo now.
  takePhoto,

  /// The display has refreshed again: the photo window is over.
  windowPassed,
}

class RefreshMarker {
  const RefreshMarker({
    required this.index,
    required this.time,
    required this.full,
    required this.passed,
    required this.isNextAfterLast,
  });

  /// 1-based refresh number.
  final int index;

  /// Seconds after the reset.
  final double time;

  /// Full-period update (false for warm-up averages).
  final bool full;
  final bool passed;

  /// The refresh that ends the photo window (drawn dashed).
  final bool isNextAfterLast;
}

class TimingSnapshot {
  const TimingSnapshot({
    required this.elapsed,
    required this.stage,
    required this.markers,
    required this.fullUpdatesPassed,
    required this.firstFullTime,
    required this.latestFullTime,
    required this.tLast,
    required this.cueTime,
    required this.windowStart,
    required this.windowEnd,
    required this.barScale,
  });

  final double elapsed;
  final MeasureStage stage;
  final List<RefreshMarker> markers;

  /// Full updates that have appeared so far (can exceed N after the window).
  final int fullUpdatesPassed;

  /// Time of the first full update.
  final double firstFullTime;

  /// Time of the latest full update that has appeared, or null if none yet.
  final double? latestFullTime;
  final double tLast;
  final double cueTime;
  final double windowStart;
  final double windowEnd;
  final double barScale;

  bool get cueReached => elapsed >= cueTime;
  bool get windowPassed => elapsed > windowEnd;

  /// The display shows the wanted full update (from `t_last` to the next refresh).
  bool get inWindow => elapsed >= windowStart && elapsed <= windowEnd;
  double get secondsToCue => math.max(0, cueTime - elapsed);
  double get secondsToWindowEnd => math.max(0, windowEnd - elapsed);
}

class TimingEngine {
  TimingEngine({
    required this.periodS,
    required this.fullUpdatesN,
    RefreshTable table = const RefreshTable(),
  }) : profile = table.profileFor(periodS) {
    if (fullUpdatesN < 1) {
      throw ArgumentError.value(fullUpdatesN, 'fullUpdatesN', 'must be >= 1');
    }
  }

  /// Beep and vibrate this long after `t_last`.
  static const double cueDelayS = 4.0;

  /// The bar runs to the next refresh plus this much.
  static const double barTailS = 3.6;

  final int periodS;
  final int fullUpdatesN;
  final RefreshProfile profile;

  /// Refresh number of the N-th full update.
  int get lastFullIndex => profile.fullUpdateIndex(fullUpdatesN);

  /// `t_last`: time of the N-th full update.
  double get tLast => profile.refreshTime(lastFullIndex);

  /// Photo cue (beep and vibration): `t_last` + 4 s.
  double get cueTime => tLast + cueDelayS;

  /// The photo window runs from `t_last` to the next refresh.
  double get windowStart => tLast;
  double get windowEnd => profile.refreshTime(lastFullIndex + 1);
  double get barScale => windowEnd + barTailS;

  /// Seconds between a stored reset time and [now] (never negative).
  static double elapsedSeconds(DateTime resetAt, DateTime now) =>
      math.max(0, now.difference(resetAt).inMicroseconds / 1e6);

  TimingSnapshot at(double elapsed) {
    final markers = <RefreshMarker>[
      for (var k = 1; k <= lastFullIndex + 1; k++)
        RefreshMarker(
          index: k,
          time: profile.refreshTime(k),
          full: profile.isFull(k),
          passed: elapsed >= profile.refreshTime(k),
          isNextAfterLast: k == lastFullIndex + 1,
        ),
    ];

    // Count the full updates that have appeared (also past the window).
    var fullPassed = 0;
    double? latestFull;
    for (var k = profile.firstFull; k < profile.firstFull + 10000; k++) {
      final t = profile.refreshTime(k);
      if (t > elapsed) break;
      fullPassed++;
      latestFull = t;
    }

    final MeasureStage stage;
    if (elapsed > windowEnd) {
      stage = MeasureStage.windowPassed;
    } else if (elapsed >= cueTime) {
      stage = MeasureStage.takePhoto;
    } else if (elapsed >= tLast) {
      stage = MeasureStage.lastFull;
    } else if (fullPassed >= 2) {
      stage = MeasureStage.nextFull;
    } else if (fullPassed == 1) {
      stage = MeasureStage.firstFull;
    } else {
      stage = MeasureStage.warmUp;
    }

    return TimingSnapshot(
      elapsed: elapsed,
      stage: stage,
      markers: markers,
      fullUpdatesPassed: fullPassed,
      firstFullTime: profile.refreshTime(profile.firstFull),
      latestFullTime: latestFull,
      tLast: tLast,
      cueTime: cueTime,
      windowStart: windowStart,
      windowEnd: windowEnd,
      barScale: barScale,
    );
  }

  /// Convenience: snapshot for a stored reset time and the current time.
  TimingSnapshot atTime(DateTime resetAt, DateTime now) =>
      at(elapsedSeconds(resetAt, now));
}
