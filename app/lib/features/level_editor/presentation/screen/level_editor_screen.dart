import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injector.dart';
import '../bloc/level_editor_bloc.dart';
import '../bloc/level_editor_event.dart';
import '../widgets/level_editor_view.dart';

/// Route entry for the debug level editor (dev builds only): creates the
/// bloc; [LevelEditorView] renders it.
class LevelEditorScreen extends StatelessWidget {
  const LevelEditorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LevelEditorBloc>()..add(const EditorStarted()),
      child: const LevelEditorView(),
    );
  }
}
