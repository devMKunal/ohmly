import 'package:equatable/equatable.dart';

import '../../../../core/content/level_place.dart';

/// A bundled level as the town knows it: its id, title and place.
final class LevelEntry extends Equatable {
  const LevelEntry({
    required this.id,
    required this.title,
    required this.place,
  });

  final String id;
  final String title;
  final LevelPlace place;

  @override
  List<Object?> get props => [id, title, place];
}
