import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/features/room/presentation/widgets/lamp_state_chip.dart';
import 'package:ohmly/features/room/presentation/widgets/scene_bulb.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  Future<void> pump(WidgetTester tester, LampStateChip chip) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: chip)),
        ),
      );

  testWidgets('a right lamp: its bulb as it was, name and state', (
    tester,
  ) async {
    await pump(
      tester,
      const LampStateChip(name: 'Bay 1 lamp', actual: LoadState.bright),
    );
    expect(find.textContaining('Bay 1 lamp BRIGHT'), findsOneWidget);
    expect(find.textContaining('should be'), findsNothing);
    final bulb = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((c) => c.painter)
        .whereType<SceneBulbPainter>()
        .single;
    expect(bulb.state, LoadState.bright);
  });

  testWidgets('a wrong lamp says what it should be', (tester) async {
    await pump(
      tester,
      const LampStateChip(
        name: 'Porch lamp',
        actual: LoadState.dim,
        shouldBe: ExpectedLoad.bright,
      ),
    );
    expect(
      find.textContaining('Porch lamp DIM · should be BRIGHT'),
      findsOneWidget,
    );
  });
}
