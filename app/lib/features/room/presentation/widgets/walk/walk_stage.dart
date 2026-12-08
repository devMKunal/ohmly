import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../domain/entities/room.dart';
import '../room_scene_view.dart';
import 'walk_timeline.dart';
import 'walk_words.dart';
import 'walker_figure.dart';

/// Walk · Test on the painted room: the walker walks the level's path,
/// flips each switch, and the room shows what the player's wiring really
/// does at every step. At a failing step the walker shrugs and the walk
/// ends; on a short the MCB lever drops, the room goes dark and the short
/// flashes. Calls [onFinished] at the end, or when the player skips.
/// Under reduced motion it ends at once.
class WalkStage extends StatefulWidget {
  const WalkStage({
    super.key,
    required this.room,
    required this.scene,
    required this.lanes,
    required this.routes,
    required this.report,
    required this.onFinished,
  });

  final Room room;
  final SceneRef scene;
  final LaneMap lanes;
  final List<RoutedWire> routes;
  final WalkReport report;
  final VoidCallback onFinished;

  @override
  State<WalkStage> createState() => _WalkStageState();
}

class _WalkStageState extends State<WalkStage>
    with SingleTickerProviderStateMixin {
  late final WalkTimeline _timeline = WalkTimeline(
    report: widget.report,
    switchAt: switchNodes(widget.room, widget.lanes),
    speed: AppSizes.walkSpeed,
    start: AppDurations.walkStart,
    flip: AppDurations.walkFlip,
    watch: AppDurations.walkWatch,
    shrug: AppDurations.walkShrug,
    end: AppDurations.walkEnd,
  );
  late final _controller = AnimationController(
    vsync: this,
    duration: _timeline.total,
  );
  var _finished = false;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _finish();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    } else {
      _controller.forward();
    }
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final loadCount = widget.room.loads.length;
    final flips = widget.report.steps.length - 1;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final frame = _timeline.at(_timeline.total * _controller.value);
        final step = widget.report.steps[frame.shown];
        final moment = step.moment;
        final line = frame.pose == WalkerPose.shrug
            ? WalkWords.failure(
                index: step.index,
                result: moment.result,
                unsafe: step.unsafe,
                wrongLoads: step.wrongLoads,
                loadCount: loadCount,
                names: widget.room.names,
              )
            : '${WalkWords.action(step.flipped, widget.room.names)} '
                  '${WalkWords.expectation(step.expect, loadCount, widget.room.names)}';
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSizes.gutter / 2,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    step.index == 0
                        ? AppStrings.start
                        : AppStrings.walkStep(step.index, flips),
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  key: const ValueKey('walk-skip'),
                  onPressed: _finish,
                  child: const Text(AppStrings.skipWalk),
                ),
              ],
            ),
            RoomSceneView(
              scene: widget.scene,
              lanes: widget.lanes,
              fittings: widget.room.fittings,
              routes: widget.routes,
              roles: widget.room.roles,
              live: moment.live,
              loads: moment.result.loads,
              openFittingId: null,
              onOpen: (_) {},
              switchStates: moment.switches,
              tripped: moment.result.mcbTripped,
              short: moment.short,
              sparkAt: sparkAt(widget.room, step.flipped, moment.short),
              overlay: (at, perMetre) =>
                  WalkerFigure(frame: frame, at: at, perMetre: perMetre),
            ),
            Text(
              line,
              key: const ValueKey('walk-line'),
              style: text.bodyMedium?.copyWith(
                color: frame.pose == WalkerPose.shrug
                    ? OhmlyColors.lamp
                    : OhmlyColors.paper,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Each switch's lane node, where the walker reaches.
Map<String, LanePoint> switchNodes(Room room, LaneMap lanes) => {
  for (final f in room.switches) f.id: ?lanes.nodes[lanes.ports[f.anchor]],
};

/// Where a short sparks: at the switch that closed it, else at a switch on
/// the short's path, else at the DB.
String? sparkAt(Room room, String? flipped, List<Wire> short) {
  if (short.isEmpty) return null;
  if (flipped != null) return flipped;
  final onPath = {
    for (final w in short) ...[w.a.fittingId, w.b.fittingId],
  };
  return room.switches.where((s) => onPath.contains(s.id)).firstOrNull?.id ??
      room.fittings.where((f) => f.kind.isSupply).firstOrNull?.id;
}
