import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import 'brass_screw.dart';

/// The open fitting: its screws drawn big, each with where its wires go.
class FittingCloseUp extends StatelessWidget {
  const FittingCloseUp({
    super.key,
    required this.fitting,
    required this.wiring,
    required this.held,
    required this.onScrew,
    required this.onClose,
  });

  final Fitting fitting;
  final Wiring wiring;
  final TerminalRef? held;
  final ValueChanged<TerminalRef> onScrew;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ScrewColors.panel,
        borderRadius: BorderRadius.circular(AppSizes.radius * 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.gutter),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSizes.gutter,
          children: [
            Text('${AppStrings.inside} ${fitting.id}', style: text.titleMedium),
            Wrap(
              spacing: AppSizes.gutter * 1.5,
              runSpacing: AppSizes.gutter,
              alignment: WrapAlignment.center,
              children: [
                for (final t in fitting.terminalRefs)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BrassScrew(
                        label: t.toString(),
                        held: t == held,
                        onTap: () => onScrew(t),
                      ),
                      Text(t.terminal, style: text.labelLarge),
                      Text(_ends(t), style: text.labelSmall),
                    ],
                  ),
              ],
            ),
            TextButton(
              onPressed: onClose,
              child: const Text(AppStrings.closeBox),
            ),
          ],
        ),
      ),
    );
  }

  String _ends(TerminalRef t) {
    final ends = wiring.at(t).map((w) => '→ ${w.other(t)}');
    return ends.isEmpty ? AppStrings.noWire : ends.join('\n');
  }
}
