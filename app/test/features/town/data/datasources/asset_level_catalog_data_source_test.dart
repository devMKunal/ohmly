import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/content/level_assets.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/features/town/data/datasources/asset_level_catalog_data_source.dart';

import '../../../../helpers/map_bundle.dart';

void main() {
  test('reads every indexed level in play order', () async {
    final source = AssetLevelCatalogDataSource(
      LevelAssets(
        MapBundle({
          'assets/levels/index.json':
              '{"levels": ["c01_l02.json", "c01_l01.json"]}',
          'assets/levels/c01_l01.json': '{"id": "c01_l01", "title": "One"}',
          'assets/levels/c01_l02.json': '{"id": "c01_l02", "title": "Two"}',
        }),
      ),
    );
    final levels = await source.readAll();
    expect([for (final l in levels) l.title], ['Two', 'One']);
  });

  test('a missing level file throws ContentException', () async {
    final source = AssetLevelCatalogDataSource(
      LevelAssets(
        MapBundle({'assets/levels/index.json': '{"levels": ["c01_l01"]}'}),
      ),
    );
    await expectLater(source.readAll(), throwsA(isA<ContentException>()));
  });
}
