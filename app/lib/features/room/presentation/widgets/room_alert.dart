import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';

/// A short warning line under the room (MCB trip, unsafe wiring).
class RoomAlert extends StatelessWidget {
  const RoomAlert({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.gutter),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.gutter / 2,
        children: [
          const Icon(Icons.warning_amber_rounded, color: OhmlyColors.fail),
          Flexible(child: Text(message)),
        ],
      ),
    );
  }
}
