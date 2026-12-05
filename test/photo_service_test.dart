import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:timegrapher_log/services/orientation_service.dart';
import 'package:timegrapher_log/services/photo_service.dart';

import 'helpers.dart';

void main() {
  test('file names follow the spec', () {
    final at = DateTime(2026, 11, 13, 8, 43, 10);
    expect(photoBaseName(0, 'DD', at), '01_DD_084310');
    expect(photoBaseName(11, 'CL', at), '12_CL_084310');
    expect(mountBaseName(at), '00_mount_084310');
    expect(hhmmss(at, sep: ':'), '08:43:10');
  });

  testWidgets('the label is drawn into the picture', (tester) async {
    // A plain mid-grey picture: the label adds white and dark pixels.
    final src = img.Image(width: 400, height: 300);
    img.fill(src, color: img.ColorRgb8(128, 128, 128));
    final jpeg = Uint8List.fromList(img.encodeJpg(src, quality: 95));

    final out = await tester.runAsync(
      () => burnLabel(jpeg, tag: 'DD · 08:43:10', code: 'DD'),
    );
    final decoded = img.decodeJpg(out!)!;
    expect(decoded.width, 400);
    expect(decoded.height, 300);

    int lum(int x, int y) => decoded.getPixel(x, y).luminance.round();
    // The corner without a label stays grey.
    expect(lum(200, 50), inInclusiveRange(110, 146));
    // The white box at the bottom right: some bright pixels.
    var bright = 0;
    for (var y = 200; y < 300; y++) {
      for (var x = 250; x < 400; x++) {
        if (lum(x, y) > 235) bright++;
      }
    }
    expect(bright, greaterThan(300));
    // The dark tag at the bottom left: some dark pixels.
    var dark = 0;
    for (var y = 240; y < 300; y++) {
      for (var x = 0; x < 150; x++) {
        if (lum(x, y) < 60) dark++;
      }
    }
    expect(dark, greaterThan(300));
  });

  testWidgets('large pictures are scaled down', (tester) async {
    final jpeg = tinyJpeg(width: 1200, height: 800);
    final out = await tester.runAsync(
      () => burnLabel(jpeg, tag: 'x', maxSide: 600),
    );
    final decoded = img.decodeJpg(out!)!;
    expect(decoded.width, 600);
    expect(decoded.height, 400);
  });

  testWidgets('a photo is staged, can be rotated, and only the labeled one '
      'is kept once confirmed', (tester) async {
    final root = Directory.systemTemp.createTempSync('store_');
    addTearDown(() => root.deleteSync(recursive: true));
    final store = DevicePhotoStore(root: () async => root);
    final jpeg = tinyJpeg(width: 200, height: 150);
    Future<T> real<T>(Future<T> Function() f) async =>
        (await tester.runAsync(f)) as T;
    List<String> files() => [
      for (final f in Directory('${root.path}/7').listSync())
        f.path.split('/').last,
    ]..sort();

    final staged = await real(
      () => store.stage(jpeg: jpeg, sessionId: 7, baseName: '01_DD_084310'),
    );
    expect(staged, '01_DD_084310_raw.jpg');
    expect(isPendingPhoto(staged), isTrue);
    expect(pendingBase(staged), '01_DD_084310');

    final turned = await real(() => store.rotate(7, staged, 1));
    expect(turned, '01_DD_084310_raw1.jpg');
    expect(files(), [turned]);
    final dims = await real(() async {
      final d = img.decodeJpg(await (await store.resolve(7, turned)).readAsBytes());
      return [d!.width, d.height];
    });
    expect(dims, [150, 200]);

    final saved = await real(
      () => store.commit(
        sessionId: 7,
        stagedFile: turned,
        baseName: '01_DD_084310',
        tag: 'DD · 08:43:10',
        code: 'DD',
        burn: true,
      ),
    );
    expect(saved.file, '01_DD_084310.jpg');
    expect(isPendingPhoto(saved.file), isFalse);
    expect(files(), ['01_DD_084310.jpg']); // nothing else is kept

    // Without the label the confirmed picture is the staged one, as it is.
    final s2 = await real(
      () => store.stage(jpeg: jpeg, sessionId: 7, baseName: '02_DU_084500'),
    );
    final plain = await real(
      () => store.commit(
        sessionId: 7,
        stagedFile: s2,
        baseName: '02_DU_084500',
        tag: 't',
        code: 'DU',
        burn: false,
      ),
    );
    final bytes = await real(
      () async => (await store.resolve(7, plain.file)).readAsBytes(),
    );
    expect(bytes, jpeg);

    await tester.runAsync(() => store.delete(7, saved.file));
    final gone = await tester.runAsync(
      () async => (await store.resolve(7, saved.file)).exists(),
    );
    expect(gone, isFalse);

    await tester.runAsync(() => store.deleteSession(7));
    expect(Directory('${root.path}/7').existsSync(), isFalse);
  });

  test('how the phone is held comes from gravity', () {
    expect(quarterTurnsFromGravity(0, 9.8, 0), 0); // portrait
    expect(quarterTurnsFromGravity(9.8, 0, 0), 1); // top to the left
    expect(quarterTurnsFromGravity(0, -9.8, 0), 2); // upside down
    expect(quarterTurnsFromGravity(-9.8, 0, 0), 3); // top to the right
    expect(quarterTurnsFromGravity(0.5, 0.5, 9.8), isNull); // flat
    expect(quarterTurnsFromGravity(6, 5, 4), 1); // tilted, x wins
  });

  test('the tracker keeps the last clear way when the phone lies flat', () {
    final t = OrientationTracker();
    expect(t.quarterTurns, 1); // nothing seen: landscape
    t.feed(0, 9.8, 0);
    expect(t.quarterTurns, 0);
    for (var i = 0; i < 10; i++) {
      t.feed(0.2, 0.2, 9.8);
    }
    expect(t.quarterTurns, 0);
    for (var i = 0; i < 10; i++) {
      t.feed(9.8, 0, 0);
    }
    expect(t.quarterTurns, 1);
  });

  test('a camera picture is made upright from how the phone was held, '
      'not from its EXIF tag', () async {
    // Landscape pixels, tag "rotate 90°" (the phone was thought upright).
    final src = img.Image(width: 80, height: 40);
    img.fill(src, color: img.ColorRgb8(255, 255, 255));
    img.fillRect(
      src,
      x1: 0,
      y1: 0,
      x2: 19,
      y2: 19,
      color: img.ColorRgb8(255, 0, 0),
    ); // red top-left corner
    src.exif.imageIfd.orientation = 6;
    final jpeg = img.encodeJpg(src, quality: 100);

    // Held landscape, top to the left: the pixels are already upright.
    final landscape = img.decodeJpg(await uprightPhoto(jpeg, displayTurns: 1))!;
    expect([landscape.width, landscape.height], [80, 40]);
    expect(landscape.getPixel(5, 5).r, greaterThan(200));
    expect(landscape.getPixel(5, 5).g, lessThan(80));

    // Held upright in portrait: turned a quarter clockwise, the red corner
    // goes to the top right.
    final portrait = img.decodeJpg(await uprightPhoto(jpeg, displayTurns: 0))!;
    expect([portrait.width, portrait.height], [40, 80]);
    expect(portrait.getPixel(35, 5).g, lessThan(80));

    // Held landscape with the top to the right: upside down.
    final flipped = img.decodeJpg(await uprightPhoto(jpeg, displayTurns: 3))!;
    expect([flipped.width, flipped.height], [80, 40]);
    expect(flipped.getPixel(75, 35).g, lessThan(80));

    // No EXIF tag left in the result.
    expect(img.decodeJpgExif(await uprightPhoto(jpeg, displayTurns: 0))?.isEmpty ?? true, isTrue);
  });

  testWidgets('a broken picture is stored as it is, never lost', (tester) async {
    final root = Directory.systemTemp.createTempSync('store_');
    addTearDown(() => root.deleteSync(recursive: true));
    final store = DevicePhotoStore(root: () async => root);
    final junk = Uint8List.fromList([1, 2, 3, 4]);
    final saved = await tester.runAsync(
      () => store.save(
        jpeg: junk,
        sessionId: 1,
        baseName: '01_DD_000000',
        tag: 't',
        code: 'DD',
        burn: true,
      ),
    );
    final bytes = await tester.runAsync(
      () async => (await store.resolve(1, saved!.file)).readAsBytes(),
    );
    expect(bytes, junk);
  });
}
