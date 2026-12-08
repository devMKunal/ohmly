import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';
import 'package:test/test.dart';

Wire w(String a, String b) => Wire.parse(a, b);

void main() {
  const chainer = RunChainer();
  final x = {'db': 0.0, 's1': 1.0, 'lamp1': 2.0, 'lamp2': 3.0, 'lamp3': 4.0};

  test('a star of neutrals from the DB becomes one loop along the run', () {
    final star = [
      w('db.N', 'lamp3.N'),
      w('db.N', 'lamp1.N'),
      w('db.N', 'lamp2.N'),
    ];
    expect(chainer.chain(star, (id) => x[id]!), [
      w('db.N', 'lamp1.N'),
      w('lamp1.N', 'lamp2.N'),
      w('lamp2.N', 'lamp3.N'),
    ]);
  });

  test('keeps nets apart and keeps their screws', () {
    final wires = [
      w('db.P', 's1.A'),
      w('s1.B', 'lamp2.L'),
      w('s1.B', 'lamp1.L'),
      w('db.N', 'lamp2.N'),
      w('lamp1.N', 'db.N'),
    ];
    final chained = chainer.chain(wires, (id) => x[id]!);
    expect(chained, hasLength(wires.length));
    expect(chained, contains(w('lamp1.L', 's1.B')));
    expect(chained, contains(w('lamp1.L', 'lamp2.L')));
    Set<Set<TerminalRef>> nets(List<Wire> ws) {
      final out = <Set<TerminalRef>>[];
      for (final wire in ws) {
        final hit = out.where((n) => n.contains(wire.a) || n.contains(wire.b));
        final merged = {wire.a, wire.b, for (final n in hit) ...n};
        out
          ..removeWhere((n) => n.contains(wire.a) || n.contains(wire.b))
          ..add(merged);
      }
      return out.toSet();
    }

    expect(
      nets(chained).map((n) => n.map((t) => '$t').toSet()).toSet(),
      nets(wires).map((n) => n.map((t) => '$t').toSet()).toSet(),
    );
  });
}
