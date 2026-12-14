import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/content/level_place.dart';
import '../../../../core/router/routes.dart';
import '../../../hints/presentation/widgets/hint_button.dart';
import '../bloc/room_bloc.dart';
import '../bloc/room_event.dart';
import '../bloc/room_state.dart';
import 'bulbs_row.dart';
import 'fitting_chips.dart';
import 'fitting_close_up.dart';
import 'goal_panel.dart';
import 'pass/pass_view.dart';
import 'lamp_view.dart';
import 'room_alert.dart';
import 'room_scene_view.dart';
import 'scene_thumbnail.dart';
import 'switch_view.dart';
import 'test_results_panel.dart';
import 'walk/replay_stage.dart';
import 'walk/walk_stage.dart';
import 'walk/walk_timeline.dart';
import 'walk/walker_figure.dart';
import 'walk_results_panel.dart';
import 'wall_view.dart';
import 'wire_status.dart';
import 'wires_counter.dart';

/// Draws whatever [RoomBloc] above it says. No DI, so widget tests can
/// provide any bloc.
class RoomView extends StatelessWidget {
  const RoomView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RoomBloc, RoomState>(
      builder: (context, state) => switch (state) {
        RoomLoading() => const Center(child: CircularProgressIndicator()),
        // Replaced by the localized message in week 6.
        RoomLoadFailed(:final failure) => Center(
          child: Text(failure.messageKey),
        ),
        // Passed: once the walk ends, the pass card over the room.
        RoomReady(
          :final room,
          :final pass?,
          :final bulbs?,
          walkPlaying: false,
          replay: null,
          :final layout,
          :final walk,
          :final report,
          :final streakBonus,
          :final saveFailure,
        ) =>
          PassView(
            room: room,
            pass: pass,
            bulbs: bulbs,
            routes: _routes(layout),
            passedCases: switch ((walk, report)) {
              (final w?, _) => w.steps.where((s) => s.passed).length,
              (_, final r?) => r.passedCount,
              _ => 0,
            },
            cases: walk?.steps.length ?? report?.cases.length ?? 0,
            streakBonus: streakBonus,
            saveFailure: saveFailure != null,
            onClose: () => context.read<RoomBloc>().add(const PassClosed()),
            onReplay: () => context.read<RoomBloc>()
              ..add(const PassClosed())
              ..add(const StartOverPressed()),
            onNext: switch (pass.nextLevelId) {
              final next? => () => context.pushReplacement(
                Routes.roomFor(next),
              ),
              null => null,
            },
            onLightUpHome: switch (LevelPlace.of(room.id)) {
              final place? => () => context.go(
                Routes.streetFor(place.chapter, arriving: room.id),
              ),
              null => null,
            },
            onFinishChapter: switch (pass.chapter) {
              final chapter? => () => context.go(
                Routes.finaleFor(chapter.chapter),
              ),
              null => null,
            },
          ),
        RoomReady(
          :final room,
          :final switchStates,
          :final check,
          :final live,
          :final short,
          :final report,
          :final walk,
          :final walkPlaying,
          :final replay,
          :final bulbs,
          :final saveFailure,
          :final best,
          :final resumed,
          :final openFittingId,
          :final held,
          :final rejection,
          :final layout,
          :final hintTokens,
          :final hintBusy,
          :final hintNotice,
          :final streakBonus,
          :final hintsUsed,
        ) =>
          Center(
            // Scrolls on short screens instead of overflowing.
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.gutter),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSizes.gutter * 1.5,
                children: [
                  WiresCounter(placed: room.wiring.placedCount, par: room.par),
                  if (walkPlaying && walk != null)
                    if ((room.scene, room.lanes) case (
                      final scene?,
                      final lanes?,
                    ))
                      WalkStage(
                        room: room,
                        scene: scene,
                        lanes: lanes,
                        routes: _routes(layout),
                        report: walk,
                        onFinished: () =>
                            context.read<RoomBloc>().add(const WalkFinished()),
                      )
                    else
                      // A walk needs the painted room; without it the
                      // results show straight away.
                      _FinishWalk(
                        onFinished: () =>
                            context.read<RoomBloc>().add(const WalkFinished()),
                      )
                  else if (replay != null)
                    if ((room.scene, room.lanes) case (
                      final scene?,
                      final lanes?,
                    ))
                      ReplayStage(
                        key: ValueKey('replay-${replay.index}'),
                        room: room,
                        scene: scene,
                        lanes: lanes,
                        routes: _routes(layout),
                        replay: replay,
                        onClose: () =>
                            context.read<RoomBloc>().add(const ReplayClosed()),
                      )
                    else ...[
                      ReplayCaption(replay: replay, room: room),
                      if ((room.lanes, layout) case (
                        final lanes?,
                        RouteLaidOut(:final routes),
                      ))
                        WallView(
                          lanes: lanes,
                          fittings: room.fittings,
                          routes: routes,
                          roles: room.roles,
                          live: replay.after.live,
                        ),
                      for (final load in room.loads)
                        LampView(
                          label: load.label,
                          state:
                              replay.after.result.loads[load.id] ??
                              LoadState.off,
                        ),
                      ReplayButtons(
                        onClose: () =>
                            context.read<RoomBloc>().add(const ReplayClosed()),
                      ),
                    ]
                  else if (room.fittings
                          .where((f) => f.id == openFittingId)
                          .firstOrNull
                      case final open?)
                    FittingCloseUp(
                      fitting: open,
                      wiring: room.wiring,
                      roles: room.roles,
                      names: room.names,
                      held: held,
                      thumbnail: switch ((room.scene, room.lanes)) {
                        (final scene?, final lanes?) => SceneThumbnail(
                          scene: scene,
                          lanes: lanes,
                          fittings: room.fittings,
                          routes: switch (layout) {
                            RouteLaidOut(:final routes) => routes,
                            _ => const [],
                          },
                          roles: room.roles,
                          live: live,
                          switchStates: switchStates,
                          loads: check.loads,
                          fittingId: open.id,
                        ),
                        _ => null,
                      },
                      onScrew: (t) =>
                          context.read<RoomBloc>().add(ScrewPicked(t)),
                      onClose: () =>
                          context.read<RoomBloc>().add(const FittingClosed()),
                    )
                  else if ((room.scene, room.lanes) case (
                    final scene?,
                    final lanes?,
                  ))
                    RoomSceneView(
                      scene: scene,
                      lanes: lanes,
                      fittings: room.fittings,
                      routes: switch (layout) {
                        RouteLaidOut(:final routes) => routes,
                        _ => const [],
                      },
                      roles: room.roles,
                      live: live,
                      loads: check.loads,
                      openFittingId: openFittingId,
                      onOpen: (id) =>
                          context.read<RoomBloc>().add(FittingOpened(id)),
                      switchStates: switchStates,
                      onFlip: (id) =>
                          context.read<RoomBloc>().add(SwitchFlipped(id)),
                      tripped: check.mcbTripped,
                      short: short,
                      sparkAt: sparkAt(room, null, short),
                      // The walker waits at the start of the walk.
                      overlay: switch (room.walk) {
                        null => null,
                        final walk => (at, perMetre) => WalkerFigure(
                          frame: WalkFrame(
                            feet: walk.path.first.at,
                            facing: 1,
                            stride: 0,
                            pose: WalkerPose.stand,
                            poseProgress: 0,
                            shown: 0,
                          ),
                          at: at,
                          perMetre: perMetre,
                        ),
                      },
                    )
                  else if ((room.lanes, layout) case (
                    final lanes?,
                    RouteLaidOut(:final routes),
                  ))
                    WallView(
                      lanes: lanes,
                      fittings: room.fittings,
                      routes: routes,
                      roles: room.roles,
                      live: live,
                    ),
                  if (!walkPlaying && replay == null) ...[
                    if (layout is RouteFailed)
                      const RoomAlert(message: AppStrings.routeFailed),
                    // The painted scene shows its own lamps.
                    if (room.scene == null)
                      for (final load in room.loads)
                        LampView(
                          label: load.label,
                          state: check.loads[load.id] ?? LoadState.off,
                        ),
                    // The painted scene flips switches on the wall.
                    if (room.scene == null || room.lanes == null)
                      for (final s in room.switches)
                        SwitchView(
                          label: s.label,
                          state: switchStates[s.id] ?? 0,
                          onTap: () =>
                              context.read<RoomBloc>().add(SwitchFlipped(s.id)),
                        ),
                    if (check.mcbTripped)
                      const RoomAlert(message: AppStrings.mcbTripped),
                    if (check.warnings.whereType<SwitchOnNeutral>().isNotEmpty)
                      const RoomAlert(message: AppStrings.switchOnNeutral),
                    if (check.warnings
                        .whereType<LiveHolderOpenCircuit>()
                        .isNotEmpty)
                      const RoomAlert(
                        message: AppStrings.liveHolderOpenCircuit,
                      ),
                    if (check.warnings
                        .whereType<LampPolaritySwapped>()
                        .isNotEmpty)
                      const RoomAlert(message: AppStrings.lampPolaritySwapped),
                    FittingChips(
                      fittings: room.fittings,
                      wiring: room.wiring,
                      openFittingId: openFittingId,
                      onOpen: (id) =>
                          context.read<RoomBloc>().add(FittingOpened(id)),
                    ),
                    if (resumed) const Text(AppStrings.resumed),
                    WireStatus(
                      held: held,
                      rejection: rejection,
                      names: room.names,
                    ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSizes.gutter,
                      runSpacing: AppSizes.gutter / 2,
                      children: [
                        OutlinedButton(
                          onPressed: room.wiring.removable.isEmpty
                              ? null
                              : () => context.read<RoomBloc>().add(
                                  const UndoPressed(),
                                ),
                          child: const Text(AppStrings.undo),
                        ),
                        HintButton(
                          tokens: hintTokens,
                          busy: hintBusy,
                          onPressed: () =>
                              context.read<RoomBloc>().add(const HintPressed()),
                        ),
                        OutlinedButton(
                          onPressed: room.wiring.removable.isEmpty
                              ? null
                              : () => context.read<RoomBloc>().add(
                                  const StartOverPressed(),
                                ),
                          child: const Text(AppStrings.startOver),
                        ),
                        if (best.isNotEmpty)
                          OutlinedButton(
                            onPressed: () => context.read<RoomBloc>().add(
                              const MyBestPressed(),
                            ),
                            child: const Text(AppStrings.myBest),
                          ),
                        FilledButton(
                          onPressed: () =>
                              context.read<RoomBloc>().add(const TestPressed()),
                          child: const Text(AppStrings.walkTest),
                        ),
                      ],
                    ),
                    if (hintNotice != null)
                      RoomAlert(message: _hintMessage(hintNotice))
                    else if (hintsUsed == 0 && (hintTokens ?? 0) > 0)
                      const Text(
                        AppStrings.hintCostsBulb,
                        textAlign: TextAlign.center,
                      ),
                  ],
                  if (!walkPlaying) ...[
                    if (walk != null)
                      WalkResultsPanel(
                        report: walk,
                        loadCount: room.loads.length,
                        names: room.names,
                        onReplay: (i) =>
                            context.read<RoomBloc>().add(ReplayRequested(i)),
                      )
                    else if (report != null)
                      TestResultsPanel(
                        report: report,
                        names: room.names,
                        onReplay: (i) =>
                            context.read<RoomBloc>().add(ReplayRequested(i)),
                      )
                    else
                      GoalPanel(
                        brief: room.brief,
                        scenarios: room.scenarios,
                        toggles: room.toggles,
                        names: room.names,
                      ),
                    if (bulbs != null) BulbsRow(bulbs: bulbs),
                    // Passed: the bulbs fly on to this level's home.
                    if ((bulbs?.solved ?? false, LevelPlace.of(room.id)) case (
                      true,
                      final place?,
                    ))
                      FilledButton(
                        key: const ValueKey('room-light-home'),
                        onPressed: () => context.go(
                          Routes.streetFor(place.chapter, arriving: room.id),
                        ),
                        child: const Text(AppStrings.lightUpHome),
                      ),
                    if (streakBonus > 0)
                      Text(AppStrings.streakBonus(streakBonus)),
                    if (saveFailure != null)
                      const RoomAlert(message: AppStrings.saveFailed),
                  ],
                ],
              ),
            ),
          ),
      },
    );
  }
}

String _hintMessage(HintNotice notice) => switch (notice) {
  HintNotice.noTokens => AppStrings.hintNoTokens,
  HintNotice.notNeeded => AppStrings.hintNotNeeded,
  HintNotice.stuck => AppStrings.hintStuck,
  HintNotice.notFound => AppStrings.hintNotFound,
  HintNotice.failed => AppStrings.hintFailed,
};

List<RoutedWire> _routes(RouteResult? layout) => switch (layout) {
  RouteLaidOut(:final routes) => routes,
  _ => const [],
};

/// Ends a walk at once on a room with no painted scene.
class _FinishWalk extends StatefulWidget {
  const _FinishWalk({required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<_FinishWalk> createState() => _FinishWalkState();
}

class _FinishWalkState extends State<_FinishWalk> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onFinished();
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
