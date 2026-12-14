import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/features/chapter_finale/domain/entities/chapter_finale.dart';
import 'package:ohmly/features/chapter_finale/presentation/bloc/chapter_finale_cubit.dart';
import 'package:ohmly/features/chapter_finale/presentation/bloc/chapter_finale_state.dart';
import 'package:ohmly/features/chapter_finale/presentation/widgets/chapter_finale_view.dart';
import 'package:ohmly/features/chapter_finale/presentation/widgets/festival_lights.dart';
import 'package:ohmly/features/town/domain/usecases/build_town.dart';
import 'package:ohmly/features/town/presentation/widgets/street_home_art.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

class _MockCubit extends MockCubit<ChapterFinaleState>
    implements ChapterFinaleCubit {}

void main() {
  late _MockCubit cubit;
  final ch1 = [for (var n = 1; n <= 8; n++) 'c01_l0$n'];
  const two = Bulbs(solved: true, withinPar: true, noHints: false);

  ChapterFinale finale({bool withNext = true}) {
    final town = const BuildTown()(
      [...ch1, if (withNext) 'c02_l01'].map(levelEntry).toList(),
      {
        for (final id in ch1)
          id: progressFor(
            id,
            bulbs: id == 'c01_l03'
                ? two
                : const Bulbs(solved: true, withinPar: true, noHints: true),
          ),
      },
    );
    return ChapterFinale(
      area: town.area(1),
      nextArea: withNext ? town.area(2) : null,
    );
  }

  setUp(() => cubit = _MockCubit());

  Future<GoRouter> pump(WidgetTester tester, ChapterFinaleState state) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => cubit.state).thenReturn(state);
    final router = GoRouter(
      initialLocation: '/finale',
      routes: [
        GoRoute(path: '/', builder: (_, s) => Text('town ${s.uri}')),
        GoRoute(
          path: '/street/:c',
          builder: (_, s) => Text('street ${s.pathParameters['c']}'),
        ),
        GoRoute(
          path: '/finale',
          builder: (_, _) => Scaffold(
            body: BlocProvider<ChapterFinaleCubit>.value(
              value: cubit,
              child: const ChapterFinaleView(),
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();
    return router;
  }

  testWidgets('the lit street, festival lights, the bulb total', (
    tester,
  ) async {
    await pump(tester, ChapterFinaleReady(finale()));
    await tester.pumpAndSettle();
    expect(find.byType(StreetHomeArt), findsNWidgets(8));
    expect(find.byType(FestivalLights), findsOneWidget);
    expect(
      find.text(AppStrings.chapterComplete(1).toUpperCase()),
      findsOneWidget,
    );
    expect(
      find.text(AppStrings.areaLit(AppStrings.areaNames[1]!)),
      findsOneWidget,
    );
    expect(find.text(AppStrings.bulbsOf(23, 24)), findsOneWidget);
    expect(find.text(AppStrings.homesLitOf(8, 8)), findsOneWidget);
  });

  testWidgets('Open the next area goes to the town, revealing it', (
    tester,
  ) async {
    final router = await pump(tester, ChapterFinaleReady(finale()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('finale-next-area')));
    await tester.pumpAndSettle();
    expect(router.state.uri.toString(), '/?reveal=2');
  });

  testWidgets('no next area yet: coming soon and Back to town', (tester) async {
    final router = await pump(
      tester,
      ChapterFinaleReady(finale(withNext: false)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('finale-next-area')), findsNothing);
    expect(find.text(AppStrings.moreAreasSoon), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('finale-town')));
    await tester.pumpAndSettle();
    expect(router.state.uri.toString(), '/');
  });

  testWidgets('Back to the street', (tester) async {
    final router = await pump(tester, ChapterFinaleReady(finale()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('finale-street')));
    await tester.pumpAndSettle();
    expect(router.state.uri.toString(), '/street/1');
  });
}
