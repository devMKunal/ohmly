import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/bootstrap.dart';
import 'package:ohmly/core/config/flavor.dart';
import 'package:ohmly/core/di/injector.dart';

void main() {
  setUp(() async {
    await getIt.reset();
    configureDependencies(Flavor.dev);
  });

  testWidgets('tapping the switch lights the lamp', (tester) async {
    await tester.pumpWidget(const OhmlyApp(flavor: Flavor.dev));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);

    await tester.tap(find.text('s1: OFF'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.lightbulb), findsOneWidget);
    expect(find.text('s1: ON'), findsOneWidget);
  });
}
