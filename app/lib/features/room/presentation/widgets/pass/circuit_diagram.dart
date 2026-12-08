import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/constants/app_strings.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../../domain/entities/fitting_names.dart';
import '../dashed_path.dart';

/// The player's wiring as a clean circuit diagram on blueprint paper
/// (design canvas "WireA2Lit"), in the wall's colours, with a key naming
/// each fitting under it. Scales to the width it gets, and scrolls
/// sideways rather than shrink text below its size.
class CircuitDiagram extends StatelessWidget {
  const CircuitDiagram({
    super.key,
    required this.schematic,
    this.names = FittingNames.none,
  });

  final Schematic schematic;
  final FittingNames names;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final labelStyle = text.labelLarge!.copyWith(
      color: DiagramColors.ink,
      fontWeight: FontWeight.w700,
    );
    final tagStyle = text.labelLarge!.copyWith(color: DiagramColors.tag);
    final key = [
      for (final s in schematic.symbols)
        if (names(s.fittingId) != s.fittingId)
          AppStrings.diagramKey(designation(s.fittingId), names(s.fittingId)),
    ];
    return Semantics(
      label: AppStrings.diagramSemantics,
      child: Container(
        decoration: BoxDecoration(
          color: DiagramColors.paper,
          borderRadius: BorderRadius.circular(AppSizes.radius * 1.25),
        ),
        padding: const EdgeInsets.all(AppSizes.gutter / 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: AppSizes.gutter / 2,
          children: [
            LayoutBuilder(
              builder: (context, box) {
                final room = box.maxWidth - AppSizes.diagramSupplyMargin;
                final unit = (room / schematic.width).clamp(
                  AppSizes.diagramUnitMin,
                  AppSizes.diagramUnitMax,
                );
                final size = Size(
                  schematic.width * unit + AppSizes.diagramSupplyMargin,
                  schematic.height * unit,
                );
                final paint = CustomPaint(
                  size: size,
                  painter: CircuitDiagramPainter(
                    schematic: schematic,
                    unit: unit,
                    labelStyle: labelStyle,
                    tagStyle: tagStyle,
                  ),
                );
                return size.width > box.maxWidth
                    ? SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: paint,
                      )
                    : Center(child: paint);
              },
            ),
            // One entry per fitting, never broken across lines.
            if (key.isNotEmpty)
              Wrap(
                spacing: AppSizes.gutter,
                runSpacing: AppSizes.gutter / 4,
                children: [
                  for (final entry in key)
                    Text(
                      entry,
                      style: text.bodyMedium?.copyWith(
                        color: DiagramColors.tag,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// The short name drawn by a symbol: its id in capitals (S1, LAMP1).
  static String designation(String fittingId) => fittingId.toUpperCase();
}

/// Paints a [Schematic]: [unit] logical pixels per grid unit, shifted
/// right to leave room for the P and N labels. Symbols follow IS 2032 /
/// IEC 60617 (see docs/wiring-standards.md); switches in their rest
/// position.
class CircuitDiagramPainter extends CustomPainter {
  const CircuitDiagramPainter({
    required this.schematic,
    required this.unit,
    required this.labelStyle,
    required this.tagStyle,
  });

  final Schematic schematic;
  final double unit;
  final TextStyle labelStyle;
  final TextStyle tagStyle;

  Offset _at(GridPoint g) =>
      Offset(g.x * unit + AppSizes.diagramSupplyMargin, g.y * unit);

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.diagramInk
      ..strokeCap = StrokeCap.round
      ..color = DiagramColors.ink;
    final inkFill = Paint()..color = DiagramColors.ink;

    for (final part in schematic.parts) {
      switch (part) {
        case SchematicWire(:final points, :final neutral):
          final path = Path()..addPolygon(points.map(_at).toList(), false);
          canvas.drawPath(
            neutral
                ? dashedPath(
                    path,
                    dash: AppSizes.diagramDash,
                    gap: AppSizes.diagramGap,
                  )
                : path,
            _wire(neutral),
          );
        case SchematicDot(:final at, :final neutral):
          canvas.drawCircle(
            _at(at),
            AppSizes.diagramDot,
            Paint()
              ..color = neutral ? DiagramColors.neutral : DiagramColors.phase,
          );
        case SchematicSupply(:final terminal, :final at):
          _text(
            canvas,
            terminal,
            labelStyle.copyWith(
              color: terminal == 'N'
                  ? DiagramColors.neutral
                  : DiagramColors.phase,
            ),
            _at(at) - const Offset(AppSizes.diagramSupplyMargin / 2, 0),
          );
        case SchematicTag(:final text, :final at):
          _text(canvas, text, tagStyle, _at(at));
        case SchematicLamp(:final from, :final to):
          _lamp(canvas, _at(from), _at(to), ink);
        case SchematicSwitch(:final from, :final to):
          _oneWay(canvas, _at(from), _at(to), ink, inkFill);
        case SchematicChangeover(
          :final common,
          :final pivot,
          :final l1,
          :final l2,
        ):
          _changeover(
            canvas,
            _at(common),
            _at(pivot),
            _at(l1),
            _at(l2),
            ink,
            inkFill,
          );
        case SchematicIntermediate(:final top, :final bottom):
          _intermediate(canvas, top, bottom, ink, inkFill);
      }
      if (part is SchematicSymbol) {
        _text(
          canvas,
          CircuitDiagram.designation(part.fittingId),
          labelStyle,
          _at(part.labelAt),
        );
      }
    }
  }

  Paint _wire(bool neutral) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = AppSizes.diagramWire
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..color = neutral ? DiagramColors.neutral : DiagramColors.phase;

  /// Lamp: a circle with a cross (IS 2032 / IEC 60617 S00965).
  void _lamp(Canvas canvas, Offset from, Offset to, Paint ink) {
    final c = Offset((from.dx + to.dx) / 2, from.dy);
    final r = AppSizes.diagramLampRadius * unit;
    final d = r * math.sqrt1_2;
    canvas
      ..drawLine(from, c - Offset(r, 0), ink)
      ..drawLine(c + Offset(r, 0), to, ink)
      ..drawCircle(c, r, Paint()..color = DiagramColors.lampFill)
      ..drawCircle(c, r, ink)
      ..drawLine(c + Offset(-d, -d), c + Offset(d, d), ink)
      ..drawLine(c + Offset(d, -d), c + Offset(-d, d), ink);
  }

  /// One-way switch: an open make contact (IEC 60617 S00227).
  void _oneWay(Canvas canvas, Offset from, Offset to, Paint ink, Paint dot) {
    final gap = AppSizes.diagramPivotGap * unit;
    final pivot = from + Offset(gap, 0);
    final contact = to - Offset(gap, 0);
    final tip = contact - Offset(0, AppSizes.diagramBladeRise * unit);
    canvas
      ..drawLine(from, pivot, ink)
      ..drawCircle(pivot, AppSizes.diagramContact, dot)
      ..drawLine(pivot, tip, ink)
      ..drawCircle(contact, AppSizes.diagramContact, ink)
      ..drawLine(contact + const Offset(AppSizes.diagramContact, 0), to, ink);
  }

  /// Two-way switch: a change-over contact (IEC 60617 S00230), blade on
  /// L1 at rest.
  void _changeover(
    Canvas canvas,
    Offset common,
    Offset pivot,
    Offset l1,
    Offset l2,
    Paint ink,
    Paint dot,
  ) {
    final toward = l1 - pivot;
    final reach = toward.distance - AppSizes.diagramContact * 1.6;
    final tip = pivot + toward / toward.distance * reach;
    canvas
      ..drawLine(common, pivot, ink)
      ..drawCircle(pivot, AppSizes.diagramContact, dot)
      ..drawLine(pivot, tip, ink)
      ..drawCircle(l1, AppSizes.diagramContact, ink)
      ..drawCircle(l2, AppSizes.diagramContact, ink);
  }

  /// Intermediate switch: two straight links at rest, the crossed pair a
  /// flip makes drawn faint (as on the close-up).
  void _intermediate(
    Canvas canvas,
    (GridPoint, GridPoint) top,
    (GridPoint, GridPoint) bottom,
    Paint ink,
    Paint dot,
  ) {
    final (a1, b1) = (_at(top.$1), _at(top.$2));
    final (a2, b2) = (_at(bottom.$1), _at(bottom.$2));
    final faint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.diagramInk * 0.7
      ..color = DiagramColors.faint;
    canvas
      ..drawLine(a1, b2, faint)
      ..drawLine(a2, b1, faint)
      ..drawLine(a1, b1, ink)
      ..drawLine(a2, b2, ink);
    for (final p in [a1, b1, a2, b2]) {
      canvas.drawCircle(p, AppSizes.diagramContact, dot);
    }
  }

  /// [text] centred on [at].
  void _text(Canvas canvas, String text, TextStyle style, Offset at) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at - Offset(painter.width / 2, painter.height / 2));
  }

  @override
  bool shouldRepaint(CircuitDiagramPainter old) =>
      old.schematic != schematic ||
      old.unit != unit ||
      old.labelStyle != labelStyle ||
      old.tagStyle != tagStyle;
}
