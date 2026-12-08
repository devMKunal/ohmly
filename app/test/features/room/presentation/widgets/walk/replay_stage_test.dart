import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/features/room/domain/entities/room.dart';
import 'package:ohmly/features/room/domain/usecases/build_replay.dart';
import 'package:ohmly/features/room/domain/usecases/run_walk.dart';
import 'package:ohmly/features/room/presentation/widgets/current_pulse.dart';
import 'package:ohmly/features/room/presentation/widgets/room_scene_view.dart';
import 'package:ohmly/features/room/presentation/widgets/walk/replay_stage.dart';
import 'package:ohmly/features/room/presentation/widgets/walk/walker_painter.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../helpers/fakes.dart';

void main() {
  Future<int> pump(WidgetTester tester, Room room, int index) async {
    var closed = 0;
    final replay = const BuildReplay(MomentTracer())(
      room,
      index: index,
      walk: const RunWalk(WalkRunner())(room),
    )!;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ReplayStage(
              room: room,
              scene: room.scene!,
              lanes: room.lanes!,
              routes: const [],
              replay: replay,
              onClose: () => closed++,
            ),
          ),
        ),
      ),
    );
    await tester.ensureVisible(find.byKey(const ValueKey('replay-close')));
    await tester.tap(find.byKey(const ValueKey('replay-close')));
    return closed;
  }

  Map<String, LoadState> loads(WidgetTester tester) =>
      tester.widget<RoomSceneView>(find.byType(RoomSceneView)).loads;

  testWidgets('replays a failed flip slowly: before, the reach, after', (
    tester,
  ) async {
    final room = paintedStairs(placed: stairsOneTraveller);
    final closed = await pump(tester, room, 3);
    expect(closed, 1);
    expect(
      find.text(
        '${AppStrings.replaying} · 4. ${AppStrings.flipRow('Stair-foot switch')}',
      ),
      findsOneWidget,
    );
    expect(
      find.text(AppStrings.stayed(AppStrings.theLamp, AppStrings.off)),
      findsOneWidget,
    );
    // Before the flip: s1 still on.
    expect(
      tester.widget<RoomSceneView>(find.byType(RoomSceneView)).switchStates,
      {'s1': 1, 's2': 1},
    );
    final pulse = tester.widget<CurrentPulse>(find.byType(CurrentPulse));
    expect(pulse.period, greaterThan(const Duration(seconds: 1)));

    await tester.pump(const Duration(seconds: 3));
    expect(
      tester.widget<RoomSceneView>(find.byType(RoomSceneView)).switchStates,
      {'s1': 0, 's2': 1},
    );
    expect(loads(tester)['lamp1'], LoadState.off);
    await tester.pump(const Duration(seconds: 2));
    final walker =
        tester
                .widget<CustomPaint>(
                  find.byWidgetPredicate(
                    (w) => w is CustomPaint && w.painter is WalkerPainter,
                  ),
                )
                .painter!
            as WalkerPainter;
    expect(walker.pose.name, 'shrug');

    await tester.tap(find.byKey(const ValueKey('replay-again')));
    await tester.pump();
    await tester.pump();
    expect(
      tester.widget<RoomSceneView>(find.byType(RoomSceneView)).switchStates,
      {'s1': 1, 's2': 1},
    );
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a short replays with the room dark', (tester) async {
    final room = paintedStairs(placed: stairsShort);
    await pump(tester, room, 1);
    await tester.pump(const Duration(seconds: 5));
    final scene = tester.widget<RoomSceneView>(find.byType(RoomSceneView));
    expect(scene.tripped, isTrue);
    expect(scene.short, hasLength(2));
    expect(scene.sparkAt, 's1');
  });
}
