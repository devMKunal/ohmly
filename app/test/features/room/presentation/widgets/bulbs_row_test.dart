import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/features/room/presentation/widgets/bulbs_row.dart';
import 'package:ohmly/features/room/presentation/widgets/glass_bulb.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  testWidgets('draws 3 glass bulbs, lit by rule, middle one larger', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: BulbsRow(
              bulbs: Bulbs(solved: true, withinPar: false, noHints: true),
            ),
          ),
        ),
      ),
    );

    final bulbs = tester.widgetList<GlassBulb>(find.byType(GlassBulb)).toList();
    expect(bulbs.map((b) => b.lit), [true, false, true]);
    expect(bulbs[1].width, greaterThan(bulbs[0].width));
    expect(
      find.bySemanticsLabel('${AppStrings.withinPar} ${AppStrings.off}'),
      findsOneWidget,
    );
  });

  test('repaints only when lit changes', () {
    const on = GlassBulbPainter(lit: true);
    expect(on.shouldRepaint(const GlassBulbPainter(lit: true)), isFalse);
    expect(on.shouldRepaint(const GlassBulbPainter(lit: false)), isTrue);
  });
}
