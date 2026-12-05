import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/features/room/presentation/widgets/room_scene_view.dart';
import 'package:ohmly/features/room/presentation/widgets/scene_bulb.dart';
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
              loads: {'lamp1': lamp},
              openFittingId: 's1',
              onOpen: opened.add,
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
}
