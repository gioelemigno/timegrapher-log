/// Weishi 1000 display refresh times after a reset (section 2.1 of the brief).
///
/// Pure Dart. The table is data: defaults live here, user edits are stored as
/// overrides (JSON) in the settings.
library;

/// Refresh times for one test period.
class RefreshProfile {
  const RefreshProfile({
    required this.periodS,
    required this.times,
    required this.step,
    required this.firstFull,
  });

  final int periodS;

  /// Measured refresh times in seconds after the reset, one per refresh.
  final List<double> times;

  /// Seconds between refreshes once past the end of [times].
  final double step;

  /// 1-based index of the first full update (window equals the test period).
  final int firstFull;

  /// Time of refresh number [k] (1-based), in seconds after the reset.
  double refreshTime(int k) {
    if (k < 1) throw ArgumentError.value(k, 'k', 'must be >= 1');
    if (times.isEmpty) throw StateError('Refresh profile has no times');
    if (k <= times.length) return times[k - 1];
    return times.last + step * (k - times.length);
  }

  /// True if refresh [k] is a full update (not a shorter warm-up average).
  bool isFull(int k) => k >= firstFull;

  /// Refresh index of the [n]-th full update (n >= 1).
  int fullUpdateIndex(int n) {
    if (n < 1) throw ArgumentError.value(n, 'n', 'must be >= 1');
    return firstFull + n - 1;
  }

  /// `t_last`: time of the [n]-th full update.
  double tLast(int n) => refreshTime(fullUpdateIndex(n));

  Map<String, dynamic> toJson() => {
    'period': periodS,
    'times': times,
    'step': step,
    'firstFull': firstFull,
  };

  factory RefreshProfile.fromJson(Map<String, dynamic> j) => RefreshProfile(
    periodS: (j['period'] as num).toInt(),
    times: [for (final t in j['times'] as List<dynamic>) (t as num).toDouble()],
    step: (j['step'] as num).toDouble(),
    firstFull: (j['firstFull'] as num).toInt(),
  );

  static const List<int> _baseWindows = [4, 4, 8, 12, 20, 30, 60];

  /// Fallback formula: windows = [4, 4, 8, 12, 20, 30, 60] cut at the period
  /// and then repeating the period; refresh k = sum of first k windows + 0.5 s x k.
  factory RefreshProfile.fromFormula(int periodS) {
    final lead = [
      for (final w in _baseWindows)
        if (w < periodS) w,
    ];
    final windows = [...lead, periodS];
    final times = <double>[];
    var sum = 0;
    for (var i = 0; i < windows.length; i++) {
      sum += windows[i];
      times.add(sum + 0.5 * (i + 1));
    }
    return RefreshProfile(
      periodS: periodS,
      times: times,
      step: periodS + 0.5,
      firstFull: lead.length + 1,
    );
  }
}

/// Measured data (default table). The 30 s row is inferred from the 60 s run
/// and is **to calibrate**.
final Map<int, RefreshProfile> defaultRefreshProfiles = {
  12: const RefreshProfile(
    periodS: 12,
    times: [4.7, 9.2, 17.6, 30.0, 42.4, 54.4],
    step: 12.2,
    firstFull: 4,
  ),
  20: const RefreshProfile(
    periodS: 20,
    times: [4.7, 9.2, 17.6, 30.0, 50.5, 70.8],
    step: 20.3,
    firstFull: 5,
  ),
  30: const RefreshProfile(
    periodS: 30,
    times: [4.7, 9.2, 17.6, 30.0, 50.3, 81.1],
    step: 30.5,
    firstFull: 6,
  ),
  60: const RefreshProfile(
    periodS: 60,
    times: [4.7, 9.2, 17.6, 30.0, 50.3, 81.1, 142.3],
    step: 60.7,
    firstFull: 7,
  ),
};

/// Test periods the Weishi 1000 offers, in seconds.
const List<int> weishiPeriods = [2, 4, 8, 12, 20, 30, 60];

/// The table the app uses: user overrides first, then measured defaults, then
/// the formula.
class RefreshTable {
  const RefreshTable({this.overrides = const {}});

  final Map<int, RefreshProfile> overrides;

  RefreshProfile profileFor(int periodS) =>
      overrides[periodS] ??
      defaultRefreshProfiles[periodS] ??
      RefreshProfile.fromFormula(periodS);

  /// Default "full updates to wait" per period (section 2.2). The values for
  /// 2, 4 and 8 s are placeholders (not specified in the brief).
  static int defaultFullUpdates(int periodS) => switch (periodS) {
    12 => 3,
    20 => 2,
    30 => 1,
    60 => 1,
    _ => 3,
  };
}
