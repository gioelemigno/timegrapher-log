import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timegrapher_log/app.dart';
import 'package:timegrapher_log/data/database.dart';
import 'package:timegrapher_log/data/settings.dart';
import 'package:timegrapher_log/domain/export_format.dart';
import 'package:timegrapher_log/domain/markdown_export.dart';
import 'package:timegrapher_log/services/export_service.dart';
import 'package:timegrapher_log/services/photo_service.dart';
import 'package:timegrapher_log/services/reminder_service.dart';

import 'helpers.dart';

class FakeSink implements ExportSink {
  final List<ExportFile> shared = [];
  final List<ExportFile> saved = [];
  bool saveResult = true;

  @override
  Future<void> share(ExportFile file, {String? subject}) async =>
      shared.add(file);

  @override
  Future<bool> save(ExportFile file) async {
    saved.add(file);
    return saveResult;
  }

  final List<ExportPlan> folders = [];

  @override
  Future<ExportFolder?> pickFolder() async =>
      const ExportFolder(uri: 'content://tree/x', label: 'Timegrapher');

  @override
  Future<String> saveToFolder(ExportPlan plan, ExportFolder folder) async {
    folders.add(plan);
    return plan.name;
  }
}

final _wind = DateTime.utc(2026, 11, 10, 10, 0, 0);

/// A finished session with two positions and a photo for each.
Future<int> seed(AppDatabase db, PhotoStore photos) async {
  final wid = await db
      .into(db.watches)
      .insert(WatchesCompanion.insert(name: 'Seiko 7S26', createdAt: _wind));
  final id = await db
      .into(db.sessions)
      .insert(
        SessionsCompanion.insert(
          watchId: Value(wid),
          watchName: const Value('Seiko 7S26, "serviced"'),
          beatRateBph: const Value(21600),
          liftAngleDeg: const Value(53),
          periodS: 12,
          settleS: 30,
          fullUpdatesN: 3,
          restMin: 15,
          positionsOrder: '[{"code":"DD"},{"code":"CH"}]',
          appVersion: '1.0.0',
          createdAt: _wind,
          windAt: Value(_wind),
          stage: const Value('finished'),
        ),
      );
  final p1 = await photos.save(
    jpeg: tinyJpeg(),
    sessionId: id,
    baseName: '01_DD_101800',
    tag: 't',
    code: 'DD',
    burn: true,
  );
  final p2 = await photos.save(
    jpeg: tinyJpeg(),
    sessionId: id,
    baseName: '02_CH_102500',
    tag: 't',
    code: 'CH',
    burn: false,
  );
  await db
      .into(db.positionRecords)
      .insert(
        PositionRecordsCompanion.insert(
          sessionId: id,
          positionIndex: 0,
          positionCode: 'DD',
          photoAt: Value(_wind.add(const Duration(minutes: 18, seconds: 30))),
          rateSd: const Value(-2),
          amplitudeDeg: const Value(263),
          beatErrorMs: const Value(0.9),
          photoFile: Value(p1.file),
          note: const Value('trace wavy, "noisy"'),
        ),
      );
  await db
      .into(db.positionRecords)
      .insert(
        PositionRecordsCompanion.insert(
          sessionId: id,
          positionIndex: 1,
          positionCode: 'CH',
          photoAt: Value(_wind.add(const Duration(minutes: 25))),
          rateSd: const Value(4.5),
          photoFile: Value(p2.file),
        ),
      );
  return id;
}

void main() {
  recheckBannerTest();
  late AppDatabase db;
  late FakePhotoStore photos;
  late int id;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    photos = FakePhotoStore();
    id = await seed(db, photos);
  });

  test('minutes since wind come from the photo time', () async {
    final b = (await loadBundle(db, id))!;
    expect(minutesSinceWind(b.session, b.positions[0]), closeTo(18.5, 1e-9));
    expect(minutesSinceWind(b.session, b.positions[1]), closeTo(25, 1e-9));
  });

  test('CSV has a header, one row per position and escapes cells', () async {
    final b = (await loadBundle(db, id))!;
    final csv = buildCsv(b);
    final lines = csv.trim().split('\r\n');
    expect(lines.length, 3);
    expect(lines.first, startsWith('session_id,reading,watch,'));
    expect(lines[1], contains('"Seiko 7S26, ""serviced"""'));
    expect(lines[1], contains('18.50'));
    expect(lines[1], contains('"trace wavy, ""noisy"""'));
    expect(lines[1], contains(',-2.0,263.0,0.9,'));
    expect(lines[2], contains(',4.5,,,'));
  });

  /// The reading after 24 h of the seeded session: one position, with a photo.
  Future<int> seedRecheck() async {
    final rid = await db
        .into(db.sessions)
        .insert(
          SessionsCompanion.insert(
            watchName: const Value('Seiko 7S26, "serviced"'),
            periodS: 12,
            settleS: 30,
            fullUpdatesN: 3,
            restMin: 15,
            positionsOrder: '[{"code":"DD"},{"code":"CH"}]',
            appVersion: '1.0.0',
            createdAt: _wind,
            windAt: Value(_wind),
            stage: const Value('finished'),
            kind: const Value('recheck'),
            linkedSessionId: Value(id),
          ),
        );
    final p = await photos.save(
      jpeg: tinyJpeg(),
      sessionId: rid,
      baseName: '01_DD_100500',
      tag: 't',
      code: 'DD',
      burn: false,
    );
    await db
        .into(db.positionRecords)
        .insert(
          PositionRecordsCompanion.insert(
            sessionId: rid,
            positionIndex: 0,
            positionCode: 'DD',
            photoAt: Value(_wind.add(const Duration(hours: 24, minutes: 5))),
            rateSd: const Value(6),
            photoFile: Value(p.file),
          ),
        );
    return rid;
  }

  test('the 24 h reading joins the CSV, the JSON and the ZIP', () async {
    final rid = await seedRecheck();
    final b = (await loadBundle(db, id))!;
    expect(b.recheck?.id, rid);
    expect(b.recheckPositions, hasLength(1));
    final csv = buildCsv(b);
    final lines = csv.trim().split('\r\n');
    expect(lines.length, 4);
    expect(lines.where((l) => l.startsWith('$id,initial,')), hasLength(2));
    expect(lines.where((l) => l.startsWith('$id,24h,')), hasLength(1));
    expect(
      b.photoEntries.where((e) => e.zipName.startsWith('photos/24h/')),
      hasLength(1),
    );
    expect(buildJson(b), contains('recheck24h'));
  });

  test('Markdown: tables, links to media, 24 h reading and the ZIP', () async {
    await seedRecheck();
    // A long comment goes in full under the photo.
    await (db.update(db.positionRecords)..where(
          (t) => t.sessionId.equals(id) & t.positionIndex.equals(1),
        ))
        .write(PositionRecordsCompanion(note: Value('${'long ' * 20}end')));
    final b = (await loadBundle(db, id))!;
    final md = buildMarkdown(b);
    final text = md.markdown;

    expect(md.folder, matches(RegExp(r'^\d{4}-\d\d-\d\d_\d{4}_Seiko_7S26_serviced$')));
    for (final h in [
      '# Seiko 7S26',
      '## Watch',
      '## Weishi settings',
      '## Session',
      '## Readings',
      '### 24 h reading',
      '## Photos',
      '### 1 DD',
      '### 2 CH',
    ]) {
      expect(text, contains(h));
    }
    expect(text, contains('| Test period | 12 s |'));
    expect(text, contains('| Beat rate | 21600 bph |'));
    expect(text, contains('| [DD](#1-dd) | 00:18:30 | −2 | 263 | 0.9 |'));
    expect(text, contains('| [CH](#2-ch) | 00:25:00 | +4.5 |'));
    expect(text, contains('(full text below)'));
    expect(text, contains('Comment: ${'long ' * 20}end'));
    expect(text, contains('| [DD](#1-dd) | 24:05:00 | +6 |'));

    // Every link points to a media entry, and nothing else is listed.
    final links = RegExp(r'\]\(media/([^)]+)\)')
        .allMatches(text)
        .map((m) => m.group(1)!)
        .toList();
    expect(links, md.media.map((m) => m.name).toList());
    expect(
      links,
      containsAll(['01_DD.jpg', '02_CH.jpg', '01_DD_24h.jpg']),
    );
    expect(links.toSet().length, links.length);

    // The ZIP holds summary.md and media/.
    final tmp = Directory.systemTemp.createTempSync('md_');
    final svc = ExportService(photos: photos, tempDir: () async => tmp);
    final f = await svc.zip(
      await svc.plan(b, ExportKind.markdown),
      sessionId: id,
    );
    expect(f.name, '${md.folder}.zip');
    final names = ZipDecoder()
        .decodeBytes(File(f.path).readAsBytesSync())
        .files
        .map((e) => e.name)
        .toList();
    expect(names, contains('${md.folder}/summary.md'));
    expect(names, contains('${md.folder}/media/01_DD.jpg'));
    expect(names, contains('${md.folder}/media/01_DD_24h.jpg'));
  });

  test('JSON carries every position and the limits', () async {
    final b = (await loadBundle(db, id))!;
    final j = jsonDecode(buildJson(b)) as Map<String, dynamic>;
    expect(j['format'], 'timegrapher-log/1');
    expect((j['positions'] as List).length, 2);
    expect((j['positions'] as List).first['rateSecPerDay'], -2.0);
    expect(j['session']['limits']['restGraceS'], 300);
  });

  test('file names are safe', () async {
    final b = (await loadBundle(db, id))!;
    expect(exportBaseName(b.session), matches(r'^Seiko_7S26_serviced_\d{8}_\d{4}$'));
  });

  test('plans: folder or ZIP, with the same content', () async {
    final b = (await loadBundle(db, id))!;
    final tmp = Directory.systemTemp.createTempSync('exp_');
    final svc = ExportService(photos: photos, tempDir: () async => tmp);
    final md = buildMarkdown(b);

    Future<List<String>> zipNames(ExportKind k) async {
      final plan = await svc.plan(b, k);
      final f = await svc.zip(plan, sessionId: id);
      expect(f.mime, 'application/zip');
      final z = ZipDecoder().decodeBytes(File(f.path).readAsBytesSync());
      return [for (final e in z) e.name]..sort();
    }

    final photosPlan = await svc.plan(b, ExportKind.photos);
    expect(photosPlan.flat, isFalse);
    expect(photosPlan.name, '${md.folder}_photos');
    expect(await zipNames(ExportKind.photos), [
      '${md.folder}_photos/media/01_DD.jpg',
      '${md.folder}_photos/media/02_CH.jpg',
    ]);

    final all = await zipNames(ExportKind.all);
    expect(all, contains('${md.folder}/summary.md'));
    expect(all.where((n) => n.endsWith('.csv')), hasLength(1));
    expect(all.where((n) => n.endsWith('.json')), hasLength(1));
    expect(all.where((n) => n.contains('/media/')), hasLength(2));
    final allPlan = await svc.plan(b, ExportKind.all);
    expect(
      allPlan.folderPreview(),
      startsWith('${md.folder}/\n├ summary.md\n├ media/\n'),
    );

    // A CSV or JSON has no folder: the file itself, or a ZIP with the file.
    final csvPlan = await svc.plan(b, ExportKind.csv);
    expect(csvPlan.flat, isTrue);
    expect(csvPlan.folderPreview(), endsWith('.csv'));
    final csv = await svc.singleFile(csvPlan, sessionId: id);
    expect(csv.name, endsWith('.csv'));
    expect(File(csv.path).readAsStringSync(), buildCsv(b));
    final csvZip = await zipNames(ExportKind.csv);
    expect(csvZip, [csv.name]);
    expect((await svc.plan(b, ExportKind.json)).entries.single.mime,
        'application/json');
  });

  testWidgets('the summary lists the positions; export goes to the sink', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final sink = FakeSink();
    final tmp = Directory.systemTemp.createTempSync('exp_');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          photoStoreProvider.overrideWithValue(photos),
          exportSinkProvider.overrideWithValue(sink),
          exportServiceProvider.overrideWithValue(
            ExportService(photos: photos, tempDir: () async => tmp),
          ),
        ],
        child: const TimegrapherApp(),
      ),
    );
    Future<void> go() async {
      for (var i = 0; i < 3; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)),
        );
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    // File work needs many turns of the real event loop.
    Future<void> many() async {
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await go();
    // The finished session is in the history; tapping it opens the summary.
    await tester.tap(find.byKey(const ValueKey('watch-1')));
    await go();
    expect(find.textContaining('Done'), findsOneWidget);
    await tester.tap(find.byKey(ValueKey('session-$id')));
    await go();
    expect(find.byKey(const ValueKey('row-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('row-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('time-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('time-1')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const ValueKey('time-0'))).data, '00:18:30');
    expect(tester.widget<Text>(find.byKey(const ValueKey('time-1'))).data, '00:25:00');
    expect(find.text('POS'), findsNothing);
    expect(find.text('-2'), findsOneWidget);
    expect(find.text('263'), findsOneWidget);
    expect(find.text('+4.5'), findsOneWidget);
    // The comment text is not shown here, only a mark that there is one.
    expect(find.textContaining('trace wavy'), findsNothing);
    expect(find.byKey(const ValueKey('has-comment-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('has-comment-1')), findsNothing);

    // Share the CSV.
    await tester.tap(find.byKey(const ValueKey('share')));
    await go();
    await tester.tap(find.byKey(const ValueKey('export-csv')));
    await many();
    expect(sink.shared.length, 1);
    expect(sink.shared.single.name, endsWith('.csv'));

    // Save everything as one ZIP.
    await tester.tap(find.byKey(const ValueKey('save-folder')));
    await go();
    await tester.tap(find.byKey(const ValueKey('export-all')));
    await many();
    await tester.tap(find.byKey(const ValueKey('how-zip')));
    await many();
    expect(sink.saved.single.name, endsWith('.zip'));
    expect(find.textContaining('Saved '), findsOneWidget);

    // Save the Markdown as a folder: first the folder is chosen.
    await tester.tap(find.byKey(const ValueKey('save-folder')));
    await go();
    await tester.tap(find.byKey(const ValueKey('export-markdown')));
    await many();
    await tester.tap(find.byKey(const ValueKey('how-folder')));
    await go();
    expect(find.text('No folder chosen yet'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('folder-save')));
    await go();
    expect(find.text('Timegrapher'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('folder-save')));
    await many();
    expect(sink.folders.single.entries.first.path, 'summary.md');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('in Timegrapher'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a row opens its details; values, comment and the session '
      'comment can be edited from a long press', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          photoStoreProvider.overrideWithValue(photos),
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

    Future<PositionRecord> rec(int index) => (db.select(db.positionRecords)
          ..where((t) => t.sessionId.equals(id) & t.positionIndex.equals(index)))
        .getSingle();

    await go();
    await tester.tap(find.byKey(const ValueKey('watch-1')));
    await go();
    await tester.tap(find.byKey(ValueKey('session-$id')));
    await go();

    // Session comment: empty, hold, edit, done.
    expect(find.textContaining('No comment yet'), findsOneWidget);
    await tester.longPress(find.textContaining('No comment yet'));
    await go();
    expect(find.text('Edit comment'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('edit-option')));
    await go();
    await tester.enterText(
      find.byKey(const ValueKey('edit-text')),
      'Rate drifts with the position: check the hairspring',
    );
    await tester.tap(find.byKey(const ValueKey('edit-done')));
    await go();
    expect(find.textContaining('Rate drifts'), findsOneWidget);
    final s = await (db.select(db.sessions)..where((t) => t.id.equals(id))).getSingle();
    expect(s.diagnosis, 'Rate drifts with the position: check the hairspring');

    // Open the first row: measurements, comment, photo.
    await tester.tap(find.byKey(const ValueKey('row-0')));
    await go();
    expect(find.text('Dial down'), findsOneWidget);
    expect(find.text('+-2'), findsNothing);
    expect(find.text('-2'), findsOneWidget);
    expect(find.text('263'), findsOneWidget);
    expect(find.textContaining('trace wavy'), findsOneWidget);
    expect(find.byKey(const ValueKey('detail-photo')), findsOneWidget);

    // Edit the measurements.
    await tester.longPress(find.text('263'));
    await go();
    expect(find.text('Edit measurements'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('edit-option')));
    await go();
    await tester.enterText(find.byKey(const ValueKey('edit-rate')), '+7,5');
    await tester.enterText(find.byKey(const ValueKey('edit-amp')), '270');
    await tester.tap(find.byKey(const ValueKey('edit-done')));
    await go();
    final r = await rec(0);
    expect(r.rateSd, 7.5);
    expect(r.amplitudeDeg, 270);
    expect(r.beatErrorMs, 0.9); // untouched
    expect(find.text('+7.5'), findsOneWidget);

    // Edit the comment, then cancel a second edit.
    await tester.longPress(find.textContaining('trace wavy'));
    await go();
    await tester.tap(find.byKey(const ValueKey('edit-option')));
    await go();
    await tester.enterText(find.byKey(const ValueKey('edit-text')), 'clean trace');
    await tester.tap(find.byKey(const ValueKey('edit-done')));
    await go();
    expect((await rec(0)).note, 'clean trace');
    await tester.longPress(find.text('clean trace'));
    await go();
    await tester.tap(find.byKey(const ValueKey('edit-option')));
    await go();
    await tester.enterText(find.byKey(const ValueKey('edit-text')), 'discarded');
    await tester.tap(find.byKey(const ValueKey('edit-cancel')));
    await go();
    expect((await rec(0)).note, 'clean trace');

    // Back on the summary the new value shows, and the export carries it.
    await tester.pageBack();
    await go();
    expect(find.text('+7.5'), findsOneWidget);
    final csv = buildCsv((await loadBundle(db, id))!);
    expect(csv, contains('Rate drifts with the position'));
    expect(csv, contains('7.5'));

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(seconds: 1));
  });
}

/// The summary of a finished session offers the 24 h reading.
void recheckBannerTest() {
  testWidgets('the summary offers the 24 h reading and starts it', (
    tester,
  ) async {
    final db = (await tester.runAsync(() async {
      final d = AppDatabase(NativeDatabase.memory());
      return d;
    }))!;
    final photos = FakePhotoStore();
    final sid = (await tester.runAsync(() => seed(db, photos)))!;
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPrefsProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          photoStoreProvider.overrideWithValue(photos),
          reminderServiceProvider.overrideWithValue(FakeReminderService()),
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
    await tester.tap(find.byKey(const ValueKey('watch-1')));
    await go();
    await tester.tap(find.byKey(ValueKey('session-$sid')));
    await go();
    expect(find.byKey(const ValueKey('recheck-banner')), findsOneWidget);
    expect(find.text('Start the 24 h reading'), findsOneWidget);
    expect(find.byKey(const ValueKey('row24-0')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('start-recheck')));
    await go();
    expect(find.text('Placed'), findsOneWidget);
    final kids = (await tester.runAsync(
      () => (db.select(db.sessions)..where((t) => t.kind.equals('recheck')))
          .get(),
    ))!;
    expect(kids, hasLength(1));
    expect(kids.single.linkedSessionId, sid);

    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  });
}
