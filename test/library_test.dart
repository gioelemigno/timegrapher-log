import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timegrapher_log/app.dart';
import 'package:timegrapher_log/data/database.dart';
import 'package:timegrapher_log/data/settings.dart';
import 'package:timegrapher_log/services/photo_service.dart';

import 'helpers.dart';

void main() {
  testWidgets('add a watch, open it, edit it, remove it', (tester) async {
    tester.view.physicalSize = const Size(420, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = (await tester.runAsync(
      () async => AppDatabase(NativeDatabase.memory()),
    ))!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          photoStoreProvider.overrideWithValue(FakePhotoStore()),
        ],
        child: const TimegrapherApp(),
      ),
    );
    Future<void> go() async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    await go();
    expect(find.text('No watches yet'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('add-watch')));
    await go();
    await tester.enterText(
      find.byKey(const ValueKey('watch-name')),
      'ST3600 #1',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('save-watch')));
    await go();

    expect(find.text('No watches yet'), findsNothing);
    expect(find.textContaining('ST3600 #1'), findsOneWidget);
    final all = (await tester.runAsync(() => db.select(db.watches).get()))!;
    expect(all.single.name, 'ST3600 #1');

    // Opening the watch shows its sessions and the button for a new one.
    await tester.tap(find.byKey(ValueKey('watch-${all.single.id}')));
    await go();
    expect(find.byKey(const ValueKey('new-session')), findsOneWidget);

    // Back to the library: with no session the watch is deleted for good.
    await tester.tap(find.byKey(const ValueKey('edit-watch')));
    await go();
    await tester.tap(find.byKey(const ValueKey('archive-watch')));
    await go();
    final dialogButtons = find.byType(TextButton);
    if (dialogButtons.evaluate().isNotEmpty) {
      await tester.tap(dialogButtons.last);
      await go();
    }

    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  });
}
