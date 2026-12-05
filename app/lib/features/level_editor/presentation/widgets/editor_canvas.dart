import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_graphics/vector_graphics.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/asset_paths.dart';
import '../bloc/level_editor_bloc.dart';
import '../bloc/level_editor_event.dart';
import '../bloc/level_editor_state.dart';
import 'canvas_geometry.dart';
import 'editor_canvas_painter.dart';

/// The level on its scene art, with the editor overlay. Taps and drags go
/// to the bloc in scene metres, with the pick radius in metres.
class EditorCanvas extends StatelessWidget {
  const EditorCanvas({super.key, required this.state});

  final EditorEditing state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<LevelEditorBloc>();
    final level = state.level;
    final scene = level.scene;
    return LayoutBuilder(
      builder: (context, box) {
        final g = CanvasGeometry.fit(level, box.biggest);
        final reach = g.metres(EditorSizes.hitRadius);
        return Center(
          child: SizedBox.fromSize(
            size: g.size,
            child: GestureDetector(
              key: const ValueKey('editor-canvas'),
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) =>
                  bloc.add(CanvasTapped(g.metresAt(d.localPosition), reach)),
              onPanStart: (d) =>
                  bloc.add(DragStarted(g.metresAt(d.localPosition), reach)),
              onPanUpdate: (d) =>
                  bloc.add(DragMoved(g.metresAt(d.localPosition))),
              onPanEnd: (_) => bloc.add(const DragEnded()),
              child: Stack(
                children: [
                  if (scene != null)
                    Positioned.fill(
                      child: VectorGraphic(
                        loader: AssetBytesLoader(AssetPaths.scene(scene.art)),
                        fit: BoxFit.fill,
                        semanticsLabel: scene.art,
                      ),
                    ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: EditorCanvasPainter(
                        level: level,
                        geometry: g,
                        selection: state.selection,
                        laneStart: state.laneStart,
                        grid: scene == null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
