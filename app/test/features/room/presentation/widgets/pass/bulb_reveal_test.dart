import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/core/constants/app_constants.dart';
import 'package:ohmly/features/room/presentation/widgets/glass_bulb.dart';
import 'package:ohmly/features/room/presentation/widgets/pass/bulb_reveal.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  List<bool> lit(WidgetTester tester) => [
    for (final b in tester.widgetList<GlassBulb>(find.byType(GlassBulb))) b.lit,
  ];

  Future<void> pump(
    WidgetTester tester,
    Bulbs bulbs,
    VoidCallback onDone, {
    bool noAnimations = false,
  }) => tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(disableAnimations: noAnimations),
      child: MaterialApp(
        home: Scaffold(
          body: BulbReveal(bulbs: bulbs, onDone: onDone),
        ),
      ),
    ),
  );

  testWidgets('earned bulbs click on one by one, then the room may light', (
    tester,
  ) async {
    var done = 0;
    await pump(
      tester,
      const Bulbs(solved: true, withinPar: false, noHints: true),
      () => done++,
    );
    expect(lit(tester), [false, false, false]);
    await tester.pump(); // starts after the first frame
    await tester.pump(AppDurations.bulbClickOn * 1.1);
    expect(lit(tester), [true, false, false]);
    await tester.pump(AppDurations.bulbClickOn);
    expect(lit(tester), [true, false, false], reason: 'not within par');
    await tester.pump(AppDurations.bulbClickOn);
    expect(lit(tester), [true, false, true]);
    expect(done, 0);
    await tester.pumpAndSettle();
    expect(done, 1);
  });

  testWidgets('with animations off the bulbs show at once', (tester) async {
    var done = 0;
    await pump(
      tester,
      const Bulbs(solved: true, withinPar: true, noHints: true),
      () => done++,
      noAnimations: true,
    );
    await tester.pump();
    await tester.pump();
    expect(lit(tester), [true, true, true]);
    expect(done, 1);
  });
}
