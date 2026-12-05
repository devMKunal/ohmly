import 'package:ohmly_domain/ohmly_domain.dart';

import '../entities/editor_tool.dart';

/// What a tap or drag on the canvas lands on, for the current tool:
/// fittings for Fittings, nodes then lanes for Lanes, walk points for Walk.
class FindAt {
  const FindAt(this._tester);

  final LevelHitTester _tester;

  static const _layers = {
    EditorTool.fittings: {HitLayer.fittings},
    EditorTool.lanes: {HitLayer.nodes, HitLayer.lanes},
    EditorTool.walk: {HitLayer.walk},
  };

  LevelHit call(Level level, EditorTool tool, LanePoint at, double reach) =>
      switch (_layers[tool]) {
        null => const NoHit(),
        final layers => _tester.at(level, at, reach, layers: layers),
      };
}
