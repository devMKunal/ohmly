import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';

/// One button per fitting: "s1 · 2 of 3", or "s1 ✓" once every screw has
/// a wire. Stands in for tapping the fitting in the painted room.
class FittingChips extends StatelessWidget {
  const FittingChips({
    super.key,
    required this.fittings,
    required this.wiring,
    required this.openFittingId,
    required this.onOpen,
  });

  final List<Fitting> fittings;
  final Wiring wiring;
  final String? openFittingId;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSizes.gutter / 2,
      runSpacing: AppSizes.gutter / 2,
      alignment: WrapAlignment.center,
      children: [
        for (final f in fittings)
          ChoiceChip(
            selected: f.id == openFittingId,
            selectedColor: ScrewColors.panel,
            side: f.id == openFittingId
                ? const BorderSide(color: OhmlyColors.lamp, width: 2)
                : null,
            label: Text(_label(f)),
            onSelected: (_) => onOpen(f.id),
          ),
      ],
    );
  }

  String _label(Fitting f) {
    final total = f.kind.terminals.length;
    final landed = wiring.landedCount(f.terminalRefs);
    return landed == total
        ? '${f.label} ${AppStrings.allLanded}'
        : '${f.label} · $landed ${AppStrings.of} $total';
  }
}
