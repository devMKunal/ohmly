import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../domain/entities/case_replay.dart';
import '../../../domain/entities/room.dart';
import '../room_scene_view.dart';
import 'walk_stage.dart';
import 'walk_timeline.dart';
import 'walk_words.dart';
import 'walker_figure.dart';

/// A failed row played again slowly on the painted room: the room before
/// the flip, the walker's slow reach, then the room after it with the
/// current crawling along the wires it really takes (or the short
/// flashing). Ends on the shrug and holds there; Replay again starts it
/// over.
class ReplayStage extends StatefulWidget {
  const ReplayStage({
    super.key,
    required this.room,
    required this.scene,
    required this.lanes,
    required this.routes,
    required this.replay,
    required this.onClose,
  });

  final Room room;
  final SceneRef scene;
  final LaneMap lanes;
  final List<RoutedWire> routes;
  final CaseReplay replay;
  final VoidCallback onClose;

  @override
  State<ReplayStage> createState() => _ReplayStageState();
}

class _ReplayStageState extends State<ReplayStage>
    with SingleTickerProviderStateMixin {
  Duration get _before =>
      widget.replay.before == null ? Duration.zero : AppDurations.replayBefore;
  Duration get _flip =>
      widget.replay.flipped == null ? Duration.zero : AppDurations.replayFlip;
  Duration get _total => _before + _flip + AppDurations.replayAfter;

  late final _controller = AnimationController(vsync: this, duration: _total);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _again() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.gutter / 2,
      children: [
        ReplayCaption(replay: widget.replay, room: widget.room),
        _scene(),
        ReplayButtons(onAgain: _again, onClose: widget.onClose),
      ],
    );
  }

  Widget _scene() {
    final r = widget.replay;
    final switchAt = switchNodes(widget.room, widget.lanes);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _total * _controller.value;
        final reachK = _flip == Duration.zero
            ? 1.0
            : ((t - _before).inMicroseconds / _flip.inMicroseconds).clamp(
                0.0,
                1.0,
              );
        final flipped = t >= _before + _flip * 0.5;
        final moment = flipped || r.before == null ? r.after : r.before!;
        final pose = t < _before
            ? WalkerPose.stand
            : t < _before + _flip
            ? WalkerPose.reach
            : WalkerPose.shrug;
        final shrugK = pose == WalkerPose.shrug
            ? ((t - _before - _flip).inMicroseconds /
                      AppDurations.replayAfter.inMicroseconds)
                  .clamp(0.0, 1.0)
            : reachK;
        final stop = r.stop;
        final target = switchAt[r.flipped];
        final facing = target == null || stop == null || target.x >= stop.at.x
            ? 1
            : -1;
        return RoomSceneView(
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
          sparkAt: sparkAt(widget.room, r.flipped, moment.short),
          pulseSlowdown: AppDurations.replaySlowdown,
          overlay: stop == null
              ? null
              : (at, perMetre) => WalkerFigure(
                  frame: WalkFrame(
                    feet: stop.at,
                    facing: facing,
                    stride: 0,
                    pose: pose,
                    poseProgress: shrugK,
                    shown: r.index,
                    target: target,
                  ),
                  at: at,
                  perMetre: perMetre,
                ),
        );
      },
    );
  }
}

/// The words over a replay: which row, what should happen, what did.
class ReplayCaption extends StatelessWidget {
  const ReplayCaption({super.key, required this.replay, required this.room});

  final CaseReplay replay;
  final Room room;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final loads = room.loads.length;
    final result = replay.after.result;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSizes.gutter / 4,
      children: [
        Text(
          '${AppStrings.replaying} · ${WalkWords.title(replay.index, replay.flipped, room.names)}',
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(
          '${WalkWords.action(replay.flipped, room.names)} '
          '${WalkWords.expectation(replay.expect, loads, room.names)}',
        ),
        Text(
          WalkWords.failure(
            index: replay.index,
            result: result,
            unsafe: replay.unsafe,
            wrongLoads: replay.wrongLoads,
            loadCount: loads,
            names: room.names,
          ),
          style: text.bodyMedium?.copyWith(color: OhmlyColors.lamp),
        ),
      ],
    );
  }
}

/// Replay again and Back to the room.
class ReplayButtons extends StatelessWidget {
  const ReplayButtons({super.key, this.onAgain, required this.onClose});

  /// Null hides Replay again (nothing moves, as on rooms without art).
  final VoidCallback? onAgain;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: AppSizes.gutter,
    children: [
      if (onAgain case final again?)
        OutlinedButton(
          key: const ValueKey('replay-again'),
          onPressed: again,
          child: const Text(AppStrings.replayAgain),
        ),
      FilledButton(
        key: const ValueKey('replay-close'),
        onPressed: onClose,
        child: const Text(AppStrings.closeReplay),
      ),
    ],
  );
}
