import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/bootstrap.dart';
import 'package:ohmly/core/config/flavor.dart';
import 'package:ohmly/core/di/injector.dart';
import 'package:ohmly/features/room/presentation/widgets/lamp_view.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  setUp(() async {
    await getIt.reset();
    configureDependencies(Flavor.dev);
  });

  testWidgets('tapping the switch lights the lamp', (tester) async {
    await tester.pumpWidget(const OhmlyApp(flavor: Flavor.dev));
    await tester.pumpAndSettle();
    await tester.tap(find.text('One lamp, one switch'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);

    await tester.tap(find.text('s1: OFF'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.lightbulb), findsOneWidget);
    expect(find.text('s1: ON'), findsOneWidget);
  });

  testWidgets('series room: both lamps dim when the switch is on', (
    tester,
  ) async {
    await tester.pumpWidget(const OhmlyApp(flavor: Flavor.dev));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Two lamps in series (dim)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('s1: OFF'));
    await tester.pumpAndSettle();
    final lamps = tester.widgetList<LampView>(find.byType(LampView));
    expect(lamps.map((l) => l.state), [LoadState.dim, LoadState.dim]);
  });
}
