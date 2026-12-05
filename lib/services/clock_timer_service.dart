import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'reminder_service.dart';

/// Starts a timer in the phone's own Clock app, which shows its countdown in
/// the status bar and rings at the end (also with Do Not Disturb on).
abstract class ClockTimerService {
  Future<ReminderResult> setTimer(Duration length, {required String label});

  /// Best effort: not every Clock app can dismiss a timer from outside.
  Future<void> dismissTimer();
}

class NoClockTimerService implements ClockTimerService {
  const NoClockTimerService();

  @override
  Future<ReminderResult> setTimer(Duration length, {required String label}) async =>
      const ReminderResult(true, 'off');

  @override
  Future<void> dismissTimer() async {}
}

class DeviceClockTimerService implements ClockTimerService {
  static const _channel = MethodChannel('timegrapher_log/clock_timer');

  @override
  Future<ReminderResult> setTimer(Duration length, {required String label}) async {
    final seconds = length.inSeconds;
    if (seconds < 1) return const ReminderResult(false, 'no time to count');
    try {
      await _channel.invokeMethod<String>('setTimer', {
        'seconds': seconds > 86400 ? 86400 : seconds,
        'label': label,
      });
      return const ReminderResult(true, 'timer started in the Clock app');
    } on PlatformException catch (e) {
      return ReminderResult(false, e.message ?? e.code);
    } on MissingPluginException {
      return const ReminderResult(false, 'not available here');
    } catch (e) {
      debugPrint('Clock timer failed: $e');
      return ReminderResult(false, '$e');
    }
  }

  @override
  Future<void> dismissTimer() async {
    try {
      await _channel.invokeMethod<String>('dismissTimer');
    } catch (e) {
      debugPrint('Could not dismiss the Clock timer: $e');
    }
  }
}

final clockTimerServiceProvider = Provider<ClockTimerService>(
  (ref) => DeviceClockTimerService(),
);
