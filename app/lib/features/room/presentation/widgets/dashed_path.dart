import 'dart:ui';

/// [source] cut into dashes of [dash] with [gap] between them, along every
/// contour (neutral wires are drawn dashed, design tokens).
Path dashedPath(Path source, {required double dash, required double gap}) {
  final out = Path();
  for (final metric in source.computeMetrics()) {
    var d = 0.0;
    while (d < metric.length) {
      out.addPath(metric.extractPath(d, d + dash), Offset.zero);
      d += dash + gap;
    }
  }
  return out;
}
