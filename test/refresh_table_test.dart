import 'package:flutter_test/flutter_test.dart';
import 'package:timegrapher_log/domain/refresh_table.dart';

void main() {
  const table = RefreshTable();

  group('t_last from the measured table', () {
    test('N=3 at 12 s is 54.4 s', () {
      expect(table.profileFor(12).tLast(3), closeTo(54.4, 0.001));
    });

    test('N=2 at 20 s is 70.8 s', () {
      expect(table.profileFor(20).tLast(2), closeTo(70.8, 0.001));
    });

    test('N=1 at 60 s is 142.3 s', () {
      expect(table.profileFor(60).tLast(1), closeTo(142.3, 0.001));
    });

    test('N=1 at 30 s is 81.1 s (inferred row, to calibrate)', () {
      expect(table.profileFor(30).tLast(1), closeTo(81.1, 0.001));
    });
  });

  group('full updates', () {
    test('first full update index per period', () {
      expect(table.profileFor(12).firstFull, 4);
      expect(table.profileFor(20).firstFull, 5);
      expect(table.profileFor(30).firstFull, 6);
      expect(table.profileFor(60).firstFull, 7);
    });

    test('warm-up refreshes are not full, later ones are', () {
      final p = table.profileFor(12);
      expect(p.isFull(3), isFalse);
      expect(p.isFull(4), isTrue);
      expect(p.isFull(6), isTrue);
    });

    test('refreshes past the table continue with the step', () {
      expect(table.profileFor(12).refreshTime(7), closeTo(66.6, 0.001));
      expect(table.profileFor(60).refreshTime(8), closeTo(203.0, 0.001));
    });

    test('refresh index below 1 is rejected', () {
      expect(() => table.profileFor(12).refreshTime(0), throwsArgumentError);
      expect(() => table.profileFor(12).tLast(0), throwsArgumentError);
    });
  });

  group('fallback formula', () {
    test('8 s: windows 4, 4, 8, 8, ... plus 0.5 s per refresh', () {
      final p = RefreshProfile.fromFormula(8);
      expect(p.firstFull, 3);
      expect(p.refreshTime(1), closeTo(4.5, 1e-9));
      expect(p.refreshTime(2), closeTo(9.0, 1e-9));
      expect(p.refreshTime(3), closeTo(17.5, 1e-9));
      expect(p.refreshTime(4), closeTo(26.0, 1e-9));
    });

    test('4 s: every refresh is full', () {
      final p = RefreshProfile.fromFormula(4);
      expect(p.firstFull, 1);
      expect(p.refreshTime(1), closeTo(4.5, 1e-9));
      expect(p.refreshTime(3), closeTo(13.5, 1e-9));
    });

    test('agrees with the measured table within one second', () {
      for (final period in [12, 20, 60]) {
        final measured = table.profileFor(period);
        final formula = RefreshProfile.fromFormula(period);
        expect(formula.firstFull, measured.firstFull);
        for (var k = 1; k <= measured.times.length; k++) {
          expect(
            formula.refreshTime(k),
            closeTo(measured.refreshTime(k), 1.0),
            reason: 'period $period, refresh $k',
          );
        }
      }
    });

    test('is used when the table has no entry', () {
      expect(
        table.profileFor(8).refreshTime(3),
        closeTo(RefreshProfile.fromFormula(8).refreshTime(3), 1e-9),
      );
    });
  });

  group('editable data', () {
    test('an override replaces the default for that period only', () {
      const custom = RefreshProfile(
        periodS: 12,
        times: [5.0, 10.0, 20.0, 31.0, 43.0, 55.0],
        step: 12.0,
        firstFull: 4,
      );
      const edited = RefreshTable(overrides: {12: custom});
      expect(edited.profileFor(12).tLast(3), closeTo(55.0, 0.001));
      expect(edited.profileFor(20).tLast(2), closeTo(70.8, 0.001));
    });

    test('a profile survives a JSON round trip', () {
      final original = table.profileFor(20);
      final copy = RefreshProfile.fromJson(original.toJson());
      expect(copy.periodS, 20);
      expect(copy.times, original.times);
      expect(copy.step, original.step);
      expect(copy.firstFull, original.firstFull);
    });
  });

  test('default full updates to wait per period', () {
    expect(RefreshTable.defaultFullUpdates(12), 3);
    expect(RefreshTable.defaultFullUpdates(20), 2);
    expect(RefreshTable.defaultFullUpdates(30), 1);
    expect(RefreshTable.defaultFullUpdates(60), 1);
  });
}
