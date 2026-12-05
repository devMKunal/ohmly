import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import 'glass_bulb.dart';

/// A level's saved bulbs, small, for list rows. Lit bulbs add a halo and a
/// thicker filament, so they differ by more than colour; the semantics label
/// reads the count for screen readers.
class SavedBulbs extends StatelessWidget {
  const SavedBulbs({super.key, required this.bulbs});

  final Bulbs bulbs;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          '${bulbs.count} ${AppStrings.of} ${GameRules.bulbsPerLevel} '
          '${AppStrings.bulbs}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.savedBulbGap,
        children: [
          for (final lit in [bulbs.solved, bulbs.withinPar, bulbs.noHints])
            GlassBulb(lit: lit, width: AppSizes.savedBulbWidth),
        ],
      ),
    );
  }
}
