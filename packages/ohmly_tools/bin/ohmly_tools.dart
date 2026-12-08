import 'dart:convert';
import 'dart:io';

import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

/// `dart run ohmly_tools <command>`:
///
/// - `validate <dir>`: checks every level file in a folder; exits 1 on any
///   issue.
/// - `solve <file>`: prints a level's par and one solution, as the
///   `solution` line to paste into the level file.
/// - `generate <blueprint> <dir>` (options `--only <id>`, `--seed <n>`,
///   `--candidates <n>`): drafts every recipe in a chapter blueprint
///   (`blueprints/cNN.json`), checks each draft as `validate` does, writes
///   the best passing draft of each as `<dir>/<id>.json` and lists the
///   others. Exits 1 if a recipe has no passing draft. A person reviews
///   every written file before it is added to `index.json`.
///
/// Planned later: daily_check, scene_import, size_report.
void main(List<String> args) {
  final command = args.isEmpty ? '' : args.first;
  final target = args.length > 1 ? args[1] : null;
  if (command == 'generate' && args.length >= 3) {
    exitCode = _generate(File(args[1]), Directory(args[2]), args.sublist(3));
    return;
  }
  switch ((command, target)) {
    case ('validate', final String dir):
      exitCode = _validate(Directory(dir));
    case ('solve', final String file):
      exitCode = _solve(File(file));
    default:
      stderr.writeln(
        'Usage: ohmly_tools validate <dir> | solve <file> | '
        'generate <blueprint> <dir> [--only <id>] [--seed <n>] '
        '[--candidates <n>]',
      );
      exitCode = 64;
  }
}

Level _read(File file) =>
    Level.fromJson(jsonDecode(file.readAsStringSync()) as Map<String, Object?>);

/// Validates the levels listed in `index.json` (the order the game uses),
/// and flags level files the index leaves out.
int _validate(Directory dir) {
  final index = File('${dir.path}/index.json');
  if (!index.existsSync()) {
    stdout.writeln('✗ ${index.path}: missing');
    return 1;
  }
  final listed =
      ((jsonDecode(index.readAsStringSync()) as Map<String, Object?>)['levels']!
              as List<Object?>)
          .cast<String>();
  final onDisk = {
    for (final f in dir.listSync().whereType<File>())
      if (f.path.endsWith('.json') && !f.path.endsWith('/index.json'))
        f.uri.pathSegments.last,
  };
  var failed = 0;
  for (final name in onDisk.difference(listed.toSet()).toList()..sort()) {
    stdout.writeln('✗ $name: not listed in index.json');
    failed++;
  }
  for (final name in listed) {
    final file = File('${dir.path}/$name');
    if (!file.existsSync()) {
      stdout.writeln('✗ $name: listed in index.json but missing');
      failed++;
      continue;
    }
    final List<LevelIssue> issues;
    try {
      issues = const LevelChecker().check(_read(file));
    } on FormatException catch (e) {
      stdout.writeln('✗ $name: ${e.message}');
      failed++;
      continue;
    }
    if (issues.isEmpty) {
      stdout.writeln('✓ $name');
    } else {
      failed++;
      for (final i in issues) {
        stdout.writeln('✗ $name: ${i.message}');
      }
    }
  }
  stdout.writeln(
    failed == 0 ? 'All ${listed.length} levels pass' : '$failed problem(s)',
  );
  return failed == 0 ? 0 : 1;
}

int _solve(File file) {
  final level = _read(file);
  switch (const ParSolver().solve(level)) {
    case Solved(:final par, :final wiring):
      stdout
        ..writeln('${level.id}: par $par')
        ..writeln(
          '"solution": ${jsonEncode([
            for (final w in wiring.placed) ['${w.a}', '${w.b}'],
          ])}',
        );
      return 0;
    case Unsolvable(:final searchedUpTo):
      stdout.writeln('${level.id}: no solution up to $searchedUpTo wires');
      return 1;
    case GaveUp(:final provenUpTo):
      stdout.writeln('${level.id}: gave up after $provenUpTo wires');
      return 1;
  }
}

int _generate(File blueprintFile, Directory out, List<String> options) {
  String? option(String name) {
    final i = options.indexOf(name);
    return i >= 0 && i + 1 < options.length ? options[i + 1] : null;
  }

  final only = option('--only');
  final seed = int.tryParse(option('--seed') ?? '') ?? 1;
  final candidates = int.tryParse(option('--candidates') ?? '') ?? 3;
  final ChapterBlueprint blueprint;
  try {
    blueprint = ChapterBlueprint.fromJson(
      jsonDecode(blueprintFile.readAsStringSync()) as Map<String, Object?>,
    );
  } on FormatException catch (e) {
    stdout.writeln('✗ ${blueprintFile.path}: ${e.message}');
    return 1;
  }
  out.createSync(recursive: true);
  const generator = LevelGenerator();
  var failed = 0;
  for (final recipe in blueprint.levels) {
    if (only != null && recipe.id != only) continue;
    final clock = Stopwatch()..start();
    final drafts = generator.generate(
      recipe,
      blueprint.scenes[recipe.scene]!,
      blueprint.safety,
      seed: seed,
      candidates: candidates,
    );
    final seconds = (clock.elapsedMilliseconds / 1000).toStringAsFixed(1);
    final best = drafts.firstOrNull;
    if (best == null || !best.passes) {
      failed++;
      stdout.writeln('✗ ${recipe.id}: no passing draft (${seconds}s)');
    } else {
      File('${out.path}/${recipe.id}.json')
          .writeAsStringSync(const LevelFileWriter().write(best.level));
      stdout.writeln(
        '✓ ${recipe.id}: par ${best.level.par}, ${best.picks} (${seconds}s)',
      );
    }
    for (final d in drafts.skip(best?.passes ?? false ? 1 : 0)) {
      stdout.writeln(
        '    draft ${d.picks}: par ${d.level.par}'
        '${d.passes ? '' : ', ${d.problems.join('; ')}'}',
      );
    }
  }
  return failed == 0 ? 0 : 1;
}
