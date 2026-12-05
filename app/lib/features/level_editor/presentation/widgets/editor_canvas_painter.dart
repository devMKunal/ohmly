import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import 'canvas_geometry.dart';

/// The editor's overlay on the scene: a grid when there is no art, the
/// lanes (as wide as their tracks, with a tick on the side the tracks
/// stack to), lane nodes, each fitting's footprint with its id and screws,
/// and the walk with its numbered stops. The selection is drawn in amber.
class EditorCanvasPainter extends CustomPainter {
  const EditorCanvasPainter({
    required this.level,
    required this.geometry,
    this.selection = const NoHit(),
    this.laneStart,
    this.grid = false,
  });

  final Level level;
  final CanvasGeometry geometry;
  final LevelHit selection;
  final String? laneStart;
  final bool grid;

  @override
  void paint(Canvas canvas, Size size) {
    if (grid) _grid(canvas, size);
    final lanes = level.lanes;
    if (lanes != null) {
      _lanes(canvas, lanes);
      _nodes(canvas, lanes);
      _fittings(canvas, lanes);
    }
    _walk(canvas);
  }

  void _grid(Canvas canvas, Size size) {
    final paint = Paint()..color = EditorColors.grid;
    final step = EditorLimits.gridStep * geometry.perMetre;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = size.height; y >= 0; y -= step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _lanes(Canvas canvas, LaneMap lanes) {
    for (final e in lanes.edges) {
      final a = geometry.at(lanes.nodes[e.a]!);
      final b = geometry.at(lanes.nodes[e.b]!);
      final selected = selection == LaneHit(e.a, e.b);
      final width = math.max(
        EditorSizes.laneLine,
        e.tracks * AppSizes.laneSpacing * geometry.perMetre,
      );
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = selected ? EditorColors.selected : EditorColors.lane
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
      // The side the tracks stack to (y flips on screen).
      final mid = Offset.lerp(a, b, 0.5)!;
      final side = Offset(e.away.x, -e.away.y) * EditorSizes.sideTick;
      canvas.drawLine(
        mid,
        mid + side,
        Paint()
          ..color = EditorColors.node
          ..strokeWidth = EditorSizes.laneLine,
      );
    }
  }

  void _nodes(Canvas canvas, LaneMap lanes) {
    for (final MapEntry(:key, :value) in lanes.nodes.entries) {
      final c = geometry.at(value);
      final marked = key == laneStart || selection == NodeHit(key);
      canvas.drawCircle(
        c,
        EditorSizes.nodeRadius,
        Paint()..color = marked ? EditorColors.selected : EditorColors.node,
      );
    }
  }

  void _fittings(Canvas canvas, LaneMap lanes) {
    final perUnit = geometry.perMetre / AppSizes.sceneUnitsPerMetre;
    for (final f in level.fittings) {
      final node = lanes.nodes[lanes.ports[f.anchor]];
      if (node == null) continue;
      final c = geometry.at(node);
      final (size, anchor) = footprint(f.kind);
      final rect = (c - anchor * perUnit) & (size * perUnit);
      final selected = selection == FittingHit(f.id);
      canvas
        ..drawRect(rect, Paint()..color = EditorColors.fittingFill)
        ..drawRect(
          rect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = selected
                ? EditorSizes.selectedStroke
                : EditorSizes.laneLine
            ..color = selected ? EditorColors.selected : EditorColors.fitting,
        );
      _label(canvas, '${f.id}  ${f.kind.terminals.join('·')}', rect.bottomLeft);
    }
  }

  void _walk(Canvas canvas) {
    final walk = level.walk;
    if (walk == null) return;
    final line = Paint()
      ..color = EditorColors.walk
      ..strokeWidth = EditorSizes.laneLine
      ..style = PaintingStyle.stroke;
    final path = Path();
    for (final (i, p) in walk.path.indexed) {
      final o = geometry.at(p.at);
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(path, line);
    var stop = 0;
    for (final (i, p) in walk.path.indexed) {
      final o = geometry.at(p.at);
      final selected = selection == WalkPointHit(i);
      final color = selected ? EditorColors.selected : EditorColors.walk;
      if (p.flip case final id?) {
        stop++;
        canvas.drawCircle(o, EditorSizes.stopRadius, Paint()..color = color);
        _label(
          canvas,
          '$stop $id',
          o + const Offset(EditorSizes.stopRadius, 0),
        );
      } else {
        canvas.drawCircle(
          o,
          EditorSizes.walkPointRadius,
          Paint()..color = color,
        );
      }
    }
  }

  void _label(Canvas canvas, String text, Offset at) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: EditorColors.label,
          fontSize: EditorSizes.label,
          backgroundColor: EditorColors.labelBack,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at);
  }

  /// A fitting's size on the scene and where its lane node sits in it, in
  /// design units (the same art sizes the room scene draws).
  static (Size, Offset) footprint(FittingKind kind) {
    if (kind.load != null) {
      return (AppSizes.sceneRoseSize, AppSizes.sceneRoseCentre);
    }
    final size = kind.isSupply
        ? AppSizes.sceneDbSize
        : AppSizes.sceneSwitchSize;
    return (size, size.center(Offset.zero));
  }

  @override
  bool shouldRepaint(EditorCanvasPainter old) =>
      old.level != level ||
      old.geometry != geometry ||
      old.selection != selection ||
      old.laneStart != laneStart ||
      old.grid != grid;
}
