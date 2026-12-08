import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/content/level_assets.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/features/room/data/datasources/asset_room_data_source.dart';
import 'package:ohmly/features/room/data/datasources/combined_room_data_source.dart';
import 'package:ohmly/features/room/data/datasources/demo_room_data_source.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/map_bundle.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the bundled level files', () {
    final source = AssetRoomDataSource(LevelAssets(rootBundle));

    test('load in index order and map to rooms', () async {
      final models = await source.readAll();
      expect(models.map((m) => m.level.id), [
        for (var i = 1; i <= 8; i++) 'c01_l0$i',
        'c02_l01',
        'c02_l02',
        'c02_l03',
        'c04_l01',
        'c06_l04',
        'c07_l01',
        'c08_l01',
      ]);
      final stair = (await source.read('c06_l04')).toEntity();
      expect(stair.toggles, isNotEmpty);
      expect(stair.lanes, isNotNull);
      expect(stair.wiring.given, isEmpty);
    });

    test('chapter 1 closes the loop: painted homes, no switches, every '
        'lamp lit straight from the DB', () async {
      final rooms = [
        for (var i = 1; i <= 8; i++) (await source.read('c01_l0$i')).toEntity(),
      ];
      for (final room in rooms) {
        expect(room.scene?.art, startsWith('home_'), reason: room.id);
        expect(room.switches, isEmpty, reason: room.id);
        expect(room.walk, isNull, reason: room.id);
        expect(room.brief, isNotEmpty, reason: room.id);
      }
      // Givens rule: bare levels keep the neutral in practice; the fault
      // level is the one pre-wired room.
      expect(rooms.where((r) => r.wiring.given.isEmpty), hasLength(6));
      expect(
        rooms[6].wiring.given,
        hasLength(greaterThan(rooms[3].wiring.given.length)),
      );
      expect(
        rooms[3].fittings.map((f) => f.kind),
        contains(FittingKinds.junction),
      );
    });

    test('the corridor and godown levels play a walk on painted art', () async {
      final corridor = (await source.read('c07_l01')).toEntity();
      expect(corridor.scene?.art, 'corridor_school');
      expect(corridor.walk?.kind, WalkKind.corridor);
      expect(
        corridor.fittings.map((f) => f.kind),
        contains(FittingKinds.intermediate),
      );
      final godown = (await source.read('c08_l01')).toEntity();
      expect(godown.scene?.art, 'godown_tunnel');
      expect(godown.walk?.kind, WalkKind.godown);
      expect(godown.loads, hasLength(3));
    });

    test('an id not in the index is a ContentException', () {
      expect(source.read('nope'), throwsA(isA<ContentException>()));
    });
  });

  test('a listed file that is missing is a ContentException', () {
    final source = AssetRoomDataSource(
      LevelAssets(
        MapBundle({'assets/levels/index.json': '{"levels": ["gone.json"]}'}),
      ),
    );
    expect(source.read('gone'), throwsA(isA<ContentException>()));
  });

  test('a bad index is a ContentException', () {
    final source = AssetRoomDataSource(
      LevelAssets(MapBundle({'assets/levels/index.json': '{"levels": 3}'})),
    );
    expect(source.readAll(), throwsA(isA<ContentException>()));
  });

  group('CombinedRoomDataSource', () {
    final combined = CombinedRoomDataSource([
      AssetRoomDataSource(LevelAssets(rootBundle)),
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
      expect((await combined.read('c02_l03')).level.id, 'c02_l03');
      expect(combined.read('nope'), throwsA(isA<ContentException>()));
    });
  });
}
