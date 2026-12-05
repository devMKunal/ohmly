import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/constants/editor_strings.dart';
import '../../bloc/level_editor_bloc.dart';
import '../../bloc/level_editor_event.dart';
import '../../bloc/level_editor_state.dart';

/// How to draw lanes; the lane chain in progress; the selected lane's
/// tracks and side, or the selected node.
class LanesPanel extends StatelessWidget {
  const LanesPanel({super.key, required this.state});

  final EditorEditing state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LevelEditorBloc>();
    final lane = switch (state.selection) {
      LaneHit(:final a, :final b) =>
        state.level.lanes?.edges.where((e) => e.joins(a, b)).firstOrNull,
      _ => null,
    };
    final node = switch (state.selection) {
      NodeHit(:final nodeId) => nodeId,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(EditorStrings.lanesHint),
        if (state.laneStart case final from?)
          ListTile(
            title: Text(EditorStrings.laneFrom(from)),
            trailing: TextButton(
              onPressed: () => bloc.add(const SelectionCleared()),
              child: const Text(EditorStrings.stopChain),
            ),
          ),
        if (lane != null) ...[
          ListTile(
            title: Text(EditorStrings.lane(lane.a, lane.b)),
            subtitle: Text('${lane.tracks} ${EditorStrings.tracks}'),
          ),
          Wrap(
            children: [
              TextButton(
                onPressed: () => bloc.add(
                  EditRequested(SetLaneTracks(lane.a, lane.b, lane.tracks - 1)),
                ),
                child: const Text('−'),
              ),
              TextButton(
                onPressed: () => bloc.add(
                  EditRequested(SetLaneTracks(lane.a, lane.b, lane.tracks + 1)),
                ),
                child: const Text('+'),
              ),
              TextButton(
                onPressed: () =>
                    bloc.add(EditRequested(FlipLaneSide(lane.a, lane.b))),
                child: const Text(EditorStrings.flipSide),
              ),
              TextButton(
                onPressed: () =>
                    bloc.add(EditRequested(RemoveLane(lane.a, lane.b))),
                child: const Text(EditorStrings.delete),
              ),
            ],
          ),
        ],
        if (node != null)
          ListTile(
            title: Text(EditorStrings.node(node)),
            trailing: TextButton(
              onPressed: () => bloc.add(EditRequested(RemoveLaneNode(node))),
              child: const Text(EditorStrings.delete),
            ),
          ),
      ],
    );
  }
}
