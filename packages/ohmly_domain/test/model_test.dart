import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

void main() {
  group('TerminalRef', () {
    test('parses fitting.terminal', () {
      final t = TerminalRef.parse('s1.C');
      expect(t.fittingId, 's1');
      expect(t.terminal, 'C');
      expect(t.toString(), 's1.C');
    });

    for (final bad in ['s1', '.C', 's1.', 'a.b.c', '']) {
      test('rejects "$bad"', () {
        expect(() => TerminalRef.parse(bad), throwsFormatException);
      });
    }
  });

  group('Wire', () {
    test('is unordered', () {
      expect(Wire.parse('db.P', 's1.A'), Wire.parse('s1.A', 'db.P'));
      expect({
        Wire.parse('db.P', 's1.A'),
        Wire.parse('s1.A', 'db.P'),
      }, hasLength(1));
    });

    test('rejects a wire to the same screw', () {
      expect(() => Wire.parse('s1.A', 's1.A'), throwsArgumentError);
    });

    test('marks a jumper when both ends are in one box', () {
      expect(Wire.parse('s1.C', 's2.C').isJumper, isFalse);
      expect(Wire.parse('sb.A', 'sb.C').isJumper, isTrue);
    });
  });

  group('Wiring', () {
    final given = Wire.parse('db.P', 's1.A');
    final w = Wire.parse('s1.B', 'lamp.L');

    test('add is idempotent and remove keeps given wires', () {
      final wiring = Wiring(given: [given]).add(w).add(w);
      expect(wiring.placedCount, 1);
      expect(wiring.remove(given).contains(given), isTrue);
      expect(wiring.remove(w).placedCount, 0);
    });

    test('a locked hint wire counts as placed but cannot be removed', () {
      final hint = Wire.parse('db.N', 'lamp.N');
      final wiring = Wiring(given: [given]).add(w).lock(hint);
      expect(wiring.placed, [w, hint]);
      expect(wiring.locked, {hint});
      expect(wiring.placedCount, 2);
      expect(wiring.removable, [w]);
      expect(wiring.remove(hint).contains(hint), isTrue);
      expect(wiring.remove(w).placed, {hint});
    });

    test('locking a placed wire keeps its place; a given wire stays given', () {
      final wiring = Wiring(given: [given]).add(w).lock(w).lock(given);
      expect(wiring.placed, [w]);
      expect(wiring.locked, {w});
      expect(wiring.given, {given});
    });

    test('built with locked wires, they join the placed ones', () {
      final hint = Wire.parse('db.N', 'lamp.N');
      final wiring = Wiring(given: [given], placed: [w], locked: [hint, given]);
      expect(wiring.placed, [w, hint]);
      expect(wiring.locked, {hint});
    });

    test('a placed wire equal to a given wire is not counted', () {
      expect(Wiring(given: [given], placed: [given]).placedCount, 0);
      expect(Wiring(given: [given]).add(given).placedCount, 0);
    });
  });

  group('FittingKinds', () {
    test('2-way switch joins C to L1 then L2', () {
      expect(FittingKinds.switch2.linksFor(0), [('C', 'L1')]);
      expect(FittingKinds.switch2.linksFor(1), [('C', 'L2')]);
      expect(() => FittingKinds.switch2.linksFor(2), throwsRangeError);
    });

    test('every link names real terminals and ids are unique', () {
      for (final k in FittingKinds.all) {
        for (final state in k.states) {
          for (final (a, b) in state) {
            expect(k.hasTerminal(a) && k.hasTerminal(b), isTrue, reason: k.id);
          }
        }
        if (k.load case final load?) {
          expect(k.hasTerminal(load.a) && k.hasTerminal(load.b), isTrue);
        }
      }
      expect(FittingKinds.byId, hasLength(FittingKinds.all.length));
    });

    test('nextState cycles through every state', () {
      expect(FittingKinds.switch1.nextState(0), 1);
      expect(FittingKinds.switch1.nextState(1), 0);
      expect(FittingKinds.lamp.nextState(0), 0);
      expect(() => FittingKinds.switch2.nextState(5), throwsRangeError);
    });

    test('unknown kind throws', () {
      expect(() => FittingKinds.of('dimmer'), throwsArgumentError);
    });
  });

  group('wire ends on screws', () {
    final dbP = TerminalRef.parse('db.P');
    final s1A = TerminalRef.parse('s1.A');
    final s1B = TerminalRef.parse('s1.B');

    test('other end of a wire', () {
      final w = Wire(dbP, s1A);
      expect(w.other(dbP), s1A);
      expect(w.other(s1A), dbP);
      expect(() => w.other(s1B), throwsArgumentError);
    });

    test('wires at a screw and landed count', () {
      final wiring = Wiring(given: [Wire(dbP, s1A)]).add(Wire(s1A, s1B));
      expect(wiring.at(s1A), hasLength(2));
      expect(wiring.at(TerminalRef.parse('db.N')), isEmpty);
      expect(wiring.landedCount([dbP, s1A, s1B, TerminalRef.parse('db.N')]), 3);
    });
  });
}
