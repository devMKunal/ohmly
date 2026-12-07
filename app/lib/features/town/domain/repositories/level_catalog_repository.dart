import '../../../../core/error/result.dart';
import '../entities/level_entry.dart';

/// The bundled levels with a chapter place. Never throws.
abstract interface class LevelCatalogRepository {
  /// Every level in play order.
  Future<Result<List<LevelEntry>>> loadAll();
}
