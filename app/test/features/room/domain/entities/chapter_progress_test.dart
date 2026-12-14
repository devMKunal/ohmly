import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/features/room/domain/entities/chapter_progress.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  const solved = Bulbs(solved: true, withinPar: false, noHints: false);

  ChapterProgress progress(List<Bulbs?> homes) =>
      ChapterProgress(chapter: 1, homes: homes, current: 8);

  test('lit counts solved homes; complete needs every home solved', () {
    final seven = progress([...List.filled(7, solved), Bulbs.none]);
    expect(seven.lit, 7);
    expect(seven.complete, isFalse);
    final all = progress(List.filled(8, solved));
    expect(all.lit, 8);
    expect(all.complete, isTrue);
    expect(progress([...List.filled(7, solved), null]).complete, isFalse);
  });

  test('just completed only when it was not complete before', () {
    final before = progress([...List.filled(7, solved), Bulbs.none]);
    final after = progress(List.filled(8, solved));
    expect(after.since(before).justCompleted, isTrue);
    expect(after.since(after).justCompleted, isFalse, reason: 'replayed');
    expect(after.since(null).justCompleted, isFalse, reason: 'unknown');
    expect(before.since(before).justCompleted, isFalse);
  });
}
