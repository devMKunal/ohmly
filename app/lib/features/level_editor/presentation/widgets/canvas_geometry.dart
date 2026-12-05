import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';

/// Maps scene metres (origin bottom left, y up) to canvas pixels and back.
/// A level with scene art uses the art's size; one without gets a plain
/// area big enough for everything in it.
@immutable
class CanvasGeometry {
  const CanvasGeometry({
    required this.width,
    required this.height,
    required this.perMetre,
  });

  /// Fits [level]'s area into [box].
  factory CanvasGeometry.fit(Level level, Size box) {
    final (w, h) = areaOf(level);
    final perMetre = math.min(box.width / w, box.height / h);
    return CanvasGeometry(width: w, height: h, perMetre: perMetre);
  }

  /// Width and height in metres.
  final double width;
  final double height;
  final double perMetre;

  Size get size => Size(width * perMetre, height * perMetre);

  Offset at(LanePoint p) => Offset(p.x * perMetre, (height - p.y) * perMetre);

  LanePoint metresAt(Offset o) =>
      LanePoint(o.dx / perMetre, height - o.dy / perMetre);

  /// [pixels] on screen, in metres.
  double metres(double pixels) => pixels / perMetre;

  /// The scene's size, or for a level with no art the smallest area of at
  /// least [EditorLimits.blankWidth] x [EditorLimits.blankHeight] that
  /// holds every lane node and walk point with a margin.
  static (double, double) areaOf(Level level) {
    if (level.scene case final scene?) return (scene.width, scene.height);
    var w = EditorLimits.blankWidth;
    var h = EditorLimits.blankHeight;
    final points = [
      ...?level.lanes?.nodes.values,
      for (final p in [...?level.walk?.path]) p.at,
    ];
    for (final p in points) {
      w = math.max(w, p.x + EditorLimits.blankMargin);
      h = math.max(h, p.y + EditorLimits.blankMargin);
    }
    return (w, h);
  }

  @override
  bool operator ==(Object other) =>
      other is CanvasGeometry &&
      other.width == width &&
      other.height == height &&
      other.perMetre == perMetre;

  @override
  int get hashCode => Object.hash(width, height, perMetre);
}
