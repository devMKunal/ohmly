import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';

/// The Hint button with the tokens left: "Hint · 3". Off when the tokens
/// could not be read ([tokens] null); a small spinner while a hint is
/// being worked out. With no tokens left it still takes a tap, so the
/// player hears why nothing happens.
class HintButton extends StatelessWidget {
  const HintButton({
    required this.tokens,
    required this.busy,
    required this.onPressed,
    super.key,
  });

  final int? tokens;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = this.tokens;
    return OutlinedButton(
      onPressed: tokens == null || busy ? null : onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.gutter / 2,
        children: [
          Text(
            tokens == null ? AppStrings.hint : '${AppStrings.hint} · $tokens',
          ),
          if (busy)
            const SizedBox.square(
              dimension: AppSizes.hintSpinner,
              child: CircularProgressIndicator(
                strokeWidth: AppSizes.hintSpinnerStroke,
              ),
            ),
        ],
      ),
    );
  }
}
