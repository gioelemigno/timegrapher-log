import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();

  test('the scheduled notification receivers are declared', () {
    // Without them the alarm is set but the notification is never shown.
    expect(
      manifest,
      contains('flutterlocalnotifications.ScheduledNotificationReceiver'),
    );
    expect(
      manifest,
      contains('flutterlocalnotifications.ScheduledNotificationBootReceiver'),
    );
    expect(manifest, contains('android.permission.POST_NOTIFICATIONS'));
    expect(manifest, contains('android.permission.CAMERA'));
    expect(manifest, contains('android.permission.USE_EXACT_ALARM'));
    expect(manifest, contains('com.android.alarm.permission.SET_ALARM'));
    expect(manifest, contains('android.intent.action.SET_TIMER'));
  });

  test('the app never asks for the internet', () {
    expect(manifest, isNot(contains('android.permission.INTERNET')));
    expect(manifest, contains('RECORD_AUDIO" tools:node="remove"'));
  });
}
