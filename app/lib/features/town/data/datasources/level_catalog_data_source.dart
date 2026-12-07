import '../models/level_entry_model.dart';

/// Raw reads of the level list. May throw `AppException`s.
abstract interface class LevelCatalogDataSource {
  /// Every bundled level, in play order.
  Future<List<LevelEntryModel>> readAll();
}
