import 'dart:convert';

import '../data/database.dart';

/// A photo file of the export: the session it is stored under, its name, and
/// where it goes in a ZIP.
class PhotoEntry {
  const PhotoEntry(this.sessionId, this.file, this.zipName);

  final int sessionId;
  final String file;
  final String zipName;
}

/// Everything recorded for one session, as read from the database. The
/// reading after 24 h ([recheck]) is a hidden session with the same wind time.
class ExportBundle {
  const ExportBundle({
    required this.session,
    required this.positions,
    required this.extras,
    this.watch,
    this.recheck,
    this.recheckPositions = const [],
    this.recheckExtras = const [],
  });

  final Session session;
  final List<PositionRecord> positions;
  final List<ExtraPhoto> extras;
  /// The watch of the library this session belongs to, if any.
  final Watch? watch;
  final Session? recheck;
  final List<PositionRecord> recheckPositions;
  final List<ExtraPhoto> recheckExtras;

  /// Every photo file, the ones of the 24 h reading under `24h/`.
  List<PhotoEntry> get photoEntries => [
    for (final f in _files(session, positions, extras))
      PhotoEntry(session.id, f, 'photos/$f'),
    if (recheck != null)
      for (final f in _files(recheck!, recheckPositions, recheckExtras))
        PhotoEntry(recheck!.id, f, 'photos/24h/$f'),
  ];

  static List<String> _files(
    Session s,
    List<PositionRecord> ps,
    List<ExtraPhoto> es,
  ) => [
    ?s.mountPhotoFile,
    for (final p in ps) ...[?p.photoFile, ?p.originalPhotoFile],
    for (final e in es) ...[e.file, ?e.originalFile],
  ];
}

/// Minutes between the wind and the photo of a position, or null.
double? minutesSinceWind(Session s, PositionRecord p) {
  final w = s.windAt;
  final t = p.photoAt;
  if (w == null || t == null) return null;
  return t.difference(w).inMilliseconds / 60000.0;
}

String _iso(DateTime? t) => t == null ? '' : t.toUtc().toIso8601String();

String _csvCell(Object? v) {
  final s = v == null ? '' : '$v';
  if (s.contains(',') ||
      s.contains('"') ||
      s.contains('\n') ||
      s.contains('\r')) {
    return '"${s.replaceAll('"', '""')}"';
  }
  return s;
}

const csvHeader = [
  'session_id',
  'reading',
  'watch',
  'beat_rate_bph',
  'lift_angle_deg',
  'temperature_c',
  'demagnetized',
  'session_notes',
  'session_diagnosis',
  'wind_at_utc',
  'session_invalid',
  'invalid_reason',
  'position_index',
  'position',
  'minutes_since_wind',
  'photo_at_utc',
  'photo_in_window',
  'rate_s_per_day',
  'amplitude_deg',
  'beat_error_ms',
  'placement_delay_s',
  'delay_status',
  'photo_file',
  'note',
];

/// One row per position (initial reading first, then the one after 24 h),
/// with the session columns repeated.
String buildCsv(ExportBundle b) {
  final s = b.session;
  final rows = <List<Object?>>[csvHeader];
  void add(String reading, Session owner, List<PositionRecord> ps) {
    for (final p in ps) {
      final m = minutesSinceWind(owner, p);
      rows.add([
        s.id,
        reading,
        s.watchName,
        s.beatRateBph ?? 'Auto',
        s.liftAngleDeg,
        s.temperatureC,
        s.demagnetized ? 1 : 0,
        s.notes,
        s.diagnosis,
        _iso(s.windAt),
        s.invalid ? 1 : 0,
        s.invalidReason,
        p.positionIndex + 1,
        p.positionCode,
        m == null ? '' : m.toStringAsFixed(2),
        _iso(p.photoAt),
        p.photoInWindow == null ? '' : (p.photoInWindow! ? 1 : 0),
        p.rateSd,
        p.amplitudeDeg,
        p.beatErrorMs,
        p.placeDelayS == null ? '' : p.placeDelayS!.toStringAsFixed(1),
        p.delayStatus,
        p.photoFile == null
            ? ''
            : (reading == 'initial' ? p.photoFile : '24h/${p.photoFile}'),
        p.note,
      ]);
    }
  }

  add('initial', s, b.positions);
  if (b.recheck != null) add('24h', b.recheck!, b.recheckPositions);
  return '${rows.map((r) => r.map(_csvCell).join(',')).join('\r\n')}\r\n';
}

/// The whole session as indented JSON.
String buildJson(ExportBundle b) {
  final s = b.session;
  final map = {
    'format': 'timegrapher-log/1',
    'appVersion': s.appVersion,
    'session': {
      'id': s.id,
      'watch': s.watchName,
      'beatRateBph': s.beatRateBph ?? 'auto',
      'liftAngleDeg': s.liftAngleDeg,
      'temperatureC': s.temperatureC,
      'demagnetized': s.demagnetized,
      'notes': s.notes,
      'diagnosis': s.diagnosis,
      'createdAtUtc': _iso(s.createdAt),
      'windAtUtc': _iso(s.windAt),
      'restMin': s.restMin,
      'periodS': s.periodS,
      'settleS': s.settleS,
      'fullUpdatesN': s.fullUpdatesN,
      'restDelayS': s.restDelayS,
      'restStatus': s.restStatus,
      'invalid': s.invalid,
      'invalidReason': s.invalidReason,
      'limits': {
        'restGraceS': s.restGraceS,
        'restExpireS': s.restExpireS,
        'placementGraceS': s.posGraceS,
        'placementExpireS': s.posExpireS,
      },
      'mountPhoto': s.mountPhotoFile,
      'sequence': jsonDecode(s.positionsOrder),
      'linkedSessionId': s.linkedSessionId,
    },
    'positions': _jsonPositions(s, b.positions),
    'recheck24h': b.recheck == null
        ? null
        : {
            'sessionId': b.recheck!.id,
            'startedAtUtc': _iso(b.recheck!.createdAt),
            'lateByS': b.recheck!.restDelayS,
            'status': b.recheck!.restStatus,
            'positions': _jsonPositions(b.recheck!, b.recheckPositions),
          },
    'extraPhotos': [
      for (final e in b.extras)
        {
          'kind': e.kind,
          'beforePosition': e.positionIndex == null ? null : e.positionIndex! + 1,
          'photo': e.file,
          'originalPhoto': e.originalFile,
          'takenAtUtc': _iso(e.takenAt),
        },
    ],
  };
  return const JsonEncoder.withIndent('  ').convert(map);
}

List<Map<String, Object?>> _jsonPositions(Session s, List<PositionRecord> ps) => [
  for (final p in ps)
    {
      'index': p.positionIndex + 1,
      'code': p.positionCode,
      'minutesSinceWind': minutesSinceWind(s, p),
      'placedAtUtc': _iso(p.placedAt),
      'settleEndAtUtc': _iso(p.settleEndAt),
      'resetAtUtc': _iso(p.resetAt),
      'photoAtUtc': _iso(p.photoAt),
      'secondsSinceWindAtReset': p.secondsSinceWindAtReset,
      'secondsSinceResetAtPhoto': p.secondsSinceResetAtPhoto,
      'fullUpdatesBeforePhoto': p.nFullUpdatesBeforePhoto,
      'photoInWindow': p.photoInWindow,
      'rateSecPerDay': p.rateSd,
      'amplitudeDeg': p.amplitudeDeg,
      'beatErrorMs': p.beatErrorMs,
      'placementDelayS': p.placeDelayS,
      'delayStatus': p.delayStatus,
      'photo': p.photoFile,
      'note': p.note,
    },
];
