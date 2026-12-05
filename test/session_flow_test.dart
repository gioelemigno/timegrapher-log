import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timegrapher_log/app.dart';
import 'package:timegrapher_log/data/database.dart';
import 'package:timegrapher_log/data/session_controller.dart';
import 'package:timegrapher_log/data/settings.dart';
import 'package:timegrapher_log/services/cue_service.dart';
import 'package:timegrapher_log/services/photo_service.dart';
import 'package:timegrapher_log/ui/camera_screen.dart';
import 'package:timegrapher_log/services/clock_timer_service.dart';
import 'package:timegrapher_log/services/reminder_service.dart';

import 'helpers.dart';

/// Stands in for the camera: a shutter button that returns a tiny picture.
class _FakeCameraPage extends ConsumerWidget {
  const _FakeCameraPage(this.request);

  final CameraRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: Column(
      children: [
        Text('Camera: ${request.title}'),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(
            CapturedPhoto(
              shutterAt: ref.read(clockProvider).now(),
              jpeg: tinyJpeg(),
            ),
          ),
          child: const Text('Shutter'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close camera'),
        ),
      ],
    ),
  );
}

void main() {
  testWidgets('beep file is a valid WAV', (tester) async {
    final wav = buildBeepWav();
    expect(utf8.decode(wav.sublist(0, 4)), 'RIFF');
    expect(utf8.decode(wav.sublist(8, 12)), 'WAVE');
    expect(wav.length, greaterThan(1000));
  });

  testWidgets('session flow: setup, wind, place, settle, measure, cue, photo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final clock = FakeClock(DateTime(2026, 11, 10, 10));
    final cue = FakeCueService();
    final photos = FakePhotoStore();
    final db = (await tester.runAsync(() async {
      final d = AppDatabase(NativeDatabase.memory());
      await d
          .into(d.watches)
          .insert(
            WatchesCompanion.insert(
              name: 'Test watch',
              createdAt: DateTime(2026, 11, 1),
            ),
          );
      return d;
    }))!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
          cueServiceProvider.overrideWithValue(cue),
          reminderServiceProvider.overrideWithValue(FakeReminderService()),
          clockTimerServiceProvider.overrideWithValue(FakeClockTimerService()),
          photoStoreProvider.overrideWithValue(photos),
          cameraPageBuilderProvider.overrideWithValue(_FakeCameraPage.new),
        ],
        child: const TimegrapherApp(),
      ),
    );

    // Database writes need real time; the 200 ms ticker never "settles".
    Future<void> go() async {
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    Future<void> tick(Duration d) async {
      clock.advance(d);
      await tester.pump(d);
      await go();
    }

    await go();
    await tester.tap(find.byKey(const ValueKey('watch-1')));
    await go();
    await tester.tap(find.byKey(const ValueKey('new-session')));
    await go();
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await go();

    // Mounting photo: take it, see it, go on.
    expect(find.text('Mounting photo'), findsOneWidget);
    await tester.tap(find.text('Take photo'));
    await go();
    expect(find.text('Camera: Mounting photo'), findsOneWidget);
    await tester.tap(find.text('Shutter'));
    await go();
    expect(find.text('Retake'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await go();

    // Wind
    expect(find.text('Wind the watch'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await go();
    expect(find.textContaining('Since wind'), findsOneWidget);
    await tester.tap(find.text('Skip rest, go to first position'));
    await go();
    // Place
    expect(find.text('Position 1 of 6'), findsOneWidget);
    await tester.tap(find.text('Placed'));
    await go();
    // Settle: wait out the 30 s
    expect(find.text('Skip'), findsOneWidget);
    await tick(const Duration(seconds: 31));
    await tick(const Duration(milliseconds: 300));

    // The measurement starts by itself, with a cue to press reset.
    expect(find.text('Reset done'), findsNothing);
    expect(find.textContaining('Press reset on the Weishi now'), findsOneWidget);
    expect(cue.cues.length, 1);
    // Measure: cue at tLast + 4 s
    expect(find.text('Skip to photo'), findsOneWidget);
    await tick(const Duration(seconds: 10));
    expect(cue.cues.length, 1); // still only the "reset now" cue
    await tick(const Duration(seconds: 49)); // 59 s after reset
    await tick(const Duration(milliseconds: 300));
    expect(cue.cues.length, 2); // the photo cue
    expect(find.text('Take photo'), findsOneWidget);

    await tester.tap(find.text('Take photo'));
    await go();
    expect(find.textContaining('Camera: '), findsOneWidget);
    await tester.tap(find.text('Shutter'));
    await go();

    // Photo and values.
    expect(find.textContaining(': reading'), findsOneWidget);
    expect(find.text('Retake photo'), findsOneWidget);
    // The picture is still to be confirmed: Rotate buttons are there.
    expect(find.byKey(const ValueKey('rotate-right')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('rate')), '-2');
    await tester.enterText(find.byKey(const ValueKey('amplitude')), '263');
    await tester.enterText(find.byKey(const ValueKey('beat-error')), '0,9');
    await tester.enterText(find.byKey(const ValueKey('note')), 'trace wavy');
    await tester.tap(find.textContaining('Save · next:'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await go();
    expect(find.text('Position 2 of 6'), findsOneWidget);
    expect(photos.labels.keys.any((k) => k.startsWith('01_DD_')), isTrue);

    // A new mounting photo during the session.
    await tester.tap(find.text('Remounted? Take a new photo'));
    await go();
    await tester.tap(find.text('Shutter'));
    await go();
    // The picture is checked before it is used (Retake goes back).
    expect(find.byKey(const ValueKey('use-photo')), findsOneWidget);
    expect(find.byKey(const ValueKey('rotate-left')), findsOneWidget);
    await tester.tap(find.text('Retake'));
    await go();
    expect(find.text('Camera: Mounting photo'), findsOneWidget);
    await tester.tap(find.text('Shutter'));
    await go();
    await tester.tap(find.byKey(const ValueKey('use-photo')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await go();
    expect(find.text('New mounting photo saved.'), findsOneWidget);

    // Leaving the session offers a confirmation.
    await tester.tap(find.byTooltip('Leave session'));
    await go();
    expect(find.text('Leave the session?'), findsOneWidget);
    await tester.tap(find.text('Leave'));
    await go();
    expect(find.text('Resume'), findsOneWidget);
    expect(find.textContaining('position 2 of 6'), findsOneWidget);

    // Resume from home.
    await tester.tap(find.text('Resume'));
    await go();
    expect(find.text('Position 2 of 6'), findsOneWidget);
    expect(cue.awake, contains(true));

    // Dispose everything so that no timer is left pending.
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('late rest is flagged, a very late one can be started over or '
      'kept as invalid, and a slow placement shows a banner', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({'mountingPhoto': false});
    final prefs = await SharedPreferences.getInstance();
    final clock = FakeClock(DateTime(2026, 11, 10, 10));
    final reminders = FakeReminderService();
    final photos = FakePhotoStore();
    final db = (await tester.runAsync(() async {
      final d = AppDatabase(NativeDatabase.memory());
      await d
          .into(d.watches)
          .insert(
            WatchesCompanion.insert(
              name: 'Test watch',
              createdAt: DateTime(2026, 11, 1),
            ),
          );
      return d;
    }))!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
          cueServiceProvider.overrideWithValue(FakeCueService()),
          reminderServiceProvider.overrideWithValue(reminders),
          clockTimerServiceProvider.overrideWithValue(FakeClockTimerService()),
          photoStoreProvider.overrideWithValue(photos),
          cameraPageBuilderProvider.overrideWithValue(_FakeCameraPage.new),
        ],
        child: const TimegrapherApp(),
      ),
    );

    Future<void> go() async {
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    Future<void> tick(Duration d) async {
      clock.advance(d);
      await tester.pump(d);
      await go();
    }

    await go();
    await tester.tap(find.byKey(const ValueKey('watch-1')));
    await go();
    await tester.tap(find.byKey(const ValueKey('new-session')));
    await go();
    await tester.tap(find.text('Continue'));
    await go();
    await tester.tap(find.text('Start'));
    await go();
    expect(reminders.scheduled.length, 1);
    expect(find.textContaining('Reminder set for'), findsOneWidget);

    // Rest is 15 min; 3 min after the end it is only a visible delay.
    await tick(const Duration(minutes: 18));
    expect(find.text('Rest done'), findsOneWidget);
    expect(find.byKey(const ValueKey('rest-late')), findsOneWidget);
    expect(find.text('This will be flagged as late.'), findsNothing);

    // 7 min late: flagged.
    await tick(const Duration(minutes: 4));
    expect(find.text('This will be flagged as late.'), findsOneWidget);
    expect(find.text('First position'), findsOneWidget);

    // 20 min late: expired, two choices.
    await tick(const Duration(minutes: 13));
    expect(find.text('Start over (wind again)'), findsOneWidget);
    expect(find.text('Keep as invalid'), findsOneWidget);
    expect(find.text('First position'), findsNothing);

    // Start over: back to the Start button, the reminder cancelled.
    await tester.tap(find.text('Start over (wind again)'));
    await go();
    expect(find.text('Start'), findsOneWidget);
    expect(reminders.cancelled, 1);

    // Wind again and be 20 min late: keep as invalid.
    await tester.tap(find.text('Start'));
    await go();
    expect(reminders.scheduled.length, 2);
    await tick(const Duration(minutes: 35));
    await tester.tap(find.text('Keep as invalid'));
    await go();
    expect(find.text('Position 1 of 6'), findsOneWidget);
    expect(find.byKey(const ValueKey('place-delay')), findsNothing);

    // Slow placement: 3 min flagged, 6 min invalid.
    await tick(const Duration(minutes: 3));
    expect(find.byKey(const ValueKey('place-delay')), findsOneWidget);
    expect(find.textContaining('flagged as late'), findsOneWidget);
    await tick(const Duration(minutes: 3));
    expect(find.textContaining('marked invalid'), findsOneWidget);

    // The home screen tags the session as invalid.
    await tester.tap(find.byTooltip('Leave session'));
    await go();
    await tester.tap(find.text('Leave'));
    await go();
    expect(find.textContaining('Invalid'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(seconds: 1));
  });
}
