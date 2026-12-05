import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/features/room/presentation/bloc/room_bloc.dart';
import 'package:ohmly/features/room/presentation/bloc/room_event.dart';
import 'package:ohmly/features/room/presentation/bloc/room_state.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/features/room/presentation/widgets/room_view.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

class _MockRoomBloc extends MockBloc<RoomEvent, RoomState>
    implements RoomBloc {}

void main() {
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
}
