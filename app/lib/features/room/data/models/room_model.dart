import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/room.dart';

/// A room as stored in level JSON (schema v2 subset). Parsing and mapping
/// live here so the domain never sees JSON.
class RoomModel {
  const RoomModel({
    required this.id,
    required this.title,
    required this.fittings,
    required this.given,
  });

  /// Throws [ContentException] on any malformed field.
  factory RoomModel.fromJson(Map<String, Object?> json) {
    try {
      final fittings = (json['fittings']! as List<Object?>)
          .cast<Map<String, Object?>>();
      final given = ((json['given'] as List<Object?>?) ?? const [])
          .cast<List<Object?>>();
      return RoomModel(
        id: json['id']! as String,
        title: (json['title'] as String?) ?? json['id']! as String,
        fittings: [
          for (final f in fittings)
            (
              id: f['id']! as String,
              kind: f['kind']! as String,
              at: f['at']! as String,
            ),
        ],
        given: [for (final p in given) (p[0]! as String, p[1]! as String)],
      );
    } on Object catch (e) {
      throw ContentException('Bad room ${json['id']}: $e');
    }
  }

  final String id;

  /// Shown in lists. Level files will hold an l10n key here.
  final String title;
  final List<({String id, String kind, String at})> fittings;
  final List<(String, String)> given;

  /// Throws [ContentException] for unknown fitting kinds or terminals.
  Room toEntity() {
    try {
      return Room(
        id: id,
        title: title,
        fittings: [
          for (final f in fittings)
            Fitting(id: f.id, kind: FittingKinds.of(f.kind), anchor: f.at),
        ],
        wiring: Wiring(given: [for (final (a, b) in given) Wire.parse(a, b)]),
      );
    } on ArgumentError catch (e) {
      throw ContentException('Bad room $id: ${e.message}');
    } on FormatException catch (e) {
      throw ContentException('Bad room $id: ${e.message}');
    }
  }
}
