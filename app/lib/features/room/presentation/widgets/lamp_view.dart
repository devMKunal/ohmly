import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';

/// Placeholder lamp until the painted room layers land (week 3).
class LampView extends StatelessWidget {
  const LampView({super.key, required this.label, required this.state});

  final String label;
  final LoadState state;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      LoadState.off => Colors.white38,
      LoadState.dim => OhmlyColors.lamp.withValues(alpha: 0.45),
      LoadState.bright => OhmlyColors.lamp,
    };
    return Semantics(
      label: '$label ${state.name}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            state == LoadState.off ? Icons.lightbulb_outline : Icons.lightbulb,
            size: AppSizes.lampIcon,
            color: color,
          ),
          Text(label),
        ],
      ),
    );
  }
}
