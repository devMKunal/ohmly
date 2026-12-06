import 'dart:math' as math;
import 'dart:ui';

/// Tap areas for the small things drawn on a painted room: switch plates,
/// lamps, the DB and the flip buttons beside switches.
///
/// On a wide room (the corridor, the godown) a plate is only about 20
/// pixels across, so each area grows to [minSize] round what is drawn.
/// Where two grown areas would overlap, the overlap is split half way
/// between the two drawings, so a tap always goes to the nearer thing and
/// never to a neighbour's button laid over it. An area never shrinks
/// inside its own drawing.
abstract final class SceneTapAreas {
  static Map<K, Rect> resolve<K>(
    Map<K, Rect> drawn, {
    required double minSize,
  }) {
    final hit = {
      for (final MapEntry(:key, :value) in drawn.entries)
        key: _grow(value, minSize),
    };
    final keys = drawn.keys.toList();
    for (var i = 0; i < keys.length; i++) {
      for (var j = i + 1; j < keys.length; j++) {
        if (!hit[keys[i]]!.overlaps(hit[keys[j]]!)) continue;
        final a = drawn[keys[i]]!;
        final b = drawn[keys[j]]!;
        final d = b.center - a.center;
        if (d.dx.abs() >= d.dy.abs()) {
          final (left, right) = d.dx >= 0
              ? (keys[i], keys[j])
              : (keys[j], keys[i]);
          final mid = (drawn[left]!.right + drawn[right]!.left) / 2;
          final l = hit[left]!;
          final r = hit[right]!;
          hit[left] = Rect.fromLTRB(
            l.left,
            l.top,
            math.max(math.min(l.right, mid), drawn[left]!.right),
            l.bottom,
          );
          hit[right] = Rect.fromLTRB(
            math.min(math.max(r.left, mid), drawn[right]!.left),
            r.top,
            r.right,
            r.bottom,
          );
        } else {
          final (top, bottom) = d.dy >= 0
              ? (keys[i], keys[j])
              : (keys[j], keys[i]);
          final mid = (drawn[top]!.bottom + drawn[bottom]!.top) / 2;
          final t = hit[top]!;
          final u = hit[bottom]!;
          hit[top] = Rect.fromLTRB(
            t.left,
            t.top,
            t.right,
            math.max(math.min(t.bottom, mid), drawn[top]!.bottom),
          );
          hit[bottom] = Rect.fromLTRB(
            u.left,
            math.min(math.max(u.top, mid), drawn[bottom]!.top),
            u.right,
            u.bottom,
          );
        }
      }
    }
    return hit;
  }

  static Rect _grow(Rect r, double minSize) => Rect.fromCenter(
    center: r.center,
    width: math.max(r.width, minSize),
    height: math.max(r.height, minSize),
  );
}
