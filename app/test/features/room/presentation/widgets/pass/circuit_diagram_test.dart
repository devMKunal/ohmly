import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/core/constants/app_constants.dart';
import 'package:ohmly/features/room/domain/entities/fitting_names.dart';
import 'package:ohmly/features/room/presentation/widgets/pass/circuit_diagram.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  const fittings = [
    Fitting(id: 'db', kind: FittingKinds.db, anchor: 'a', name: 'DB'),
    Fitting(
      id: 's1',
      kind: FittingKinds.switch1,
      anchor: 'b',
      name: 'Door switch',
    ),
    Fitting(id: 'lamp1', kind: FittingKinds.lamp, anchor: 'c'),
  ];
  final schematic = const SchematicBuilder().build(
    fittings: fittings,
    wiring: Wiring(
      placed: [
        Wire.parse('db.P', 's1.A'),
        Wire.parse('s1.B', 'lamp1.L'),
        Wire.parse('db.N', 'lamp1.N'),
      ],
    ),
  )!;

  Future<void> pump(WidgetTester tester, double width) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: CircuitDiagram(
              schematic: schematic,
              names: FittingNames.of(fittings),
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('draws the diagram and names the named fittings in a key', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, 360);
    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(CircuitDiagram),
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is CircuitDiagramPainter,
        ),
      ),
    );
    final painter = paint.painter! as CircuitDiagramPainter;
    expect(painter.unit, lessThanOrEqualTo(AppSizes.diagramUnitMax));
    expect(find.text('S1 Door switch'), findsOneWidget);
    expect(find.textContaining('LAMP1'), findsNothing);
    expect(
      find.bySemanticsLabel(RegExp('^Circuit diagram of your wiring')),
      findsOne,
    );
    semantics.dispose();
  });

  testWidgets('too narrow: keeps its size and scrolls sideways', (
    tester,
  ) async {
    await pump(tester, 120);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    final painter =
        tester
                .widget<CustomPaint>(
                  find.byWidgetPredicate(
                    (w) =>
                        w is CustomPaint && w.painter is CircuitDiagramPainter,
                  ),
                )
                .painter!
            as CircuitDiagramPainter;
    expect(painter.unit, AppSizes.diagramUnitMin);
  });

  test('designations are ids in capitals', () {
    expect(CircuitDiagram.designation('s1'), 'S1');
  });
}
