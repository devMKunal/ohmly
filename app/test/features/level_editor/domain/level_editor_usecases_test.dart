import 'package:flutter_test/flutter_test.dart';
import 'package:ohmly/features/level_editor/domain/entities/edit_history.dart';
import 'package:ohmly/features/level_editor/domain/entities/editor_tool.dart';
import 'package:ohmly/features/level_editor/domain/usecases/apply_level_edit.dart';
import 'package:ohmly/features/level_editor/domain/usecases/find_at.dart';
import 'package:ohmly/features/level_editor/domain/usecases/start_new_level.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  const scene = SceneRef(art: 'stairwell_a2', width: 3.58, height: 4.7);

  test('a new level is empty, on its scene, with an empty lane map', () {
    final level = const StartNewLevel()(scene);
    expect(level.id, StartNewLevel.newId);
    expect(level.scene, scene);
    expect(level.fittings, isEmpty);
    expect(level.lanes!.nodes, isEmpty);
    expect(level.safety, SafetyRule.fail);
    expect(const StartNewLevel()(null).scene, isNull);
  });

  test('ApplyLevelEdit passes the outcome on', () {
    const apply = ApplyLevelEdit(LevelEditor());
    final level = const StartNewLevel()(scene);
    expect(
      apply(level, const AddFitting(FittingKinds.lamp, LanePoint(1, 4))),
      isA<Edited>(),
    );
    expect(apply(level, const RemoveFitting('x')), isA<Refused>());
  });

  group('FindAt', () {
    const findAt = FindAt(LevelHitTester());
    final level = (const LevelEditor().apply(
      const StartNewLevel()(scene),
      const AddFitting(FittingKinds.switch1, LanePoint(1, 1)),
    ) as Edited).level;
    const at = LanePoint(1, 1);

    test('fittings for Fittings, nodes for Lanes', () {
      expect(
        findAt(level, EditorTool.fittings, at, 0.1),
        const FittingHit('s1'),
      );
      expect(findAt(level, EditorTool.lanes, at, 0.1), const NodeHit('s1'));
      expect(findAt(level, EditorTool.walk, at, 0.1), const NoHit());
    });

    test('panels without a canvas tool pick nothing', () {
      for (final tool in [
        EditorTool.cases,
        EditorTool.level,
        EditorTool.check,
      ]) {
        expect(findAt(level, tool, at, 0.1), const NoHit());
      }
    });
  });

  group('EditHistory', () {
    final a = const StartNewLevel()(null);
    final b = a.copyWith(par: 1);
    final c = a.copyWith(par: 2);

    test('undo returns the newest first', () {
      final h = const EditHistory().push(a).push(b);
      final (first, rest) = h.pop()!;
      expect(first, same(b));
      expect(rest.pop()!.$1, same(a));
      expect(const EditHistory().pop(), isNull);
      expect(const EditHistory().canUndo, isFalse);
    });

    test('keeps at most depth versions', () {
      final h = const EditHistory(depth: 2).push(a).push(b).push(c);
      expect(h.levels, [same(b), same(c)]);
    });
  });
}
