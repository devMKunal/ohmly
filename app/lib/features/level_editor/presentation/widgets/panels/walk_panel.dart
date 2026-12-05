import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/constants/editor_strings.dart';
import '../../bloc/level_editor_bloc.dart';
import '../../bloc/level_editor_event.dart';
import '../../bloc/level_editor_state.dart';

/// The walk: its kind, what the next point is (walk on, or flip a switch),
/// its steps, and removing points.
class WalkPanel extends StatelessWidget {
  const WalkPanel({super.key, required this.state});

  final EditorEditing state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LevelEditorBloc>();
    final walk = state.level.walk;
    final switches = [
      for (final f in state.level.fittings)
        if (f.kind.isSwitch) f.id,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(EditorStrings.walkHint),
        if (walk != null)
          SegmentedButton<WalkKind>(
            segments: [
              for (final k in WalkKind.values)
                ButtonSegment(value: k, label: Text(k.name)),
            ],
            selected: {walk.kind},
            onSelectionChanged: (k) =>
                bloc.add(EditRequested(SetWalkKind(k.single))),
          ),
        Wrap(
          spacing: AppSizes.gutter / 2,
          children: [
            ChoiceChip(
              label: const Text(EditorStrings.walkOn),
              selected: state.walkFlip == null,
              onSelected: (_) => bloc.add(const WalkFlipSelected(null)),
            ),
            for (final id in switches)
              ChoiceChip(
                key: ValueKey('flip-$id'),
                label: Text(EditorStrings.flip(id)),
                selected: state.walkFlip == id,
                onSelected: (_) => bloc.add(WalkFlipSelected(id)),
              ),
          ],
        ),
        Text(
          walk == null
              ? EditorStrings.noWalk
              : '${EditorStrings.steps}: ${walk.steps.join(' → ')}',
        ),
        if (walk != null)
          Wrap(
            children: [
              if (state.selection case WalkPointHit(:final index))
                TextButton(
                  onPressed: () =>
                      bloc.add(EditRequested(RemoveWalkPoint(index))),
                  child: Text(
                    '${EditorStrings.delete} ${EditorStrings.walkPoint(index)}',
                  ),
                ),
              TextButton(
                onPressed: () => bloc.add(
                  EditRequested(RemoveWalkPoint(walk.path.length - 1)),
                ),
                child: const Text(EditorStrings.removeLastPoint),
              ),
              TextButton(
                onPressed: () => bloc.add(const EditRequested(ClearWalk())),
                child: const Text(EditorStrings.clearWalk),
              ),
            ],
          ),
      ],
    );
  }
}
