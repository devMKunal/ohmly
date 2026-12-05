import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/editor_strings.dart';
import '../../domain/entities/editor_tool.dart';
import '../bloc/level_editor_bloc.dart';
import '../bloc/level_editor_event.dart';
import '../bloc/level_editor_state.dart';
import 'editor_canvas.dart';
import 'panels/cases_panel.dart';
import 'panels/check_panel.dart';
import 'panels/fittings_panel.dart';
import 'panels/lanes_panel.dart';
import 'panels/level_panel.dart';
import 'panels/walk_panel.dart';

/// Editing a level: Undo, Check and Export in the app bar, the canvas,
/// the tool bar and the current tool's panel.
class EditorWorkspace extends StatelessWidget {
  const EditorWorkspace({super.key, required this.state});

  final EditorEditing state;

  static const _toolNames = {
    EditorTool.fittings: EditorStrings.toolFittings,
    EditorTool.lanes: EditorStrings.toolLanes,
    EditorTool.walk: EditorStrings.toolWalk,
    EditorTool.cases: EditorStrings.toolCases,
    EditorTool.level: EditorStrings.toolLevel,
    EditorTool.check: EditorStrings.toolCheck,
  };

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LevelEditorBloc>();
    return Scaffold(
      appBar: AppBar(
        title: Text(state.level.id),
        actions: [
          TextButton(
            onPressed: state.history.canUndo
                ? () => bloc.add(const UndoPressed())
                : null,
            child: const Text(EditorStrings.undo),
          ),
          TextButton(
            onPressed: () => bloc.add(const CheckPressed()),
            child: const Text(EditorStrings.check),
          ),
          TextButton(
            onPressed: () => bloc.add(const ExportPressed()),
            child: const Text(EditorStrings.export),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.gutter / 2),
                child: EditorCanvas(state: state),
              ),
            ),
            if (state.failure case final f?)
              // Replaced by the localized message in week 6.
              Text(f.messageKey),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final tool in EditorTool.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.gutter / 4,
                      ),
                      child: ChoiceChip(
                        label: Text(_toolNames[tool]!),
                        selected: state.tool == tool,
                        onSelected: (_) => bloc.add(ToolSelected(tool)),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: EditorSizes.panelHeight,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.gutter / 2),
                child: switch (state.tool) {
                  EditorTool.fittings => FittingsPanel(state: state),
                  EditorTool.lanes => LanesPanel(state: state),
                  EditorTool.walk => WalkPanel(state: state),
                  EditorTool.cases => CasesPanel(state: state),
                  EditorTool.level => LevelPanel(state: state),
                  EditorTool.check => CheckPanel(state: state),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
