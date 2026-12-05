import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/editor_strings.dart';
import '../../domain/entities/exported_level.dart';

/// The exported level file (already on the clipboard) and where it goes.
class ExportSheet extends StatelessWidget {
  const ExportSheet({super.key, required this.file});

  final ExportedLevel file;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${EditorStrings.exported}: ${file.fileName}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(EditorStrings.exportedHint(file.fileName)),
            const SizedBox(height: AppSizes.gutter / 2),
            Flexible(
              child: SingleChildScrollView(
                child: SelectableText(
                  file.text,
                  style: const TextStyle(fontFamily: 'monospace'),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(EditorStrings.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
