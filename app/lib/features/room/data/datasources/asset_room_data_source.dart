import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/error/exceptions.dart';
import '../models/room_model.dart';
import 'room_data_source.dart';

/// The bundled level files: `index.json` lists them in play order, and each
/// level is `<id>.json`. The level checker validates the same files in CI.
class AssetRoomDataSource implements RoomDataSource {
  const AssetRoomDataSource(this._bundle);

  final AssetBundle _bundle;

  @override
  Future<List<RoomModel>> readAll() async => [
    for (final id in await _ids()) await read(id),
  ];

  @override
  Future<RoomModel> read(String roomId) async {
    if (!(await _ids()).contains(roomId)) {
      throw ContentException('No level $roomId');
    }
    return RoomModel.fromJson(await _json(AssetPaths.level(roomId)));
  }

  Future<List<String>> _ids() async {
    final files = (await _json(AssetPaths.levelIndex))['levels'];
    if (files is! List<Object?>) {
      throw const ContentException('Level index has no levels list');
    }
    return [
      for (final f in files.cast<String>())
        f.endsWith('.json') ? f.substring(0, f.length - '.json'.length) : f,
    ];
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
