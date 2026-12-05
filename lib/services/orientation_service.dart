import 'dart:async';

import 'package:sensors_plus/sensors_plus.dart';

import 'photo_service.dart';

/// Follows how the phone is held, from the accelerometer, even though the app
/// itself is locked to portrait. Needs no permission.
class OrientationTracker {
  StreamSubscription<AccelerometerEvent>? _sub;
  double _x = 0, _y = 9.8, _z = 0;
  bool _seen = false;
  int _turns = 1;

  /// Quarter turns of the phone counter-clockwise from portrait (see
  /// [quarterTurnsFromGravity]). Until the phone has been held clearly in one
  /// way, or when it lies flat, the last clear way counts; with no reading at
  /// all the answer is landscape (the usual way to shoot the Weishi display).
  int get quarterTurns => _turns;

  void start() {
    _sub ??= accelerometerEventStream(
      samplingPeriod: SensorInterval.uiInterval,
    ).listen(
      (e) => feed(e.x, e.y, e.z),
      onError: (_) {},
      cancelOnError: false,
    );
  }

  /// One accelerometer reading, smoothed so that a shake does not flip it.
  void feed(double x, double y, double z) {
    if (!_seen) {
      _x = x;
      _y = y;
      _z = z;
      _seen = true;
    } else {
      const a = 0.35;
      _x += a * (x - _x);
      _y += a * (y - _y);
      _z += a * (z - _z);
    }
    final t = quarterTurnsFromGravity(_x, _y, _z);
    if (t != null) _turns = t;
  }

  void stop() {
    unawaited(_sub?.cancel());
    _sub = null;
  }
}
