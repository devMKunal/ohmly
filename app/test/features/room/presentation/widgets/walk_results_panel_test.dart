import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/features/room/domain/usecases/run_walk.dart';
import 'package:ohmly/features/room/presentation/widgets/lamp_state_chip.dart';
import 'package:ohmly/features/room/presentation/widgets/result_badge.dart';
import 'package:ohmly/features/room/presentation/widgets/walk_results_panel.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

void main() {
  Future<List<int>> pump(WidgetTester tester, List<Wire> placed) async {
    final tapped = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: WalkResultsPanel(
              report: const RunWalk(WalkRunner())(stairRoom(placed: placed))!,
              loadCount: 1,
              onReplay: tapped.add,
            ),
          ),
        ),
      ),
    );
    return tapped;
  }

  testWidgets('a passing walk: one passed row per step', (tester) async {
    final tapped = await pump(tester, stairsCrossed);
    expect(find.text('1. ${AppStrings.start}'), findsOneWidget);
    expect(find.text('2. ${AppStrings.flipRow('S1')}'), findsOneWidget);
    expect(
      find.text('5 ${AppStrings.of} 5 ${AppStrings.passedOf}'),
      findsOneWidget,
    );
    expect(
      tester
          .widgetList<ResultBadge>(find.byType(ResultBadge))
          .map((b) => b.passed),
      everyElement(isTrue),
    );
    expect(find.text(AppStrings.tapToReplay), findsNothing);
    await tester.tap(find.byKey(const ValueKey('walk-row-1')));
    expect(tapped, isEmpty);
  });

  testWidgets('the failing row says why and replays on tap; later rows wait', (
    tester,
  ) async {
    final tapped = await pump(tester, stairsOneTraveller);
    expect(
      find.text('3 ${AppStrings.of} 5 ${AppStrings.passedOf}'),
      findsOneWidget,
    );
    // The wrong lamp's chip shows what it did and what it should be.
    final chip = tester.widget<LampStateChip>(
      find.byKey(const ValueKey('walk-lamp-3-lamp1')),
    );
    expect(chip.actual, LoadState.off);
    expect(chip.shouldBe, isNotNull);
    expect(
      tester
          .widget<LampStateChip>(
            find.byKey(const ValueKey('walk-lamp-2-lamp1')),
          )
          .shouldBe,
      isNull,
    );
    expect(find.text(AppStrings.notReached), findsOneWidget);
    expect(find.text(AppStrings.tapToReplay), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('walk-row-3')));
    await tester.tap(find.byKey(const ValueKey('walk-row-4')));
    expect(tapped, [3]);
  });

  testWidgets('a short reads as an MCB trip', (tester) async {
    await pump(tester, stairsShort);
    expect(find.text(AppStrings.mcbShort), findsOneWidget);
    expect(find.textContaining(AppStrings.tripped), findsOneWidget);
  });
}
