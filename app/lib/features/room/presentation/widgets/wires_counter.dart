import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';

/// "4 / 5  wires / par", as in the room header of the design.
class WiresCounter extends StatelessWidget {
  const WiresCounter({super.key, required this.placed, required this.par});

  final int placed;
  final int par;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$placed / $par', style: text.titleLarge),
        Text(AppStrings.wiresPar, style: text.labelSmall),
      ],
    );
  }
}
