import 'dart:ui';

/// Game rules and limits from the design doc. Change them here only.
abstract final class GameRules {
  static const chapters = 9;
  static const levelsPerChapter = 8;

  /// A chapter opens when the previous one has this many levels solved.
  static const levelsToUnlockNextChapter = 6;

  /// The pass screen tries at most this many sets of switch positions to
  /// find the one that lights the room best (2^8: eight switches).
  static const passLightSearchLimit = 256;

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

  /// The chapter finale's sparks fall for this long, then rest.
  static const finaleSparks = Duration(milliseconds: 3200);

  /// One pulse of the glow round a newly opened area on the town.
  static const areaReveal = Duration(milliseconds: 1400);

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

  /// A rating bulb waiting its turn on the pass screen is this much
  /// smaller; it pops to full size as it lights.
  static const revealUnlitScale = 0.88;

  /// The frosted pass screen: how much the room behind is blurred, the
  /// widest its content gets (tablets) and its chips' corner radius.
  static const passFrostSigma = 12.0;
  static const passContentMaxWidth = 440.0;
  static const passChipRadius = 24.0;

  /// The street of homes on the pass screen: its height, and how much
  /// this level's home is drawn bigger than the others.
  static const passStripHomeHeight = 44.0;
  static const passStripCurrentScale = 1.22;
  static const passStripRadius = 18.0;

  /// The chapter finale: festival light bulbs, sparks, and the bulb on its
  /// total.
  static const toranBulbs = 16;
  static const toranBulb = 9.0;
  static const toranSag = 0.08;
  static const toranTop = 0.17;
  static const toranString = 1.5;
  static const toranGlow = 6.0;
  static const toranBulbAspect = 1.3;
  static const finaleSparkCount = 70;
  static const finaleSpark = 6.0;

  /// Sparks rest in the top share of the screen, falling from this share
  /// above it.
  static const finaleSparkBand = 0.45;
  static const finaleSparkDrop = 0.2;
  static const finaleBulbScale = 0.75;

  /// The glow round a newly opened area on the town, in town units.
  static const revealGlowRadius = 70.0;

  /// Bulbs on the pass screen are drawn bigger than in lists.
  static const passBulbScale = 1.6;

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

  /// Round PVC junction box on the ceiling; its lane node is the centre.
  static const sceneJunctionSize = Size(30, 30);

  /// The small bulb on a lamp chip in the results.
  static const chipBulb = Size(14, 15);

  /// Pass screen circuit diagram: logical pixels per grid unit (the
  /// diagram scrolls sideways below the smallest), the left margin for the
  /// P and N labels, strokes, dashes and symbol parts.
  static const diagramUnitMax = 44.0;
  static const diagramUnitMin = 28.0;
  static const diagramSupplyMargin = 18.0;
  static const diagramWire = 3.0;
  static const diagramInk = 2.0;
  static const diagramDash = 8.0;
  static const diagramGap = 5.0;
  static const diagramDot = 3.5;
  static const diagramContact = 3.5;

  /// Lamp circle radius and switch parts, in grid units.
  static const diagramLampRadius = 0.3;
  static const diagramPivotGap = 0.22;
  static const diagramBladeRise = 0.38;

  /// Glass bulb under the rose, in design units from the rose's top left.
  static const sceneBulbOffset = Offset(1, 41);
  static const sceneBulbSize = Size(34, 36);

  /// Centre of the glass bulb from the rose's centre, in design units.
  static const sceneGlowCentre = Offset(0, 41);

  /// Lamp glow radius, in metres.
  static const sceneGlowRadius = 1.6;

  /// A dim lamp's halo, as a share of a bright lamp's.
  static const sceneDimGlowScale = 0.5;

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

/// How the town and street show progress (design canvas "Town",
/// "Street"; sizes in design units of their art).
abstract final class TownLook {
  /// An open area with no bulbs yet still glows this much; each bulb adds
  /// to it until all 24 light the area fully.
  static const litFloor = 0.2;

  /// Glow radius over a lit building, plus this much per unit of height.
  static const glowRadius = 28.0;
  static const glowPerHeight = 0.4;
  static const glowAlpha = 0.55;

  /// Fog over a locked area.
  static const fogWidth = 70.0;
  static const fogHeight = 30.0;
  static const fogAlpha = 0.10;
  static const fogDrift = 6.0;

  /// Overhead lines and the current dots on live ones.
  static const wireSag = 8.0;
  static const wireLiveWidth = 1.8;
  static const wireDeadWidth = 1.2;
  static const poleWidth = 1.6;
  static const poleArm = 0.25;
  static const poleArmDrop = 2.0;
  static const pulseRadius = 2.5;

  /// Chapter badges on the town and the current chapter's chip.
  static const badge = 26.0;
  static const badgeFont = 12.0;
  static const badgeCurrent = 32.0;
  static const badgeCurrentEdge = 2.0;
  static const badgeFontCurrent = 15.0;
  static const chipGap = 4.0;
  static const chipShadow = 12.0;

  /// Dashed ring on the ground round the current chapter's plot.
  static const ringWidth = 2.0;
  static const ringDash = 5.0;
  static const ringGap = 4.0;
  static const chipFont = 12.0;
  static const chipRadius = 12.0;
  static const chipPadH = 10.0;
  static const chipPadV = 6.0;
  static const lockIcon = 12.0;

  /// Where the sky behind the town turns from night to dusk.
  static const skyMidStop = 0.6;

  /// Header over the town and street.
  static const headerButton = 44.0;
  static const headerIcon = 22.0;
  static const logo = 34.0;
  static const logoFont = 26.0;
  static const bulbChipBulb = 14.0;

  /// The paper sheet under the town.
  static const sheetRadius = 24.0;
  static const sheetOverlap = 24.0;

  /// Its text is real screen size (the town and street art scale), so it
  /// is set larger than the canvas mock-up's 12 and 21 px (Dev, Dec 7:
  /// too small to read on a phone).
  static const sheetCaptionFont = 14.0;
  static const sheetTitleFont = 26.0;
  static const sheetButtonFont = 16.0;
  static const railDot = 28.0;
  static const railFont = 13.0;
  static const railGap = 6.0;
  static const continueHeight = 56.0;
  static const buttonRadius = 16.0;
  static const captionFont = 12.0;
  static const titleFont = 21.0;
  static const continueFont = 18.0;

  /// Street: plaques, nodes, the bottom card, glows round lit homes.
  static const plaqueFont = 10.0;
  static const plaqueRadius = 5.0;
  static const nodeFont = 14.0;
  static const nodeFontNext = 18.0;
  static const nodeEdge = 1.5;
  static const nodeEdgeNext = 5.0;
  static const roadLine = 2.0;
  static const roadDash = 8.0;
  static const roadGap = 10.0;
  static const pathWidth = 3.0;
  static const pathDash = 2.0;
  static const pathGap = 5.0;
  static const homeGlowWidth = 100.0;
  static const homeGlowHeight = 46.0;
  static const porchGlowRadius = 16.0;
  static const soonOpacity = 0.45;
  static const conceptIcon = Size(24, 17);
  static const conceptLabelWidth = 110.0;
  static const conceptLabelGap = 4.0;
  static const conceptFont = 11.0;
  static const cardBottom = 14.0;
  static const backIcon = 20.0;
  static const headerFade = 0.7;
  static const cardShadow = 24.0;
  static const cardRadius = 20.0;
  static const cardInset = 12.0;
  static const playHeight = 48.0;

  /// Bulbs flying into a home: their size at the start and on landing,
  /// where they start (design units of the street), how high they arc,
  /// and how much the flights overlap.
  static const flightStartWidth = 44.0;
  static const flightEndWidth = 12.0;
  static const flightStartY = 420.0;
  static const flightSpread = 52.0;
  static const flightArc = 90.0;
  static const flightOverlap = 0.4;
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
