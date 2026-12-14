import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/core/constants/app_constants.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/features/room/domain/entities/chapter_progress.dart';
import 'package:ohmly/features/room/domain/entities/room.dart';
import 'package:ohmly/features/room/domain/entities/room_pass.dart';
import 'package:ohmly/features/room/domain/usecases/build_room_pass.dart';
import 'package:ohmly/features/room/domain/usecases/run_room_check.dart';
import 'package:ohmly/features/room/domain/usecases/trace_current.dart';
import 'package:ohmly/features/room/presentation/widgets/glass_bulb.dart';
import 'package:ohmly/features/room/presentation/widgets/pass/chapter_strip.dart';
import 'package:ohmly/features/room/presentation/widgets/pass/circuit_diagram.dart';
import 'package:ohmly/features/room/presentation/widgets/pass/pass_view.dart';
import 'package:ohmly/features/room/presentation/widgets/room_scene_view.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../helpers/fakes.dart';

void main() {
  late Room room;
  late RoomPass pass;

  setUp(() async {
    room = await demoRoom();
    pass = const BuildRoomPass(
      RunRoomCheck(CircuitSimulator()),
      TraceCurrent(CurrentFlow()),
      SchematicBuilder(),
    )(room);
  });

  Future<void> pump(
    WidgetTester tester, {
    RoomPass? passOverride,
    Room? roomOverride,
    Bulbs bulbs = const Bulbs(solved: true, withinPar: true, noHints: true),
    VoidCallback? onClose,
    VoidCallback? onReplay,
    VoidCallback? onNext,
    VoidCallback? onLight,
    VoidCallback? onFinish,
    bool saveFailure = false,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PassView(
            room: roomOverride ?? room,
            pass: passOverride ?? pass,
            bulbs: bulbs,
            routes: const [],
            passedCases: 2,
            cases: 2,
            onClose: onClose ?? () {},
            onReplay: onReplay ?? () {},
            onNext: onNext,
            onLightUpHome: onLight,
            onFinishChapter: onFinish,
            saveFailure: saveFailure,
          ),
        ),
      ),
    );
  }

  Future<void> pumpPainted(WidgetTester tester) {
    final bare = paintedStairs();
    final painted = bare.copyWith(wiring: Wiring(placed: bare.solution));
    return pump(
      tester,
      roomOverride: painted,
      passOverride: const BuildRoomPass(
        RunRoomCheck(CircuitSimulator()),
        TraceCurrent(CurrentFlow()),
        SchematicBuilder(),
      )(painted),
    );
  }

  testWidgets('covers the room: bulbs in the middle, options at the bottom', (
    tester,
  ) async {
    await pump(tester, onNext: () {}, onLight: () {});
    final screen = tester.getRect(find.byType(PassView));
    final bulbs = tester.getRect(find.byType(GlassBulb).first);
    final next = tester.getRect(find.byKey(const ValueKey('pass-next')));
    expect(bulbs.center.dy, greaterThan(screen.height * 0.25));
    expect(bulbs.center.dy, lessThan(screen.height * 0.75));
    expect(next.top, greaterThan(screen.height * 0.6));
    expect(find.text(AppStrings.wellDone), findsOneWidget);
    expect(find.text(AppStrings.wiresAgainstPar(2, 2)), findsNothing);
    expect(
      find.text(AppStrings.wiresAgainstPar(room.wiring.placedCount, room.par)),
      findsOneWidget,
    );
    expect(find.text(AppStrings.casesPassed(2, 2)), findsOneWidget);
    expect(find.text(AppStrings.replayLevel), findsOneWidget);
    expect(find.text(AppStrings.lightUpHome), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('the room behind is blurred, frozen and not tappable', (
    tester,
  ) async {
    await pumpPainted(tester);
    expect(find.byKey(const ValueKey('pass-frost')), findsOneWidget);
    final scene = tester.widget<RoomSceneView>(
      find.byKey(const ValueKey('pass-scene')),
    );
    expect(scene.live, isEmpty);
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('pass-scene')),
        matching: find.byType(RepaintBoundary),
      ),
      findsWidgets,
    );
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('pass-scene')),
        matching: find.byType(IgnorePointer),
      ),
      findsWidgets,
    );
    await tester.pumpAndSettle();
  });

  testWidgets('less motion: a plain dark layer, no blur', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpPainted(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pass-frost')), findsNothing);
    expect(find.byKey(const ValueKey('pass-scene')), findsOneWidget);
  });

  testWidgets('the diagram shows with no extra tap', (tester) async {
    await pump(tester, onNext: () {}, onLight: () {});
    await tester.pumpAndSettle();
    expect(find.byType(CircuitDiagram), findsOneWidget);
    expect(find.text(AppStrings.diagramCaption), findsOneWidget);
    final bulbs = tester.getRect(find.byType(GlassBulb).first);
    final diagram = tester.getRect(find.byType(CircuitDiagram));
    final next = tester.getRect(find.byKey(const ValueKey('pass-next')));
    expect(diagram.top, greaterThan(bulbs.bottom));
    expect(diagram.bottom, lessThanOrEqualTo(next.top));
  });

  testWidgets('no diagram: the score alone', (tester) async {
    await pump(
      tester,
      passOverride: RoomPass(
        litStates: pass.litStates,
        lit: pass.lit,
        live: pass.live,
        diagram: null,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CircuitDiagram), findsNothing);
    expect(find.text(AppStrings.diagramCaption), findsNothing);
  });

  testWidgets('the room behind is lit from the first frame and stays so', (
    tester,
  ) async {
    await pumpPainted(tester);
    RoomSceneView scene() =>
        tester.widget<RoomSceneView>(find.byKey(const ValueKey('pass-scene')));
    final lit = scene().loads;
    expect(lit.values, isNotEmpty);
    expect(lit.values.every((s) => s == LoadState.off), isFalse);
    await tester.pumpAndSettle();
    expect(scene().loads, same(lit));
    expect(scene().live, isEmpty);
  });

  testWidgets('the bulbs click on one by one', (tester) async {
    await pump(tester);
    await tester.pump();
    await tester.pump(AppDurations.bulbClickOn * 2);
    expect(tester.widget<GlassBulb>(find.byType(GlassBulb).last).lit, isFalse);
    await tester.pumpAndSettle();
    expect(tester.widget<GlassBulb>(find.byType(GlassBulb).last).lit, isTrue);
  });

  testWidgets('the phone\'s back closes the pass, not the level', (
    tester,
  ) async {
    var closed = 0;
    await pump(tester, onClose: () => closed++);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(closed, 1);
    expect(find.byType(PassView), findsOneWidget);
  });

  testWidgets('every option calls back', (tester) async {
    final taps = <String>[];
    await pump(
      tester,
      onNext: () => taps.add('next'),
      onReplay: () => taps.add('replay'),
      onLight: () => taps.add('home'),
      onClose: () => taps.add('close'),
    );
    await tester.pumpAndSettle();
    for (final key in ['pass-next', 'pass-replay', 'room-light-home']) {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.tap(find.byKey(ValueKey(key)));
    }
    await tester.ensureVisible(find.text(AppStrings.backToRoom));
    await tester.tap(find.text(AppStrings.backToRoom));
    expect(taps, ['next', 'replay', 'home', 'close']);
  });

  testWidgets('no next level and no home: Replay and Back only', (
    tester,
  ) async {
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('pass-next')), findsNothing);
    expect(find.byKey(const ValueKey('room-light-home')), findsNothing);
    expect(find.text(AppStrings.replayLevel), findsOneWidget);
  });

  testWidgets('missing bulbs: a nudge to try for all of them', (tester) async {
    await pump(
      tester,
      bulbs: const Bulbs(solved: true, withinPar: false, noHints: true),
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.tryForAllBulbs), findsOneWidget);
  });

  testWidgets('says when the result could not be saved', (tester) async {
    await pump(tester, saveFailure: true);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.saveFailed), findsOneWidget);
  });

  ChapterProgress chapter({int lit = 4, bool justCompleted = false}) =>
      ChapterProgress(
        chapter: 1,
        homes: [
          for (var k = 0; k < 8; k++)
            k < lit
                ? const Bulbs(solved: true, withinPar: true, noHints: false)
                : (k < 7 ? Bulbs.none : null),
        ],
        current: lit,
        justCompleted: justCompleted,
      );

  testWidgets('the street of homes sits on top once the chapter is known', (
    tester,
  ) async {
    await pump(tester, onNext: () {});
    await tester.pumpAndSettle();
    expect(find.byType(ChapterStrip), findsNothing);

    await pump(
      tester,
      passOverride: pass.withFollowUp(chapter: chapter()),
      onNext: () {},
    );
    await tester.pumpAndSettle();
    expect(find.byType(ChapterStrip), findsOneWidget);
    expect(find.text(AppStrings.homesLitOf(4, 8)), findsOneWidget);
    final strip = tester.getRect(find.byType(ChapterStrip));
    final bulbs = tester.getRect(find.byType(GlassBulb).first);
    expect(strip.bottom, lessThan(bulbs.top));
    expect(find.byKey(const ValueKey('pass-next')), findsOneWidget);
    expect(find.text(AppStrings.streetComplete), findsNothing);
  });

  testWidgets('the pass that completes the chapter offers Finish chapter', (
    tester,
  ) async {
    var finished = 0;
    await pump(
      tester,
      passOverride: pass.withFollowUp(
        nextLevelId: 'c02_l01',
        chapter: chapter(lit: 8, justCompleted: true),
      ),
      onNext: () {},
      onLight: () {},
      onFinish: () => finished++,
    );
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.streetComplete), findsOneWidget);
    expect(find.byKey(const ValueKey('pass-next')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('pass-finish')));
    expect(finished, 1);
  });
}
