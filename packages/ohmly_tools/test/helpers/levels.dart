import 'dart:convert';
import 'dart:io';

import 'package:ohmly_domain/ohmly_domain.dart';

/// The game's level files.
final levelsDir = Directory('../../app/assets/levels');

/// Small fixed rooms the solver and checker tests lean on, kept here so
/// reworking the game's levels never changes these tests.
final fixturesDir = Directory('test/fixtures');

/// Reads a test fixture if one has [name], else a game level file.
Level readLevel(String name) {
  final fixture = File('${fixturesDir.path}/$name');
  final file = fixture.existsSync() ? fixture : File('${levelsDir.path}/$name');
  return Level.fromJson(
    jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
  );
}
