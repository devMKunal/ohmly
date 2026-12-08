import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/features/room/presentation/widgets/room_scene_view.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

/// Every painted level, not only the staircase (see room_scene_view_test):
/// the corridor and the godown are wide rooms, so fittings must still land
/// on their lane nodes and inside the art.
void main() {
  Level read(String id) => Level.fromJson(
    jsonDecode(File('assets/levels/$id.json').readAsStringSync())
        as Map<String, Object?>,
  );

  Future<void> pump(
    WidgetTester tester,
    Level level, {
    Map<String, LoadState> loads = const {},
    ValueChanged<String>? onOpen,
    ValueChanged<String>? onFlip,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: RoomSceneView(
            scene: level.scene!,
            lanes: level.lanes!,
            fittings: level.fittings,
            routes: const [],
            loads: loads,
            openFittingId: null,
            onOpen: onOpen ?? (_) {},
            onFlip: onFlip,
          ),
        ),
      ),
    ),
  );

  for (final id in [
    for (var i = 1; i <= 8; i++) 'c01_l0$i',
    for (var i = 1; i <= 8; i++) 'c02_l0$i',
    'c07_l01',
    'c08_l01',
  ]) {
    group(id, () {
      final level = read(id);

      testWidgets('every fitting sits on its lane node, inside the art', (
        tester,
      ) async {
        await pump(tester, level);
        final scene = tester.getRect(find.byType(RoomSceneView));
        final perMetre = scene.width / level.scene!.width;
        expect(
          scene.height,
          closeTo(level.scene!.height * perMetre, 0.5),
          reason: 'the room keeps its true proportions',
        );
        for (final f in level.fittings) {
          final node = level.lanes!.nodes[level.lanes!.ports[f.anchor]]!;
          final expected =
              scene.topLeft +
              Offset(
                node.x * perMetre,
                (level.scene!.height - node.y) * perMetre,
              );
          final box = tester.getRect(
            find.byKey(ValueKey('scene-fitting-${f.id}')),
          );
          expect(box.overlaps(scene), isTrue, reason: f.id);
          expect(scene.contains(expected), isTrue, reason: f.id);
          if (f.kind.load == null) {
            expect((box.center - expected).distance, lessThan(1), reason: f.id);
          }
        }
      });

      testWidgets('on a phone, a tap on a switch opens that switch and a '
          'tap on its button flips only that switch', (tester) async {
        tester.view.physicalSize = const Size(360, 720);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final opened = <String>[];
        final flipped = <String>[];
        await pump(tester, level, onOpen: opened.add, onFlip: flipped.add);
        final switches = [
          for (final f in level.fittings)
            if (f.kind.isSwitch) f.id,
        ];
        for (final id in switches) {
          await tester.tapAt(
            tester.getCenter(find.byKey(ValueKey('scene-fitting-$id'))),
          );
          final button = find.byKey(ValueKey('scene-flip-$id'));
          final disc = find.descendant(
            of: button,
            matching: find.byType(CustomPaint),
          );
          await tester.tapAt(tester.getCenter(disc));
        }
        expect(opened, switches);
        expect(flipped, switches);
      });

      testWidgets('no two tap areas overlap on a phone', (tester) async {
        tester.view.physicalSize = const Size(360, 720);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await pump(tester, level, onFlip: (_) {});
        final areas = [
          for (final f in level.fittings)
            tester.getRect(
              find
                  .ancestor(
                    of: find.byKey(ValueKey('scene-fitting-${f.id}')),
                    matching: find.byType(GestureDetector),
                  )
                  .first,
            ),
          for (final f in level.fittings)
            if (f.kind.isSwitch)
              tester.getRect(find.byKey(ValueKey('scene-flip-${f.id}'))),
        ];
        for (var i = 0; i < areas.length; i++) {
          for (var j = i + 1; j < areas.length; j++) {
            expect(areas[i].overlaps(areas[j]), isFalse, reason: '$i, $j');
          }
        }
      });

      testWidgets('each lit lamp glows', (tester) async {
        final lamps = [
          for (final f in level.fittings)
            if (f.kind.load != null) f.id,
        ];
        await pump(
          tester,
          level,
          loads: {for (final l in lamps) l: LoadState.bright},
        );
        final light = tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((c) => c.painter)
            .whereType<SceneLightPainter>()
            .single;
        expect(light.lamps, hasLength(lamps.length));
      });
    });
  }
}
