import 'package:material_ui/material_ui.dart';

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
      child: Text('$label: ${state == 0 ? 'OFF' : 'ON'}'),
    );
  }
}
