import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/features/room/presentation/widgets/glass_bulb.dart';
import 'package:ohmly/features/town/domain/entities/town.dart';
import 'package:ohmly/features/town/domain/usecases/build_town.dart';
import 'package:ohmly/features/town/presentation/bloc/street_cubit.dart';
import 'package:ohmly/features/town/presentation/bloc/street_state.dart';
import 'package:ohmly/features/town/presentation/widgets/street_home_art.dart';
import 'package:ohmly/features/town/presentation/widgets/street_scene.dart';
import 'package:ohmly/features/town/presentation/widgets/street_view.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

class _MockCubit extends MockCubit<StreetState> implements StreetCubit {}

const _two = Bulbs(solved: true, withinPar: true, noHints: false);

ChapterArea _street() => const BuildTown()(
  [
    levelEntry('c01_l01', title: 'One'),
    levelEntry('c01_l02', title: 'Two'),
    levelEntry('c01_l03', title: 'Three'),
  ],
  {
    'c01_l01': progressFor('c01_l01'),
    'c01_l02': progressFor('c01_l02', bulbs: _two),
  },
).area(1);

HomeLights _lightsOf(WidgetTester tester, int number) =>
    tester.widget<StreetHomeArt>(find.byKey(ValueKey('home-$number'))).lights;

void main() {
  late _MockCubit cubit;

  setUp(() {
    cubit = _MockCubit();
    when(() => cubit.load(any())).thenAnswer((_) async {});
  });

  Future<GoRouter> pump(
    WidgetTester tester,
    StreetState state, {
    bool reducedMotion = false,
    Size screen = const Size(390, 844),
  }) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (reducedMotion) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }
    when(() => cubit.state).thenReturn(state);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: BlocProvider<StreetCubit>.value(
              value: cubit,
              child: const StreetView(chapter: 1),
            ),
          ),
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

  testWidgets("each home's lights follow its saved bulbs", (tester) async {
    await pump(tester, StreetReady(_street()));
    expect(_lightsOf(tester, 1), (porch: true, ground: true, first: true));
    expect(_lightsOf(tester, 2), (porch: true, ground: true, first: false));
    expect(_lightsOf(tester, 3), noLights);
    expect(find.text('${ChapterArea.maxBulbs}'), findsNothing);
    expect(find.text('5/24\n${AppStrings.bulbsWord}'), findsOneWidget);
    // The next home is the first one not solved.
    expect(find.text('1-3 Three'), findsOneWidget);
  });

  testWidgets('a home marker opens its level; return reloads', (tester) async {
    final router = await pump(tester, StreetReady(_street()));
    await tester.tap(find.byKey(const ValueKey('street-node-2')));
    await tester.pumpAndSettle();
    expect(find.text('room c01_l02'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    verify(() => cubit.load(1)).called(1);
  });

  testWidgets('homes without a level cannot be opened', (tester) async {
    await pump(tester, StreetReady(_street()));
    final soon = find.byKey(const ValueKey('street-node-6'));
    expect(tester.getSemantics(soon).label, contains(AppStrings.homeNotBuilt));
    await tester.tap(soon);
    await tester.pumpAndSettle();
    expect(find.textContaining('room'), findsNothing);
  });

  testWidgets('Play opens the next home', (tester) async {
    await pump(tester, StreetReady(_street()));
    await tester.tap(find.byKey(const ValueKey('street-play')));
    await tester.pumpAndSettle();
    expect(find.text('room c01_l03'), findsOneWidget);
  });

  testWidgets('arriving bulbs fly in one by one, lighting the home', (
    tester,
  ) async {
    await pump(tester, StreetReady(_street(), arriving: 'c01_l02'));
    // Waiting in a row: the home is still dark, two bulbs in the air.
    expect(_lightsOf(tester, 2), noLights);
    expect(find.byType(GlassBulb), findsNWidgets(2));
    // The other homes keep their lights.
    expect(_lightsOf(tester, 1), (porch: true, ground: true, first: true));

    await tester.pump(const Duration(milliseconds: 1300));
    expect(_lightsOf(tester, 2), (porch: true, ground: false, first: false));
    verifyNever(() => cubit.arrivalShown());

    await tester.pump(const Duration(seconds: 2));
    expect(_lightsOf(tester, 2), (porch: true, ground: true, first: false));
    expect(find.byType(GlassBulb), findsNothing);
    verify(() => cubit.arrivalShown()).called(1);
  });

  testWidgets('with reduced motion the bulbs land at once', (tester) async {
    await pump(
      tester,
      StreetReady(_street(), arriving: 'c01_l01'),
      reducedMotion: true,
    );
    await tester.pump();
    expect(_lightsOf(tester, 1), (porch: true, ground: true, first: true));
    expect(find.byType(GlassBulb), findsNothing);
    verify(() => cubit.arrivalShown()).called(1);
  });

  testWidgets('a locked street says so', (tester) async {
    final locked = const BuildTown()([
      levelEntry('c01_l01'),
      levelEntry('c06_l04'),
    ], {}).area(6);
    await pump(tester, StreetReady(locked));
    expect(find.text(AppStrings.chapterLocked), findsOneWidget);
  });

  testWidgets('on a tall phone the street fills the screen edge to edge', (
    tester,
  ) async {
    await pump(tester, StreetReady(_street()), screen: const Size(448, 998));
    final scene = tester.getRect(find.byType(StreetScene));
    expect(scene.width, closeTo(448, 0.01));
    expect(scene.height, closeTo(998, 0.01));
  });

  testWidgets('a street with homes still to build says more are coming', (
    tester,
  ) async {
    const three = Bulbs(solved: true, withinPar: true, noHints: true);
    final done = const BuildTown()(
      [levelEntry('c01_l01')],
      {'c01_l01': progressFor('c01_l01', bulbs: three)},
    ).area(1);
    await pump(tester, StreetReady(done));
    expect(find.text(AppStrings.streetBuiltLit), findsOneWidget);
    expect(find.text(AppStrings.streetAllLit), findsNothing);
  });
}
