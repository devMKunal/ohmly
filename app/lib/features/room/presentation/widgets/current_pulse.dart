import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';

/// Gives [builder] a repeating 0 to 1 animation for the current pulses
/// while [running], or null when still: nothing flows, or the player asked
/// the system for reduced motion.
class CurrentPulse extends StatefulWidget {
  const CurrentPulse({
    super.key,
    required this.running,
    this.period = AppDurations.currentPulse,
    required this.builder,
  });

  final bool running;

  /// Time for a pulse to move one spacing (longer in the slow replay).
  final Duration period;
  final Widget Function(BuildContext context, Animation<double>? pulse) builder;

  @override
  State<CurrentPulse> createState() => _CurrentPulseState();
}

class _CurrentPulseState extends State<CurrentPulse>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  bool get _animate =>
      widget.running && !MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(CurrentPulse old) {
    super.didUpdateWidget(old);
    if (old.period != widget.period) {
      _controller.duration = widget.period;
      if (_controller.isAnimating) _controller.repeat();
    }
    _sync();
  }

  void _sync() {
    if (_animate) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _animate ? _controller : null);
}
