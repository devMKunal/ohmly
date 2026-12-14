import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/features/town/domain/entities/town.dart';
import 'package:ohmly/features/town/domain/usecases/build_town.dart';
import 'package:ohmly/features/town/presentation/art/town_layout.dart';
import 'package:ohmly/features/town/presentation/bloc/town_cubit.dart';
import 'package:ohmly/features/town/presentation/bloc/town_state.dart';
import 'package:ohmly/features/town/presentation/widgets/area_badge.dart';
import 'package:ohmly/features/town/presentation/widgets/town_view.dart';

import '../../../../helpers/fakes.dart';

class _MockCubit extends MockCubit<TownState> implements TownCubit {}

final _levels = [
  levelEntry('c01_l01', title: 'Finish the lamp wiring'),
  levelEntry('c01_l02', title: 'Wire the switch room'),
  levelEntry('c06_l04', title: 'Staircase'),
];

Town _town([Map<String, String> solved = const {}]) => const BuildTown()(
  _levels,
  {for (final id in solved.keys) id: progressFor(id)},
);

/// The town's lights keep moving, so it never settles: pump a while.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late _MockCubit cubit;

  setUp(() {
    cubit = _MockCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
  });

  Future<GoRouter> pump(
    WidgetTester tester,
    TownState state, {
    int? revealing,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => cubit.state).thenReturn(state);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: BlocProvider<TownCubit>.value(
              value: cubit,
              child: TownView(revealing: revealing),
            ),
          ),
          routes: [
            GoRoute(
              path: 'street/:chapter',
              builder: (_, s) => Text('street ${s.pathParameters['chapter']}'),
            ),
            GoRoute(path: 'levels', builder: (_, _) => const Text('levels')),
          ],
        ),
        GoRoute(
          path: '/room/:id',
          builder: (_, s) => Text('room ${s.pathParameters['id']}'),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();
    return router;
  }

  testWidgets('shows the bulb total, the current chapter and Continue', (
    tester,
  ) async {
    await pump(tester, TownReady(_town({'c01_l01': ''})));
    expect(find.text(AppStrings.bulbsTotal(3)), findsOneWidget);
    expect(find.text(AppStrings.chapterTitles[1]!), findsOneWidget);
    expect(
      find.text(AppStrings.continueLevel('1-2', 'Wire the switch room')),
      findsOneWidget,
    );
    // Chapter 1 is current: its name shows on the town.
    expect(find.byType(CurrentAreaChip), findsOneWidget);
    expect(find.text(AppStrings.areaNames[1]!), findsOneWidget);
    expect(find.byType(AreaBadge), findsNWidgets(8));
  });

  testWidgets('Continue opens the next level', (tester) async {
    await pump(tester, TownReady(_town()));
    await tester.tap(find.byKey(const ValueKey('town-continue')));
    await _settle(tester);
    expect(find.text('room c01_l01'), findsOneWidget);
  });

  testWidgets('tapping an open plot walks into its street', (tester) async {
    await pump(tester, TownReady(_town()));
    await tester.tap(find.byKey(const ValueKey('town-area-1')));
    await _settle(tester);
    expect(find.text('street 1'), findsOneWidget);
  });

  testWidgets("a rail dot opens its chapter's street", (tester) async {
    await pump(tester, TownReady(_town()));
    await tester.tap(find.byKey(const ValueKey('rail-1')));
    await _settle(tester);
    expect(find.text('street 1'), findsOneWidget);
  });

  testWidgets('a locked chapter\'s rail dot does nothing', (tester) async {
    await pump(tester, TownReady(_town()));
    await tester.tap(find.byKey(const ValueKey('rail-6')));
    await _settle(tester);
    expect(find.textContaining(RegExp(r'^street ')), findsNothing);
  });

  testWidgets('a locked chapter does not open', (tester) async {
    await pump(tester, TownReady(_town()));
    final locked = find.byKey(const ValueKey('town-area-6'));
    expect(
      tester.getSemantics(locked).label,
      contains(AppStrings.opensAfter(6)),
    );
    await tester.tap(locked);
    await _settle(tester);
    expect(find.textContaining(RegExp(r'^street ')), findsNothing);
  });

  testWidgets('the list button opens All levels', (tester) async {
    await pump(tester, TownReady(_town()));
    await tester.tap(find.bySemanticsLabel(AppStrings.allLevelsButton));
    await _settle(tester);
    expect(find.text('levels'), findsOneWidget);
  });

  testWidgets('a tap on the ground of an open plot enters it', (tester) async {
    await pump(tester, TownReady(_town()));
    final scene = find.byKey(const ValueKey('town-ground'));
    final box = tester.getRect(scene);
    final centre = TownLayout.plotCentre(1);
    final scale = box.width / TownLayout.width;
    await tester.tapAt(
      box.topLeft + Offset(centre.x * scale, (centre.y + 10) * scale),
    );
    await _settle(tester);
    expect(find.text('street 1'), findsOneWidget);
  });

  testWidgets('shows the failure key', (tester) async {
    await pump(tester, const TownFailed(ContentFailure()));
    expect(find.text('errorContent'), findsOneWidget);
  });

  group('after a chapter finale', () {
    final chapter1 = {
      for (final id in ['c01_l01', 'c01_l02']) id: id,
    };

    testWidgets('the newly opened area glows and a card offers to start it', (
      tester,
    ) async {
      // Chapter 1's two built levels solved: chapter 2 opens.
      final town = const BuildTown()(
        [..._levels, levelEntry('c02_l01')],
        {for (final id in chapter1.keys) id: progressFor(id)},
      );
      final router = await pump(tester, TownReady(town), revealing: 2);
      await _settle(tester);
      expect(find.byKey(const ValueKey('town-reveal')), findsOneWidget);
      expect(find.byKey(const ValueKey('town-reveal-glow')), findsOneWidget);
      expect(find.text(AppStrings.areaNames[2]!), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('town-reveal-start')));
      await _settle(tester);
      expect(router.state.uri.toString(), '/street/2');
    });

    testWidgets('no reveal for a locked or unknown area', (tester) async {
      await pump(tester, TownReady(_town()), revealing: 6);
      await _settle(tester);
      expect(find.byKey(const ValueKey('town-reveal')), findsNothing);
      expect(find.byKey(const ValueKey('town-reveal-glow')), findsNothing);
      await pump(tester, TownReady(_town()), revealing: 42);
      await _settle(tester);
      expect(find.byKey(const ValueKey('town-reveal')), findsNothing);
    });
  });
}
