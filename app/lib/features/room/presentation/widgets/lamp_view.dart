import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';

/// Placeholder lamp until the painted room layers land (week 3).
class LampView extends StatelessWidget {
  const LampView({super.key, required this.label, required this.on});

  final String label;
  final bool on;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label ${on ? 'on' : 'off'}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            on ? Icons.lightbulb : Icons.lightbulb_outline,
            size: 72,
            color: on ? OhmlyColors.lamp : Colors.white38,
          ),
          Text(label),
        ],
      ),
    );
  }
}
