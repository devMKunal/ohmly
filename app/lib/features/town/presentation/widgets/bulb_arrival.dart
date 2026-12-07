import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../room/presentation/widgets/glass_bulb.dart';
import '../art/town_layout.dart';

/// The end of the bulb reward (design canvas "Bulb reward", frame 4): the
/// bulbs earned on a level wait in a row, then fly one after another into
/// that level's home, each switching on one of its lights as it lands.
///
/// [builder] draws the street with the number of bulbs landed so far.
/// With reduced motion every bulb lands at once.
class BulbArrival extends StatefulWidget {
  const BulbArrival({
    super.key,
    required this.targets,
    required this.onDone,
    required this.builder,
  });

  /// Where each bulb lands, in flight order, in street design units.
  final List<ArtPoint> targets;
  final VoidCallback onDone;
  final Widget Function(BuildContext context, int landed) builder;

  @override
  State<BulbArrival> createState() => _BulbArrivalState();
}

class _BulbArrivalState extends State<BulbArrival>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  var _started = false;

  int get _count => widget.targets.length;

  /// Each flight starts this far into the clock, as a share of one flight.
  static const _stagger = 1 - TownLook.flightOverlap;

  @override
  void initState() {
    super.initState();
    final flights = _count == 0 ? 0.0 : 1 + (_count - 1) * _stagger;
    _clock = AnimationController(
      vsync: this,
      duration: AppDurations.bulbClickOn + AppDurations.bulbFlight * flights,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (_count == 0 || MediaQuery.disableAnimationsOf(context)) {
      _clock.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onDone();
      });
    } else {
      _clock.forward().then((_) {
        if (mounted) widget.onDone();
      });
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  /// Progress of flight [f], 0 (waiting) to 1 (landed).
  double _flight(int f) {
    final total = _clock.duration!.inMicroseconds;
    final wait = AppDurations.bulbClickOn.inMicroseconds;
    final one = AppDurations.bulbFlight.inMicroseconds;
    final now = _clock.value * total - wait - f * _stagger * one;
    return (now / one).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _clock,
      builder: (context, _) {
        final progress = [for (var f = 0; f < _count; f++) _flight(f)];
        final landed = progress.where((p) => p >= 1).length;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(child: widget.builder(context, landed)),
            for (var f = 0; f < _count; f++)
              if (progress[f] < 1) _bulb(f, progress[f]),
          ],
        );
      },
    );
  }

  Widget _bulb(int f, double t) {
    final start = ArtPoint(
      StreetLayout.width / 2 + (f - (_count - 1) / 2) * TownLook.flightSpread,
      TownLook.flightStartY,
    );
    final end = widget.targets[f];
    final e = Curves.easeInOut.transform(t);
    final control = Offset(
      (start.x + end.x) / 2,
      (start.y < end.y ? start.y : end.y) - TownLook.flightArc,
    );
    final u = 1 - e;
    final p =
        Offset(start.x, start.y) * (u * u) +
        control * (2 * u * e) +
        Offset(end.x, end.y) * (e * e);
    final width =
        TownLook.flightStartWidth +
        (TownLook.flightEndWidth - TownLook.flightStartWidth) * e;
    final height = width * GlassBulb.aspect;
    return Positioned(
      key: ValueKey('flying-bulb-$f'),
      left: p.dx - width / 2,
      top: p.dy - height / 2,
      child: IgnorePointer(child: GlassBulb(lit: true, width: width)),
    );
  }
}
