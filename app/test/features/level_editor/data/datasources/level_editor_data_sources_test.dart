import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/content/level_assets.dart';
import 'package:ohmly/features/level_editor/data/datasources/asset_level_file_data_source.dart';
import 'package:ohmly/features/level_editor/data/datasources/clipboard_level_export_data_source.dart';
import 'package:ohmly/features/level_editor/data/datasources/isolate_level_review_data_source.dart';
import 'package:ohmly/features/level_editor/data/datasources/scene_catalog_data_source.dart';
import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled level files in index order', () async {
    final source = AssetLevelFileDataSource(LevelAssets(rootBundle));
    final ids = await source.ids();
    expect(ids.first, 'c01_l01');
    expect((await source.read('c06_l04'))['id'], 'c06_l04');
  });

  test('every scene in the catalog has its art', () {
    for (final s in const BundledSceneCatalog().scenes()) {
      expect(File('assets/scenes/${s.art}.svg').existsSync(), isTrue);
    }
  });

  test('every level scene is in the catalog, drawn 100 units a metre', () {
    final catalog = {
      for (final s in const BundledSceneCatalog().scenes()) s.art: s,
    };
    final index = jsonDecode(
      File('assets/levels/index.json').readAsStringSync(),
    ) as Map<String, Object?>;
    for (final file in (index['levels']! as List<Object?>).cast<String>()) {
      final level = Level.fromJson(
        jsonDecode(File('assets/levels/$file').readAsStringSync())
            as Map<String, Object?>,
      );
      final scene = level.scene;
      if (scene == null) continue;
      expect(catalog[scene.art], scene, reason: file);
    }
    for (final s in catalog.values) {
      final svg = File('assets/scenes/${s.art}.svg').readAsStringSync();
      final box = RegExp(r'viewBox="0 0 ([\d.]+) ([\d.]+)"').firstMatch(svg)!;
      expect(double.parse(box[1]!), closeTo(s.width * 100, 0.5), reason: s.art);
      expect(
        double.parse(box[2]!),
        closeTo(s.height * 100, 0.5),
        reason: s.art,
      );
    }
  });

  test('reviews on a background isolate', () async {
    final level = Level.fromJson(
      jsonDecode(File('assets/levels/c06_l04.json').readAsStringSync())
          as Map<String, Object?>,
    );
    final review = await const IsolateLevelReviewDataSource(LevelReviewer())
        .review(level);
    expect(review.passes, isTrue);
    expect(review.solverPar, 5);
  });

  test('export copies the file to the clipboard', () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          calls.add(call);
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await const ClipboardLevelExportDataSource().write('a.json', '{}\n');
    expect(calls.single.method, 'Clipboard.setData');
    expect((calls.single.arguments as Map)['text'], '{}\n');
  });
}
