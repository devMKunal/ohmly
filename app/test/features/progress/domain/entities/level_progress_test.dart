import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/features/progress/domain/entities/level_progress.dart';
import 'package:ohmly/features/progress/domain/entities/progress_snapshot.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  LevelProgress p(
    String id, {
    bool solved = true,
    bool par = false,
    bool hints = false,
    int wires = 5,
    int day = 1,
    List<Wire> wiring = const [],
  }) => LevelProgress(
    levelId: id,
    bulbs: Bulbs(solved: solved, withinPar: par, noHints: hints),
    bestWires: wires,
    updatedAt: DateTime.utc(2026, 12, day),
    bestWiring: wiring,
  );

  group('LevelProgress.merge', () {
    test('keeps every bulb either side earned, fewest wires, latest time', () {
      final a = p('l1', par: true, wires: 6, day: 1);
      final b = p('l1', hints: true, wires: 4, day: 3);
      expect(a.merge(b), p('l1', par: true, hints: true, wires: 4, day: 3));
    });

    test('the wiring follows the run with fewer wires', () {
      final short = [Wire.parse('db.P', 's1.C')];
      final long = [Wire.parse('db.P', 's1.C'), Wire.parse('s1.L1', 'l.L')];
      final a = p('l1', wires: 2, wiring: long, day: 4);
      final b = p('l1', wires: 1, wiring: short, day: 1);
      expect(a.merge(b).bestWiring, short);
      expect(b.merge(a).bestWiring, short);
    });

    test('is order independent', () {
      final a = p('l1', par: true, wires: 6, day: 2);
      final b = p('l1', hints: true, wires: 4, day: 1);
      expect(a.merge(b), b.merge(a));
    });

    test('a worse run never takes a bulb away', () {
      final best = p('l1', par: true, hints: true, wires: 3);
      final worse = p('l1', wires: 9, day: 5);
      expect(best.merge(worse).bulbs.count, 3);
      expect(best.merge(worse).bestWires, 3);
    });
  });

  group('ProgressSnapshot.merge', () {
    test('unions levels, merges shared ones and keeps this player id', () {
      final mine = ProgressSnapshot(
        playerId: 'me',
        updatedAt: DateTime.utc(2026, 12, 1),
        levels: {'l1': p('l1', wires: 6), 'l2': p('l2')},
      );
      final theirs = ProgressSnapshot(
        playerId: 'other',
        updatedAt: DateTime.utc(2026, 12, 4),
        levels: {'l1': p('l1', par: true, wires: 4), 'l3': p('l3')},
      );
      final merged = mine.merge(theirs);
      expect(merged.playerId, 'me');
      expect(merged.updatedAt, DateTime.utc(2026, 12, 4));
      expect(merged.levels.keys, unorderedEquals(['l1', 'l2', 'l3']));
      expect(merged.levels['l1'], p('l1', par: true, wires: 4));
    });
  });
}
