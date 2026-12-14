import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:ohmly/features/chapter_finale/presentation/widgets/chapter_finale_view.dart';
import 'package:ohmly/features/room/presentation/widgets/pass/pass_view.dart';
import 'package:ohmly/features/town/presentation/widgets/town_view.dart';
import 'package:ohmly/bootstrap.dart';
import 'package:ohmly/core/config/flavor.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/core/constants/editor_strings.dart';
import 'package:ohmly/core/di/injector.dart';
import 'package:ohmly/features/room/presentation/widgets/glass_bulb.dart';
import 'package:ohmly/features/room/presentation/widgets/lamp_view.dart';
import 'package:ohmly/features/room/presentation/widgets/room_scene_view.dart';
import 'package:ohmly/features/room/presentation/widgets/scene_switch.dart';
import 'package:ohmly/features/room/presentation/widgets/wires_counter.dart';
import 'package:ohmly/features/town/presentation/widgets/street_home_art.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  setUp(() async {
    // Live wires pulse forever; with reduced motion they hold still, so
    // pumpAndSettle can settle. The pulse has its own tests.
    TestWidgetsFlutterBinding
        .instance
        .platformDispatcher
        .accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(
      TestWidgetsFlutterBinding
          .instance
          .platformDispatcher
          .clearAccessibilityFeaturesTestValue,
    );
    await getIt.reset();
    configureDependencies(Flavor.dev, database: NativeDatabase.memory());
  });

  testWidgets('tapping the switch lights the lamp', (tester) async {
    await tester.pumpWidget(const OhmlyApp(flavor: Flavor.dev));
    await tester.pumpAndSettle();
    await openAllLevels(tester);
    await tester.scrollUntilVisible(
      find.text('Demo, pre-wired · One lamp, one switch'),
      200,
    );
    await tester.tap(find.text('Demo, pre-wired · One lamp, one switch'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.lightbulb_outline), findsOneWidget);

    await tester.ensureVisible(find.text('s1: OFF'));

    await tester.tap(find.text('s1: OFF'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.lightbulb), findsOneWidget);
    expect(find.text('s1: ON'), findsOneWidget);
  });

  testWidgets('series room: both lamps dim when the switch is on', (
    tester,
  ) async {
    await tester.pumpWidget(const OhmlyApp(flavor: Flavor.dev));
    await tester.pumpAndSettle();
    await openAllLevels(tester);
    await tester.scrollUntilVisible(
      find.text('Demo, pre-wired · Two lamps in series (dim)'),
      200,
    );
    await tester.tap(find.text('Demo, pre-wired · Two lamps in series (dim)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('s1: OFF'));
    await tester.tap(find.text('s1: OFF'));
    await tester.pumpAndSettle();
    final lamps = tester.widgetList<LampView>(find.byType(LampView));
    expect(lamps.map((l) => l.state), [LoadState.dim, LoadState.dim]);
  });

  testWidgets('wire a blank room by tapping screws, then Walk · Test passes', (
    tester,
  ) async {
    await tester.pumpWidget(const OhmlyApp(flavor: Flavor.dev));
    await tester.pumpAndSettle();
    await openAllLevels(tester);
    await tester.scrollUntilVisible(find.text(_porch), 200);
    await tester.tap(find.text(_porch));
    await tester.pumpAndSettle();

    Future<void> screw(String fitting, String ref) async {
      final chip = find.textContaining(RegExp('^$fitting( ·| ✓)'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      final target = find.bySemanticsLabel(ref);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await screw('DB', 'db.P');
    await screw('Porch lamp', 'lamp1.L');
    await screw('Porch lamp', 'lamp1.N');
    await screw('DB', 'db.N');
    expect(wiresCount('2 / 2'), findsOneWidget);

    await tester.ensureVisible(find.text('Walk · Test'));
    await tester.tap(find.text('Walk · Test'));
    await tester.pumpAndSettle();
    // Passed: the pass card over the room.
    expect(find.byType(PassView), findsOneWidget);
    // It fills the screen with no app bar; the phone's back closes it.
    expect(find.byType(AppBar), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(PassView), findsNothing);
    expect(find.byType(AppBar), findsOneWidget);

    // Back on the list, the saved result shows as 3 lit bulbs.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(_porch), 200);
    final row = find.ancestor(
      of: find.text(_porch),
      matching: find.byType(ListTile),
    );
    final lit = tester
        .widgetList<GlassBulb>(
          find.descendant(of: row, matching: find.byType(GlassBulb)),
        )
        .map((b) => b.lit);
    expect(lit, [true, true, true]);
  });

  testWidgets('home is the town; a pass lights its home on the street', (
    tester,
  ) async {
    await tester.pumpWidget(const OhmlyApp(flavor: Flavor.dev));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.bulbsTotal(0)), findsOneWidget);
    // Chapter 1 is open; chapter 6 waits on it.
    expect(
      tester.getSemantics(find.byKey(const ValueKey('town-area-6'))).label,
      contains(AppStrings.opensAfter(6)),
    );

    await tester.tap(find.byKey(const ValueKey('town-walk-street')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('street-node-2')));
    await tester.pumpAndSettle();
    for (final (fitting, ref) in [
      ('DB', 'db.P'),
      ('Porch lamp', 'lamp1.L'),
      ('Porch lamp', 'lamp1.L'),
      ('Gate lamp', 'lamp2.L'),
      ('DB', 'db.N'),
      ('Porch lamp', 'lamp1.N'),
      ('Porch lamp', 'lamp1.N'),
      ('Gate lamp', 'lamp2.N'),
    ]) {
      final chip = find.textContaining(RegExp('^$fitting( ·| ✓)'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.bySemanticsLabel(ref));
      await tester.tap(find.bySemanticsLabel(ref));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.text(AppStrings.walkTest));
    await tester.tap(find.text(AppStrings.walkTest));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(AppStrings.lightUpHome));
    await tester.tap(find.text(AppStrings.lightUpHome));
    await tester.pumpAndSettle();
    final home = tester.widget<StreetHomeArt>(
      find.byKey(const ValueKey('home-2')),
    );
    expect(home.lights, (porch: true, ground: true, first: true));

    // Back on the town, the bulbs are counted.
    await tester.tap(find.byKey(const ValueKey('street-back')));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.bulbsTotal(3)), findsOneWidget);
  });

  testWidgets('Hint places a locked wire and costs the no-hints bulb', (
    tester,
  ) async {
    await tester.pumpWidget(const OhmlyApp(flavor: Flavor.dev));
    await tester.pumpAndSettle();
    await openAllLevels(tester);
    await tester.scrollUntilVisible(find.text(_porch), 200);
    await tester.tap(find.text(_porch));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.hintCostsBulb), findsOneWidget);

    // Two hints wire the room (par 2); the search runs on an isolate.
    for (var left = 2; left >= 1; left--) {
      final button = find.textContaining('${AppStrings.hint} · ');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.runAsync(() async {
        for (var i = 0; i < 100; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await tester.pump();
          if (find.text('${AppStrings.hint} · $left').evaluate().isNotEmpty) {
            break;
          }
        }
      });
      await tester.pumpAndSettle();
      expect(find.text('${AppStrings.hint} · $left'), findsOneWidget);
    }
    expect(wiresCount('2 / 2'), findsOneWidget);
    expect(find.text(AppStrings.hintCostsBulb), findsNothing);

    await tester.ensureVisible(find.text('Walk · Test'));
    await tester.tap(find.text('Walk · Test'));
    await tester.pumpAndSettle();
    // Passed: the pass card over the room.
    expect(find.byType(PassView), findsOneWidget);
    final lit = tester
        .widgetList<GlassBulb>(find.byType(GlassBulb))
        .map((b) => b.lit);
    expect(lit, [true, true, false]);
  });

  testWidgets('leaving mid-level and coming back resumes the wiring', (
    tester,
  ) async {
    await tester.pumpWidget(const OhmlyApp(flavor: Flavor.dev));
    await tester.pumpAndSettle();
    await openAllLevels(tester);
    await tester.scrollUntilVisible(find.text(_porch), 200);
    await tester.tap(find.text(_porch));
    await tester.pumpAndSettle();

    for (final (fitting, ref) in [('DB', 'db.P'), ('Porch lamp', 'lamp1.L')]) {
      final chip = find.textContaining(RegExp('^$fitting( ·| ✓)'));
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.bySemanticsLabel(ref));
      await tester.tap(find.bySemanticsLabel(ref));
      await tester.pumpAndSettle();
    }
    expect(wiresCount('1 / 2'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(_porch), 200);
    await tester.tap(find.text(_porch));
    await tester.pumpAndSettle();
    expect(wiresCount('1 / 2'), findsOneWidget);
    expect(find.text('Picked up where you left off.'), findsOneWidget);
  });

  testWidgets('the staircase opens in its painted room; tap a fitting', (
    tester,
  ) async {
    await tester.pumpWidget(const OhmlyApp(flavor: Flavor.dev));
    await tester.pumpAndSettle();
    await openAllLevels(tester);
    await tester.scrollUntilVisible(
      find.text('Staircase: two 2-way switches'),
      200,
    );
    await tester.tap(find.text('Staircase: two 2-way switches'));
    await tester.pumpAndSettle();
    expect(find.byType(RoomSceneView), findsOneWidget);
    expect(find.byType(LampView), findsNothing);
    // The scene flips its own switches; no switch buttons below it.
    expect(find.text('s1: OFF'), findsNothing);
    final flip = find.byKey(const ValueKey('scene-flip-s1'));
    await tester.ensureVisible(flip);
    await tester.tap(flip);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SceneFlipButton>(
            find.ancestor(of: flip, matching: find.byType(SceneFlipButton)),
          )
          .on,
      isTrue,
    );

    await tester.ensureVisible(find.byKey(const ValueKey('scene-fitting-s2')));
    await tester.tap(find.byKey(const ValueKey('scene-fitting-s2')));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('s2.L1'), findsOneWidget);
  });

  testWidgets('staircase Walk · Test: results per step, replay a failed one', (
    tester,
  ) async {
    await tester.pumpWidget(const OhmlyApp(flavor: Flavor.dev));
    await tester.pumpAndSettle();
    await openAllLevels(tester);
    await tester.scrollUntilVisible(
      find.text('Staircase: two 2-way switches'),
      200,
    );
    await tester.tap(find.text('Staircase: two 2-way switches'));
    await tester.pumpAndSettle();

    // Nothing wired: the lamp never comes on, so the first flip fails.
    await tester.ensureVisible(find.text('Walk · Test'));
    await tester.tap(find.text('Walk · Test'));
    // Reduced motion: the walk ends at once and the results show.
    await tester.pumpAndSettle();
    final failed = find.byKey(const ValueKey('walk-row-1'));
    await tester.ensureVisible(failed);
    expect(find.text('2. Flip Stair-foot switch'), findsOneWidget);
    await tester.tap(failed);
    await tester.pumpAndSettle();
    expect(find.text('Replay · 2. Flip Stair-foot switch'), findsOneWidget);

    final close = find.byKey(const ValueKey('replay-close'));
    await tester.ensureVisible(close);
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(find.text('Replay · 2. Flip Stair-foot switch'), findsNothing);
    expect(find.byKey(const ValueKey('walk-row-1')), findsOneWidget);
  });

  testWidgets('dev level editor: open the staircase, check it, export it', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(const OhmlyApp(flavor: Flavor.dev));
    await tester.pumpAndSettle();
    await openAllLevels(tester);
    await tester.tap(find.text(EditorStrings.open));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('c06_l04'), 200);
    await tester.tap(find.text('c06_l04'));
    await tester.pumpAndSettle();

    // The solver runs on another isolate: let real time pass.
    await tester.tap(find.widgetWithText(TextButton, EditorStrings.check));
    await tester.runAsync(() async {
      for (var i = 0; i < 100; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        if (find.text('✓ ${EditorStrings.passes}').evaluate().isNotEmpty) {
          break;
        }
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('✓ ${EditorStrings.passes}'), findsOneWidget);
    expect(find.text(EditorStrings.solverPar(5, 5)), findsOneWidget);

    await tester.tap(find.text(EditorStrings.export));
    await tester.pumpAndSettle();
    expect(
      find.text(EditorStrings.exportedHint('c06_l04.json')),
      findsOneWidget,
    );
    expect(copied, startsWith('{\n  "id": "c06_l04",'));
  });

  testWidgets('the finale and the town reveal have routes', (tester) async {
    await tester.pumpWidget(const OhmlyApp(flavor: Flavor.dev));
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.byType(TownView)));
    router.go('/street/1/finale');
    await tester.pumpAndSettle();
    expect(find.byType(ChapterFinaleView), findsOneWidget);
    expect(
      find.text(AppStrings.chapterComplete(1).toUpperCase()),
      findsOneWidget,
    );
    router.go('/?reveal=2');
    await tester.pumpAndSettle();
    expect(find.byType(TownView), findsOneWidget);
    // Chapter 2 is still locked on a fresh install: no reveal.
    expect(find.byKey(const ValueKey('town-reveal')), findsNothing);
  });
}

/// The wires-placed counter showing [text] (the close-up also counts its
/// landed screws the same way).
Finder wiresCount(String text) =>
    find.descendant(of: find.byType(WiresCounter), matching: find.text(text));

/// Chapter 1, level 1: the first room a new player wires.
const _porch = 'Light the porch';

/// Home is the town; the plain list is its side door.
Future<void> openAllLevels(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel(AppStrings.allLevelsButton));
  await tester.pumpAndSettle();
}
