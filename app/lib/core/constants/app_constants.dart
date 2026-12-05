/// Game rules and limits from the design doc. Change them here only.
abstract final class GameRules {
  static const chapters = 9;
  static const levelsPerChapter = 8;

  /// A chapter opens when the previous one has this many levels solved.
  static const levelsToUnlockNextChapter = 6;

  static const freeHintsPerDay = 3;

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

  /// Fitting box on the wall view.
  static const fittingBox = 22.0;

  /// Ring around the held screw.
  static const heldRing = 4.0;

  /// Rating bulbs: the middle one is drawn larger, as in the design.
  static const bulbWidth = 44.0;
  static const bulbWidthCentre = 52.0;

  /// Saved bulbs on list rows.
  static const savedBulbWidth = 18.0;
  static const savedBulbGap = 2.0;
}
