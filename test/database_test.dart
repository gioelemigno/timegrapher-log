import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timegrapher_log/data/database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> insertSession({int? linkedTo}) => db
      .into(db.sessions)
      .insert(
        SessionsCompanion.insert(
          periodS: 12,
          settleS: 30,
          fullUpdatesN: 3,
          restMin: 15,
          positionsOrder: '["DD","DU"]',
          appVersion: '1.0.0',
          createdAt: DateTime.utc(2026, 11, 13, 8, 30, 15, 250),
          watchName: const Value('Seiko 7S26'),
          linkedSessionId: Value(linkedTo),
        ),
      );

  test('a session round-trips with millisecond precision', () async {
    final id = await insertSession();
    final s = await (db.select(
      db.sessions,
    )..where((t) => t.id.equals(id))).getSingle();
    expect(s.watchName, 'Seiko 7S26');
    expect(s.stage, 'setup');
    expect(s.currentIndex, 0);
    expect(s.demagnetized, isFalse);
    expect(s.windAt, isNull);
    expect(s.createdAt.toUtc(), DateTime.utc(2026, 11, 13, 8, 30, 15, 250));
  });

  test('position records are stored per session and index', () async {
    final id = await insertSession();
    await db
        .into(db.positionRecords)
        .insert(
          PositionRecordsCompanion.insert(
            sessionId: id,
            positionIndex: 0,
            positionCode: 'DD',
            rateSd: const Value(-2.0),
            amplitudeDeg: const Value(263.0),
            beatErrorMs: const Value(0.9),
            photoInWindow: const Value(true),
          ),
        );
    final rows = await db.select(db.positionRecords).get();
    expect(rows, hasLength(1));
    expect(rows.single.rateSd, -2.0);
    expect(rows.single.note, '');

    // The same index twice in one session is refused.
    expect(
      () => db
          .into(db.positionRecords)
          .insert(
            PositionRecordsCompanion.insert(
              sessionId: id,
              positionIndex: 0,
              positionCode: 'DU',
            ),
          ),
      throwsA(isA<Exception>()),
    );
  });

  test('deleting a session deletes its positions', () async {
    final id = await insertSession();
    for (var i = 0; i < 3; i++) {
      await db
          .into(db.positionRecords)
          .insert(
            PositionRecordsCompanion.insert(
              sessionId: id,
              positionIndex: i,
              positionCode: 'P$i',
            ),
          );
    }
    await (db.delete(db.sessions)..where((t) => t.id.equals(id))).go();
    expect(await db.select(db.positionRecords).get(), isEmpty);
  });

  test('a recheck session links to the original', () async {
    final original = await insertSession();
    final recheck = await insertSession(linkedTo: original);
    final s = await (db.select(
      db.sessions,
    )..where((t) => t.id.equals(recheck))).getSingle();
    expect(s.linkedSessionId, original);
  });

  test('per-watch defaults are keyed by watch name', () async {
    await db
        .into(db.watchDefaults)
        .insert(
          WatchDefaultsCompanion.insert(
            watchName: 'Seiko 7S26',
            beatRateBph: const Value(21600),
            liftAngleDeg: const Value(53.0),
          ),
        );
    final d = await db.select(db.watchDefaults).getSingle();
    expect(d.beatRateBph, 21600);
    expect(d.liftAngleDeg, 53.0);
    expect(
      () => db
          .into(db.watchDefaults)
          .insert(WatchDefaultsCompanion.insert(watchName: 'Seiko 7S26')),
      throwsA(isA<Exception>()),
    );
  });
}
