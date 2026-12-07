import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:test/test.dart';

void main() {
  const picker = ScrewPicker();
  final fittings = [
    const Fitting(id: 'db', kind: FittingKinds.db, anchor: 'a'),
    const Fitting(id: 's1', kind: FittingKinds.switch1, anchor: 'b'),
  ];
  final dbP = TerminalRef.parse('db.P');
  final s1A = TerminalRef.parse('s1.A');
  final s1B = TerminalRef.parse('s1.B');

  PickOutcome pick(TerminalRef? held, TerminalRef picked, [Wiring? w]) =>
      picker.pick(
        fittings: fittings,
        wiring: w ?? Wiring.empty,
        held: held,
        picked: picked,
      );

  test('the first screw starts a wire', () {
    final o = pick(null, dbP);
    expect(o, isA<WireStarted>().having((o) => o.end, 'end', dbP));
  });

  test('a second screw lands it', () {
    final o = pick(dbP, s1A) as WirePlaced;
    expect(o.wire, Wire(dbP, s1A));
    expect(o.wiring.placed, {Wire(dbP, s1A)});
  });

  test('both ends in one fitting make a jumper', () {
    final o = pick(s1A, s1B) as WirePlaced;
    expect(o.wire.isJumper, isTrue);
  });

  test('tapping the held screw again lets it go', () {
    expect(pick(dbP, dbP), isA<WireCancelled>());
  });

  test('an existing wire is rejected, given or placed', () {
    final given = Wiring(given: [Wire(dbP, s1A)]);
    expect(
      pick(s1A, dbP, given),
      isA<PickRejected>().having(
        (o) => o.reason,
        'reason',
        PickRejection.duplicateWire,
      ),
    );
  });

  test('a screw that is not in the room is rejected', () {
    for (final ref in [TerminalRef.parse('x.P'), TerminalRef.parse('db.Q')]) {
      expect(
        pick(null, ref),
        isA<PickRejected>().having(
          (o) => o.reason,
          'reason',
          PickRejection.unknownScrew,
        ),
      );
    }
  });

  test('undo skips locked hint wires', () {
    final w = Wiring(given: [Wire(dbP, s1A)])
        .add(Wire(s1B, dbP))
        .lock(Wire(s1A, s1B));
    expect(picker.undo(w).placed, {Wire(s1A, s1B)});
    expect(picker.undo(picker.undo(w)).placed, {Wire(s1A, s1B)});
  });

  test('undo removes the last placed wire and keeps given ones', () {
    final w = Wiring(given: [Wire(dbP, s1A)])
        .add(Wire(s1B, dbP))
        .add(Wire(s1A, s1B));
    final once = picker.undo(w);
    expect(once.placed, {Wire(s1B, dbP)});
    final empty = picker.undo(picker.undo(once));
    expect(empty.placed, isEmpty);
    expect(empty.given, {Wire(dbP, s1A)});
  });
}
