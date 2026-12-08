import 'dart:convert';
import 'dart:io';

import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';
import 'package:test/test.dart';

import '../helpers/levels.dart';

final blueprint = ChapterBlueprint.fromJson(
  jsonDecode(File('blueprints/c02.json').readAsStringSync())
      as Map<String, Object?>,
);

LevelRecipe recipe(String id) => blueprint.levels.firstWhere((r) => r.id == id);

List<GeneratedLevel> generate(LevelRecipe r, {int seed = 1}) =>
    const LevelGenerator().generate(
      r,
      blueprint.scenes[r.scene]!,
      blueprint.safety,
      seed: seed,
    );

void main() {
  const writer = LevelFileWriter();

  test('the same seed drafts the same levels', () {
    final a = generate(recipe('c02_l05'), seed: 7);
    final b = generate(recipe('c02_l05'), seed: 7);
    expect(
      [for (final g in a) writer.write(g.level)],
      [for (final g in b) writer.write(g.level)],
    );
  });

  test('drafts take different spots, never one spot twice', () {
    final drafts = generate(recipe('c02_l05'));
    expect(drafts.map((d) => d.picks).toSet(), hasLength(drafts.length));
    expect(drafts.length, greaterThan(1));
    for (final d in drafts) {
      final anchors = [for (final f in d.level.fittings) f.anchor];
      expect(anchors.toSet(), hasLength(anchors.length));
    }
  });

  test('a fault draft is pre-wired but for one switched wire', () {
    final d = generate(recipe('c02_l07')).first;
    expect(d.passes, isTrue, reason: d.problems.join('; '));
    expect(d.level.par, 1);
    final missing = d.level.solution.single;
    expect(
      [missing.a.fittingId, missing.b.fittingId],
      contains('s1'),
      reason: 'the switch clicks but its lamps stay dark',
    );
    expect(d.level.given.given, isNot(contains(missing)));
  });

  test('a neutral plan gives the neutral run and nothing else', () {
    final r = recipe('c02_l03');
    final neutral = LevelRecipe(
      id: r.id,
      title: r.title,
      brief: r.brief,
      scene: r.scene,
      fittings: r.fittings,
      control: r.control,
      given: GivenPlan.neutral,
    );
    final d = generate(neutral).first;
    expect(d.passes, isTrue, reason: d.problems.join('; '));
    final roles = wireRoles(d.level.fittings, d.level.given.given);
    expect(d.level.given.given, isNotEmpty);
    expect(roles.values, everyElement(WireRole.neutral));
    expect(d.level.par, 3);
  });

  test('every draft carries the recipe story and a stored solution', () {
    final d = generate(recipe('c02_l03')).first;
    expect(d.level.title, 'Two lamps, one switch');
    expect(d.level.brief, startsWith('Guests come in'));
    expect(d.level.fittings.map((f) => f.name), everyElement(isNotNull));
    expect(d.level.solution, hasLength(d.level.par));
    expect(d.level.safety, SafetyRule.fail);
  });

  group('chapter 2 level files are the generator\'s best drafts', () {
    // Change a chapter 2 level by editing blueprints/c02.json and running
    // `dart run ohmly_tools generate blueprints/c02.json
    // ../../app/assets/levels`, so the blueprint and the files agree.
    for (final r in blueprint.levels) {
      test(r.id, () {
        final best = generate(r).first;
        expect(best.passes, isTrue, reason: best.problems.join('; '));
        final file = File('${levelsDir.path}/${r.id}.json');
        expect(writer.write(best.level), file.readAsStringSync());
      });
    }
  });
}
