import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/fitting_names.dart';

/// The line under the room: what to do next, the held wire end, or why the
/// last tap did nothing.
class WireStatus extends StatelessWidget {
  const WireStatus({
    super.key,
    required this.held,
    required this.rejection,
    this.names = FittingNames.none,
  });

  final TerminalRef? held;
  final FittingNames names;
  final PickRejection? rejection;

  @override
  Widget build(BuildContext context) {
    final message = switch ((rejection, held)) {
      (PickRejection.duplicateWire, _) => AppStrings.alreadyWired,
      (PickRejection.unknownScrew, _) => AppStrings.notInRoom,
      (null, final TerminalRef end) =>
        '${AppStrings.wireFrom} ${names.screw(end)}: '
            '${AppStrings.pickOtherEnd}. '
            '${AppStrings.tapAgainToDrop}',
      (null, null) => AppStrings.openHint,
    };
    return Text(
      message,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}
