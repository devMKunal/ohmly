import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';

/// Placeholder wall switch: tap to flip.
class SwitchView extends StatelessWidget {
  const SwitchView({
    super.key,
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final int state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: onTap,
      child: Text('$label: ${state == 0 ? AppStrings.off : AppStrings.on}'),
    );
  }
}
