import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/fitting_names.dart';
import 'lamp_state_chip.dart';
import 'result_badge.dart';
import 'walk/walk_words.dart';

/// One row per walk step (design canvas "Test results with walk"): what
/// the walker did, what the lamp should do and what it did. Rows after
/// the step where the walker stopped are "not reached". Failed rows open
/// the slow replay.
class WalkResultsPanel extends StatelessWidget {
  const WalkResultsPanel({
    super.key,
    required this.report,
    required this.loadCount,
    required this.onReplay,
    this.names = FittingNames.none,
  });

  final WalkReport report;
  final int loadCount;
  final FittingNames names;
  final ValueChanged<int> onReplay;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final stop = report.firstFailure;
    final reached = stop == null ? report.steps : report.steps.take(stop + 1);
    final passed = reached.where((s) => s.passed).length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.gutter / 2,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.results,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              '$passed ${AppStrings.of} ${report.steps.length} '
              '${AppStrings.passedOf}',
              style: text.labelLarge?.copyWith(
                color: report.passed ? ResultColors.muted : OhmlyColors.lamp,
              ),
            ),
          ],
        ),
        for (final s in report.steps)
          _Row(
            step: s,
            reached: stop == null || s.index <= stop,
            loadCount: loadCount,
            names: names,
            onTap: s.passed ? null : () => onReplay(s.index),
          ),
        if (!report.passed)
          Text(
            AppStrings.tapToReplay,
            style: text.bodySmall?.copyWith(color: ResultColors.muted),
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.step,
    required this.reached,
    required this.loadCount,
    required this.names,
    required this.onTap,
  });

  final WalkStep step;
  final bool reached;
  final int loadCount;
  final FittingNames names;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final failed = reached && !step.passed;
    // Lamp chips show what each lamp did; only a trip or a switch on the
    // neutral needs words.
    final why = failed && (step.mcbTripped || step.unsafe)
        ? WalkWords.failure(
            index: step.index,
            result: step.moment.result,
            unsafe: step.unsafe,
            wrongLoads: step.wrongLoads,
            loadCount: loadCount,
            names: names,
          )
        : null;
    final loads = step.moment.result.loads;
    return Semantics(
      button: failed,
      child: Material(
        color: failed ? ResultColors.failCard : ResultColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius * 1.5),
          side: BorderSide(
            color: failed ? OhmlyColors.fail : ResultColors.border,
            width: 2,
          ),
        ),
        child: InkWell(
          key: ValueKey('walk-row-${step.index}'),
          borderRadius: BorderRadius.circular(AppSizes.radius * 1.5),
          onTap: reached ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.gutter * 0.75,
                vertical: AppSizes.gutter / 2,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSizes.gutter / 3,
                children: [
                  Row(
                    spacing: AppSizes.gutter * 0.6,
                    children: [
                      if (reached)
                        ResultBadge(passed: step.passed)
                      else
                        const SizedBox.square(dimension: 26),
                      Expanded(
                        child: Text(
                          WalkWords.title(step.index, step.flipped, names),
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: reached ? null : ResultColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!reached)
                    Text(
                      AppStrings.notReached,
                      style: text.bodySmall?.copyWith(
                        color: ResultColors.muted,
                      ),
                    )
                  else if (step.mcbTripped)
                    Text(
                      AppStrings.mcbShort,
                      style: text.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: OhmlyColors.lamp,
                      ),
                    )
                  else
                    Wrap(
                      spacing: AppSizes.gutter / 3,
                      runSpacing: AppSizes.gutter / 4,
                      children: [
                        for (final id in step.expect.keys.toList()..sort())
                          LampStateChip(
                            key: ValueKey('walk-lamp-${step.index}-$id'),
                            name: names.spoken(id),
                            actual: loads[id] ?? LoadState.off,
                            shouldBe: step.wrongLoads.contains(id)
                                ? step.expect[id]
                                : null,
                          ),
                      ],
                    ),
                  if (why case final w? when w.isNotEmpty)
                    Text(
                      w,
                      style: text.bodySmall?.copyWith(color: OhmlyColors.lamp),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
