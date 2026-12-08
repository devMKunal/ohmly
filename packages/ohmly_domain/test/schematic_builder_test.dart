import 'dart:convert';
import 'dart:io';

import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

void main() {
  const builder = SchematicBuilder();
  Fitting f(String id, FittingKind kind) =>
      Fitting(id: id, kind: kind, anchor: id);
  Wiring wires(List<(String, String)> pairs) =>
      Wiring(placed: [for (final (a, b) in pairs) Wire.parse(a, b)]);
  Schematic draw(List<Fitting> fittings, List<(String, String)> pairs) {
    final s = builder.build(fittings: fittings, wiring: wires(pairs));
    expect(s, isNotNull, reason: 'expected a diagram');
    expectNoCrossings(s!);
    return s;
  }

  final db = f('db', FittingKinds.db);
  final lamp1 = f('lamp1', FittingKinds.lamp);
  final lamp2 = f('lamp2', FittingKinds.lamp);
  final lamp3 = f('lamp3', FittingKinds.lamp);

  test('lamps in parallel: one rung each, joined by dots on P and N', () {
    final s = draw(
      [db, lamp1, lamp2, lamp3],
      [
        ('db.P', 'lamp1.L'),
        ('lamp1.L', 'lamp2.L'),
        ('lamp2.L', 'lamp3.L'),
        ('db.N', 'lamp1.N'),
        ('lamp1.N', 'lamp2.N'),
        ('lamp2.N', 'lamp3.N'),
      ],
    );
    final lamps = s.parts.whereType<SchematicLamp>().toList();
    expect(lamps.map((l) => l.fittingId), ['lamp1', 'lamp2', 'lamp3']);
    // Three rows, one under the other, at the same column.
    expect(lamps.map((l) => l.from.x).toSet(), hasLength(1));
    expect(lamps.map((l) => l.from.y).toSet(), hasLength(3));
    final dots = s.parts.whereType<SchematicDot>().toList();
    expect(dots.where((d) => !d.neutral), hasLength(2));
    expect(dots.where((d) => d.neutral), hasLength(2));
    expect(s.parts.whereType<SchematicSupply>().map((p) => p.terminal), [
      'P',
      'N',
    ]);
  });

  test('a junction box is a joint, not a symbol', () {
    final s = draw(
      [db, f('jb1', FittingKinds.junction), lamp1, lamp2],
      [
        ('db.P', 'jb1.T1'),
        ('jb1.T2', 'lamp1.L'),
        ('jb1.T3', 'lamp2.L'),
        ('db.N', 'lamp1.N'),
        ('lamp1.N', 'lamp2.N'),
      ],
    );
    expect(s.symbols.map((x) => x.fittingId), ['lamp1', 'lamp2']);
  });

  test('one-way switch in series before the lamp', () {
    final s = draw(
      [db, f('s1', FittingKinds.switch1), lamp1],
      [('db.P', 's1.A'), ('s1.B', 'lamp1.L'), ('db.N', 'lamp1.N')],
    );
    final sw = s.parts.whereType<SchematicSwitch>().single;
    final lamp = s.parts.whereType<SchematicLamp>().single;
    expect(sw.to.x, lessThan(lamp.from.x));
    expect(sw.from.y, lamp.from.y);
    // Phase up to the lamp, neutral after it.
    final lineIntoLamp = s.parts.whereType<SchematicWire>().firstWhere(
      (w) => w.points.last == lamp.from,
    );
    expect(lineIntoLamp.neutral, isFalse);
  });

  test('two-way pair: both switches on one row, travellers tagged', () {
    final s = draw(
      [db, f('s1', FittingKinds.switch2), f('s2', FittingKinds.switch2), lamp1],
      [
        ('db.P', 's1.C'),
        ('s1.L1', 's2.L1'),
        ('s1.L2', 's2.L2'),
        ('lamp1.L', 's2.C'),
        ('db.N', 'lamp1.N'),
      ],
    );
    final ways = s.parts.whereType<SchematicChangeover>().toList();
    expect(ways.map((w) => w.fittingId), ['s1', 's2']);
    expect(ways.first.common.x, lessThan(ways.first.pivot.x));
    expect(ways.last.common.x, greaterThan(ways.last.pivot.x));
    // Each blade rests on L1, on the top traveller.
    expect(ways.first.l1.y, lessThan(ways.first.l2.y));
    expect(ways.last.l1.y, lessThan(ways.last.l2.y));
    expect(s.parts.whereType<SchematicTag>().map((t) => t.text), ['L1', 'L2']);
  });

  test('crossed travellers: the far switch rests on its lower way', () {
    final s = draw(
      [db, f('s1', FittingKinds.switch2), f('s2', FittingKinds.switch2), lamp1],
      [
        ('db.P', 's1.C'),
        ('s1.L1', 's2.L2'),
        ('s1.L2', 's2.L1'),
        ('lamp1.L', 's2.C'),
        ('db.N', 'lamp1.N'),
      ],
    );
    final far = s.parts.whereType<SchematicChangeover>().last;
    expect(far.l1.y, greaterThan(far.l2.y));
  });

  test('a pair wired from the lamp end is drawn from P', () {
    final s = draw(
      [db, f('s1', FittingKinds.switch2), f('s2', FittingKinds.switch2), lamp1],
      [
        ('db.P', 's2.C'),
        ('s1.L1', 's2.L1'),
        ('s1.L2', 's2.L2'),
        ('lamp1.L', 's1.C'),
        ('db.N', 'lamp1.N'),
      ],
    );
    expect(s.parts.whereType<SchematicChangeover>().map((w) => w.fittingId), [
      's2',
      's1',
    ]);
  });

  test('intermediate switch between the two-ways', () {
    final s = draw(
      [
        db,
        f('s1', FittingKinds.switch2),
        f('s2', FittingKinds.intermediate),
        f('s3', FittingKinds.switch2),
        lamp1,
      ],
      [
        ('db.P', 's1.C'),
        ('s1.L1', 's2.A1'),
        ('s1.L2', 's2.A2'),
        ('s2.B1', 's3.L1'),
        ('s2.B2', 's3.L2'),
        ('lamp1.L', 's3.C'),
        ('db.N', 'lamp1.N'),
      ],
    );
    final mid = s.parts.whereType<SchematicIntermediate>().single;
    expect(mid.fittingId, 's2');
    expect(mid.top.$1.y, lessThan(mid.bottom.$1.y));
    final ways = s.parts.whereType<SchematicChangeover>().toList();
    expect(ways.first.pivot.x, lessThan(mid.top.$1.x));
    expect(ways.last.pivot.x, greaterThan(mid.top.$2.x));
  });

  test('godown: a two-way that branches to a lamp and the next switch', () {
    final s = draw(
      [
        db,
        f('s1', FittingKinds.switch1),
        f('s2', FittingKinds.switch2),
        f('s3', FittingKinds.switch2),
        lamp1,
        lamp2,
        lamp3,
      ],
      [
        ('db.P', 's1.A'),
        ('s1.B', 's2.C'),
        ('lamp1.L', 's2.L1'),
        ('s2.L2', 's3.C'),
        ('lamp2.L', 's3.L1'),
        ('lamp3.L', 's3.L2'),
        ('db.N', 'lamp1.N'),
        ('db.N', 'lamp2.N'),
        ('db.N', 'lamp3.N'),
      ],
    );
    final lamps = {
      for (final l in s.parts.whereType<SchematicLamp>()) l.fittingId: l,
    };
    expect(lamps['lamp1']!.from.y, lessThan(lamps['lamp2']!.from.y));
    expect(lamps['lamp2']!.from.y, lessThan(lamps['lamp3']!.from.y));
    expect(s.parts.whereType<SchematicChangeover>(), hasLength(2));
    expect(s.parts.whereType<SchematicTag>(), isEmpty);
  });

  test('two lamps in series: one after the other on a row', () {
    final s = draw(
      [db, f('s1', FittingKinds.switch1), lamp1, lamp2],
      [
        ('db.P', 's1.A'),
        ('lamp1.L', 'lamp2.L'),
        ('lamp2.N', 's1.B'),
        ('db.N', 'lamp1.N'),
      ],
    );
    final lamps = s.parts.whereType<SchematicLamp>().toList();
    expect(lamps.map((l) => l.fittingId), ['lamp2', 'lamp1']);
    expect(lamps.first.to.x, lessThanOrEqualTo(lamps.last.from.x));
    expect(lamps.first.from.y, lamps.last.from.y);
  });

  test('a switch in the neutral is drawn where it is', () {
    final s = draw(
      [db, f('s1', FittingKinds.switch1), lamp1],
      [('db.P', 'lamp1.L'), ('lamp1.N', 's1.A'), ('s1.B', 'db.N')],
    );
    final sw = s.parts.whereType<SchematicSwitch>().single;
    final lamp = s.parts.whereType<SchematicLamp>().single;
    expect(sw.from.x, greaterThanOrEqualTo(lamp.to.x));
  });

  test('a two-way used as a one-way leaves its spare way bare', () {
    final s = draw(
      [db, f('s1', FittingKinds.switch2), lamp1],
      [('db.P', 's1.C'), ('s1.L1', 'lamp1.L'), ('db.N', 'lamp1.N')],
    );
    final way = s.parts.whereType<SchematicChangeover>().single;
    final touchingL2 = s.parts.whereType<SchematicWire>().where(
      (w) => w.points.contains(way.l2),
    );
    expect(touchingL2, isEmpty);
  });

  test('unwired fittings are left out', () {
    final s = draw(
      [db, lamp1, lamp2, f('s9', FittingKinds.switch1)],
      [('db.P', 'lamp1.L'), ('db.N', 'lamp1.N')],
    );
    expect(s.symbols.map((x) => x.fittingId), ['lamp1']);
  });

  group('no diagram', () {
    Schematic? attempt(List<Fitting> fs, List<(String, String)> pairs) =>
        builder.build(fittings: fs, wiring: wires(pairs));

    test('for a loop (two switches side by side)', () {
      expect(
        attempt(
          [
            db,
            f('s1', FittingKinds.switch1),
            f('s2', FittingKinds.switch1),
            lamp1,
          ],
          [
            ('db.P', 's1.A'),
            ('db.P', 's2.A'),
            ('s1.B', 'lamp1.L'),
            ('s2.B', 'lamp1.L'),
            ('db.N', 'lamp1.N'),
          ],
        ),
        isNull,
      );
    });

    test('for a fitting with no symbol yet', () {
      expect(
        attempt(
          [db, f('fan1', FittingKinds.fan)],
          [('db.P', 'fan1.L'), ('db.N', 'fan1.N')],
        ),
        isNull,
      );
    });

    test('for a short (P and N one net)', () {
      expect(attempt([db, lamp1], [('db.P', 'db.N')]), isNull);
    });

    test('for nothing wired from P', () {
      expect(attempt([db, lamp1], [('db.N', 'lamp1.N')]), isNull);
    });

    test('for a two-way fed from a way', () {
      expect(
        attempt(
          [db, f('s1', FittingKinds.switch2), lamp1, lamp2],
          [
            ('db.P', 's1.L1'),
            ('s1.C', 'lamp1.L'),
            ('s1.L2', 'lamp2.L'),
            ('db.N', 'lamp1.N'),
            ('db.N', 'lamp2.N'),
          ],
        ),
        isNull,
      );
    });

    test('for an intermediate not between two-ways', () {
      expect(
        attempt(
          [db, f('s2', FittingKinds.intermediate), lamp1],
          [('db.P', 's2.A1'), ('s2.B1', 'lamp1.L'), ('db.N', 'lamp1.N')],
        ),
        isNull,
      );
    });
  });

  test('every bundled level\'s stored solution draws with no crossing', () {
    final dir = Directory('../../app/assets/levels');
    for (final file in dir.listSync().whereType<File>()) {
      if (file.path.endsWith('index.json')) continue;
      final level = Level.fromJson(
        jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
      );
      final s = builder.build(
        fittings: level.fittings,
        wiring: Wiring(given: level.given.all, placed: level.solution),
      );
      expect(s, isNotNull, reason: file.path);
      expectNoCrossings(s!);
      final wired = {
        for (final w in [...level.given.all, ...level.solution])
          for (final t in [w.a, w.b]) t.fittingId,
      };
      final drawn = {
        for (final f in level.fittings)
          if (wired.contains(f.id) &&
              !f.kind.isSupply &&
              f.kind != FittingKinds.junction)
            f.id,
      };
      expect(
        s.symbols.map((x) => x.fittingId).toSet(),
        drawn,
        reason: file.path,
      );
    }
  });

  test('same wiring, same drawing', () {
    final fittings = [db, f('s1', FittingKinds.switch1), lamp1];
    final w = [('db.P', 's1.A'), ('s1.B', 'lamp1.L'), ('db.N', 'lamp1.N')];
    String dump(Schematic s) => [
      for (final p in s.parts)
        switch (p) {
          SchematicWire(:final points) => 'w$points',
          SchematicSymbol(:final fittingId, :final labelAt) =>
            '$fittingId@$labelAt',
          _ => p.runtimeType.toString(),
        },
    ].join();
    expect(dump(draw(fittings, w)), dump(draw(fittings, w)));
  });
}

/// No two wire segments cross at a point inside both (a crossing with no
/// junction dot). Segments are horizontal or vertical.
void expectNoCrossings(Schematic s) {
  final segments = [
    for (final w in s.parts.whereType<SchematicWire>())
      for (var i = 0; i + 1 < w.points.length; i++)
        (w.points[i], w.points[i + 1]),
  ];
  bool inside(double v, double a, double b) =>
      v > (a < b ? a : b) + 1e-9 && v < (a < b ? b : a) - 1e-9;
  for (var i = 0; i < segments.length; i++) {
    for (var j = i + 1; j < segments.length; j++) {
      final (a1, a2) = segments[i];
      final (b1, b2) = segments[j];
      final aH = a1.y == a2.y, bH = b1.y == b2.y;
      if (aH == bH) continue;
      final (h1, h2, v1, v2) = aH ? (a1, a2, b1, b2) : (b1, b2, a1, a2);
      if (inside(v1.x, h1.x, h2.x) && inside(h1.y, v1.y, v2.y)) {
        fail('wires cross at (${v1.x}, ${h1.y})');
      }
    }
  }
}
