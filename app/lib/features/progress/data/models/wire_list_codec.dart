import 'dart:convert';

import 'package:ohmly_domain/ohmly_domain.dart';

/// Placed wires as JSON, in the level-file shape: `[["db.P","s1.C"], ...]`.
/// Order is kept, so Undo still takes back the last wire after a resume.
abstract final class WireListCodec {
  static List<List<String>> toJson(List<Wire> wires) => [
    for (final w in wires) ['${w.a}', '${w.b}'],
  ];

  /// Throws [FormatException] or a [TypeError] on a bad list.
  static List<Wire> fromJson(List<Object?> json) => [
    for (final pair in json)
      switch (pair) {
        [final String a, final String b] => Wire.parse(a, b),
        _ => throw FormatException('expected ["a.X","b.Y"]', pair),
      },
  ];

  static String encode(List<Wire> wires) => jsonEncode(toJson(wires));

  static List<Wire> decode(String text) =>
      fromJson(jsonDecode(text) as List<Object?>);
}
