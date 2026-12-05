import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'database.g.dart';

/// A watch of the library. Sessions belong to a watch.
@DataClassName('Watch')
class Watches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get brand => text().withDefault(const Constant(''))();
  TextColumn get serial => text().withDefault(const Constant(''))();
  IntColumn get beatRateBph => integer().nullable()();
  RealColumn get liftAngleDeg => real().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// Photo file, kept in the photo folder of "session" `-id`.
  TextColumn get photoFile => text().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

/// One measurement session (section 7.2). `stage` and `currentIndex` let the
/// app resume after a crash; `linkedSessionId` ties a 24 h recheck to the
/// original session.
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get watchName => text().withDefault(const Constant(''))();
  IntColumn get beatRateBph => integer().nullable()();
  RealColumn get liftAngleDeg => real().nullable()();
  RealColumn get temperatureC => real().nullable()();
  BoolColumn get demagnetized => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  IntColumn get periodS => integer()();
  IntColumn get settleS => integer()();
  IntColumn get fullUpdatesN => integer()();
  DateTimeColumn get windAt => dateTime().nullable()();
  IntColumn get restMin => integer()();
  TextColumn get mountPhotoFile => text().nullable()();

  /// JSON list of the positions of this session, in order (code, and name for
  /// custom ones).
  TextColumn get positionsOrder => text()();
  TextColumn get appVersion => text()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get stage => text().withDefault(const Constant('setup'))();
  IntColumn get currentIndex => integer().withDefault(const Constant(0))();
  IntColumn get linkedSessionId =>
      integer().nullable().references(Sessions, #id)();

  // Delay limits chosen for this session, in seconds.
  IntColumn get restGraceS => integer().withDefault(const Constant(300))();
  IntColumn get restExpireS => integer().withDefault(const Constant(900))();
  IntColumn get posGraceS => integer().withDefault(const Constant(120))();
  IntColumn get posExpireS => integer().withDefault(const Constant(300))();

  /// How long after the end of the rest the first position was shown, and
  /// the verdict (`ok`, `late`, `expired`).
  RealColumn get restDelayS => real().nullable()();
  TextColumn get restStatus => text().withDefault(const Constant('ok'))();

  /// Set when the session started too late. Never deleted automatically.
  BoolColumn get invalid => boolean().withDefault(const Constant(false))();
  TextColumn get invalidReason => text().withDefault(const Constant(''))();

  /// The watch of the library this session belongs to.
  IntColumn get watchId => integer().nullable().references(Watches, #id)();

  /// `initial`, or `recheck` for the reading after 24 h: a hidden session
  /// linked (`linkedSessionId`) to the initial one, with the same wind time.
  TextColumn get kind => text().withDefault(const Constant('initial'))();

  /// The person's reading of the results (diagnosis), written afterwards.
  TextColumn get diagnosis => text().withDefault(const Constant(''))();

  /// When the current position was shown (start of the placement delay).
  DateTimeColumn get placeShownAt => dateTime().nullable()();
}

/// One row per position of a session (section 7.1).
class PositionRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(Sessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get positionIndex => integer()();
  TextColumn get positionCode => text()();
  DateTimeColumn get placedAt => dateTime().nullable()();
  DateTimeColumn get settleEndAt => dateTime().nullable()();
  DateTimeColumn get resetAt => dateTime().nullable()();
  DateTimeColumn get photoAt => dateTime().nullable()();
  RealColumn get secondsSinceWindAtReset => real().nullable()();
  RealColumn get secondsSinceResetAtPhoto => real().nullable()();
  IntColumn get nFullUpdatesBeforePhoto => integer().nullable()();
  BoolColumn get photoInWindow => boolean().nullable()();
  RealColumn get rateSd => real().nullable()();
  RealColumn get amplitudeDeg => real().nullable()();
  RealColumn get beatErrorMs => real().nullable()();
  TextColumn get photoFile => text().nullable()();

  /// The unlabeled original, kept next to the labeled photo.
  TextColumn get originalPhotoFile => text().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// Seconds from showing the position to "Placed", and the verdict.
  RealColumn get placeDelayS => real().nullable()();
  TextColumn get delayStatus => text().withDefault(const Constant('ok'))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {sessionId, positionIndex},
  ];
}

/// Photos besides the one of each position: the new mounting photo after a
/// remount (`remount`, before position `positionIndex`) and the optional
/// second picture of a position (`extra`).
class ExtraPhotos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(Sessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get positionIndex => integer().nullable()();
  TextColumn get kind => text()();
  TextColumn get file => text()();
  TextColumn get originalFile => text().nullable()();
  DateTimeColumn get takenAt => dateTime()();
}

/// Remembered per watch name (section 6.5).
class WatchDefaults extends Table {
  TextColumn get watchName => text()();
  IntColumn get beatRateBph => integer().nullable()();
  RealColumn get liftAngleDeg => real().nullable()();
  TextColumn get positionsJson => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {watchName};
}

@DriftDatabase(
  tables: [Watches, Sessions, PositionRecords, ExtraPhotos, WatchDefaults],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'timegrapher_log'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 5) {
        await m.createTable(watches);
        await m.addColumn(sessions, sessions.watchId);
        await m.addColumn(sessions, sessions.kind);
        // One watch per name used so far; the sessions are attached to it.
        await customStatement(
          'INSERT INTO watches (name, beat_rate_bph, lift_angle_deg, created_at) '
          "SELECT CASE WHEN TRIM(watch_name) = '' THEN 'Unnamed watch' "
          'ELSE TRIM(watch_name) END, MAX(beat_rate_bph), MAX(lift_angle_deg), '
          'MIN(created_at) FROM sessions GROUP BY 1',
        );
        await customStatement(
          'UPDATE sessions SET watch_id = (SELECT w.id FROM watches w WHERE '
          "w.name = CASE WHEN TRIM(sessions.watch_name) = '' "
          "THEN 'Unnamed watch' ELSE TRIM(sessions.watch_name) END)",
        );
      }
      if (from < 4) {
        await m.addColumn(sessions, sessions.diagnosis);
      }
      if (from < 3) {
        await m.createTable(extraPhotos);
      }
      if (from < 2) {
        await m.addColumn(sessions, sessions.restGraceS);
        await m.addColumn(sessions, sessions.restExpireS);
        await m.addColumn(sessions, sessions.posGraceS);
        await m.addColumn(sessions, sessions.posExpireS);
        await m.addColumn(sessions, sessions.restDelayS);
        await m.addColumn(sessions, sessions.restStatus);
        await m.addColumn(sessions, sessions.invalid);
        await m.addColumn(sessions, sessions.invalidReason);
        await m.addColumn(sessions, sessions.placeShownAt);
        await m.addColumn(positionRecords, positionRecords.placeDelayS);
        await m.addColumn(positionRecords, positionRecords.delayStatus);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Saved watch names with their remembered settings, A to Z.
final watchDefaultsProvider = StreamProvider<List<WatchDefault>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.watchDefaults,
  )..orderBy([(t) => OrderingTerm.asc(t.watchName)])).watch();
});

/// Past sessions, newest first.
final sessionsProvider = StreamProvider<List<Session>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(
    db.sessions,
  )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
});

/// The 24 h readings (hidden sessions), by the id of the initial session.
final rechecksProvider = Provider<Map<int, Session>>((ref) {
  final all = ref.watch(sessionsProvider).value ?? const <Session>[];
  return {
    for (final s in all)
      if (s.kind == 'recheck' && s.linkedSessionId != null)
        s.linkedSessionId!: s,
  };
});

/// Edits made from the summary, after the session.
Future<void> updatePositionValues(
  AppDatabase db,
  int sessionId,
  int positionIndex, {
  required double? rateSd,
  required double? amplitudeDeg,
  required double? beatErrorMs,
}) =>
    (db.update(db.positionRecords)..where(
          (t) =>
              t.sessionId.equals(sessionId) &
              t.positionIndex.equals(positionIndex),
        ))
        .write(
          PositionRecordsCompanion(
            rateSd: Value(rateSd),
            amplitudeDeg: Value(amplitudeDeg),
            beatErrorMs: Value(beatErrorMs),
          ),
        );

Future<void> updatePositionNote(
  AppDatabase db,
  int sessionId,
  int positionIndex,
  String note,
) =>
    (db.update(db.positionRecords)..where(
          (t) =>
              t.sessionId.equals(sessionId) &
              t.positionIndex.equals(positionIndex),
        ))
        .write(PositionRecordsCompanion(note: Value(note.trim())));

Future<void> updateSessionDiagnosis(
  AppDatabase db,
  int sessionId,
  String text,
) => (db.update(db.sessions)..where((t) => t.id.equals(sessionId))).write(
  SessionsCompanion(diagnosis: Value(text.trim())),
);

final watchesProvider = StreamProvider<List<Watch>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.watches)
        ..where((t) => t.archived.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .watch();
});

/// All watches, archived ones too (a watch page can still be open).
final watchesAnyProvider = StreamProvider<List<Watch>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.watches).watch();
});
