import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui' show Color, FontWeight, Offset, Paint, RRect, Radius, Rect;

import 'package:flutter/painting.dart'
    show TextDirection, TextPainter, TextSpan, TextStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// A picture just taken: the JPEG as the camera made it and the moment of the
/// shutter. [jpeg] is null when the user went on without a photo.
class CapturedPhoto {
  const CapturedPhoto({required this.shutterAt, this.jpeg});

  final DateTime shutterAt;
  final Uint8List? jpeg;
}

/// File names, relative to the photo folder of the app.
class SavedPhoto {
  const SavedPhoto({required this.file, this.originalFile});

  /// The photo shown and exported (with the label when it is turned on).
  final String file;

  /// The photo exactly as the camera made it, when a label was burned in.
  final String? originalFile;
}

/// Keeps the photos of the sessions as files in the app storage.
///
/// A new picture is first *staged*: upright, without label, as
/// `<base>_raw.jpg`. The person can rotate it; when they confirm, it is
/// *committed*: the label is drawn, the final `<base>.jpg` is written and the
/// staged file is deleted. Only the final photo is kept.
abstract class PhotoStore {
  /// Writes an upright, unlabelled picture to be confirmed. Returns its name.
  Future<String> stage({
    required Uint8List jpeg,
    required int sessionId,
    required String baseName,
  });

  /// Turns a staged picture by [quarterTurns] quarter turns clockwise.
  /// Returns the name of the new staged file (the old one is deleted).
  Future<String> rotate(int sessionId, String file, int quarterTurns);

  /// Draws the label (white code box bottom right, [tag] bottom left) into a
  /// staged picture, writes `<baseName>.jpg` and deletes the staged file.
  /// With [burn] false the picture is kept as it is.
  Future<SavedPhoto> commit({
    required int sessionId,
    required String stagedFile,
    required String baseName,
    required String tag,
    String? code,
    required bool burn,
  });

  /// Stages and commits in one go (for pictures confirmed before saving).
  Future<SavedPhoto> save({
    required Uint8List jpeg,
    required int sessionId,
    required String baseName,
    required String tag,
    String? code,
    required bool burn,
  });

  /// The file for a name returned by [save] or [stage].
  Future<File> resolve(int sessionId, String file);

  Future<void> delete(int sessionId, String? file);

  Future<void> deleteSession(int sessionId);
}

final _pendingRe = RegExp(r'_raw\d*\.jpg$');

/// True for a staged picture that still has to be confirmed.
bool isPendingPhoto(String? file) => file != null && _pendingRe.hasMatch(file);

/// `01_DD_084310_raw2.jpg` -> `01_DD_084310`.
String pendingBase(String file) => file.replaceFirst(_pendingRe, '');

/// `00_mount_084310` -> `08:43:10`; empty when there is no time in the name.
String timeOfBase(String base) {
  final m = RegExp(r'(\d{2})(\d{2})(\d{2})$').firstMatch(base);
  return m == null ? '' : '${m[1]}:${m[2]}:${m[3]}';
}

/// `01_DD_084310`: position number, code and time of the shutter.
String photoBaseName(int index, String code, DateTime at) =>
    '${(index + 1).toString().padLeft(2, '0')}_${code}_${hhmmss(at)}';

/// `00_mount_084310`.
String mountBaseName(DateTime at) => '00_mount_${hhmmss(at)}';

String hhmmss(DateTime t, {String sep = ''}) {
  final l = t.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(l.hour)}$sep${two(l.minute)}$sep${two(l.second)}';
}

class DevicePhotoStore implements PhotoStore {
  /// [root] is where the photos go (tests use a temporary folder).
  DevicePhotoStore({Future<Directory> Function()? root})
    : _root = root ?? _defaultRoot;

  final Future<Directory> Function() _root;

  static Future<Directory> _defaultRoot() async =>
      Directory(p.join((await getApplicationDocumentsDirectory()).path, 'photos'));

  Future<Directory> _dir(int sessionId) async {
    final d = Directory(p.join((await _root()).path, '$sessionId'));
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  @override
  Future<String> stage({
    required Uint8List jpeg,
    required int sessionId,
    required String baseName,
  }) async {
    final dir = await _dir(sessionId);
    final name = '${baseName}_raw.jpg';
    await File(p.join(dir.path, name)).writeAsBytes(jpeg, flush: true);
    return name;
  }

  @override
  Future<String> rotate(int sessionId, String file, int quarterTurns) async {
    final dir = await _dir(sessionId);
    final old = File(p.join(dir.path, file));
    final bytes = await old.readAsBytes();
    final turned = await rotateJpeg(bytes, quarterTurns);
    final n = int.tryParse(RegExp(r'_raw(\d*)\.jpg$').firstMatch(file)![1]!) ?? 0;
    final name = '${pendingBase(file)}_raw${n + 1}.jpg';
    await File(p.join(dir.path, name)).writeAsBytes(turned, flush: true);
    await old.delete();
    return name;
  }

  @override
  Future<SavedPhoto> commit({
    required int sessionId,
    required String stagedFile,
    required String baseName,
    required String tag,
    String? code,
    required bool burn,
  }) async {
    final dir = await _dir(sessionId);
    final raw = File(p.join(dir.path, stagedFile));
    final name = '$baseName.jpg';
    final out = File(p.join(dir.path, name));
    final bytes = await raw.readAsBytes();
    Uint8List result = bytes;
    if (burn) {
      try {
        result = await burnLabel(bytes, tag: tag, code: code);
      } catch (_) {
        // The label is a convenience: never lose the picture because of it.
        result = bytes;
      }
    }
    await out.writeAsBytes(result, flush: true);
    if (raw.path != out.path) await raw.delete();
    return SavedPhoto(file: name);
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
      File(p.join((await _dir(sessionId)).path, file));

  @override
  Future<void> delete(int sessionId, String? file) async {
    if (file == null) return;
    final f = await resolve(sessionId, file);
    if (await f.exists()) await f.delete();
  }

  @override
  Future<void> deleteSession(int sessionId) async {
    final d = Directory(p.join((await _root()).path, '$sessionId'));
    if (await d.exists()) await d.delete(recursive: true);
  }
}

final photoStoreProvider = Provider<PhotoStore>((ref) => DevicePhotoStore());

/// Draws the label into a JPEG and returns a new JPEG. Large pictures are
/// scaled down to at most [maxSide] pixels (the original is kept anyway).
Future<Uint8List> burnLabel(
  Uint8List jpeg, {
  required String tag,
  String? code,
  int maxSide = 2560,
  int quality = 90,
}) async {
  final codec = await ui.instantiateImageCodec(jpeg);
  final frame = await codec.getNextFrame();
  final src = frame.image;
  final scale = (src.width > src.height ? src.width : src.height) > maxSide
      ? maxSide / (src.width > src.height ? src.width : src.height)
      : 1.0;
  final w = (src.width * scale).round();
  final h = (src.height * scale).round();

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawImageRect(
    src,
    ui.Rect.fromLTWH(0, 0, src.width.toDouble(), src.height.toDouble()),
    ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    ui.Paint()..filterQuality = ui.FilterQuality.high,
  );

  final s = (w < h ? w : h).toDouble();
  final margin = s * 0.03;

  // Small dark tag at the bottom left.
  final tagPainter = TextPainter(
    text: TextSpan(
      text: tag,
      style: TextStyle(
        color: const Color(0xFFFFFFFF),
        fontSize: s * 0.034,
        fontWeight: FontWeight.w600,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final tagPad = s * 0.016;
  final tagRect = RRect.fromRectAndRadius(
    Rect.fromLTWH(
      margin,
      h - margin - tagPainter.height - tagPad * 2,
      tagPainter.width + tagPad * 2,
      tagPainter.height + tagPad * 2,
    ),
    Radius.circular(s * 0.02),
  );
  canvas.drawRRect(tagRect, Paint()..color = const Color(0xE60B1230));
  tagPainter.paint(canvas, Offset(tagRect.left + tagPad, tagRect.top + tagPad));

  // Large code in a white rounded box at the bottom right.
  if (code != null && code.isNotEmpty) {
    final codePainter = TextPainter(
      text: TextSpan(
        text: code,
        style: TextStyle(
          color: const Color(0xFF111111),
          fontSize: s * 0.09,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final pad = s * 0.024;
    final box = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        w - margin - codePainter.width - pad * 2,
        h - margin - codePainter.height - pad * 2,
        codePainter.width + pad * 2,
        codePainter.height + pad * 2,
      ),
      Radius.circular(s * 0.026),
    );
    canvas.drawRRect(box, Paint()..color = const Color(0xFFFFFFFF));
    codePainter.paint(canvas, Offset(box.left + pad, box.top + pad));
  }

  final picture = recorder.endRecording();
  final out = await picture.toImage(w, h);
  final data = await out.toByteData(format: ui.ImageByteFormat.rawRgba);
  src.dispose();
  out.dispose();
  picture.dispose();
  final rgba = data!.buffer.asUint8List();
  return Isolate.run(() => _encodeJpeg(rgba, w, h, quality));
}

Uint8List _encodeJpeg(Uint8List rgba, int w, int h, int quality) {
  final image = img.Image.fromBytes(
    width: w,
    height: h,
    bytes: rgba.buffer,
    numChannels: 4,
    order: img.ChannelOrder.rgba,
  );
  return img.encodeJpg(image, quality: quality);
}


/// Turns a JPEG by [quarterTurns] quarter turns clockwise. The result has no
/// EXIF orientation tag, so every viewer shows it the same way.
Future<Uint8List> rotateJpeg(Uint8List jpeg, int quarterTurns) =>
    Isolate.run(() => _uprightJpeg(jpeg, extraTurns: quarterTurns));

/// Makes a camera picture upright. The camera file holds the sensor pixels
/// and an EXIF tag for a phone held upright (the app is locked to portrait),
/// so the tag is *not* trusted: the rotation comes from how the phone was
/// really held ([displayTurns]: quarter turns counter-clockwise of the phone
/// from portrait, see [quarterTurnsFromGravity]).
Future<Uint8List> uprightPhoto(Uint8List jpeg, {required int displayTurns}) =>
    Isolate.run(() => _uprightJpeg(jpeg, displayTurns: displayTurns, fromCamera: true));

Uint8List _uprightJpeg(
  Uint8List jpeg, {
  int extraTurns = 0,
  int displayTurns = 0,
  bool fromCamera = false,
  int maxSide = 2560,
  int quality = 92,
}) {
  var image = img.decodeJpg(jpeg);
  if (image == null) throw const FormatException('Not a JPEG');
  var turns = extraTurns;
  if (fromCamera) {
    // `decodeJpg` already turns the pixels as the camera's EXIF tag asks (the
    // sensor orientation, as for a phone held upright in portrait). So only
    // the difference from how the phone was really held is left to do.
    final hasTag = img.decodeJpgExif(jpeg)?.imageIfd.orientation != null;
    // No tag: assume the usual sensor (a landscape picture needs a quarter
    // turn for a phone held upright).
    final applied = hasTag ? 0 : (image.width > image.height ? 1 : 0);
    turns = applied - displayTurns;
  }
  turns = ((turns % 4) + 4) % 4;
  final longest = image.width > image.height ? image.width : image.height;
  if (longest > maxSide) {
    image = image.width >= image.height
        ? img.copyResize(image, width: maxSide, interpolation: img.Interpolation.linear)
        : img.copyResize(image, height: maxSide, interpolation: img.Interpolation.linear);
  }
  if (turns != 0) image = img.copyRotate(image, angle: 90.0 * turns);
  image.exif = img.ExifData();
  return img.encodeJpg(image, quality: quality);
}

/// How the phone is held, from the accelerometer (gravity, in m/s², device
/// axes: x right, y up the screen, z out of the screen): quarter turns of the
/// phone counter-clockwise from portrait. 0 portrait, 1 landscape with the top
/// to the left, 2 upside down, 3 landscape with the top to the right. Null
/// when the phone is almost flat and the reading says nothing.
int? quarterTurnsFromGravity(double x, double y, double z) {
  final h = math.sqrt(x * x + y * y);
  if (h < 3.5) return null;
  if (y.abs() >= x.abs()) return y > 0 ? 0 : 2;
  return x > 0 ? 1 : 3;
}
