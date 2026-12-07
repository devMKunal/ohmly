import 'dart:ui';

/// Game rules and limits from the design doc. Change them here only.
abstract final class GameRules {
  static const chapters = 9;
  static const levelsPerChapter = 8;

  /// A chapter opens when the previous one has this many levels solved.
  static const levelsToUnlockNextChapter = 6;

  /// Hint tokens (design doc, Monetization: "3 per day + streak bonuses").
  /// Free tokens top up to this each new local day; unused ones do not
  /// pile up.
  static const freeHintsPerDay = 3;

  /// Every this many days in a row with a passed Walk · Test earns
  /// [streakBonusTokens] bonus tokens. Bonus tokens keep across days, up to
  /// [maxBonusTokens], and are spent after the day's free ones.
  static const streakDaysPerBonus = 3;
  static const streakBonusTokens = 1;
  static const maxBonusTokens = 5;

  /// Skip is offered (ad or Pro) after this many failed Tests on a level.
  static const failedTestsBeforeSkip = 3;

  static const bulbsPerLevel = 3;
}

/// Timings shared by animations; reduced motion skips them.
abstract final class AppDurations {
  static const snap = Duration(milliseconds: 120);
  static const bulbClickOn = Duration(milliseconds: 350);
  static const bulbFlight = Duration(milliseconds: 900);
  static const pageTransition = Duration(milliseconds: 250);
  static const adLoadTimeout = Duration(seconds: 5);

  /// Time for a current pulse to move one spacing along a live wire.
  static const currentPulse = Duration(milliseconds: 700);

  /// Walk · Test walk: a pause at the door, the reach to flip a switch
  /// (the switch flips half way), a pause to watch the lamp, the shrug at
  /// a failing step, and a last look once the walk is done.
  static const walkStart = Duration(milliseconds: 700);
  static const walkFlip = Duration(milliseconds: 700);
  static const walkWatch = Duration(milliseconds: 550);
  static const walkShrug = Duration(milliseconds: 1600);
  static const walkEnd = Duration(milliseconds: 500);

  /// Slow replay of a failed row: the room before the flip, a slow reach,
  /// and current pulses this many times slower.
  static const replayBefore = Duration(milliseconds: 1200);
  static const replayFlip = Duration(milliseconds: 1800);
  static const replayAfter = Duration(milliseconds: 1200);
  static const replaySlowdown = 3;

  /// One on-off cycle of the short path flashing after an MCB trip.
  static const shortFlash = Duration(milliseconds: 500);
}

/// Sizes from the design doc and Android touch guidelines.
abstract final class AppSizes {
  /// Smallest tap target anywhere.
  static const minTapTarget = 48.0;

  /// Screws in the fitting close-up (about 12 mm on screen).
  static const screwDiameter = 56.0;

  static const gutter = 16.0;

  /// Placeholder lamp icon until the painted room lands.
  static const lampIcon = 72.0;
  static const radius = 8.0;

  /// Gap between neighbouring wires in a lane, in scene metres.
  static const laneSpacing = 0.05;

  /// Drawn wire and lane widths on the wall view, in logical pixels.
  static const wireWidth = 3.0;
  static const laneWidth = 8.0;
  static const neutralDash = 6.0;

  /// Current pulses on live wires on the wall view.
  static const currentPulseSpacing = 26.0;
  static const currentPulseLength = 7.0;

  /// Fitting box on the wall view.
  static const fittingBox = 22.0;

  /// Ring around the held screw.
  static const heldRing = 4.0;

  /// Rating bulbs: the middle one is drawn larger, as in the design.
  static const bulbWidth = 44.0;
  static const bulbWidthCentre = 52.0;

  /// Room scenes: design-canvas units per metre of scene (art is drawn at
  /// 1 unit = 1 cm), and wire drawing sizes in metres so they scale with
  /// the art.
  static const sceneUnitsPerMetre = 100.0;
  static const sceneWireWidth = 0.042;
  static const sceneDash = 0.09;
  static const sceneDashGap = 0.06;
  static const scenePulseSpacing = 0.3;
  static const scenePulseLength = 0.08;

  /// Fittings on the scene, in design units, and where the lane node sits
  /// inside each (the box centre; the rose's centre for the lamp).
  static const sceneDbSize = Size(34, 44);
  static const sceneSwitchSize = Size(36, 36);
  static const sceneRoseSize = Size(36, 44);
  static const sceneRoseCentre = Offset(18, 18);

  /// Glass bulb under the rose, in design units from the rose's top left.
  static const sceneBulbOffset = Offset(1, 41);
  static const sceneBulbSize = Size(34, 36);

  /// Centre of the glass bulb from the rose's centre, in design units.
  static const sceneGlowCentre = Offset(0, 41);

  /// Lamp glow radius, in metres.
  static const sceneGlowRadius = 1.6;

  /// Amber ring round the open fitting, in design units.
  static const sceneFocusPadding = 4.0;

  /// Flip button beside a scene switch: drawn diameter, and the gap from
  /// the plate's edge, in design units.
  static const sceneFlipDiameter = 20.0;
  static const sceneFlipGap = 8.0;

  /// Fitting close-up: the back box is drawn in design units (358 wide)
  /// and scaled to fit; the scene thumbnail beside the checklist.
  static const closeUpDesignWidth = 358.0;
  static const closeUpThumb = Size(132, 96);
  static const closeUpThumbSceneWidth = 315.0;
  static const closeUpThumbRing = 30.0;
  static const checkBadge = 16.0;

  /// The walker (design canvas WireA2, "Ravi"): drawn in design units at
  /// the scene's scale, so 134 units stand 1.34 m tall. Walking speed in
  /// scene metres per second, and the distance of one full stride cycle.
  static const walkSpeed = 1.5;
  static const walkStride = 0.9;

  /// How far a hand reaches from the shoulder, in design units.
  static const walkerReach = 44.0;

  /// Spark at a short, in metres.
  static const sparkRadius = 0.16;

  /// Spinner on the Hint button while a hint is worked out.
  static const hintSpinner = 14.0;
  static const hintSpinnerStroke = 2.0;

  /// Saved bulbs on list rows.
  static const savedBulbWidth = 18.0;
  static const savedBulbGap = 2.0;
}

/// The debug level editor (dev builds only).
abstract final class EditorLimits {
  /// Undo steps kept.
  static const historyDepth = 100;

  /// Wires a new lane has room for.
  static const laneTracks = 4;

  /// The solver searches at least this many wires deep for a par.
  static const solverSearchFloor = 6;

  /// Smallest canvas for a level with no scene art, in metres, and the
  /// margin kept round its contents.
  static const blankWidth = 4.0;
  static const blankHeight = 3.0;
  static const blankMargin = 0.5;

  /// Grid spacing on a canvas with no scene art, in metres.
  static const gridStep = 0.5;
}

/// Drawing sizes of the level editor canvas, in logical pixels.
abstract final class EditorSizes {
  /// How far from a thing a tap still picks it.
  static const hitRadius = 18.0;
  static const nodeRadius = 5.0;
  static const walkPointRadius = 6.0;
  static const stopRadius = 10.0;
  static const laneLine = 2.0;
  static const sideTick = 10.0;
  static const label = 11.0;
  static const selectedStroke = 3.0;
  static const panelHeight = 260.0;
}
