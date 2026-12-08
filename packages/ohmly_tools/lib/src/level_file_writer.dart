import 'dart:convert';

import 'package:ohmly_domain/ohmly_domain.dart';

/// The text layout of the hand-written level files, shared by the level
/// editor's export and the level generator, so a written file diffs
/// cleanly against the one it came from: two-space indent; objects one key
/// per line; lists of plain values (points, steps, lane rows) on one line;
/// whole numbers without `.0`; a trailing newline. The fields are
/// [Level.toJson]'s.
final class LevelFileWriter {
  const LevelFileWriter();

  String write(Level level) => '${_value(level.toJson(), '')}\n';

  static const _indent = '  ';

  static String _value(Object? v, String pad) => switch (v) {
    final Map<String, Object?> m when m.isEmpty => '{}',
    final Map<String, Object?> m => _object(m, pad),
    final List<Object?> l when l.isEmpty => '[]',
    final List<Object?> l when l.every(_isPlain) =>
      '[${l.map((e) => _value(e, pad)).join(', ')}]',
    final List<Object?> l => _list(l, pad),
    final double d when d == d.truncateToDouble() && d.isFinite =>
      '${d.toInt()}',
    _ => jsonEncode(v),
  };

  static bool _isPlain(Object? v) => v is! Map && v is! List;

  static String _object(Map<String, Object?> m, String pad) {
    final inner = '$pad$_indent';
    final rows = [
      for (final MapEntry(:key, :value) in m.entries)
        '$inner${jsonEncode(key)}: ${_value(value, inner)}',
    ];
    return '{\n${rows.join(',\n')}\n$pad}';
  }

  static String _list(List<Object?> l, String pad) {
    final inner = '$pad$_indent';
    return '[\n${l.map((e) => '$inner${_value(e, inner)}').join(',\n')}\n$pad]';
  }
}
