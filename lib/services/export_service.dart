import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show BooleanExpressionOperators, OrderingTerm;
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:saf_stream/saf_stream.dart';
import 'package:saf_util/saf_util.dart';
import 'package:share_plus/share_plus.dart';

import '../data/database.dart';
import '../data/settings.dart';
import '../domain/export_format.dart';
import '../domain/markdown_export.dart';
import 'photo_service.dart';

enum ExportKind { markdown, csv, json, photos, all }

/// A file ready to be handed to another app.
class ExportFile {
  const ExportFile({required this.path, required this.name, required this.mime});

  final String path;
  final String name;
  final String mime;
}

/// Reads a session with its positions and extra photos, and the reading
/// after 24 h that belongs to it, if there is one.
Future<ExportBundle?> loadBundle(AppDatabase db, int sessionId) async {
  final s = await (db.select(
    db.sessions,
  )..where((t) => t.id.equals(sessionId))).getSingleOrNull();
  if (s == null) return null;
  Future<List<PositionRecord>> positionsOf(int id) =>
      (db.select(db.positionRecords)
            ..where((t) => t.sessionId.equals(id))
            ..orderBy([(t) => OrderingTerm.asc(t.positionIndex)]))
          .get();
  Future<List<ExtraPhoto>> extrasOf(int id) =>
      (db.select(db.extraPhotos)
            ..where((t) => t.sessionId.equals(id))
            ..orderBy([(t) => OrderingTerm.asc(t.takenAt)]))
          .get();
  final child =
      s.kind == 'initial'
          ? await (db.select(db.sessions)..where(
                  (t) => t.linkedSessionId.equals(sessionId) &
                      t.kind.equals('recheck'),
                ))
              .getSingleOrNull()
          : null;
  final watch = s.watchId == null
      ? null
      : await (db.select(
          db.watches,
        )..where((t) => t.id.equals(s.watchId!))).getSingleOrNull();
  return ExportBundle(
    session: s,
    watch: watch,
    positions: await positionsOf(sessionId),
    extras: await extrasOf(sessionId),
    recheck: child,
    recheckPositions: child == null ? const [] : await positionsOf(child.id),
    recheckExtras: child == null ? const [] : await extrasOf(child.id),
  );
}

/// `Seiko_7S26_20261110_1005`: safe for a file name.
String exportBaseName(Session s) {
  final slug = s.watchName
      .trim()
      .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  final t = s.createdAt.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  final stamp = '${t.year}${two(t.month)}${two(t.day)}_${two(t.hour)}${two(t.minute)}';
  return '${slug.isEmpty ? 'session' : slug}_$stamp';
}

/// One file of an export: its path inside the folder (with `/`), and either
/// its text or the local file to copy.
class PlanEntry {
  const PlanEntry(this.path, {this.text, this.source, required this.mime});

  final String path;
  final String? text;
  final String? source;
  final String mime;

  String get fileName => path.split('/').last;
  List<String> get dirs => path.split('/').sublist(0, path.split('/').length - 1);
}

/// What an export contains. Saved as a folder named [name] with the entries
/// inside, or as `<name>.zip`; a [flat] plan (a single CSV or JSON) has no
/// folder: its file goes straight to the destination.
class ExportPlan {
  const ExportPlan({
    required this.name,
    required this.flat,
    required this.entries,
  });

  final String name;
  final bool flat;
  final List<PlanEntry> entries;

  /// The names at the top of the export, folders with a `/`.
  List<String> get topLevel {
    final seen = <String>[];
    for (final e in entries) {
      final parts = e.path.split('/');
      final t = parts.length > 1 ? '${parts.first}/' : parts.first;
      if (!seen.contains(t)) seen.add(t);
    }
    return seen;
  }

  /// A small tree for the "how to save it" step.
  String folderPreview() {
    if (flat) return entries.first.path;
    final top = topLevel;
    final buf = StringBuffer('$name/');
    for (var i = 0; i < top.length; i++) {
      buf.write('\n${i == top.length - 1 ? '└' : '├'} ${top[i]}');
    }
    return buf.toString();
  }

  String get zipName => '$name.zip';
}

/// Builds the files of an export.
class ExportService {
  ExportService({required this.photos, Future<Directory> Function()? tempDir})
    : _tempDir = tempDir ?? getTemporaryDirectory;

  final PhotoStore photos;
  final Future<Directory> Function() _tempDir;

  Future<ExportPlan> plan(ExportBundle b, ExportKind kind) async {
    final base = exportBaseName(b.session);
    final md = buildMarkdown(b);

    Future<List<PlanEntry>> media() async => [
      for (final e in md.media)
        if (await (await photos.resolve(e.sessionId, e.file)).exists())
          PlanEntry(
            'media/${e.name}',
            source: (await photos.resolve(e.sessionId, e.file)).path,
            mime: 'image/jpeg',
          ),
    ];
    PlanEntry summary() =>
        PlanEntry('summary.md', text: md.markdown, mime: 'text/markdown');
    PlanEntry csv() =>
        PlanEntry('$base.csv', text: buildCsv(b), mime: 'text/csv');
    PlanEntry json() =>
        PlanEntry('$base.json', text: buildJson(b), mime: 'application/json');

    switch (kind) {
      case ExportKind.markdown:
        return ExportPlan(
          name: md.folder,
          flat: false,
          entries: [summary(), ...await media()],
        );
      case ExportKind.csv:
        return ExportPlan(name: base, flat: true, entries: [csv()]);
      case ExportKind.json:
        return ExportPlan(name: base, flat: true, entries: [json()]);
      case ExportKind.photos:
        return ExportPlan(
          name: '${md.folder}_photos',
          flat: false,
          entries: await media(),
        );
      case ExportKind.all:
        return ExportPlan(
          name: md.folder,
          flat: false,
          entries: [summary(), ...await media(), csv(), json()],
        );
    }
  }

  /// A plan as one ZIP: `<name>/…`, or the files at the top if [flat].
  Future<ExportFile> zip(ExportPlan plan, {required int sessionId}) async {
    final dir = await _dir(sessionId);
    final prefix = plan.flat ? '' : '${plan.name}/';
    final out = p.join(dir.path, plan.zipName);
    final items = [
      for (final e in plan.entries) (prefix + e.path, e.text, e.source),
    ];
    await Isolate.run(() {
      final archive = Archive();
      for (final (name, text, source) in items) {
        final bytes = text != null
            ? utf8.encode(text)
            : File(source!).readAsBytesSync();
        archive.addFile(ArchiveFile(name, bytes.length, bytes));
      }
      File(out).writeAsBytesSync(ZipEncoder().encode(archive), flush: true);
    });
    return ExportFile(path: out, name: plan.zipName, mime: 'application/zip');
  }

  /// The single file of a flat plan, in the temporary folder.
  Future<ExportFile> singleFile(ExportPlan plan, {required int sessionId}) async {
    final e = plan.entries.first;
    final f = File(p.join((await _dir(sessionId)).path, e.fileName));
    await f.writeAsString(e.text ?? '', flush: true);
    return ExportFile(path: f.path, name: e.fileName, mime: e.mime);
  }

  Future<Directory> _dir(int sessionId) async {
    final dir = Directory(p.join((await _tempDir()).path, 'export_$sessionId'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }
}

final exportServiceProvider = Provider<ExportService>(
  (ref) => ExportService(photos: ref.watch(photoStoreProvider)),
);

/// A folder chosen by the person, kept between exports.
class ExportFolder {
  const ExportFolder({required this.uri, required this.label});

  final String uri;
  final String label;
}

class ExportFolderNotifier extends Notifier<ExportFolder?> {
  static const _uriKey = 'exportFolderUri';
  static const _labelKey = 'exportFolderLabel';

  @override
  ExportFolder? build() {
    final prefs = ref.read(sharedPrefsProvider);
    final uri = prefs.getString(_uriKey);
    if (uri == null) return null;
    return ExportFolder(uri: uri, label: prefs.getString(_labelKey) ?? uri);
  }

  void set(ExportFolder? f) {
    state = f;
    final prefs = ref.read(sharedPrefsProvider);
    if (f == null) {
      prefs.remove(_uriKey);
      prefs.remove(_labelKey);
    } else {
      prefs.setString(_uriKey, f.uri);
      prefs.setString(_labelKey, f.label);
    }
  }
}

final exportFolderProvider =
    NotifierProvider<ExportFolderNotifier, ExportFolder?>(
      ExportFolderNotifier.new,
    );

/// Where an export goes: the share sheet, a file the person saves, or a folder.
abstract class ExportSink {
  Future<void> share(ExportFile file, {String? subject});

  /// Returns true when saved, false when the person cancelled.
  Future<bool> save(ExportFile file);

  /// The system folder picker; null when the person cancelled.
  Future<ExportFolder?> pickFolder();

  /// Writes the plan into [folder]: in a new sub-folder named like the plan
  /// (with a number added if it exists), or straight in it if the plan is
  /// flat. Returns the name written.
  Future<String> saveToFolder(ExportPlan plan, ExportFolder folder);
}

class DeviceExportSink implements ExportSink {
  @override
  Future<void> share(ExportFile file, {String? subject}) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: file.mime, name: file.name)],
        subject: subject,
      ),
    );
  }

  @override
  Future<bool> save(ExportFile file) async {
    final saved = await FlutterFileDialog.saveFile(
      params: SaveFileDialogParams(
        sourceFilePath: file.path,
        fileName: file.name,
        mimeTypesFilter: [file.mime],
      ),
    );
    return saved != null;
  }

  @override
  Future<ExportFolder?> pickFolder() async {
    final d = await SafUtil().pickDirectory(
      writePermission: true,
      persistablePermission: true,
    );
    return d == null ? null : ExportFolder(uri: d.uri, label: d.name);
  }

  @override
  Future<String> saveToFolder(ExportPlan plan, ExportFolder folder) async {
    final util = SafUtil();
    final stream = SafStream();
    var root = folder.uri;
    var written = plan.entries.length == 1 ? plan.entries.first.fileName : plan.name;
    if (!plan.flat) {
      var name = plan.name;
      for (var n = 2; await util.child(folder.uri, [name]) != null; n++) {
        name = '${plan.name} ($n)';
      }
      written = name;
      root = (await util.mkdirp(folder.uri, [name])).uri;
    }
    final dirs = <String, String>{'': root};
    for (final e in plan.entries) {
      final key = e.dirs.join('/');
      final dir = dirs[key] ??= (await util.mkdirp(root, e.dirs)).uri;
      if (e.text != null) {
        await stream.writeFileBytes(
          dir,
          e.fileName,
          e.mime,
          Uint8List.fromList(utf8.encode(e.text!)),
        );
      } else {
        await stream.pasteLocalFile(e.source!, dir, e.fileName, e.mime);
      }
    }
    return written;
  }
}

final exportSinkProvider = Provider<ExportSink>((ref) => DeviceExportSink());
