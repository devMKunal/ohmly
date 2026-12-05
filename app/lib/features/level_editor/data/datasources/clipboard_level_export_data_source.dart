import 'package:flutter/services.dart';

import 'level_export_data_source.dart';

/// Copies the level file to the clipboard; the author pastes it into
/// `app/assets/levels/<id>.json` (the editor shows where).
class ClipboardLevelExportDataSource implements LevelExportDataSource {
  const ClipboardLevelExportDataSource();

  @override
  Future<void> write(String fileName, String text) =>
      Clipboard.setData(ClipboardData(text: text));
}
