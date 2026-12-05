import 'package:flutter_test/flutter_test.dart';
import 'package:timegrapher_log/domain/positions.dart';

void main() {
  test('default order is DD, DU, CD, CU, CL, CR', () {
    expect([for (final e in defaultSequence) e.code], defaultOrder);
    expect(defaultOrder, ['DD', 'DU', 'CD', 'CU', 'CL', 'CR']);
  });

  group('presets', () {
    List<String> enabled(List<SeqEntry> s) => [
      for (final e in s)
        if (e.enabled) e.code,
    ];

    test('Standard 6 is all six', () {
      expect(enabled(sequenceForPreset(SeqPreset.standard6)), defaultOrder);
    });

    test('COSC 5 is all except CR', () {
      expect(enabled(sequenceForPreset(SeqPreset.cosc5)), [
        'DD',
        'DU',
        'CD',
        'CU',
        'CL',
      ]);
    });

    test('3 positions is DD, DU, CD', () {
      expect(enabled(sequenceForPreset(SeqPreset.three)), ['DD', 'DU', 'CD']);
    });

    test('a preset is detected from the enabled positions', () {
      for (final p in [SeqPreset.standard6, SeqPreset.cosc5, SeqPreset.three]) {
        expect(detectPreset(sequenceForPreset(p)), p);
      }
    });

    test('a different order or set is Custom', () {
      final reordered = [...defaultSequence].reversed.toList();
      expect(detectPreset(reordered), SeqPreset.custom);
      final withExtra = [
        ...defaultSequence,
        const SeqEntry(code: '45U', customName: '45° dial up'),
      ];
      expect(detectPreset(withExtra), SeqPreset.custom);
    });

    test('a custom position switched off still matches its preset', () {
      final seq = [
        ...sequenceForPreset(SeqPreset.standard6),
        const SeqEntry(code: '45U', customName: '45° dial up', enabled: false),
      ];
      expect(detectPreset(seq), SeqPreset.standard6);
    });
  });

  group('entries', () {
    test('built-in positions keep their name and group', () {
      const e = SeqEntry(code: 'CL');
      expect(e.name, 'Crown left');
      expect(e.isCustom, isFalse);
    });

    test('custom positions are named by the user and show their code', () {
      const e = SeqEntry(code: '45U', customName: '45° dial up');
      expect(e.isCustom, isTrue);
      expect(e.name, '45° dial up');
      expect(e.group, PositionGroup.other);
    });

    test('a sequence survives encode and decode', () {
      final seq = [
        const SeqEntry(code: 'DU'),
        const SeqEntry(code: 'DD', enabled: false),
        const SeqEntry(code: '45U', customName: '45° dial up'),
      ];
      final back = decodeSequence(encodeSequence(seq));
      expect([for (final e in back) e.code], ['DU', 'DD', '45U']);
      expect([for (final e in back) e.enabled], [true, false, true]);
      expect(back[2].customName, '45° dial up');
    });

    test('an old stored custom position with a tilt still loads', () {
      final back = decodeSequence(
        '[{"code":"DU","enabled":true},'
        '{"code":"45U","enabled":true,"name":"45° dial up","tilt":45}]',
      );
      expect([for (final e in back) e.code], ['DU', '45U']);
      expect(back[1].isCustom, isTrue);
      expect(back[1].name, '45° dial up');
    });

    test('bad or missing stored data falls back to the default', () {
      expect(decodeSequence(null).length, 6);
      expect(decodeSequence('not json').length, 6);
      expect(decodeSequence('[]').length, 6);
    });
  });
}
