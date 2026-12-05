import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/features/room/data/datasources/asset_room_data_source.dart';
import 'package:ohmly/features/room/data/datasources/combined_room_data_source.dart';
import 'package:ohmly/features/room/data/datasources/demo_room_data_source.dart';

/// An in-memory bundle: path -> text.
class _MapBundle extends AssetBundle {
  _MapBundle(this.files);

  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async {
    final text = files[key];
    if (text == null) throw FlutterError('Unable to load asset: $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(text)));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final text = files[key];
    if (text == null) throw FlutterError('Unable to load asset: $key');
    return text;
  }

  @override
  Future<T> loadStructuredData<T>(
    String key,
    Future<T> Function(String value) parser,
  ) async => parser(await loadString(key));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the bundled level files', () {
    final source = AssetRoomDataSource(rootBundle);

    test('load in index order and map to rooms', () async {
      final models = await source.readAll();
      expect(models.map((m) => m.level.id), [
        'c01_l01',
        'c01_l02',
        'c01_l03',
        'c01_l04',
        'c06_l04',
      ]);
      final stair = (await source.read('c06_l04')).toEntity();
      expect(stair.toggles, isNotEmpty);
      expect(stair.lanes, isNotNull);
      expect(stair.wiring.given, isEmpty);
    });

    test('an id not in the index is a ContentException', () {
      expect(source.read('nope'), throwsA(isA<ContentException>()));
    });
  });

  test('a listed file that is missing is a ContentException', () {
    final source = AssetRoomDataSource(
      _MapBundle({'assets/levels/index.json': '{"levels": ["gone.json"]}'}),
    );
    expect(source.read('gone'), throwsA(isA<ContentException>()));
  });

  test('a bad index is a ContentException', () {
    final source = AssetRoomDataSource(
      _MapBundle({'assets/levels/index.json': '{"levels": 3}'}),
    );
    expect(source.readAll(), throwsA(isA<ContentException>()));
  });

  group('CombinedRoomDataSource', () {
    final combined = CombinedRoomDataSource([
      AssetRoomDataSource(rootBundle),
      const DemoRoomDataSource(),
    ]);

    test('lists levels first, then showcase rooms', () async {
      final ids = [for (final m in await combined.readAll()) m.level.id];
      expect(ids.first, 'c01_l01');
      expect(ids, contains('demo_staircase'));
      expect(ids.indexOf('c06_l04'), lessThan(ids.indexOf('demo_one_lamp')));
    });

    test('reads from whichever source has the room', () async {
      expect((await combined.read('demo_short')).level.id, 'demo_short');
      expect((await combined.read('c01_l03')).level.id, 'c01_l03');
      expect(combined.read('nope'), throwsA(isA<ContentException>()));
    });
  });
}
