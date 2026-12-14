import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/content/level_place.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../domain/entities/room.dart';
import '../../../domain/entities/room_pass.dart';
import '../room_alert.dart';
import '../room_scene_view.dart';
import 'bulb_reveal.dart';
import 'chapter_strip.dart';
import 'circuit_diagram.dart';

/// The pass screen (Dev, Dec 8: "show the pass screen all over with some
/// transparency"; picked mockup A, frosted glass). It covers the whole
/// level: the room stays behind, blurred and dimmed, while the 3 glass
/// bulbs click on one by one in the middle. The room behind is a still
/// picture with its lamps already lit: nothing in it moves or changes.
/// Above them, the chapter's street of homes (lit by saved bulbs); on the
/// pass that completes the chapter, "Street complete!" and Finish chapter
/// in place of Next level. Under the bulbs: wires against par and cases
/// passed.
/// The circuit diagram of the player's wiring shows under the score with
/// no extra tap (Dev, Dec 8); the middle scrolls when it is tall. At the
/// bottom: Next level, Replay, Light up the home (the bulbs fly to the
/// level's home on its street) and Back to the room, which closes the
/// screen.
///
/// Holds no state of its own: everything comes from the bloc's state.
class PassView extends StatelessWidget {
  const PassView({
    super.key,
    required this.room,
    required this.pass,
    required this.bulbs,
    required this.routes,
    required this.passedCases,
    required this.cases,
    required this.onClose,
    required this.onReplay,
    this.onNext,
    this.onLightUpHome,
    this.onFinishChapter,
    this.streakBonus = 0,
    this.saveFailure = false,
  });

  final Room room;
  final RoomPass pass;
  final Bulbs bulbs;
  final List<RoutedWire> routes;

  /// Rows (walk steps or cases) passed, out of [cases].
  final int passedCases;
  final int cases;

  /// Closes the card to look at the room.
  final VoidCallback onClose;

  /// Starts the room again from its bare wall.
  final VoidCallback onReplay;

  /// Opens the next level; null hides the button (none, or still locked).
  final VoidCallback? onNext;

  /// Null when the level has no home on a street (showcase rooms).
  final VoidCallback? onLightUpHome;

  /// Opens the chapter finale; shown instead of Next level when this pass
  /// completed the chapter.
  final VoidCallback? onFinishChapter;
  final int streakBonus;
  final bool saveFailure;

  @override
  Widget build(BuildContext context) {
    // A plain dark layer when the phone asks for less motion; frosted
    // glass otherwise.
    final frosted = !MediaQuery.disableAnimationsOf(context);
    // There is no app bar here: the phone's back closes the pass, like
    // Back to the room, instead of leaving the level.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onClose();
      },
      child: Stack(
        children: [
          Positioned.fill(child: _frostedRoom(frosted: frosted)),
          Positioned.fill(
            child: ColoredBox(
              color: frosted ? PassColors.frost : PassColors.frostPlain,
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.passContentMaxWidth,
                  ),
                  child: _content(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The room behind the glass. It gets no live current and its lamps are
  /// lit from the first frame, so nothing in it animates: the blur is drawn
  /// once, and the RepaintBoundary keeps that picture while the bulbs animate
  /// on top. Cheap on low-end phones, unlike a BackdropFilter.
  Widget _frostedRoom({required bool frosted}) {
    // The room fills the whole screen behind the glass (cropped at the
    // sides on tall phones), drawn at its own width in scene units.
    final behind = switch ((room.scene, room.lanes)) {
      (final scene?, final lanes?) => IgnorePointer(
        child: ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: scene.width * AppSizes.sceneUnitsPerMetre,
              height: scene.height * AppSizes.sceneUnitsPerMetre,
              child: RoomSceneView(
                key: const ValueKey('pass-scene'),
                scene: scene,
                lanes: lanes,
                fittings: room.fittings,
                routes: routes,
                roles: room.roles,
                live: const {},
                // Lit from the start and never changes (Dev, Dec 8: a
                // still picture, no walk-test glow behind the glass).
                loads: pass.lit.loads,
                switchStates: pass.litStates,
                openFittingId: null,
                onOpen: (_) {},
              ),
            ),
          ),
        ),
      ),
      _ => const SizedBox.shrink(),
    };
    return RepaintBoundary(
      child: frosted
          ? ImageFiltered(
              key: const ValueKey('pass-frost'),
              imageFilter: ui.ImageFilter.blur(
                sigmaX: AppSizes.passFrostSigma,
                sigmaY: AppSizes.passFrostSigma,
                tileMode: TileMode.clamp,
              ),
              child: behind,
            )
          : behind,
    );
  }

  Widget _content(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final place = LevelPlace.of(room.id);
    final diagram = pass.diagram;
    final chapter = pass.chapter;
    final finish = chapter != null && chapter.justCompleted
        ? onFinishChapter
        : null;
    return Padding(
      key: const ValueKey('pass-overlay'),
      padding: const EdgeInsets.all(AppSizes.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSizes.gutter * 0.6,
        children: [
          if (chapter != null)
            ChapterStrip(key: const ValueKey('pass-strip'), progress: chapter),
          // The score and the diagram float in the middle; they scroll
          // when they are taller than the space.
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSizes.gutter * 0.6,
                    children: [
                      Text(
                        place == null
                            ? AppStrings.levelSolvedPlain.toUpperCase()
                            : AppStrings.levelSolved(place.label).toUpperCase(),
                        textAlign: TextAlign.center,
                        style: text.labelLarge?.copyWith(
                          color: PassColors.caption,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        AppStrings.wellDone,
                        textAlign: TextAlign.center,
                        style: text.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Center(
                        child: BulbReveal(
                          bulbs: bulbs,
                          scale: AppSizes.passBulbScale,
                        ),
                      ),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: AppSizes.gutter / 2,
                        runSpacing: AppSizes.gutter / 2,
                        children: [
                          _Chip(
                            AppStrings.wiresAgainstPar(
                              room.wiring.placedCount,
                              room.par,
                            ),
                          ),
                          _Chip(AppStrings.casesPassed(passedCases, cases)),
                        ],
                      ),
                      if (chapter != null && chapter.justCompleted)
                        Text(
                          AppStrings.streetComplete,
                          key: const ValueKey('pass-street-complete'),
                          textAlign: TextAlign.center,
                          style: text.titleLarge?.copyWith(
                            color: PassColors.banner,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      if (bulbs.count < GameRules.bulbsPerLevel)
                        Text(
                          AppStrings.tryForAllBulbs,
                          textAlign: TextAlign.center,
                          style: text.bodyMedium?.copyWith(
                            color: PassColors.muted,
                          ),
                        ),
                      if (streakBonus > 0)
                        Text(
                          AppStrings.streakBonus(streakBonus),
                          textAlign: TextAlign.center,
                        ),
                      if (saveFailure)
                        const RoomAlert(message: AppStrings.saveFailed),
                      if (diagram != null) ...[
                        CircuitDiagram(
                          key: const ValueKey('pass-diagram'),
                          schematic: diagram,
                          names: room.names,
                        ),
                        Text(
                          AppStrings.diagramCaption,
                          style: text.bodyMedium?.copyWith(
                            color: PassColors.muted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (finish != null)
            FilledButton(
              key: const ValueKey('pass-finish'),
              onPressed: finish,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSizes.minTapTarget + 8),
              ),
              child: const Text(AppStrings.finishChapter),
            )
          else if (onNext case final next?)
            FilledButton(
              key: const ValueKey('pass-next'),
              onPressed: next,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSizes.minTapTarget + 8),
              ),
              child: const Text(AppStrings.nextLevel),
            ),
          Row(
            spacing: AppSizes.gutter / 2,
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('pass-replay'),
                  onPressed: onReplay,
                  child: const Text(AppStrings.replayLevel),
                ),
              ),
              if (onLightUpHome case final light?)
                Expanded(
                  child: onNext == null && finish == null
                      ? FilledButton(
                          key: const ValueKey('room-light-home'),
                          onPressed: light,
                          child: const Text(AppStrings.lightUpHome),
                        )
                      : OutlinedButton(
                          key: const ValueKey('room-light-home'),
                          onPressed: light,
                          child: const Text(AppStrings.lightUpHome),
                        ),
                ),
            ],
          ),
          TextButton(
            key: const ValueKey('pass-close'),
            onPressed: onClose,
            child: const Text(AppStrings.backToRoom),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PassColors.chip,
        borderRadius: BorderRadius.circular(AppSizes.passChipRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.gutter * 0.75,
          vertical: AppSizes.gutter / 4,
        ),
        child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ),
    );
  }
}
