/// How late something is compared with when it was due.
enum DelayStatus {
  /// On time, or late by no more than the grace period.
  ok,

  /// Later than the grace period: kept, but flagged.
  late,

  /// Later than the expiry limit: the reading is marked invalid.
  expired;

  static DelayStatus fromName(String? name) => DelayStatus.values.firstWhere(
    (e) => e.name == name,
    orElse: () => DelayStatus.ok,
  );
}

/// Two limits for one kind of delay, in seconds.
class DelayLimits {
  const DelayLimits({required this.graceS, required this.expireS})
    : assert(graceS >= 0),
      assert(expireS >= graceS);

  /// Up to this late is still fine (shown, not flagged).
  final int graceS;

  /// More than this late is invalid.
  final int expireS;

  /// After the rest that follows winding: 5 min grace, 15 min expiry.
  static const rest = DelayLimits(graceS: 300, expireS: 900);

  /// From showing a position to pressing "Placed": 2 min and 5 min.
  static const placement = DelayLimits(graceS: 120, expireS: 300);

  DelayStatus statusFor(double delayS) {
    if (delayS > expireS) return DelayStatus.expired;
    if (delayS > graceS) return DelayStatus.late;
    return DelayStatus.ok;
  }

  /// The same grace with an expiry that is never below it.
  DelayLimits copyWith({int? graceS, int? expireS}) {
    final g = graceS ?? this.graceS;
    final e = expireS ?? this.expireS;
    return DelayLimits(graceS: g, expireS: e < g ? g : e);
  }

  @override
  bool operator ==(Object other) =>
      other is DelayLimits &&
      other.graceS == graceS &&
      other.expireS == expireS;

  @override
  int get hashCode => Object.hash(graceS, expireS);
}
