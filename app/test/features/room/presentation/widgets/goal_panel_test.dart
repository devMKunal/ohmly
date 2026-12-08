import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/features/room/presentation/widgets/goal_panel.dart';
import 'package:ohmly/features/room/presentation/widgets/result_badge.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  Future<void> pump(WidgetTester tester, GoalPanel panel) =>
      tester.pumpWidget(MaterialApp(home: Scaffold(body: panel)));

  testWidgets('a room with no switch: the brief, then what each lamp must '
      'do, not yet tested', (tester) async {
    await pump(
      tester,
      const GoalPanel(
        brief: 'Light both lamps at full brightness.',
        scenarios: [
          Scenario(
            switches: {},
            expect: {
              'lamp2': ExpectedLoad.bright,
              'lamp1': ExpectedLoad.bright,
            },
          ),
        ],
      ),
    );
    expect(find.text(AppStrings.goal), findsOneWidget);
    expect(find.text('Light both lamps at full brightness.'), findsOneWidget);
    expect(find.text('lamp1 bright, lamp2 bright'), findsOneWidget);
    final badge = tester.widget<ResultBadge>(find.byType(ResultBadge));
    expect(badge.passed, isNull);
  });

  testWidgets('switch cases show positions and loads; toggles read as a '
      'rule; no brief, no brief line', (tester) async {
    await pump(
      tester,
      GoalPanel(
        scenarios: const [
          Scenario(switches: {'s1': 1}, expect: {'lamp1': ExpectedLoad.on}),
          Scenario(switches: {'s1': 0}, expect: {'lamp1': ExpectedLoad.off}),
        ],
        toggles: [
          ToggleCheck(load: 'lamp1', switches: ['s2', 's1']),
        ],
      ),
    );
    expect(find.text('s1 ON: lamp1 on'), findsOneWidget);
    expect(find.text('s1 OFF: lamp1 off'), findsOneWidget);
    expect(
      find.text('Each flip of s1 or s2 turns lamp1 on or off'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('goal-brief')), findsNothing);
    expect(find.byType(ResultBadge), findsNWidgets(3));
  });
}
