import '../../../../core/content/level_assets.dart';
import '../models/level_entry_model.dart';
import 'level_catalog_data_source.dart';

/// The level list from the bundled level files.
class AssetLevelCatalogDataSource implements LevelCatalogDataSource {
  const AssetLevelCatalogDataSource(this._assets);

  final LevelAssets _assets;

  @override
  Future<List<LevelEntryModel>> readAll() async => [
    for (final id in await _assets.ids())
      LevelEntryModel.fromJson(await _assets.read(id)),
  ];
}
