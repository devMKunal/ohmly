import '../routing/lane_map.dart';

/// The painted room a level is played in: which art to show and how big it
/// is. Scene space is in metres with the origin at the bottom left and y
/// up, the same space as the lane map, so lane nodes (and the fittings
/// sitting on them) land on the art without any other mapping.
final class SceneRef {
  const SceneRef({required this.art, required this.width, required this.height})
    : assert(width > 0 && height > 0, 'scene needs a size');

  /// Art id; the app loads `assets/scenes/<art>.svg`.
  final String art;

  /// Size in metres.
  final double width;
  final double height;

  bool contains(LanePoint p) =>
      p.x >= 0 && p.x <= width && p.y >= 0 && p.y <= height;

  @override
  bool operator ==(Object other) =>
      other is SceneRef &&
      other.art == art &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(art, width, height);

  @override
  String toString() => 'SceneRef($art, ${width}x$height m)';
}
