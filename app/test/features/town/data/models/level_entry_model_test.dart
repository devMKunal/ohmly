import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/core/content/level_place.dart';
import 'package:ohmly/core/error/exceptions.dart';
import 'package:ohmly/features/town/data/models/level_entry_model.dart';

void main() {
  test('reads id and title, and finds the place from the id', () {
    final entry = LevelEntryModel.fromJson(const {
      'id': 'c06_l04',
      'title': 'Staircase',
      'fittings': <Object?>[],
    }).toEntity();
    expect(entry.id, 'c06_l04');
    expect(entry.title, 'Staircase');
    expect(entry.place, const LevelPlace(6, 4));
  });

  test('a file without a title is a content error', () {
    expect(
      () => LevelEntryModel.fromJson(const {'id': 'c01_l01'}),
      throwsA(isA<ContentException>()),
    );
  });

  test('an id without a chapter place is a content error', () {
    expect(
      () => const LevelEntryModel(id: 'lamp', title: 'Lamp').toEntity(),
      throwsA(isA<ContentException>()),
    );
  });
}
