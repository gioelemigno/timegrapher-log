import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timegrapher_log/app.dart';
import 'package:timegrapher_log/data/database.dart';
import 'package:timegrapher_log/data/settings.dart';
import 'package:timegrapher_log/services/photo_service.dart';
import 'package:timegrapher_log/services/reminder_service.dart';

import 'helpers.dart';

void main() {
  testWidgets('settings: Weishi beat rate and lift angle', (tester) async {
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = (await tester.runAsync(
      () async => AppDatabase(NativeDatabase.memory()),
    ))!;
    final reminders = FakeReminderService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          reminderServiceProvider.overrideWithValue(reminders),
        ],
        child: const TimegrapherApp(),
      ),
    );
    Future<void> go() async {
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    await go();
    await tester.tap(find.byTooltip('Settings'));
    await go();
    expect(find.text('WEISHI'), findsOneWidget);
    expect(find.text('Voice (position names)'), findsNothing);
    expect(find.text('Auto'), findsOneWidget);
    expect(find.text('52°'), findsOneWidget);

    // A number for the beat rate.
    await tester.tap(find.text('Beat rate'));
    await go();
    await tester.tap(find.byKey(const ValueKey('beat-number')));
    await go();
    await tester.enterText(find.byKey(const ValueKey('beat-text')), '19800');
    await go();
    await tester.tap(find.byKey(const ValueKey('beat-save')));
    await go();
    expect(find.text('19800 bph'), findsOneWidget);
    expect(prefs.getInt('beatRateBph'), 19800);

    // Back to Auto.
    await tester.tap(find.text('Beat rate'));
    await go();
    await tester.tap(find.byKey(const ValueKey('beat-auto')));
    await go();
    await tester.tap(find.byKey(const ValueKey('beat-save')));
    await go();
    expect(find.text('Auto'), findsOneWidget);
    expect(prefs.getInt('beatRateBph'), isNull);

    // The lift angle accepts a decimal.
    await tester.tap(find.text('Lift angle'));
    await go();
    await tester.enterText(find.byKey(const ValueKey('lift-text')), '49.5');
    await go();
    await tester.tap(find.byKey(const ValueKey('lift-save')));
    await go();
    expect(find.text('49.5°'), findsOneWidget);
    expect(prefs.getDouble('liftAngleDeg'), 49.5);

    // The 24 h reminder can be tried: it is set 10 s from now.
    await tester.scrollUntilVisible(
      find.text('Test the 24 h reminder'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Test the 24 h reminder'));
    await go();
    expect(reminders.rechecks.keys, [0]);
    expect(
      reminders.rechecks[0]!.difference(DateTime.now()).inSeconds,
      inInclusiveRange(5, 11),
    );
    expect(find.textContaining('It appears in 10 s'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  });

  testWidgets('setup: skip positions, lift angle warning, values saved', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'beatRateBph': 21600});
    final prefs = await SharedPreferences.getInstance();
    final db = (await tester.runAsync(() async {
      final d = AppDatabase(NativeDatabase.memory());
      await d
          .into(d.watches)
          .insert(
            WatchesCompanion.insert(
              name: 'ST3600',
              liftAngleDeg: const Value(44),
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
          photoStoreProvider.overrideWithValue(FakePhotoStore()),
          reminderServiceProvider.overrideWithValue(FakeReminderService()),
        ],
        child: const TimegrapherApp(),
      ),
    );
    Future<void> go() async {
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    await go();
    await tester.tap(find.byKey(const ValueKey('watch-1')));
    await go();
    await tester.tap(find.byKey(const ValueKey('new-session')));
    await go();

    // The watch data is not asked here; the Weishi has its own settings.
    expect(find.text('Beat rate (bph)'), findsNothing);
    expect(find.text('21600'), findsOneWidget); // beat rate from Settings
    expect(find.text('6 of 6 positions in this session. The list comes from '
        'Settings; the change applies only here.'), findsOneWidget);

    // Lift angle: Settings has 52, the watch 44.
    expect(find.byKey(const ValueKey('lift-warning')), findsOneWidget);

    // Skip the second and the fifth position.
    await tester.tap(find.byKey(const ValueKey('pos-1')));
    await tester.tap(find.byKey(const ValueKey('pos-4')));
    await go();
    expect(find.textContaining('4 of 6 positions'), findsOneWidget);
    expect(find.text('2 CD'), findsOneWidget); // renumbered

    await tester.ensureVisible(find.byKey(const ValueKey('use-watch-lift')));
    await tester.tap(find.byKey(const ValueKey('use-watch-lift')));
    await go();
    expect(find.byKey(const ValueKey('lift-warning')), findsNothing);

    // Auto beat rate for this session only.
    await tester.tap(find.byKey(const ValueKey('beat-auto')));
    await go();
    await tester.tap(find.byKey(const ValueKey('setup-continue')));
    await go();

    final s = (await tester.runAsync(() => db.select(db.sessions).getSingle()))!;
    expect(s.liftAngleDeg, 44);
    expect(s.beatRateBph, isNull);
    expect(s.watchId, 1);
    expect(s.positionsOrder, isNot(contains('"DU"')));
    expect(s.positionsOrder, contains('"DD"'));
    // Settings are untouched: the next session starts from them again.
    expect(prefs.getInt('beatRateBph'), 21600);
    expect(prefs.getDouble('liftAngleDeg') ?? 52, 52);

    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  });
}
