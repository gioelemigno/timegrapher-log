import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

/// What happened when a reminder was scheduled.
class ReminderResult {
  const ReminderResult(this.ok, this.detail);

  final bool ok;

  /// Short text for the user: "exact", or the reason it did not work.
  final String detail;
}

/// A notification that fires even when the app is closed or the screen is
/// off: used when the rest after winding is over.
abstract class ReminderService {
  /// Asks for the notification permission (once; harmless if already given).
  Future<void> requestPermission();

  /// Shows a notification at [at]. Replaces a reminder already scheduled.
  Future<ReminderResult> scheduleRestEnd(
    DateTime at, {
    required String body,
    String title = 'Rest done',
  });

  Future<void> cancelRestEnd();

  /// The reminder for the 24 h reading of a session (one per session).
  Future<ReminderResult> scheduleRecheck(
    int sessionId,
    DateTime at, {
    required String body,
  });

  Future<void> cancelRecheck(int sessionId);
}

/// Does nothing: tests, and platforms without notifications.
class NoReminderService implements ReminderService {
  const NoReminderService();

  @override
  Future<void> requestPermission() async {}

  @override
  Future<ReminderResult> scheduleRestEnd(
    DateTime at, {
    required String body,
    String title = 'Rest done',
  }) async => const ReminderResult(true, 'off');

  @override
  Future<void> cancelRestEnd() async {}

  @override
  Future<ReminderResult> scheduleRecheck(
    int sessionId,
    DateTime at, {
    required String body,
  }) async => const ReminderResult(true, 'off');

  @override
  Future<void> cancelRecheck(int sessionId) async {}
}

/// Android implementation with the system alarm (works in Doze).
class DeviceReminderService implements ReminderService {
  DeviceReminderService();

  static const _id = 1;
  static const _recheckBase = 1000;
  static const _channelId = 'rest_end';

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _init() => _ready ??= _plugin
      .initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      )
      .then((_) {});

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> requestPermission() async {
    try {
      await _init();
      await _android?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Notification permission failed: $e');
    }
  }

  Future<ReminderResult> _schedule(
    int id,
    DateTime at, {
    required String body,
    required String title,
    required String channelId,
    required String channelName,
    required String channelDescription,
  }) async {
    try {
      await _init();
      final enabled = await _android?.areNotificationsEnabled() ?? true;
      if (!enabled) {
        return const ReminderResult(
          false,
          'notifications are turned off for this app in the phone settings',
        );
      }
      final when = tz.TZDateTime.from(at, tz.UTC);
      if (!when.isAfter(tz.TZDateTime.now(tz.UTC))) {
        return const ReminderResult(false, 'that time has already passed');
      }
      final exact = await _android?.canScheduleExactNotifications() ?? false;
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: when,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: channelDescription,
            importance: Importance.max,
            priority: Priority.max,
            category: AndroidNotificationCategory.alarm,
            visibility: NotificationVisibility.public,
            audioAttributesUsage: AudioAttributesUsage.alarm,
          ),
        ),
        // An "alarm clock" alarm is the most reliable: the phone treats it
        // like the clock app's alarm (works in Doze and battery saving).
        androidScheduleMode: exact
            ? AndroidScheduleMode.alarmClock
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
      final pending = await _plugin.pendingNotificationRequests();
      final found = pending.any((n) => n.id == id);
      if (!found) {
        return const ReminderResult(
          false,
          'the phone did not keep the alarm',
        );
      }
      return ReminderResult(true, exact ? 'alarm clock' : 'approximate alarm');
    } catch (e) {
      debugPrint('Could not schedule the reminder: $e');
      return ReminderResult(false, '$e');
    }
  }

  @override
  Future<ReminderResult> scheduleRestEnd(
    DateTime at, {
    required String body,
    String title = 'Rest done',
  }) => _schedule(
    _id,
    at,
    body: body,
    title: title,
    channelId: _channelId,
    channelName: 'Rest after winding',
    channelDescription: 'Tells you when the rest after winding is over',
  );

  @override
  Future<ReminderResult> scheduleRecheck(
    int sessionId,
    DateTime at, {
    required String body,
  }) => _schedule(
    _recheckBase + sessionId,
    at,
    body: body,
    title: '24 h reading',
    channelId: 'recheck',
    channelName: '24 h reading',
    channelDescription: 'Tells you when the 24 h reading of a session is due',
  );

  @override
  Future<void> cancelRecheck(int sessionId) async {
    try {
      await _init();
      await _plugin.cancel(id: _recheckBase + sessionId);
    } catch (e) {
      debugPrint('Could not cancel the reminder: $e');
    }
  }

  @override
  Future<void> cancelRestEnd() async {
    try {
      await _init();
      await _plugin.cancel(id: _id);
    } catch (e) {
      debugPrint('Could not cancel the reminder: $e');
    }
  }
}

/// Text shown on the wind screen: whether the reminder was set.
class ReminderStatus extends Notifier<String?> {
  @override
  String? build() => null;

  // A plain setter: the notifier is the state holder.
  void set(String? v) => state = v;
}

final reminderStatusProvider =
    NotifierProvider<ReminderStatus, String?>(ReminderStatus.new);

final reminderServiceProvider = Provider<ReminderService>(
  (ref) => DeviceReminderService(),
);
