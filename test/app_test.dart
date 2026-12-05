import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timegrapher_log/app.dart';
import 'package:timegrapher_log/data/database.dart';
import 'package:timegrapher_log/data/settings.dart';
import 'package:timegrapher_log/domain/positions.dart';
import 'package:timegrapher_log/theme/app_theme.dart';
import 'package:timegrapher_log/ui/position_icon.dart';

Future<SharedPreferences> _pumpApp(
  WidgetTester tester, {
  Map<String, Object> stored = const {},
  // Tall by default so that the whole position list is built.
  Size size = const Size(800, 2200),
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        sessionsProvider.overrideWith((ref) => Stream.value(const <Session>[])),
        watchesProvider.overrideWith((ref) => Stream.value(const <Watch>[])),
        watchesAnyProvider.overrideWith((ref) => Stream.value(const <Watch>[])),
      ],
      child: const TimegrapherApp(),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home shows the empty state and opens Settings', (tester) async {
    await _pumpApp(tester);
    expect(find.text('No watches yet'), findsOneWidget);
    expect(find.text('Add a watch'), findsOneWidget);

    await _openSettings(tester);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('DD · DU · CD · CU · CL · CR'), findsOneWidget);
  });

  testWidgets('changing the period updates the derived seconds', (
    tester,
  ) async {
    final prefs = await _pumpApp(tester);
    await _openSettings(tester);

    expect(find.text('After the Weishi reset · ≈ 54 s now'), findsOneWidget);

    await tester.tap(find.text('Test period'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20 s'));
    await tester.pumpAndSettle();

    // 20 s resets "full updates to wait" to 2, so t_last is 70.8 s.
    expect(find.text('After the Weishi reset · ≈ 71 s now'), findsOneWidget);
    expect(prefs.getInt('periodS'), 20);
    expect(prefs.getInt('fullUpdatesN'), 2);
  });

  testWidgets('theme switch is applied and stored', (tester) async {
    final prefs = await _pumpApp(tester);
    await _openSettings(tester);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);
    expect(prefs.getString('themeMode'), 'light');
  });

  testWidgets('settings are restored from storage', (tester) async {
    await _pumpApp(tester, stored: {'periodS': 60, 'fullUpdatesN': 1});
    await _openSettings(tester);
    expect(find.text('60 s'), findsOneWidget);
    expect(find.text('After the Weishi reset · ≈ 142 s now'), findsOneWidget);
  });

  testWidgets('sequence editor: a preset and a switch change the sequence', (
    tester,
  ) async {
    final prefs = await _pumpApp(tester);
    await _openSettings(tester);

    await tester.tap(find.text('Position sequence'));
    await tester.pumpAndSettle();

    ChoiceChip chip(String label) =>
        tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label));
    expect(chip('Standard 6').selected, isTrue);

    // Switch CR (the last row) off: that is the COSC 5 preset.
    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();
    expect(chip('COSC 5').selected, isTrue);
    expect(chip('Standard 6').selected, isFalse);

    // Pick "3 positions".
    await tester.tap(find.text('3 positions'));
    await tester.pumpAndSettle();
    expect(chip('3 positions').selected, isTrue);

    await tester.tap(find.text('Save sequence'));
    await tester.pumpAndSettle();

    expect(find.text('DD · DU · CD'), findsOneWidget);
    final stored = decodeSequence(prefs.getString('sequence'));
    expect(
      [
        for (final e in stored)
          if (e.enabled) e.code,
      ],
      ['DD', 'DU', 'CD'],
    );
  });

  testWidgets('sequence editor: Save is disabled with nothing enabled', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openSettings(tester);
    await tester.tap(find.text('Position sequence'));
    await tester.pumpAndSettle();

    for (final s in tester.widgetList<Switch>(find.byType(Switch)).toList()) {
      expect(s.value, isTrue);
    }
    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byType(Switch).at(i));
      await tester.pumpAndSettle();
    }
    expect(find.text('Turn on at least one position.'), findsOneWidget);
    final save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save sequence'),
    );
    expect(save.onPressed, isNull);
  });

  testWidgets('sequence editor: add and remove a custom position', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openSettings(tester);
    await tester.tap(find.text('Position sequence'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Add position (e.g. 45° dial up)'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Name'),
      '45° dial up',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Short code'), '45u');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('45° dial up'), findsOneWidget);
    expect(find.text('45U · custom'), findsOneWidget);
    // A custom position shows its code as the icon.
    expect(find.byType(PositionBadge), findsOneWidget);
    expect(find.text('45U'), findsOneWidget);

    // A used code is refused.
    await tester.tap(find.text('+ Add position (e.g. 45° dial up)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Other');
    await tester.enterText(find.widgetWithText(TextField, 'Short code'), 'dd');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('The code DD is already used.'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Hold the custom row and delete it.
    await tester.longPress(find.text('45° dial up'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete position'));
    await tester.pumpAndSettle();
    expect(find.text('45° dial up'), findsNothing);
  });

  testWidgets('sequence editor: hold to delete a position, Undo restores it', (
    tester,
  ) async {
    final prefs = await _pumpApp(tester);
    await _openSettings(tester);
    await tester.tap(find.text('Position sequence'));
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Dial up'));
    await tester.pumpAndSettle();
    expect(find.text('Dial up (DU)'), findsOneWidget);
    await tester.tap(find.text('Delete position'));
    await tester.pumpAndSettle();

    expect(find.text('Dial up'), findsNothing);
    expect(find.text('Dial up deleted'), findsOneWidget);
    expect(find.byType(Switch), findsNWidgets(5));

    // Undo puts it back in the same place.
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Dial up'), findsOneWidget);
    expect(find.byType(Switch), findsNWidgets(6));

    // Delete again and save: the sequence has five positions.
    await tester.longPress(find.text('Dial up'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete position'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save sequence'));
    await tester.pumpAndSettle();

    final stored = decodeSequence(prefs.getString('sequence'));
    expect([for (final e in stored) e.code], ['DD', 'CD', 'CU', 'CL', 'CR']);
  });

  for (final scale in [1.0, 1.5]) {
    testWidgets('phone width (360 dp) does not overflow at ${scale}x text', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        size: const Size(360, 800),
        textScale: scale,
        stored: {
          // A long custom name must wrap, not overflow.
          'sequence': encodeSequence([
            ...defaultSequence,
            const SeqEntry(
              code: '45U',
              customName: 'Forty-five degrees dial up, crown right',
            ),
          ]),
        },
      );
      expect(tester.takeException(), isNull);

      await _openSettings(tester);
      expect(tester.takeException(), isNull);
      // Scroll to the bottom so the theme row is built too.
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, 2000));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Position sequence'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the delete message goes away by itself', (tester) async {
    await _pumpApp(tester);
    await _openSettings(tester);
    await tester.tap(find.text('Position sequence'));
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Dial up'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete position'));
    await tester.pumpAndSettle();
    expect(find.text('Dial up deleted'), findsOneWidget);

    // Not dismissed by hand: it must leave on its own, even with an Undo action.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Dial up deleted'), findsNothing);
  });

  testWidgets('the delete message does not follow you to another screen', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openSettings(tester);
    await tester.tap(find.text('Position sequence'));
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Dial up'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete position'));
    await tester.pumpAndSettle();
    expect(find.text('Dial up deleted'), findsOneWidget);

    // Leave with the back button, without waiting.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Position sequence'), findsOneWidget); // the Settings row
    expect(find.text('Dial up deleted'), findsNothing);
  });

  testWidgets('position icons draw in dark and light, custom ones as a badge', (
    tester,
  ) async {
    for (final brightness in [Brightness.dark, Brightness.light]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(brightness),
          home: Scaffold(
            body: Wrap(
              children: [
                for (final code in defaultOrder)
                  PositionIcon(code: code, size: 96),
                const PositionBadge(code: '45U', size: 96),
                const PositionBadge(code: 'ABCD', size: 48),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(PositionIcon), findsNWidgets(6));
      expect(find.byType(PositionBadge), findsNWidgets(2));
      expect(find.text('45U'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Settings shows and edits the delay limits', (tester) async {
    final prefs = await _pumpApp(tester);
    await _openSettings(tester);

    expect(find.text('Rest overrun: flagged late after'), findsOneWidget);
    expect(find.text('5 min'), findsOneWidget);
    expect(find.text('15 min'), findsWidgets);
    expect(find.text('Placing a position: flagged late after'), findsOneWidget);
    expect(find.text('120 s'), findsOneWidget);
    expect(find.text('300 s'), findsOneWidget);

    await tester.tap(find.text('Placing a position: invalid after'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Increase'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(prefs.getInt('placeExpireS'), 310);
    expect(prefs.getInt('placeGraceS'), 120);
  });
}
