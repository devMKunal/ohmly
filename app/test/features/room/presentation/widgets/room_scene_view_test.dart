import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/features/room/presentation/widgets/room_scene_view.dart';
import 'package:ohmly/features/room/presentation/widgets/scene_bulb.dart';
import 'package:ohmly/features/room/presentation/widgets/scene_switch.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  late Level level;

  setUpAll(() {
    level = Level.fromJson(
      jsonDecode(File('assets/levels/c06_l04.json').readAsStringSync())
          as Map<String, Object?>,
    );
  });

  Future<List<String>> pump(
    WidgetTester tester, {
    LoadState lamp = LoadState.off,
    Map<Wire, TerminalRef> live = const {},
    Map<String, int> switchStates = const {},
    ValueChanged<String>? onFlip,
  }) async {
    final opened = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: RoomSceneView(
              scene: level.scene!,
              lanes: level.lanes!,
              fittings: level.fittings,
              routes: const [],
              live: live,
              loads: {'lamp1': lamp},
              openFittingId: 's1',
              onOpen: opened.add,
              switchStates: switchStates,
              onFlip: onFlip,
            ),
          ),
        ),
      ),
    );
    return opened;
  }

  SceneLightPainter light(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((c) => c.painter)
      .whereType<SceneLightPainter>()
      .single;

  testWidgets('places every fitting; tapping one opens it', (tester) async {
    final opened = await pump(tester);
    for (final f in level.fittings) {
      expect(find.byKey(ValueKey('scene-fitting-${f.id}')), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey('scene-fitting-db')));
    await tester.tap(find.byKey(const ValueKey('scene-fitting-lamp1')));
    expect(opened, ['db', 'lamp1']);
  });

  testWidgets('fittings sit on their lane nodes', (tester) async {
    await pump(tester);
    final scene = tester.getRect(find.byType(RoomSceneView));
    final perMetre = scene.width / level.scene!.width;
    final node = level.lanes!.nodes['s1']!;
    final expected =
        scene.topLeft +
        Offset(node.x * perMetre, (level.scene!.height - node.y) * perMetre);
    final box = tester.getRect(find.byKey(const ValueKey('scene-fitting-s1')));
    expect((box.center - expected).distance, lessThan(1));
  });

  testWidgets('all lamps off: dusk wash, clear bulb', (tester) async {
    await pump(tester);
    expect(light(tester).lamps, isEmpty);
    final bulb = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((c) => c.painter)
        .whereType<SceneBulbPainter>()
        .single;
    expect(bulb.lit, isFalse);
  });

  testWidgets('a lit lamp glows', (tester) async {
    await pump(tester, lamp: LoadState.bright);
    expect(light(tester).lamps, hasLength(1));
  });

  testWidgets('a dim lamp gets the small dim halo and dull glass, not the '
      'bright ones', (tester) async {
    await pump(tester, lamp: LoadState.dim);
    expect(light(tester).lamps, isEmpty);
    expect(light(tester).dimLamps, hasLength(1));
    final bulb = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((c) => c.painter)
        .whereType<SceneBulbPainter>()
        .single;
    expect(bulb.state, LoadState.dim);
    expect(bulb.lit, isTrue);
  });

  testWidgets('live wires reach the painter and start the pulses', (
    tester,
  ) async {
    SceneWiresPainter wires() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((c) => c.painter)
        .whereType<SceneWiresPainter>()
        .single;
    await pump(tester);
    expect(wires().pulse, isNull);

    final w = Wire.parse('db.P', 's1.C');
    await pump(tester, live: {w: w.a});
    expect(wires().live, {w: w.a});
    expect(wires().pulse, isNotNull);
  });

  testWidgets('switches flip from the button beside them', (tester) async {
    final flipped = <String>[];
    await pump(tester, switchStates: const {'s2': 1}, onFlip: flipped.add);
    RockerPainter rocker(String id) =>
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byKey(ValueKey('scene-fitting-$id')),
                    matching: find.byWidgetPredicate(
                      (w) => w is CustomPaint && w.painter is RockerPainter,
                    ),
                  ),
                )
                .painter!
            as RockerPainter;
    expect(rocker('s1').on, isFalse);
    expect(rocker('s2').on, isTrue);

    final button = find.byKey(const ValueKey('scene-flip-s1'));
    expect(tester.getSize(button).shortestSide, greaterThanOrEqualTo(48));
    await tester.ensureVisible(button);
    await tester.tap(button);
    expect(flipped, ['s1']);
    expect(find.bySemanticsLabel('Flip S2'), findsOneWidget);
  });

  testWidgets('no flip buttons without onFlip', (tester) async {
    await pump(tester);
    expect(find.byKey(const ValueKey('scene-flip-s1')), findsNothing);
  });
}
