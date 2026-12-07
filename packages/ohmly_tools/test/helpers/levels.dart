import 'dart:convert';
import 'dart:io';

import 'package:ohmly_domain/ohmly_domain.dart';

/// The game's level files.
final levelsDir = Directory('../../app/assets/levels');

Level readLevel(String name) => Level.fromJson(
  jsonDecode(File('${levelsDir.path}/$name').readAsStringSync())
      as Map<String, Object?>,
);
