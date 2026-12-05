import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/editor_strings.dart';
import '../bloc/level_editor_bloc.dart';
import '../bloc/level_editor_event.dart';
import '../bloc/level_editor_state.dart';
import 'editor_start_view.dart';
import 'editor_workspace.dart';
import 'export_sheet.dart';

/// Renders the level editor bloc: the start page, the workspace, a
/// snack bar when an edit is refused and the exported file in a sheet.
class LevelEditorView extends StatelessWidget {
  const LevelEditorView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LevelEditorBloc, LevelEditorState>(
      listenWhen: (a, b) =>
          b is EditorEditing &&
          (a is! EditorEditing ||
              a.refusals != b.refusals ||
              (b.exported != null && a.exported != b.exported)),
      listener: (context, state) {
        if (state is! EditorEditing) return;
        final bloc = context.read<LevelEditorBloc>();
        if (state.exported case final file?) {
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            builder: (_) => ExportSheet(file: file),
          ).whenComplete(() => bloc.add(const ExportClosed()));
          return;
        }
        if (state.refusal case final reason?) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(EditorStrings.refusals[reason.name] ?? ''),
              ),
            );
        }
      },
      builder: (context, state) => switch (state) {
        EditorLoading() => Scaffold(
          appBar: AppBar(title: const Text(EditorStrings.title)),
          body: const Center(child: CircularProgressIndicator()),
        ),
        // Replaced by the localized message in week 6.
        EditorFailed(:final failure) => Scaffold(
          appBar: AppBar(title: const Text(EditorStrings.title)),
          body: Center(child: Text(failure.messageKey)),
        ),
        EditorChoosing(:final start) => Scaffold(
          appBar: AppBar(title: const Text(EditorStrings.title)),
          body: EditorStartView(start: start),
        ),
        final EditorEditing s => EditorWorkspace(state: s),
      },
    );
  }
}
