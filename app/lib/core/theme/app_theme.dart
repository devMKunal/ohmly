import 'package:material_ui/material_ui.dart';

/// Lantern Town colour tokens (design doc, Visual style).
abstract final class OhmlyColors {
  static const dusk = Color(0xFF1B2340);
  static const paper = Color(0xFFF7F2E8);
  static const lamp = Color(0xFFF2A93B);
  static const pass = Color(0xFF2563A8);
  static const fail = Color(0xFFC2560F);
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

/// The painted room (design canvas, "Idea A2").
abstract final class SceneColors {
  /// Dusk wash over a room whose lamps are all off.
  static const dim = Color(0x471B2340);
  static const glow = Color(0xC7FFD978);
  static const glassOff = Color(0xFFE7E4DC);
  static const glassOffLine = Color(0xFFA9A497);
  static const filamentOff = Color(0xFF8E897D);
  static const shine = Color(0xCCFFFFFF);
  static const focus = OhmlyColors.lamp;
  static const focusFill = Color(0x2EF2A93B);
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
