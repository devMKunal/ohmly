import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/constants/editor_strings.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/features/level_editor/domain/entities/edit_history.dart';
import 'package:ohmly/features/level_editor/domain/entities/editor_start.dart';
import 'package:ohmly/features/level_editor/domain/entities/editor_tool.dart';
import 'package:ohmly/features/level_editor/domain/entities/exported_level.dart';
import 'package:ohmly/features/level_editor/domain/usecases/start_new_level.dart';
import 'package:ohmly/features/level_editor/presentation/bloc/level_editor_bloc.dart';
import 'package:ohmly/features/level_editor/presentation/bloc/level_editor_event.dart';
import 'package:ohmly/features/level_editor/presentation/bloc/level_editor_state.dart';
import 'package:ohmly/features/level_editor/presentation/widgets/editor_canvas.dart';
import 'package:ohmly/features/level_editor/presentation/widgets/level_editor_view.dart';
import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

class _MockBloc extends MockBloc<LevelEditorEvent, LevelEditorState>
    implements LevelEditorBloc {}

const _scene = SceneRef(art: 'stairwell_a2', width: 3.58, height: 4.7);

/// A blank-grid level with a db, a 2-way switch and a lamp.
Level _level() {
  var level = const StartNewLevel()(null);
  for (final e in const [
    AddFitting(FittingKinds.db, LanePoint(0.5, 1)),
    AddFitting(FittingKinds.switch2, LanePoint(1.5, 1)),
    AddFitting(FittingKinds.lamp, LanePoint(2.5, 2.5)),
  ]) {
    level = (const LevelEditor().apply(level, e) as Edited).level;
  }
  return level;
}

void main() {
  late _MockBloc bloc;

  setUpAll(() => registerFallbackValue(const EditorStarted()));
  setUp(() => bloc = _MockBloc());

  Future<void> pump(WidgetTester tester, LevelEditorState state) async {
    when(() => bloc.state).thenReturn(state);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<LevelEditorBloc>.value(
          value: bloc,
          child: const LevelEditorView(),
        ),
      ),
    );
  }

  List<LevelEditorEvent> sent() =>
      verify(() => bloc.add(captureAny())).captured.cast<LevelEditorEvent>();

  EditorEditing editing({
    EditorTool tool = EditorTool.fittings,
    LevelHit selection = const NoHit(),
    ReviewStatus review = const ReviewIdle(),
    Level? level,
  }) => EditorEditing(
    level: level ?? _level(),
    scenes: const [_scene],
    tool: tool,
    selection: selection,
    review: review,
  );

  testWidgets('start page: new level on a scene, or a bundled level', (
    tester,
  ) async {
    await pump(
      tester,
      const EditorChoosing(
        EditorStart(levelIds: ['c06_l04'], scenes: [_scene]),
      ),
    );
    await tester.tap(find.text('${EditorStrings.newOnScene} stairwell_a2'));
    await tester.tap(find.text('c06_l04'));
    expect(sent(), [
      isA<NewLevelRequested>().having((e) => e.scene, 'scene', _scene),
      isA<LevelOpened>().having((e) => e.levelId, 'id', 'c06_l04'),
    ]);
  });

  testWidgets('a failure shows its message key', (tester) async {
    await pump(tester, const EditorFailed(ContentFailure()));
    expect(find.text('errorContent'), findsOneWidget);
  });

  testWidgets('canvas taps go to the bloc in scene metres', (tester) async {
    await pump(tester, editing());
    expect(find.text(EditorStrings.toolLanes), findsOneWidget);
    final canvas = find.byKey(const ValueKey('editor-canvas'));
    final box = tester.getRect(canvas);
    // Bottom-left corner of the area is (0, 0) in metres.
    await tester.tapAt(box.bottomLeft + const Offset(1, -1));
    final tap = sent().single as CanvasTapped;
    expect(tap.at.x, closeTo(0, 0.05));
    expect(tap.at.y, closeTo(0, 0.05));
    expect(tap.reach, greaterThan(0));
  });

  testWidgets('scene art is drawn under the overlay', (tester) async {
    await pump(tester, editing(level: const StartNewLevel()(_scene)));
    expect(find.bySemanticsLabel('stairwell_a2'), findsOneWidget);
    expect(find.byType(EditorCanvas), findsOneWidget);
  });

  testWidgets('Undo is off with no history; Check and Export send', (
    tester,
  ) async {
    await pump(tester, editing());
    final undo = tester.widget<TextButton>(
      find.widgetWithText(TextButton, EditorStrings.undo),
    );
    expect(undo.onPressed, isNull);
    await tester.tap(find.widgetWithText(TextButton, EditorStrings.check));
    await tester.tap(find.text(EditorStrings.export));
    expect(sent(), [isA<CheckPressed>(), isA<ExportPressed>()]);
  });

  testWidgets('Undo is on with history', (tester) async {
    final s = editing();
    await pump(
      tester,
      EditorEditing(
        level: s.level,
        scenes: s.scenes,
        history: const EditHistory().push(s.level),
      ),
    );
    await tester.tap(find.text(EditorStrings.undo));
    expect(sent(), [isA<UndoPressed>()]);
  });

  testWidgets('fittings panel: pick a kind, delete the selected fitting', (
    tester,
  ) async {
    await pump(tester, editing(selection: const FittingHit('s1')));
    expect(find.textContaining('C, L1, L2'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('kind-lamp')));
    await tester.tap(find.text(EditorStrings.delete));
    final events = sent();
    expect((events[0] as KindSelected).kind, FittingKinds.lamp);
    expect(
      ((events[1] as EditRequested).edit as RemoveFitting).fittingId,
      's1',
    );
  });

  testWidgets('walk panel: pick the switch the next point flips', (
    tester,
  ) async {
    await pump(tester, editing(tool: EditorTool.walk));
    expect(find.text(EditorStrings.noWalk), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('flip-s1')));
    expect((sent().single as WalkFlipSelected).switchId, 's1');
  });

  testWidgets('cases panel: add a toggle for the lamp from s1', (tester) async {
    await pump(tester, editing(tool: EditorTool.cases));
    await tester.tap(find.byKey(const ValueKey('toggle-load')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('lamp1').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('toggle-s1')));
    await tester.pump();
    await tester.tap(find.text(EditorStrings.addToggle));
    final edit = (sent().single as EditRequested).edit as AddToggle;
    expect(edit.load, 'lamp1');
    expect(edit.switches, ['s1']);
  });

  testWidgets('level panel: apply id, title, par and rule', (tester) async {
    await pump(tester, editing(tool: EditorTool.level));
    await tester.enterText(find.byKey(const ValueKey('level-id')), 'c06_l05');
    await tester.enterText(
      find.byKey(const ValueKey('level-title')),
      'Corridor',
    );
    await tester.tap(find.text('+').first);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('level-apply')));
    final edit = (sent().single as EditRequested).edit as SetLevelInfo;
    expect(edit.id, 'c06_l05');
    expect(edit.title, 'Corridor');
    expect(edit.par, 1);
    expect(edit.safety, SafetyRule.fail);
  });

  testWidgets('check panel: problems, solver par and Use par', (tester) async {
    await pump(
      tester,
      editing(
        tool: EditorTool.check,
        review: const ReviewDone(
          LevelReview(problems: ['the walk never reaches s1=1'], solverPar: 3),
          stale: true,
        ),
      ),
    );
    expect(find.text('✗ the walk never reaches s1=1'), findsOneWidget);
    expect(find.text(EditorStrings.changedSinceCheck), findsOneWidget);
    expect(find.text(EditorStrings.solverPar(3, 0)), findsOneWidget);
    await tester.tap(find.text(EditorStrings.usePar(3)));
    expect(sent(), [isA<SolverParAccepted>()]);
  });

  testWidgets('check panel: a passing level', (tester) async {
    await pump(
      tester,
      editing(
        tool: EditorTool.check,
        review: const ReviewDone(LevelReview(problems: [], solverPar: 0)),
      ),
    );
    expect(find.text('✓ ${EditorStrings.passes}'), findsOneWidget);
  });

  testWidgets('a refused edit shows why', (tester) async {
    final before = editing();
    final after = EditorEditing(
      level: before.level,
      scenes: before.scenes,
      refusal: EditRefusal.walkStartsAtStop,
      refusals: 1,
    );
    whenListen(bloc, Stream.value(after), initialState: before);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<LevelEditorBloc>.value(
          value: bloc,
          child: const LevelEditorView(),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.text(EditorStrings.refusals['walkStartsAtStop']!),
      findsOneWidget,
    );
  });

  testWidgets('an export opens the file sheet; closing tells the bloc', (
    tester,
  ) async {
    final before = editing();
    const file = ExportedLevel(fileName: 'new_level.json', text: '{\n}\n');
    final after = EditorEditing(
      level: before.level,
      scenes: before.scenes,
      exported: file,
    );
    whenListen(bloc, Stream.value(after), initialState: before);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<LevelEditorBloc>.value(
          value: bloc,
          child: const LevelEditorView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(EditorStrings.exportedHint('new_level.json')),
      findsOneWidget,
    );
    await tester.tap(find.text(EditorStrings.close));
    await tester.pumpAndSettle();
    expect(sent(), [isA<ExportClosed>()]);
  });
}
