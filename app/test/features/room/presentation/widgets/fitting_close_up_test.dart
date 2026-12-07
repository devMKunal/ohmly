import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/features/room/presentation/widgets/brass_screw.dart';
import 'package:ohmly/features/room/presentation/widgets/close_up/back_box_layout.dart';
import 'package:ohmly/features/room/presentation/widgets/fitting_chips.dart';
import 'package:ohmly/features/room/presentation/widgets/fitting_close_up.dart';
import 'package:ohmly/features/room/presentation/widgets/wire_status.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  const s1 = Fitting(id: 's1', kind: FittingKinds.switch1, anchor: 'a');
  const db = Fitting(id: 'db', kind: FittingKinds.db, anchor: 'b');
  final wiring = Wiring(given: [Wire.parse('db.P', 's1.A')]);

  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );

  testWidgets('close-up: big screws, wire ends, taps and close', (
    tester,
  ) async {
    final picked = <TerminalRef>[];
    var closed = false;
    await pump(
      tester,
      FittingCloseUp(
        fitting: s1,
        wiring: wiring,
        held: TerminalRef.parse('s1.B'),
        onScrew: picked.add,
        onClose: () => closed = true,
      ),
    );

    expect(find.byType(BrassScrew), findsNWidgets(2));
    expect(find.text('${AppStrings.inside} S1'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('A · ${AppStrings.phase} · db.P'), findsOneWidget);
    expect(find.text('B: ${AppStrings.noWireYet}'), findsOneWidget);
    final held = tester.widget<BrassScrew>(
      find.byWidgetPredicate((w) => w is BrassScrew && w.label == 's1.B'),
    );
    expect(held.held, isTrue);

    await tester.ensureVisible(find.bySemanticsLabel('s1.A'));
    await tester.tap(find.bySemanticsLabel('s1.A'));
    expect(picked, [TerminalRef.parse('s1.A')]);
    await tester.ensureVisible(find.text(AppStrings.closeBox));
    await tester.tap(find.text(AppStrings.closeBox));
    expect(closed, isTrue);
  });

  testWidgets('close-up: a hint wire says it is locked', (tester) async {
    await pump(
      tester,
      FittingCloseUp(
        fitting: s1,
        wiring: wiring.lock(Wire.parse('s1.B', 'db.P')),
        held: null,
        onScrew: (_) {},
        onClose: () {},
      ),
    );
    expect(
      find.text('B · ${AppStrings.phase} · db.P (${AppStrings.hintLocked})'),
      findsOneWidget,
    );
  });

  testWidgets('close-up: neutral wire is named neutral', (tester) async {
    final w = Wire.parse('db.N', 's1.B');
    await pump(
      tester,
      SingleChildScrollView(
        child: FittingCloseUp(
          fitting: s1,
          wiring: Wiring(given: [w]),
          held: null,
          roles: {w: WireRole.neutral},
          onScrew: (_) {},
          onClose: () {},
        ),
      ),
    );
    expect(find.text('B · ${AppStrings.neutral} · db.N'), findsOneWidget);
  });

  test('back box spreads screws evenly and centred', () {
    for (final n in [1, 2, 3, 4]) {
      final c = BackBoxLayout.screws(n);
      expect(c, hasLength(n));
      final mid = (c.first.dx + c.last.dx) / 2;
      expect(mid, closeTo(BackBoxLayout.size.width / 2, 1e-9));
    }
  });

  testWidgets('chips show landed screws and open a fitting', (tester) async {
    final opened = <String>[];
    await pump(
      tester,
      FittingChips(
        fittings: const [db, s1],
        wiring: wiring,
        openFittingId: null,
        onOpen: opened.add,
      ),
    );
    expect(find.text('db · 1 ${AppStrings.of} 2'), findsOneWidget);
    expect(find.text('s1 · 1 ${AppStrings.of} 2'), findsOneWidget);
    await tester.tap(find.text('s1 · 1 ${AppStrings.of} 2'));
    expect(opened, ['s1']);
  });

  testWidgets('status line: hint, held end, rejection', (tester) async {
    await pump(tester, const WireStatus(held: null, rejection: null));
    expect(find.text(AppStrings.openHint), findsOneWidget);

    await pump(
      tester,
      WireStatus(held: TerminalRef.parse('db.P'), rejection: null),
    );
    expect(find.textContaining('db.P'), findsOneWidget);

    await pump(
      tester,
      WireStatus(
        held: TerminalRef.parse('db.P'),
        rejection: PickRejection.duplicateWire,
      ),
    );
    expect(find.text(AppStrings.alreadyWired), findsOneWidget);
  });

  test('screw painter repaints only when held changes', () {
    const p = BrassScrewPainter(held: true);
    expect(p.shouldRepaint(const BrassScrewPainter(held: true)), isFalse);
    expect(p.shouldRepaint(const BrassScrewPainter(held: false)), isTrue);
  });
}
