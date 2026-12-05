import '../../../../core/content/level_assets.dart';
import 'level_file_data_source.dart';

/// The level files bundled with the app.
class AssetLevelFileDataSource implements LevelFileDataSource {
  const AssetLevelFileDataSource(this._assets);

  final LevelAssets _assets;

  @override
  Future<List<String>> ids() => _assets.ids();

  @override
  Future<Map<String, Object?>> read(String id) => _assets.read(id);
}
