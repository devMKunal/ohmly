import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/level_editor/domain/entities/editor_start.dart';
import 'package:ohmly/features/level_editor/domain/entities/editor_tool.dart';
import 'package:ohmly/features/level_editor/domain/entities/exported_level.dart';
import 'package:ohmly/features/level_editor/domain/usecases/apply_level_edit.dart';
import 'package:ohmly/features/level_editor/domain/usecases/export_level.dart';
import 'package:ohmly/features/level_editor/domain/usecases/find_at.dart';
import 'package:ohmly/features/level_editor/domain/usecases/load_editor_start.dart';
import 'package:ohmly/features/level_editor/domain/usecases/open_level.dart';
import 'package:ohmly/features/level_editor/domain/usecases/review_level.dart';
import 'package:ohmly/features/level_editor/domain/usecases/start_new_level.dart';
import 'package:ohmly/features/level_editor/presentation/bloc/level_editor_bloc.dart';
import 'package:ohmly/features/level_editor/presentation/bloc/level_editor_event.dart';
import 'package:ohmly/features/level_editor/presentation/bloc/level_editor_state.dart';
import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

class _MockLoadStart extends Mock implements LoadEditorStart {}

class _MockOpenLevel extends Mock implements OpenLevel {}

class _MockReview extends Mock implements ReviewLevel {}

class _MockExport extends Mock implements ExportLevel {}

const _scene = SceneRef(art: 'stairwell_a2', width: 3.58, height: 4.7);
const _reach = 0.1;

void main() {
  late _MockLoadStart loadStart;
  late _MockOpenLevel openLevel;
  late _MockReview review;
  late _MockExport export;

  setUpAll(() => registerFallbackValue(const StartNewLevel()(null)));

  setUp(() {
    loadStart = _MockLoadStart();
    openLevel = _MockOpenLevel();
    review = _MockReview();
    export = _MockExport();
    when(() => loadStart()).thenAnswer(
      (_) async =>
          const Ok(EditorStart(levelIds: ['c06_l04'], scenes: [_scene])),
    );
  });

  LevelEditorBloc build() => LevelEditorBloc(
    loadStart: loadStart,
    openLevel: openLevel,
    startNew: const StartNewLevel(),
    applyEdit: const ApplyLevelEdit(LevelEditor()),
    findAt: const FindAt(LevelHitTester()),
    review: review,
    export: export,
  );

  EditorEditing editing(LevelEditorBloc b) => b.state as EditorEditing;

  /// A new level on the stairwell scene, with [events] applied.
  Future<LevelEditorBloc> started(List<LevelEditorEvent> events) async {
    final bloc = build()
      ..add(const EditorStarted())
      ..add(const NewLevelRequested(_scene));
    for (final e in events) {
      bloc.add(e);
    }
    await pumpEventQueue();
    return bloc;
  }

  group('start', () {
    blocTest<LevelEditorBloc, LevelEditorState>(
      'lists levels and scenes',
      build: build,
      act: (b) => b.add(const EditorStarted()),
      expect: () => [
        const EditorLoading(),
        const EditorChoosing(
          EditorStart(levelIds: ['c06_l04'], scenes: [_scene]),
        ),
      ],
    );

    blocTest<LevelEditorBloc, LevelEditorState>(
      'a failed start shows the failure',
      setUp: () =>
          when(() => loadStart())
              .thenAnswer((_) async => const Err(ContentFailure())),
      build: build,
      act: (b) => b.add(const EditorStarted()),
      expect: () => [
        const EditorLoading(),
        const EditorFailed(ContentFailure()),
      ],
    );

    test(
      'opening a level edits it, with the scenes for the Level panel',
      () async {
        final level = const StartNewLevel()(_scene).copyWith(id: 'c06_l04');
        when(() => openLevel('c06_l04')).thenAnswer((_) async => Ok(level));
        final bloc = build()
          ..add(const EditorStarted())
          ..add(const LevelOpened('c06_l04'));
        await pumpEventQueue();
        expect(editing(bloc).level, same(level));
        expect(editing(bloc).scenes, [_scene]);
      },
    );

    blocTest<LevelEditorBloc, LevelEditorState>(
      'a level that will not open shows the failure',
      setUp: () =>
          when(() => openLevel('x'))
              .thenAnswer((_) async => const Err(ContentFailure())),
      build: build,
      act: (b) => b.add(const LevelOpened('x')),
      expect: () => [
        const EditorLoading(),
        const EditorFailed(ContentFailure()),
      ],
    );
  });

  group('fittings tool', () {
    test('a tap places the chosen kind and selects it', () async {
      final bloc = await started([
        const KindSelected(FittingKinds.switch2),
        const CanvasTapped(LanePoint(1, 1), _reach),
        const CanvasTapped(LanePoint(1, 3), _reach),
      ]);
      final s = editing(bloc);
      expect(s.level.fittings.map((f) => f.id), ['s1', 's2']);
      expect(s.selection, const FittingHit('s2'));
      expect(s.history.levels, hasLength(2));
    });

    test('a tap on a fitting selects it instead', () async {
      final bloc = await started([
        const CanvasTapped(LanePoint(1, 1), _reach),
        const CanvasTapped(LanePoint(2, 2), _reach),
        const CanvasTapped(LanePoint(1.02, 1), _reach),
      ]);
      expect(editing(bloc).level.fittings, hasLength(2));
      expect(editing(bloc).selection, const FittingHit('s1'));
    });

    test('deleting the selected fitting clears the selection', () async {
      final bloc = await started([
        const CanvasTapped(LanePoint(1, 1), _reach),
        const EditRequested(RemoveFitting('s1')),
      ]);
      expect(editing(bloc).level.fittings, isEmpty);
      expect(editing(bloc).selection, const NoHit());
    });
  });

  group('lanes tool', () {
    test('taps on empty wall chain nodes into lanes', () async {
      final bloc = await started([
        const ToolSelected(EditorTool.lanes),
        const CanvasTapped(LanePoint(1, 1), _reach),
        const CanvasTapped(LanePoint(1, 2), _reach),
        const CanvasTapped(LanePoint(2, 2), _reach),
      ]);
      final s = editing(bloc);
      expect(s.level.lanes!.nodes.keys, ['n1', 'n2', 'n3']);
      expect(
        [for (final e in s.level.lanes!.edges) '${e.a}-${e.b}'],
        ['n1-n2', 'n2-n3'],
      );
      expect(s.laneStart, 'n3');
      // One Undo step per tap: node and lane together.
      expect(s.history.levels, hasLength(3));
    });

    test(
      'tapping two existing nodes joins them; the same node twice stops',
      () async {
        final bloc = await started([
          const CanvasTapped(LanePoint(1, 1), _reach),
          const CanvasTapped(LanePoint(2, 1), _reach),
          const ToolSelected(EditorTool.lanes),
          const CanvasTapped(LanePoint(1, 1), _reach),
          const CanvasTapped(LanePoint(2, 1), _reach),
          const CanvasTapped(LanePoint(2, 1), _reach),
        ]);
        final s = editing(bloc);
        expect(s.level.lanes!.edges.single.joins('s1', 's2'), isTrue);
        expect(s.level.lanes!.edges.single.tracks, 4);
        expect(s.laneStart, isNull);
      },
    );

    test('a tap on a lane selects it; Stop ends a chain', () async {
      final bloc = await started([
        const ToolSelected(EditorTool.lanes),
        const CanvasTapped(LanePoint(1, 1), _reach),
        const CanvasTapped(LanePoint(3, 1), _reach),
        const SelectionCleared(),
        const CanvasTapped(LanePoint(2, 1.02), _reach),
      ]);
      expect(editing(bloc).selection, const LaneHit('n1', 'n2'));
      expect(editing(bloc).laneStart, isNull);
    });
  });

  group('walk tool', () {
    test('a stop is placed once, then the next point walks on', () async {
      final bloc = await started([
        const CanvasTapped(LanePoint(1, 1), _reach),
        const ToolSelected(EditorTool.walk),
        const CanvasTapped(LanePoint(0.3, 0.2), _reach),
        const WalkFlipSelected('s1'),
        const CanvasTapped(LanePoint(1, 0.2), _reach),
        const CanvasTapped(LanePoint(2, 0.2), _reach),
      ]);
      final walk = editing(bloc).level.walk!;
      expect(walk.kind, WalkKind.stairs);
      expect(walk.steps, ['s1']);
      expect(walk.path, hasLength(3));
      expect(editing(bloc).walkFlip, isNull);
    });

    test('a refused edit counts, so the same reason shows twice', () async {
      final bloc = await started([
        const CanvasTapped(LanePoint(1, 1), _reach),
        const ToolSelected(EditorTool.walk),
        const WalkFlipSelected('s1'),
        const CanvasTapped(LanePoint(1, 0.2), _reach),
        const CanvasTapped(LanePoint(1.5, 0.2), _reach),
      ]);
      expect(editing(bloc).refusal, EditRefusal.walkStartsAtStop);
      expect(editing(bloc).refusals, 2);
      expect(editing(bloc).level.walk, isNull);
    });
  });

  group('drag and undo', () {
    test('a drag moves the fitting in one Undo step', () async {
      final bloc = await started([
        const CanvasTapped(LanePoint(1, 1), _reach),
        const DragStarted(LanePoint(1, 1), _reach),
        const DragMoved(LanePoint(1.5, 1)),
        const DragMoved(LanePoint(2, 1.5)),
        const DragEnded(),
      ]);
      expect(editing(bloc).level.lanes!.nodes['s1'], const LanePoint(2, 1.5));
      expect(editing(bloc).history.levels, hasLength(2));
      bloc.add(const UndoPressed());
      await pumpEventQueue();
      expect(editing(bloc).level.lanes!.nodes['s1'], const LanePoint(1, 1));
      bloc.add(const UndoPressed());
      await pumpEventQueue();
      expect(editing(bloc).level.fittings, isEmpty);
      expect(editing(bloc).history.canUndo, isFalse);
    });

    test('a drag that does not move leaves no Undo step', () async {
      final bloc = await started([
        const CanvasTapped(LanePoint(1, 1), _reach),
        const DragStarted(LanePoint(1, 1), _reach),
        const DragEnded(),
      ]);
      expect(editing(bloc).history.levels, hasLength(1));
    });

    test('a drag on empty wall does nothing', () async {
      final bloc = await started([
        const DragStarted(LanePoint(1, 1), _reach),
        const DragMoved(LanePoint(2, 2)),
        const DragEnded(),
      ]);
      expect(editing(bloc).history.canUndo, isFalse);
      expect(editing(bloc).dragging, const NoHit());
    });
  });

  group('check', () {
    final done = LevelReview(
      problems: const ['par is 0 but the solver needs 5'],
      solverPar: 5,
      solution: [Wire.parse('db.P', 's1.C')],
    );

    test('runs the review, then Use par sets the level par', () async {
      when(() => review(any())).thenAnswer((_) async => Ok(done));
      final bloc = await started([const CheckPressed()]);
      expect(editing(bloc).tool, EditorTool.check);
      expect(editing(bloc).review, ReviewDone(done));
      final before = editing(bloc).level;
      bloc.add(const SolverParAccepted());
      await pumpEventQueue();
      expect(editing(bloc).level.par, 5);
      // Hints take wires from the stored solution.
      expect(editing(bloc).level.solution, done.solution);
      // The level changed after the check.
      expect(editing(bloc).review, ReviewDone(done, stale: true));
      // One Undo takes back both.
      bloc.add(const UndoPressed());
      await pumpEventQueue();
      expect(editing(bloc).level.par, before.par);
      expect(editing(bloc).level.solution, before.solution);
    });

    test('a failed review is shown', () async {
      when(() => review(any()))
          .thenAnswer((_) async => const Err(UnexpectedFailure()));
      final bloc = await started([const CheckPressed()]);
      expect(editing(bloc).review, const ReviewFailed(UnexpectedFailure()));
    });
  });

  group('export', () {
    const file = ExportedLevel(fileName: 'new_level.json', text: '{}\n');

    test('keeps the file until closed', () async {
      when(() => export(any())).thenAnswer((_) async => const Ok(file));
      final bloc = await started([const ExportPressed()]);
      expect(editing(bloc).exported, file);
      bloc.add(const ExportClosed());
      await pumpEventQueue();
      expect(editing(bloc).exported, isNull);
    });

    test('a failed export keeps the failure', () async {
      when(() => export(any()))
          .thenAnswer((_) async => const Err(UnexpectedFailure()));
      final bloc = await started([const ExportPressed()]);
      expect(editing(bloc).failure, const UnexpectedFailure());
    });
  });
}
