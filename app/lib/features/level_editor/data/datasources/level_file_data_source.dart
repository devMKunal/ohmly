/// Raw level files the editor can open. Throws [ContentException] when a
/// file is missing or malformed.
abstract interface class LevelFileDataSource {
  /// Level ids in play order.
  Future<List<String>> ids();

  /// The decoded level file of [id].
  Future<Map<String, Object?>> read(String id);
}
