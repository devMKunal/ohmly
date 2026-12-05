/// Where an exported level file goes.
abstract interface class LevelExportDataSource {
  /// Hands over [text], the file to be saved as [fileName].
  Future<void> write(String fileName, String text);
}
