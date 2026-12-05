import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/editor_strings.dart';
import '../../domain/entities/editor_start.dart';
import '../bloc/level_editor_bloc.dart';
import '../bloc/level_editor_event.dart';

/// Pick a bundled level to edit, or start a new one on scene art.
class EditorStartView extends StatelessWidget {
  const EditorStartView({super.key, required this.start});

  final EditorStart start;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LevelEditorBloc>();
    return ListView(
      children: [
        const ListTile(title: Text(EditorStrings.newLevel)),
        for (final scene in start.scenes)
          ListTile(
            title: Text('${EditorStrings.newOnScene} ${scene.art}'),
            subtitle: Text('${scene.width} × ${scene.height} m'),
            onTap: () => bloc.add(NewLevelRequested(scene)),
          ),
        ListTile(
          title: const Text(EditorStrings.newBlank),
          onTap: () => bloc.add(const NewLevelRequested(null)),
        ),
        const Divider(),
        const ListTile(title: Text(EditorStrings.startFrom)),
        for (final id in start.levelIds)
          ListTile(title: Text(id), onTap: () => bloc.add(LevelOpened(id))),
      ],
    );
  }
}
