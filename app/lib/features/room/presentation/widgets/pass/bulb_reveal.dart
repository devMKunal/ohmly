import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/constants/app_strings.dart';
import '../glass_bulb.dart';

/// The 3 glass bulbs clicking on one by one (design canvas "Bulb reward",
/// frames 1 to 3): each earned bulb lights with a small pop and a tap of
/// haptics, an unearned one stays clear. [onDone], if given, fires once the
/// last has had its turn. With animations turned off in the
/// system settings the bulbs show at once.
class BulbReveal extends StatefulWidget {
  const BulbReveal({
    super.key,
    required this.bulbs,
    this.onDone,
    this.scale = 1,
  });

  final Bulbs bulbs;

  /// Bulb size against the rating row elsewhere.
  final double scale;
  final VoidCallback? onDone;

  @override
  State<BulbReveal> createState() => _BulbRevealState();
}

class _BulbRevealState extends State<BulbReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.bulbClickOn * (GameRules.bulbsPerLevel + 1),
  );

  /// Bulbs whose turn has come.
  var _shown = 0;

  List<bool> get _earned => [
    widget.bulbs.solved,
    widget.bulbs.withinPar,
    widget.bulbs.noHints,
  ];

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(_tick)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onDone?.call();
      });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    });
  }

  void _tick() {
    final shown = (_controller.value * (GameRules.bulbsPerLevel + 1))
        .floor()
        .clamp(0, GameRules.bulbsPerLevel);
    if (shown == _shown) return;
    if (_earned[shown - 1] && !MediaQuery.disableAnimationsOf(context)) {
      HapticFeedback.lightImpact();
    }
    setState(() => _shown = shown);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge;
    const labels = [
      AppStrings.solved,
      AppStrings.withinPar,
      AppStrings.noHints,
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: AppSizes.gutter,
      children: [
        for (var i = 0; i < GameRules.bulbsPerLevel; i++)
          Flexible(
            child: _RevealBulb(
              key: ValueKey('reveal-bulb-$i'),
              lit: _earned[i] && i < _shown,
              turned: i < _shown,
              label: labels[i],
              style: style,
              width:
                  (i == 1 ? AppSizes.bulbWidthCentre : AppSizes.bulbWidth) *
                  widget.scale,
            ),
          ),
      ],
    );
  }
}

class _RevealBulb extends StatelessWidget {
  const _RevealBulb({
    super.key,
    required this.lit,
    required this.turned,
    required this.label,
    required this.style,
    required this.width,
  });

  final bool lit;

  /// Its turn has come, lit or not.
  final bool turned;
  final String label;
  final TextStyle? style;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label ${lit ? AppStrings.on : AppStrings.off}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedScale(
            scale: turned ? 1 : AppSizes.revealUnlitScale,
            duration: AppDurations.bulbClickOn,
            curve: Curves.elasticOut,
            child: GlassBulb(lit: lit, width: width),
          ),
          Text(label, style: style, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
