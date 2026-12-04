import 'package:material_ui/material_ui.dart';

/// Lantern Town colour tokens (design doc, Visual style).
abstract final class OhmlyColors {
  static const dusk = Color(0xFF1B2340);
  static const paper = Color(0xFFF7F2E8);
  static const lamp = Color(0xFFF2A93B);
  static const pass = Color(0xFF2563A8);
  static const fail = Color(0xFFC2560F);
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
