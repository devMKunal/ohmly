import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/features/room/presentation/widgets/test_results_panel.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  Future<void> pump(WidgetTester tester, TestReport report) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: TestResultsPanel(report: report)),
        ),
      );

  CaseResult result(
    Scenario s,
    Map<String, LoadState> loads,
    List<String> wrong,
  ) => CaseResult(
    scenario: s,
    result: SimResult(
      mcbTripped: false,
      loads: loads,
      voltages: const {},
      warnings: const [],
    ),
    wrongLoads: wrong,
    unsafe: false,
  );

  const twoBright = Scenario(
    switches: {},
    expect: {'lamp1': ExpectedLoad.bright, 'lamp2': ExpectedLoad.bright},
  );

  testWidgets('a room with no switch names what each lamp must do', (
    tester,
  ) async {
    await pump(
      tester,
      TestReport([
        result(twoBright, const {
          'lamp1': LoadState.bright,
          'lamp2': LoadState.bright,
        }, const []),
      ]),
    );
    expect(find.text('lamp1 bright, lamp2 bright'), findsOneWidget);
    expect(find.text('Pass'), findsOneWidget);
  });

  testWidgets('lamps in series fail and say they are dim, not bright', (
    tester,
  ) async {
    await pump(
      tester,
      TestReport([
        result(
          twoBright,
          const {'lamp1': LoadState.dim, 'lamp2': LoadState.dim},
          const ['lamp1', 'lamp2'],
        ),
      ]),
    );
    expect(find.text('Fail'), findsOneWidget);
    expect(
      find.text('lamp1 is dim, needs bright; lamp2 is dim, needs bright'),
      findsOneWidget,
    );
  });

  testWidgets('switch cases still list the switch positions', (tester) async {
    const s = Scenario(switches: {'s1': 1}, expect: {'lamp1': ExpectedLoad.on});
    await pump(
      tester,
      TestReport([
        result(s, const {'lamp1': LoadState.off}, const ['lamp1']),
      ]),
    );
    expect(find.text('s1 ON'), findsOneWidget);
    expect(find.text('lamp1 is off, needs on'), findsOneWidget);
  });
}
