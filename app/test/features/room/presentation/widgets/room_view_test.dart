import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/features/room/presentation/bloc/room_bloc.dart';
import 'package:ohmly/features/room/presentation/bloc/room_event.dart';
import 'package:ohmly/features/room/presentation/bloc/room_state.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/features/room/domain/entities/room.dart';
import 'package:ohmly/features/room/domain/usecases/build_replay.dart';
import 'package:ohmly/features/room/domain/usecases/build_room_pass.dart';
import 'package:ohmly/features/room/domain/usecases/run_room_check.dart';
import 'package:ohmly/features/room/domain/usecases/run_walk_test.dart';
import 'package:ohmly/features/room/domain/usecases/trace_current.dart';
import 'package:ohmly/features/room/presentation/widgets/pass/pass_view.dart';
import 'package:ohmly/features/room/domain/usecases/find_short_path.dart';
import 'package:ohmly/features/room/domain/usecases/route_room.dart';
import 'package:ohmly/features/room/domain/usecases/run_walk.dart';
import 'package:ohmly/features/room/presentation/widgets/fitting_chips.dart';
import 'package:ohmly/features/room/presentation/widgets/room_scene_view.dart';
import 'package:ohmly/features/room/presentation/widgets/goal_panel.dart';
import 'package:ohmly/features/room/presentation/widgets/room_view.dart';
import 'package:ohmly/features/room/presentation/widgets/test_results_panel.dart';
import 'package:ohmly/features/room/presentation/widgets/short_flash.dart';
import 'package:ohmly/features/room/presentation/widgets/walk/replay_stage.dart';
import 'package:ohmly/features/room/presentation/widgets/walk/walk_stage.dart';
import 'package:ohmly/features/room/presentation/widgets/walk_results_panel.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

class _MockRoomBloc extends MockBloc<RoomEvent, RoomState>
    implements RoomBloc {}

void main() {
  group('hints', hintTests);

  late _MockRoomBloc bloc;

  setUp(() => bloc = _MockRoomBloc());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: BlocProvider<RoomBloc>.value(
          value: bloc,
          child: const RoomView(),
        ),
      ),
    ),
  );

  testWidgets('before Walk · Test the goal list shows the cases', (
    tester,
  ) async {
    final room = await demoRoom();
    when(() => bloc.state).thenReturn(
      RoomReady(
        room: room,
        switchStates: const {'s1': 0},
        check: const SimResult(
          mcbTripped: false,
          loads: {'lamp1': LoadState.off},
          voltages: {'lamp1': 0},
          warnings: [],
        ),
      ),
    );
    await pump(tester);
    final goal = tester.widget<GoalPanel>(find.byType(GoalPanel));
    expect(goal.scenarios, room.scenarios);
    expect(find.byType(TestResultsPanel), findsNothing);
  });

  testWidgets('shows a lit lamp and sends SwitchFlipped on tap', (
    tester,
  ) async {
    when(() => bloc.state).thenReturn(
      RoomReady(
        room: await demoRoom(),
        switchStates: const {'s1': 1},
        check: const SimResult(
          mcbTripped: false,
          loads: {'lamp1': LoadState.bright},
          voltages: {'lamp1': 1},
          warnings: [],
        ),
      ),
    );
    await pump(tester);
    expect(find.byIcon(Icons.lightbulb), findsOneWidget);

    await tester.tap(find.text('s1: ON'));
    verify(() => bloc.add(const SwitchFlipped('s1'))).called(1);
  });

  testWidgets('shows the MCB trip and the switch-on-neutral alerts', (
    tester,
  ) async {
    when(() => bloc.state).thenReturn(
      RoomReady(
        room: await demoRoom(),
        switchStates: const {'s1': 0},
        check: const SimResult(
          mcbTripped: true,
          loads: {'lamp1': LoadState.off},
          voltages: {'lamp1': 0},
          warnings: [SwitchOnNeutral('lamp1')],
        ),
      ),
    );
    await pump(tester);
    expect(find.text(AppStrings.mcbTripped), findsOneWidget);
    expect(find.text(AppStrings.switchOnNeutral), findsOneWidget);
  });

  testWidgets('a live holder in a room with no switch blames the open '
      'neutral, not a switch', (tester) async {
    when(() => bloc.state).thenReturn(
      RoomReady(
        room: await demoRoom(),
        switchStates: const {'s1': 0},
        check: const SimResult(
          mcbTripped: false,
          loads: {'lamp1': LoadState.off},
          voltages: {'lamp1': 0},
          warnings: [LiveHolderOpenCircuit('lamp1')],
        ),
      ),
    );
    await pump(tester);
    expect(find.text(AppStrings.liveHolderOpenCircuit), findsOneWidget);
    expect(find.text(AppStrings.switchOnNeutral), findsNothing);
  });

  testWidgets('Walk · Test sends TestPressed; results and bulbs show', (
    tester,
  ) async {
    final room = await demoRoom();
    final report = const ScenarioRunner().run(
      fittings: room.fittings,
      wiring: room.wiring,
      scenarios: room.scenarios,
    );
    when(() => bloc.state).thenReturn(
      RoomReady(
        room: room,
        switchStates: const {'s1': 0},
        check: const SimResult(
          mcbTripped: false,
          loads: {'lamp1': LoadState.off},
          voltages: {'lamp1': 0},
          warnings: [],
        ),
        report: report,
        bulbs: const Bulbs(solved: true, withinPar: true, noHints: false),
      ),
    );
    await pump(tester);

    expect(find.text(AppStrings.casePassed), findsNWidgets(2));
    expect(find.text(AppStrings.caseFailed), findsNothing);
    expect(
      find.bySemanticsLabel('${AppStrings.solved} ${AppStrings.on}'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('${AppStrings.noHints} ${AppStrings.off}'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text(AppStrings.walkTest));
    await tester.tap(find.text(AppStrings.walkTest));
    verify(() => bloc.add(const TestPressed())).called(1);
  });

  group('after a pass', () {
    Future<RoomReady> passed(String id) async {
      final demo = await demoRoom();
      return RoomReady(
        room: Room(
          id: id,
          title: demo.title,
          fittings: demo.fittings,
          wiring: demo.wiring,
        ),
        switchStates: const {'s1': 0},
        check: const SimResult(
          mcbTripped: false,
          loads: {'lamp1': LoadState.off},
          voltages: {'lamp1': 0},
          warnings: [],
        ),
        bulbs: const Bulbs(solved: true, withinPar: true, noHints: false),
      );
    }

    testWidgets('Light up the home goes to its street with the bulbs', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(await passed('c01_l02'));
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(
              body: BlocProvider<RoomBloc>.value(
                value: bloc,
                child: const RoomView(),
              ),
            ),
          ),
          GoRoute(
            path: '/street/:chapter',
            builder: (_, s) => Text('street ${s.uri}'),
          ),
        ],
      );
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      final button = find.byKey(const ValueKey('room-light-home'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('street /street/1?arrive=c01_l02'), findsOneWidget);
    });

    testWidgets('a room outside the chapters has no home to light', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(await passed('demo_one_lamp'));
      await pump(tester);
      expect(find.byKey(const ValueKey('room-light-home')), findsNothing);
    });
  });

  testWidgets('after a passed walk the pass card opens; Back and Replay '
      'close it', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final room = await demoRoom();
    final pass = const BuildRoomPass(
      RunRoomCheck(CircuitSimulator()),
      TraceCurrent(CurrentFlow()),
      SchematicBuilder(),
    )(room);
    when(() => bloc.state).thenReturn(
      RoomReady(
        room: room,
        switchStates: const {'s1': 0},
        check: const RunRoomCheck(CircuitSimulator())(room, const {'s1': 0}),
        report: const RunWalkTest(ScenarioRunner())(room),
        bulbs: const Bulbs(solved: true, withinPar: true, noHints: true),
        pass: pass,
      ),
    );
    await pump(tester);
    expect(find.byType(PassView), findsOneWidget);
    expect(find.byType(GoalPanel), findsNothing);
    expect(find.text(AppStrings.walkTest), findsNothing);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(AppStrings.backToRoom));
    await tester.tap(find.text(AppStrings.backToRoom));
    verify(() => bloc.add(const PassClosed())).called(1);
    await tester.ensureVisible(find.text(AppStrings.replayLevel));
    await tester.tap(find.text(AppStrings.replayLevel));
    verify(() => bloc.add(const PassClosed())).called(1);
    verify(() => bloc.add(const StartOverPressed())).called(1);
  });

  testWidgets('shows the failure message key', (tester) async {
    when(() => bloc.state).thenReturn(const RoomLoadFailed(ContentFailure()));
    await pump(tester);
    expect(find.text('errorContent'), findsOneWidget);
  });

  testWidgets('says when a passed result could not be saved', (tester) async {
    when(() => bloc.state).thenReturn(
      RoomReady(
        room: await demoRoom(),
        switchStates: const {'s1': 0},
        check: const SimResult(
          mcbTripped: false,
          loads: {'lamp1': LoadState.off},
          voltages: {'lamp1': 0},
          warnings: [],
        ),
        bulbs: const Bulbs(solved: true, withinPar: true, noHints: true),
        saveFailure: const StorageFailure(),
      ),
    );
    await pump(tester);
    await tester.ensureVisible(find.text(AppStrings.saveFailed));
    expect(find.text(AppStrings.saveFailed), findsOneWidget);
  });

  testWidgets('My best shows only with a saved best and sends MyBestPressed', (
    tester,
  ) async {
    when(() => bloc.state).thenReturn(
      RoomReady(
        room: await demoRoom(),
        switchStates: const {'s1': 0},
        check: const SimResult(
          mcbTripped: false,
          loads: {'lamp1': LoadState.off},
          voltages: {'lamp1': 0},
          warnings: [],
        ),
        best: [Wire.parse('db.N', 's1.A')],
        resumed: true,
      ),
    );
    await pump(tester);
    expect(find.text(AppStrings.resumed), findsOneWidget);
    await tester.ensureVisible(find.text(AppStrings.myBest));
    await tester.tap(find.text(AppStrings.myBest));
    verify(() => bloc.add(const MyBestPressed())).called(1);
  });

  testWidgets('warns when the lamp L and N are swapped', (tester) async {
    when(() => bloc.state).thenReturn(
      RoomReady(
        room: await demoRoom(),
        switchStates: const {'s1': 1},
        check: const SimResult(
          mcbTripped: false,
          loads: {'lamp1': LoadState.bright},
          voltages: {'lamp1': 1},
          warnings: [LampPolaritySwapped('lamp1')],
        ),
      ),
    );
    await pump(tester);
    await tester.ensureVisible(find.text(AppStrings.lampPolaritySwapped));
    expect(find.text(AppStrings.lampPolaritySwapped), findsOneWidget);
  });

  group('walk', () {
    Future<RoomReady> tested(List<Wire> placed) async {
      final room = paintedStairs(placed: placed);
      final states = {for (final s in room.switches) s.id: 0};
      return RoomReady(
        room: room,
        switchStates: states,
        check: const CircuitSimulator().simulate(
          fittings: room.fittings,
          wiring: room.wiring,
          switchStates: states,
        ),
        report: const ScenarioRunner().run(
          fittings: room.fittings,
          wiring: room.wiring,
          toggles: room.toggles,
          safety: room.safety,
        ),
        walk: const RunWalk(WalkRunner())(room),
        layout: const RouteRoom(LaneRouter())(room),
      );
    }

    testWidgets('while walking: the walk plays, controls and results wait', (
      tester,
    ) async {
      final state = (await tested(stairsOneTraveller))
          .copyWith(walkPlaying: true);
      when(() => bloc.state).thenReturn(state);
      await pump(tester);
      expect(find.byType(WalkStage), findsOneWidget);
      expect(find.text(AppStrings.walkTest), findsNothing);
      expect(find.byType(WalkResultsPanel), findsNothing);

      await tester.tap(find.byKey(const ValueKey('walk-skip')));
      verify(() => bloc.add(const WalkFinished())).called(1);
      await tester.pump(const Duration(seconds: 30));
    });

    testWidgets('after the walk: one row per step, a failed row replays', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(await tested(stairsOneTraveller));
      await pump(tester);
      expect(find.byType(WalkStage), findsNothing);
      final row = find.byKey(const ValueKey('walk-row-3'));
      await tester.ensureVisible(row);
      await tester.tap(row);
      verify(() => bloc.add(const ReplayRequested(3))).called(1);
    });

    testWidgets('a replay takes the room\'s place until closed', (
      tester,
    ) async {
      final state = await tested(stairsOneTraveller);
      when(() => bloc.state).thenReturn(
        state.copyWith(
          replay: () => const BuildReplay(MomentTracer())(
            state.room,
            index: 3,
            walk: state.walk,
          ),
        ),
      );
      await pump(tester);
      expect(find.byType(ReplayStage), findsOneWidget);
      expect(find.byType(FittingChips), findsNothing);
      final close = find.byKey(const ValueKey('replay-close'));
      await tester.ensureVisible(close);
      await tester.tap(close);
      verify(() => bloc.add(const ReplayClosed())).called(1);
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('a tripped room drops the MCB lever and flashes the short', (
      tester,
    ) async {
      final room = paintedStairs(placed: stairsShort);
      const states = {'s1': 1, 's2': 0};
      when(() => bloc.state).thenReturn(
        RoomReady(
          room: room,
          switchStates: states,
          check: const CircuitSimulator().simulate(
            fittings: room.fittings,
            wiring: room.wiring,
            switchStates: states,
          ),
          short: const FindShortPath(ShortPath())(room, states),
          layout: const RouteRoom(LaneRouter())(room),
        ),
      );
      await pump(tester);
      expect(tester.widget<McbLever>(find.byType(McbLever)).tripped, isTrue);
      expect(find.byType(ShortFlash), findsOneWidget);
      expect(
        tester.widget<RoomSceneView>(find.byType(RoomSceneView)).sparkAt,
        's1',
      );
      await tester.pump(const Duration(seconds: 1));
    });
  });
}

void hintTests() {
  late _MockRoomBloc bloc;

  setUp(() => bloc = _MockRoomBloc());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: BlocProvider<RoomBloc>.value(
          value: bloc,
          child: const RoomView(),
        ),
      ),
    ),
  );

  const dark = SimResult(
    mcbTripped: false,
    loads: {'lamp1': LoadState.off},
    voltages: {'lamp1': 0},
    warnings: [],
  );

  testWidgets('Hint shows the tokens, sends HintPressed and names the cost', (
    tester,
  ) async {
    when(() => bloc.state).thenReturn(
      RoomReady(
        room: await demoRoom(),
        switchStates: const {'s1': 0},
        check: dark,
        hintTokens: 3,
      ),
    );
    await pump(tester);
    expect(find.text(AppStrings.hintCostsBulb), findsOneWidget);
    await tester.ensureVisible(find.text('${AppStrings.hint} · 3'));
    await tester.tap(find.text('${AppStrings.hint} · 3'));
    verify(() => bloc.add(const HintPressed())).called(1);
  });

  testWidgets('a hint notice replaces the cost line', (tester) async {
    when(() => bloc.state).thenReturn(
      RoomReady(
        room: await demoRoom(),
        switchStates: const {'s1': 0},
        check: dark,
        hintTokens: 0,
        hintNotice: HintNotice.noTokens,
      ),
    );
    await pump(tester);
    expect(find.text(AppStrings.hintNoTokens), findsOneWidget);
    expect(find.text(AppStrings.hintCostsBulb), findsNothing);
  });

  testWidgets('Undo is off when only hint wires are placed', (tester) async {
    final demo = await demoRoom();
    final hint = Wire.parse('db.N', 'lamp1.N');
    when(() => bloc.state).thenReturn(
      RoomReady(
        room: demo.copyWith(wiring: Wiring().lock(hint)),
        switchStates: const {'s1': 0},
        check: dark,
        hintTokens: 2,
      ),
    );
    await pump(tester);
    final undo = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text(AppStrings.undo),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(undo.onPressed, isNull);
    // A hint is used: the cost line has done its job.
    expect(find.text(AppStrings.hintCostsBulb), findsNothing);
  });

  testWidgets('a streak bonus shows after a pass', (tester) async {
    when(() => bloc.state).thenReturn(
      RoomReady(
        room: await demoRoom(),
        switchStates: const {'s1': 0},
        check: dark,
        hintTokens: 4,
        streakBonus: 1,
      ),
    );
    await pump(tester);
    expect(find.text(AppStrings.streakBonus(1)), findsOneWidget);
  });
}
