import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:timegrapher_log/data/session_controller.dart';
import 'package:timegrapher_log/domain/clock.dart';
import 'package:timegrapher_log/domain/positions.dart';
import 'package:timegrapher_log/services/clock_timer_service.dart';
import 'package:timegrapher_log/services/cue_service.dart';
import 'package:timegrapher_log/services/photo_service.dart';
import 'package:timegrapher_log/services/reminder_service.dart';

/// A clock the test moves by hand.
class FakeClock implements Clock {
  FakeClock(this.current);

  DateTime current;

  @override
  DateTime now() => current;

  void advance(Duration d) => current = current.add(d);
}

/// Records the cues instead of making noise.
class FakeCueService implements CueService {
  final List<({bool beep, bool vibrate})> cues = [];
  final List<bool> awake = [];

  @override
  Future<void> cue({required bool beep, required bool vibrate}) async =>
      cues.add((beep: beep, vibrate: vibrate));

  @override
  Future<void> keepAwake(bool on) async => awake.add(on);
}

/// Three positions, 12 s period, wait for 3 full updates, 30 s settle.
SetupData sampleSetup({
  int positions = 3,
  int restMin = 15,
  int? watchId,
}) => SetupData(
  watchName: 'Seiko 7S26',
  watchId: watchId,
  beatRateBph: 21600,
  liftAngleDeg: 53,
  temperatureC: 21.5,
  demagnetized: true,
  notes: 'new mainspring',
  periodS: 12,
  settleS: 30,
  fullUpdatesN: 3,
  restMin: restMin,
  positions: [
    for (final code in defaultOrder.take(positions)) SeqEntry(code: code),
  ],
);

/// Records the reminders instead of scheduling them.
class FakeReminderService implements ReminderService {
  final List<DateTime> scheduled = [];
  int cancelled = 0;
  int permissionAsked = 0;

  @override
  Future<void> requestPermission() async => permissionAsked++;

  @override
  Future<ReminderResult> scheduleRestEnd(
    DateTime at, {
    required String body,
    String title = 'Rest done',
  }) async {
    scheduled.add(at);
    return const ReminderResult(true, 'exact alarm');
  }

  @override
  Future<void> cancelRestEnd() async => cancelled++;

  final Map<int, DateTime> rechecks = {};

  @override
  Future<ReminderResult> scheduleRecheck(
    int sessionId,
    DateTime at, {
    required String body,
  }) async {
    rechecks[sessionId] = at;
    return const ReminderResult(true, 'exact alarm');
  }

  @override
  Future<void> cancelRecheck(int sessionId) async => rechecks.remove(sessionId);
}

/// Records the Clock app timers instead of starting them.
class FakeClockTimerService implements ClockTimerService {
  final List<Duration> timers = [];
  int dismissed = 0;

  @override
  Future<ReminderResult> setTimer(Duration length, {required String label}) async {
    timers.add(length);
    return const ReminderResult(true, 'ok');
  }

  @override
  Future<void> dismissTimer() async => dismissed++;
}

/// A small valid JPEG.
Uint8List tinyJpeg({int width = 8, int height = 6}) =>
    img.encodeJpg(img.Image(width: width, height: height));

/// Keeps photos in a temporary folder and remembers what was asked of it.
/// No label is drawn: the "labeled" file is the same picture.
class FakePhotoStore implements PhotoStore {
  FakePhotoStore() : root = Directory.systemTemp.createTempSync('photos_');

  final Directory root;
  final List<int> deletedSessions = [];

  Directory _dir(int id) => Directory(p.join(root.path, '$id'))
    ..createSync(recursive: true);

  /// The names of the files of a session.
  List<String> names(int sessionId) => [
    for (final f in _dir(sessionId).listSync())
      if (f is File) p.basename(f.path),
  ]..sort();

  @override
  Future<String> stage({
    required Uint8List jpeg,
    required int sessionId,
    required String baseName,
  }) async {
    final name = '${baseName}_raw.jpg';
    File(p.join(_dir(sessionId).path, name)).writeAsBytesSync(jpeg);
    return name;
  }

  /// Rotations asked for: `file -> quarter turns`.
  final List<(String, int)> rotations = [];

  @override
  Future<String> rotate(int sessionId, String file, int quarterTurns) async {
    rotations.add((file, quarterTurns));
    final dir = _dir(sessionId);
    final old = File(p.join(dir.path, file));
    final n = int.tryParse(RegExp(r'_raw(\d*)\.jpg$').firstMatch(file)![1]!) ?? 0;
    final name = '${pendingBase(file)}_raw${n + 1}.jpg';
    File(p.join(dir.path, name)).writeAsBytesSync(old.readAsBytesSync());
    old.deleteSync();
    return name;
  }

  /// The labels asked for: `baseName -> tag`.
  final Map<String, String> labels = {};

  @override
  Future<SavedPhoto> commit({
    required int sessionId,
    required String stagedFile,
    required String baseName,
    required String tag,
    String? code,
    required bool burn,
  }) async {
    final dir = _dir(sessionId);
    final raw = File(p.join(dir.path, stagedFile));
    final out = File(p.join(dir.path, '$baseName.jpg'));
    out.writeAsBytesSync(raw.readAsBytesSync());
    if (raw.path != out.path) raw.deleteSync();
    if (burn) labels[baseName] = tag;
    return SavedPhoto(file: '$baseName.jpg');
  }

  @override
  Future<SavedPhoto> save({
    required Uint8List jpeg,
    required int sessionId,
    required String baseName,
    required String tag,
    String? code,
    required bool burn,
  }) async {
    final staged = await stage(jpeg: jpeg, sessionId: sessionId, baseName: baseName);
    return commit(
      sessionId: sessionId,
      stagedFile: staged,
      baseName: baseName,
      tag: tag,
      code: code,
      burn: burn,
    );
  }

  @override
  Future<File> resolve(int sessionId, String file) async =>
      File(p.join(_dir(sessionId).path, file));

  @override
  Future<void> delete(int sessionId, String? file) async {
    if (file == null) return;
    final f = File(p.join(_dir(sessionId).path, file));
    if (f.existsSync()) f.deleteSync();
  }

  @override
  Future<void> deleteSession(int sessionId) async {
    deletedSessions.add(sessionId);
    final d = Directory(p.join(root.path, '$sessionId'));
    if (d.existsSync()) d.deleteSync(recursive: true);
  }
}
