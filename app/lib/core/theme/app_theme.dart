import 'package:material_ui/material_ui.dart';

/// Lantern Town colour tokens (design doc, Visual style).
abstract final class OhmlyColors {
  static const dusk = Color(0xFF1B2340);
  static const paper = Color(0xFFF7F2E8);
  static const lamp = Color(0xFFF2A93B);
  static const pass = Color(0xFF2563A8);
  static const fail = Color(0xFFC2560F);
  static const white = Color(0xFFFFFFFF);
}

/// Glass rating bulb (design canvas, "Bulb reward"). Lit = amber glass
/// with a glowing filament; unlit = clear glass.
abstract final class BulbColors {
  static const halo = Color(0xFFFFD978);
  static const clearCore = Color(0xFFE9EDF5);
  static const clearMid = Color(0x8CB9C1D3);
  static const clearEdge = Color(0x807E88A3);
  static const clearLine = Color(0xFF8F98B3);
  static const litCore = Color(0xFFFFFBEA);
  static const litMid = Color(0xFFFFE08A);
  static const litLine = OhmlyColors.lamp;
  static const litLeads = Color(0xFFC9772E);
  static const litFilament = Color(0xFFFF8A00);

  /// A dim lamp (two in series, for example): dull amber glass, a red-orange
  /// filament, no white core, so it never reads as a full-bright lamp.
  static const dimCore = Color(0xFFE8B866);
  static const dimMid = Color(0xFFC98A3A);
  static const dimLine = Color(0xFFA8742E);
  static const dimFilament = Color(0xFFD9541E);
  static const highlight = Color(0xCCFFFFFF);
  static const brassDark = Color(0xFF8A6A1E);
  static const brassLight = Color(0xFFE9C46A);
  static const brassRing = Color(0xFF7A5A1A);
  static const tip = Color(0xFF3B3A3A);
}

/// Brass screw heads in the fitting close-up (design canvas, "Open a
/// fitting: big screws").
abstract final class ScrewColors {
  static const head = BulbColors.brassLight;
  static const edge = BulbColors.brassRing;
  static const held = OhmlyColors.lamp;
  static const panel = Color(0xFF26305A);
}

/// The fitting close-up (design canvas, "WireA2Zoom"): an open back box.
abstract final class CloseUpColors {
  static const boxOuter = Color(0xFF8E95A6);
  static const boxInner = Color(0xFFC3C8D2);
  static const boxEdge = Color(0xFFA3A9B7);
  static const entryOuter = Color(0xFF5C6273);
  static const entryInner = Color(0xFF3E4352);
  static const mechanism = Color(0xFFF4F2EC);
  static const mechanismEdge = Color(0xFFA9A49A);
  static const mechanismInner = Color(0xFFE3DFD5);
  static const rocker = Color(0xFFCFC9BC);
  static const phaseEdge = Color(0xFF8F1F1B);
  static const neutralEdge = Color(0xFF000000);
  static const copper = Color(0xFFC9772E);
  static const block = Color(0xFFD9B45A);
  static const blockEdge = Color(0xFF8A6A1E);
  static const ring = Color(0x59FFFFFF);
  static const heldGlow = Color(0x38F2A93B);
  static const finger = Color(0xE6FFFFFF);
  static const symbolStrip = Color(0xFFF6F9FD);
  static const symbolInk = Color(0xFF22283A);
  static const chip = OhmlyColors.dusk;
  static const chipText = OhmlyColors.paper;
  static const tick = OhmlyColors.pass;
  static const muted = Color(0xFFC9CDDB);
}

/// The debug level editor's overlay on the scene.
abstract final class EditorColors {
  static const grid = Color(0x22776D5F);
  static const lane = Color(0x662563A8);
  static const node = Color(0xFF2563A8);
  static const fitting = Color(0xCC1B2340);
  static const fittingFill = Color(0x33F7F2E8);
  static const label = Color(0xFF1B2340);
  static const labelBack = Color(0xD9FFFFFF);
  static const walk = Color(0xFF6B3FA0);
  static const selected = OhmlyColors.lamp;
}

/// The wall view (design: phase red solid, neutral black dashed).
abstract final class WallColors {
  static const wall = Color(0xFFEDE3D1);
  static const lane = Color(0x33776D5F);
  static const phase = Color(0xFFC62F2A);
  static const neutral = Color(0xFF1F1F1F);
  static const box = Color(0xFFFFFFFF);
  static const boxEdge = Color(0xFFB9B2A2);
  static const label = OhmlyColors.dusk;
}

/// Live current on wires: a warm halo (the lamp amber) under the wire and
/// pale pulses running along it.
/// The pass screen's circuit diagram (design canvas "WireA2Lit"): wires in
/// the wall's colours on blueprint paper, symbols in ink.
/// The frosted pass screen over the room (design canvas "Complete";
/// Dev's pick, mockup A).
abstract final class PassColors {
  static const chip = Color(0xFF26305A);
  static const caption = OhmlyColors.lamp;
  static const muted = Color(0xFFC9CDDB);

  /// Dusk glass over the blurred room, and a darker one when there is no
  /// blur (the phone asks for less motion) so the text still reads.
  static const frost = Color(0xB3141A33);
  static const frostPlain = Color(0xE6141A33);

  /// The glow round a newly opened area on the town pulses between these.
  static const revealGlowLow = 0.25;
  static const revealGlowHigh = 0.6;

  /// The street of homes: its panel, edge, and this level's home glow.
  static const strip = Color(0x8C11152A);
  static const stripEdge = Color(0x40F2A93B);
  static const currentGlow = Color(0xE6F2A93B);
  static const banner = Color(0xFFFFE08A);
}

/// The chapter finale (design board "Chapter progress + chapter finale").
abstract final class FinaleColors {
  static const card = Color(0xD111152A);
  static const warmth = Color(0x59F2A93B);
  static const warmthClear = Color(0x00F2A93B);

  /// Festival lights (toran) and the sparks, in the wire and lamp colours.
  static const lights = [
    Color(0xFFFFD978),
    Color(0xFFFF8A00),
    Color(0xFFE53935),
    Color(0xFF7FD37F),
  ];
  static const sparks = [
    OhmlyColors.lamp,
    Color(0xFFFFE08A),
    Color(0xFFE53935),
    Color(0xFF7FB3FF),
    OhmlyColors.white,
  ];
  static const string = Color(0xFF3A4570);

  /// How strong a festival light's halo and a spark are.
  static const halo = 0.45;
  static const spark = 0.85;
}

abstract final class DiagramColors {
  static const paper = Color(0xFFF4F8FC);
  static const ink = CloseUpColors.symbolInk;
  static const lampFill = Color(0xFFFFF1C4);
  static const tag = Color(0xFF3B4254);
  static const phase = WallColors.phase;
  static const neutral = WallColors.neutral;

  /// The crossed links of an intermediate switch, drawn faint.
  static const faint = Color(0x8022283A);
}

abstract final class WireColors {
  static const currentHalo = Color(0x8CF2A93B);
  static const currentPulse = Color(0xFFFFF4D6);
}

/// The painted room (design canvas, "Idea A2").
abstract final class SceneColors {
  /// Dusk wash over a room whose lamps are all off.
  static const dim = Color(0x471B2340);
  static const glow = Color(0xC7FFD978);

  /// The weaker halo round a dim lamp.
  static const glowDim = Color(0x59E8A04A);
  static const glassOff = Color(0xFFE7E4DC);
  static const glassOffLine = Color(0xFFA9A497);
  static const filamentOff = Color(0xFF8E897D);
  static const shine = Color(0xCCFFFFFF);
  static const focus = OhmlyColors.lamp;
  static const focusFill = Color(0x2EF2A93B);

  /// Switch rocker (design canvas WireA2) and the flip button beside it.
  static const rocker = Color(0xFFEFEBE3);
  static const rockerLine = Color(0xFFB9B2A2);
  static const rockerPressed = Color(0xFFD6D0C3);
  static const flipButton = Color(0xEB1B2340);
  static const flipIdle = Color(0x669AA1B2);

  /// The room after an MCB trip: darker than the dusk wash.
  static const tripped = Color(0x991B2340);

  /// MCB lever on the DB (design canvas WireA2) and its slot.
  static const mcbLever = OhmlyColors.pass;

  /// The short path flashing and the spark at the short.
  static const shortFlash = OhmlyColors.fail;
  static const sparkCore = Color(0xFFFFFBEA);
  static const sparkRay = OhmlyColors.lamp;
}

/// The walker figure (design canvas WireA2).
abstract final class WalkerColors {
  static const skin = Color(0xFFA86B4A);
  static const hair = Color(0xFF1C1717);
  static const kurta = Color(0xFFB5562E);
  static const sleeveBack = Color(0xFF24566A);
  static const trousersBack = Color(0xFF2E3139);
  static const trousersFront = Color(0xFF3B3F4A);
  static const shoe = Color(0xFF3A2A1E);
}

/// The Walk · Test results list (design canvas "Test results with walk").
abstract final class ResultColors {
  static const card = Color(0xFF26305A);
  static const failCard = Color(0x33C2560F);
  static const border = Color(0xFF3A4570);
  static const muted = Color(0xFFC9CDDB);
}

/// The town map (design canvas "Town").
abstract final class TownColors {
  static const night = Color(0xFF141A33);
  static const nightClear = Color(0x00141A33);

  /// The sky behind the town art (design canvas "Town").
  static const skyTop = Color(0xFF121834);
  static const skyMid = Color(0xFF26305A);
  static const skyBottom = Color(0xFF3B3A62);
  static const chip = Color(0xD926305A);
  static const chipEdge = Color(0xFF4A5788);
  static const chipLocked = Color(0xCC141A33);
  static const muted = Color(0xFFC9CDDB);
  static const glow = Color(0xFFFFC76B);
  static const fog = Color(0xFFC9CDDB);
  static const pole = Color(0xFF9AA1B2);
  static const wireLive = OhmlyColors.lamp;
  static const wireDead = Color(0xFF4A5788);
  static const pulse = Color(0xFFFFE08F);

  /// The paper sheet under the town.
  static const sheetInk = Color(0xFF22283A);
  static const sheetCaption = Color(0xFF8A5A12);
  static const sheetEdge = Color(0xFFE2D9C6);
  static const railOpen = OhmlyColors.dusk;
  static const railCurrentEdge = Color(0xFFD08A1F);
  static const railLockedText = Color(0xFF6A6F7D);
  static const railLockedEdge = Color(0xFFCFC6B4);
}

/// The chapter street (design canvas "Street").
abstract final class StreetColors {
  /// The top of the street backdrop's sky; fills above it on tall screens.
  static const skyTop = Color(0xFF121834);
  static const roadLit = Color(0xFF4A4A6E);
  static const roadDark = Color(0xFF2E3966);
  static const dashLit = Color(0xFFE9B566);
  static const dashDark = Color(0xFF56628F);
  static const pathLit = OhmlyColors.lamp;
  static const pathDark = Color(0xFF3A4570);
  static const node = Color(0xFF26305A);
  static const nodeEdge = Color(0xFF4A5788);
  static const nodeSolvedEdge = Color(0xFFFFD36B);
  static const nodeText = Color(0xFF8B92B0);
  static const plaque = Color(0xFF26305A);
  static const plaqueDim = Color(0xFF1E2648);
  static const plaqueDimText = Color(0xFF6B7499);
  static const book = Color(0xFF26305A);
  static const bookEdge = Color(0xFF5A6593);
  static const muted = Color(0xFFC9CDDB);
  static const glow = Color(0xFFFFC76B);
  static const cardCaption = Color(0xFF5C6273);
  static const shadow = Color(0x73000000);
}

abstract final class AppTheme {
  /// Game screens are always at dusk.
  static final dusk = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: OhmlyColors.dusk,
    colorScheme: ColorScheme.fromSeed(
      seedColor: OhmlyColors.lamp,
      brightness: Brightness.dark,
      surface: OhmlyColors.dusk,
    ),
  );

  /// Optional reading theme for lists, Notebook and Settings.
  static final paper = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: OhmlyColors.paper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: OhmlyColors.dusk,
      surface: OhmlyColors.paper,
    ),
  );
}
