import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/constants/editor_strings.dart';
import '../../bloc/level_editor_bloc.dart';
import '../../bloc/level_editor_event.dart';
import '../../bloc/level_editor_state.dart';

/// The result of Check: the CI level checks (including "the walk reaches
/// every case"), the solver's par with a button to use it, and its wiring.
class CheckPanel extends StatelessWidget {
  const CheckPanel({super.key, required this.state});

  final EditorEditing state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LevelEditorBloc>();
    final run = TextButton(
      onPressed: () => bloc.add(const CheckPressed()),
      child: const Text(EditorStrings.runCheck),
    );
    return switch (state.review) {
      ReviewIdle() => run,
      ReviewRunning() => const Row(
        children: [
          SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 8),
          Text(EditorStrings.checking),
        ],
      ),
      // Replaced by the localized message in week 6.
      ReviewFailed(:final failure) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(failure.messageKey), run],
      ),
      ReviewDone(:final review, :final stale) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (stale) Text(EditorStrings.changedSinceCheck),
          if (review.passes)
            const Text('✓ ${EditorStrings.passes}')
          else
            for (final p in review.problems) Text('✗ $p'),
          if (review.solverPar case final par?) ...[
            Row(
              children: [
                Expanded(
                  child: Text(EditorStrings.solverPar(par, state.level.par)),
                ),
                // Hints place wires from the stored solution.
                if (par != state.level.par || state.level.solution.isEmpty)
                  TextButton(
                    onPressed: () => bloc.add(const SolverParAccepted()),
                    child: Text(EditorStrings.usePar(par)),
                  ),
              ],
            ),
            Text('${EditorStrings.solution}: ${review.solution.join(', ')}'),
          ] else
            const Text(EditorStrings.noSolution),
          run,
        ],
      ),
    };
  }
}
