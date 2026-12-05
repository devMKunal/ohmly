import 'package:ohmly_domain/ohmly_domain.dart';

/// Applies one editor change; a refused change says why.
class ApplyLevelEdit {
  const ApplyLevelEdit(this._editor);

  final LevelEditor _editor;

  EditOutcome call(Level level, LevelEdit edit) => _editor.apply(level, edit);
}
