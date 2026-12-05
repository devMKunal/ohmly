import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../constants/asset_paths.dart';
import '../error/exceptions.dart';

/// The bundled level files: `index.json` lists them in play order, and each
/// level is `<id>.json`. Shared by the room list and the level editor; the
/// level checker validates the same files in CI. Throws [ContentException]
/// for a missing or malformed file.
class LevelAssets {
  const LevelAssets(this._bundle);

  final AssetBundle _bundle;

  /// Level ids in play order.
  Future<List<String>> ids() async {
    final files = (await _json(AssetPaths.levelIndex))['levels'];
    if (files is! List<Object?>) {
      throw const ContentException('Level index has no levels list');
    }
    return [
      for (final f in files.cast<String>())
        f.endsWith('.json') ? f.substring(0, f.length - '.json'.length) : f,
    ];
  }

  /// The decoded level file of [id], which must be listed in the index.
  Future<Map<String, Object?>> read(String id) async {
    if (!(await ids()).contains(id)) {
      throw ContentException('No level $id');
    }
    return _json(AssetPaths.level(id));
  }

  Future<Map<String, Object?>> _json(String path) async {
    final String text;
    try {
      // No cache: the files are small and read once per screen.
      text = await _bundle.loadString(path, cache: false);
    } on FlutterError catch (e) {
      throw ContentException('Missing asset $path: ${e.message}');
    }
    final decoded = jsonDecode(text);
    if (decoded is! Map<String, Object?>) {
      throw ContentException('$path is not a JSON object');
    }
    return decoded;
  }
}
