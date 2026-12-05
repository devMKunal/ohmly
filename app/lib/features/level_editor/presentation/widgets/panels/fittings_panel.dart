import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/constants/editor_strings.dart';
import '../../bloc/level_editor_bloc.dart';
import '../../bloc/level_editor_event.dart';
import '../../bloc/level_editor_state.dart';

/// Pick the kind a tap places; the selected fitting with its screws and a
/// Delete button.
class FittingsPanel extends StatelessWidget {
  const FittingsPanel({super.key, required this.state});

  final EditorEditing state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LevelEditorBloc>();
    final selected = switch (state.selection) {
      FittingHit(:final fittingId) =>
        state.level.fittings.where((f) => f.id == fittingId).firstOrNull,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(EditorStrings.fittingsHint),
        Wrap(
          spacing: AppSizes.gutter / 2,
          children: [
            for (final kind in FittingKinds.all)
              ChoiceChip(
                key: ValueKey('kind-${kind.id}'),
                label: Text(AppStrings.kindNames[kind.id] ?? kind.id),
                selected: state.kind == kind,
                onSelected: (_) => bloc.add(KindSelected(kind)),
              ),
          ],
        ),
        if (selected != null)
          ListTile(
            title: Text(
              '${selected.id} · '
              '${AppStrings.kindNames[selected.kind.id] ?? selected.kind.id}',
            ),
            subtitle: Text(
              '${EditorStrings.screws}: ${selected.kind.terminals.join(', ')}',
            ),
            trailing: TextButton(
              onPressed: () =>
                  bloc.add(EditRequested(RemoveFitting(selected.id))),
              child: const Text(EditorStrings.delete),
            ),
          ),
      ],
    );
  }
}
