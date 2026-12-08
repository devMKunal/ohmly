import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/features/room/domain/entities/room.dart';
import 'package:ohmly/features/room/domain/usecases/run_walk.dart';
import 'package:ohmly/features/room/presentation/widgets/short_flash.dart';
import 'package:ohmly/features/room/presentation/widgets/walk/walk_stage.dart';
import 'package:ohmly/features/room/presentation/widgets/walk/walker_painter.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../helpers/fakes.dart';

void main() {
  // c06_l04's own wiring names: crossed travellers pass, one traveller
  // fails on the second trip up, s1.L2 to N shorts at the first flip.
  Future<int> pump(
    WidgetTester tester,
    Room room, {
    bool reducedMotion = false,
  }) async {
    var finished = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reducedMotion),
          child: Scaffold(
            body: SingleChildScrollView(
              child: WalkStage(
                room: room,
                scene: room.scene!,
                lanes: room.lanes!,
                routes: const [],
                report: const RunWalk(WalkRunner())(room)!,
                onFinished: () => finished++,
              ),
            ),
          ),
        ),
      ),
    );
    addTearDown(() => expect(finished, lessThanOrEqualTo(1)));
    return finished;
  }

  Finder walker() => find.byWidgetPredicate(
    (w) => w is CustomPaint && w.painter is WalkerPainter,
  );

  String line(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const ValueKey('walk-line'))).data!;

  testWidgets('starts at the door, then flips S1 and the lamp comes on', (
    tester,
  ) async {
    await pump(tester, paintedStairs(placed: stairsCrossed));
    expect(walker(), findsOneWidget);
    expect(find.text(AppStrings.start), findsOneWidget);
    expect(line(tester), contains(AppStrings.walker));

    await tester.pump(const Duration(seconds: 2));
    expect(find.text(AppStrings.walkStep(1, 4)), findsOneWidget);
    expect(line(tester), contains('Stair-foot switch'));
    expect(
      line(tester),
      contains(AppStrings.shouldBe(AppStrings.theLamp, AppStrings.on)),
    );
    // Let the walk run out.
    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets(
    'a wrong wiring: the walker stops with a shrug and the walk ends',
    (tester) async {
      var done = 0;
      final room = paintedStairs(placed: stairsOneTraveller);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: WalkStage(
                room: room,
                scene: room.scene!,
                lanes: room.lanes!,
                routes: const [],
                report: const RunWalk(WalkRunner())(room)!,
                onFinished: () => done++,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 13));
      expect(
        line(tester),
        AppStrings.stayed(AppStrings.theLamp, AppStrings.off),
      );
      final painter =
          tester.widget<CustomPaint>(walker()).painter! as WalkerPainter;
      expect(painter.pose.name, 'shrug');
      await tester.pump(const Duration(seconds: 5));
      expect(done, 1);
    },
  );

  testWidgets(
    'a short: the MCB trips, the room goes dark and the short flashes',
    (tester) async {
      await pump(tester, paintedStairs(placed: stairsShort));
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(ShortFlash), findsOneWidget);
      final lever = tester.widget<McbLever>(find.byType(McbLever));
      expect(lever.tripped, isTrue);
      expect(
        line(tester),
        anyOf(contains('Stair-foot switch'), AppStrings.tripped),
      );
      await tester.pump(const Duration(seconds: 5));
      expect(line(tester), AppStrings.tripped);
      await tester.pump(const Duration(seconds: 5));
    },
  );

  testWidgets('Skip ends the walk at once', (tester) async {
    var done = 0;
    final room = paintedStairs(placed: stairsCrossed);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: WalkStage(
              room: room,
              scene: room.scene!,
              lanes: room.lanes!,
              routes: const [],
              report: const RunWalk(WalkRunner())(room)!,
              onFinished: () => done++,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('walk-skip')));
    expect(done, 1);
    await tester.pump(const Duration(seconds: 30));
    expect(done, 1);
  });

  testWidgets('reduced motion skips the walk and shows its end', (
    tester,
  ) async {
    var done = 0;
    final room = paintedStairs(placed: stairsCrossed);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: SingleChildScrollView(
              child: WalkStage(
                room: room,
                scene: room.scene!,
                lanes: room.lanes!,
                routes: const [],
                report: const RunWalk(WalkRunner())(room)!,
                onFinished: () => done++,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(done, 1);
    expect(find.text(AppStrings.walkStep(4, 4)), findsOneWidget);
  });
}
