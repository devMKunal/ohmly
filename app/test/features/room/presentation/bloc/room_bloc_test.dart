import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/constants/app_constants.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/time/local_day.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/hints/data/models/hint_wallet_model.dart';
import 'package:ohmly/features/hints/data/repositories/hint_wallet_repository_impl.dart';
import 'package:ohmly/features/hints/domain/usecases/load_hint_tokens.dart';
import 'package:ohmly/features/hints/domain/usecases/record_play_day.dart';
import 'package:ohmly/features/hints/domain/usecases/spend_hint_token.dart';
import 'package:ohmly/features/progress/data/models/level_progress_model.dart';
import 'package:ohmly/features/progress/data/repositories/draft_repository_impl.dart';
import 'package:ohmly/features/progress/data/repositories/progress_repository_impl.dart';
import 'package:ohmly/features/progress/domain/entities/level_progress.dart';
import 'package:ohmly/features/progress/domain/entities/wiring_draft.dart';
import 'package:ohmly/features/progress/domain/usecases/clear_draft.dart';
import 'package:ohmly/features/progress/domain/usecases/load_draft.dart';
import 'package:ohmly/features/progress/domain/usecases/load_level_progress.dart';
import 'package:ohmly/features/progress/domain/usecases/record_level_result.dart';
import 'package:ohmly/features/progress/domain/usecases/save_draft.dart';
import 'package:ohmly/features/room/domain/usecases/apply_saved_wires.dart';
import 'package:ohmly/features/room/data/datasources/hint_data_source.dart';
import 'package:ohmly/features/room/data/repositories/hint_repository_impl.dart';
import 'package:ohmly/features/room/domain/usecases/build_replay.dart';
import 'package:ohmly/features/room/domain/usecases/build_room_pass.dart';
import 'package:ohmly/features/room/domain/usecases/find_hint.dart';
import 'package:ohmly/features/room/domain/entities/chapter_progress.dart';
import 'package:ohmly/features/room/domain/usecases/find_next_level.dart';
import 'package:ohmly/features/room/domain/usecases/load_chapter_progress.dart';
import 'package:ohmly/features/room/domain/usecases/place_hint_wire.dart';
import 'package:ohmly/features/room/domain/usecases/find_short_path.dart';
import 'package:ohmly/features/room/domain/entities/room.dart';
import 'package:ohmly/features/room/domain/repositories/room_repository.dart';
import 'package:ohmly/features/room/domain/usecases/flip_switch.dart';
import 'package:ohmly/features/room/domain/usecases/pick_screw.dart';
import 'package:ohmly/features/room/domain/usecases/rate_room.dart';
import 'package:ohmly/features/room/domain/usecases/route_room.dart';
import 'package:ohmly/features/room/domain/usecases/run_room_check.dart';
import 'package:ohmly/features/room/domain/usecases/run_walk.dart';
import 'package:ohmly/features/room/domain/usecases/run_walk_test.dart';
import 'package:ohmly/features/room/domain/usecases/trace_current.dart';
import 'package:ohmly/features/room/domain/usecases/undo_wire.dart';
import 'package:ohmly/features/room/presentation/bloc/room_bloc.dart';
import 'package:ohmly/features/room/presentation/bloc/room_event.dart';
import 'package:ohmly/features/room/presentation/bloc/room_state.dart';
import 'package:ohmly_domain/ohmly_domain.dart';
import 'package:ohmly_tools/ohmly_tools.dart';

import '../../../../helpers/fakes.dart';

class _MockRepo extends Mock implements RoomRepository {}

class _MockRecord extends Mock implements RecordLevelResult {}

class _MockFindNext extends Mock implements FindNextLevel {}

class _MockChapterProgress extends Mock implements LoadChapterProgress {}

final clock = FixedClock(DateTime.utc(2026, 12, 5));

DraftRepositoryImpl _drafts(InMemoryDraftSource s) =>
    DraftRepositoryImpl(s, RecordingErrorReporter());

void main() {
  late _MockRepo repo;
  late _MockRecord record;
  late _MockFindNext findNext;
  late _MockChapterProgress chapterProgress;
  late Room room;
  late InMemoryDraftSource drafts;
  late InMemoryProgressSource progress;
  late InMemoryHintWalletSource wallet;

  setUpAll(() {
    registerFallbackValue(Bulbs.none);
    registerFallbackValue(Wiring.empty);
  });

  setUp(() async {
    repo = _MockRepo();
    record = _MockRecord();
    findNext = _MockFindNext();
    when(() => findNext(any())).thenAnswer((_) async => null);
    chapterProgress = _MockChapterProgress();
    when(() => chapterProgress(any())).thenAnswer((_) async => null);
    drafts = InMemoryDraftSource();
    progress = InMemoryProgressSource();
    wallet = InMemoryHintWalletSource();
    when(
      () => record(
        levelId: any(named: 'levelId'),
        bulbs: any(named: 'bulbs'),
        wiring: any(named: 'wiring'),
      ),
    ).thenAnswer((_) async => const Ok(null));
    room = await demoRoom();
  });

  RoomBloc build({RecordLevelResult? recorder}) {
    final wallets = HintWalletRepositoryImpl(wallet, RecordingErrorReporter());
    final loadTokens = LoadHintTokens(wallets, clock);
    return RoomBloc(
      repository: repo,
      check: const RunRoomCheck(CircuitSimulator()),
      traceCurrent: const TraceCurrent(CurrentFlow()),
      findShort: const FindShortPath(ShortPath()),
      flipSwitch: FlipSwitch(),
      runWalkTest: const RunWalkTest(ScenarioRunner()),
      runWalk: const RunWalk(WalkRunner()),
      buildReplay: const BuildReplay(MomentTracer()),
      rate: const RateRoom(),
      pickScrew: const PickScrew(ScrewPicker()),
      undoWire: const UndoWire(ScrewPicker()),
      routeRoom: const RouteRoom(LaneRouter()),
      recordResult: recorder ?? record,
      loadProgress: LoadLevelProgress(
        ProgressRepositoryImpl(progress, RecordingErrorReporter()),
      ),
      loadDraft: LoadDraft(_drafts(drafts)),
      saveDraft: SaveDraft(_drafts(drafts), clock),
      clearDraft: ClearDraft(_drafts(drafts), clock),
      applyWires: const ApplySavedWires(),
      findHint: FindHint(
        HintRepositoryImpl(const InlineHintSource(), RecordingErrorReporter()),
      ),
      placeHint: const PlaceHintWire(),
      loadHintTokens: loadTokens,
      spendHintToken: SpendHintToken(loadTokens, wallets),
      recordPlayDay: RecordPlayDay(loadTokens, wallets, clock),
      buildPass: const BuildRoomPass(
        RunRoomCheck(CircuitSimulator()),
        TraceCurrent(CurrentFlow()),
        SchematicBuilder(),
      ),
      findNext: findNext,
      chapterProgress: chapterProgress,
    );
  }

  blocTest<RoomBloc, RoomState>(
    'loads with the lamp off, then flipping s1 turns it on',
    setUp: () => when(() => repo.load(any())).thenAnswer((_) async => Ok(room)),
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SwitchFlipped('s1'));
    },
    expect: () => [
      isA<RoomReady>()
          .having((s) => s.check.loads['lamp1'], 'lamp', LoadState.off)
          .having((s) => s.live, 'live wires', isEmpty),
      isA<RoomReady>()
          .having((s) => s.check.loads['lamp1'], 'lamp', LoadState.bright)
          .having((s) => s.live, 'live wires', isNotEmpty),
    ],
  );

  blocTest<RoomBloc, RoomState>(
    'a failed load shows the failure',
    setUp: () =>
        when(() => repo.load(any()))
            .thenAnswer((_) async => const Err(ContentFailure('gone'))),
    build: build,
    act: (bloc) => bloc.add(const RoomStarted('nope')),
    expect: () => [const RoomLoadFailed(ContentFailure('gone'))],
  );

  blocTest<RoomBloc, RoomState>(
    'ignores switch taps before the room loads',
    build: build,
    act: (bloc) => bloc.add(const SwitchFlipped('s1')),
    expect: () => <RoomState>[],
  );

  blocTest<RoomBloc, RoomState>(
    'Walk · Test on the correct demo room passes and lights all 3 bulbs',
    setUp: () => when(() => repo.load(any())).thenAnswer((_) async => Ok(room)),
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TestPressed());
    },
    skip: 1,
    expect: () => [
      isA<RoomReady>()
          .having((s) => s.report?.passed, 'passed', isTrue)
          .having((s) => s.bulbs?.count, 'bulbs', 3),
    ],
  );

  blocTest<RoomBloc, RoomState>(
    'a pass opens the pass screen with the room lit and a diagram',
    setUp: () => when(() => repo.load(any())).thenAnswer((_) async => Ok(room)),
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TestPressed());
    },
    skip: 1,
    expect: () => [
      isA<RoomReady>()
          .having((s) => s.showsPass, 'shows pass', isTrue)
          .having((s) => s.pass?.diagram, 'diagram', isNotNull)
          .having((s) => s.pass?.litStates, 'lit states', {'s1': 1})
          .having((s) => s.pass?.lit.loads['lamp1'], 'lamp', LoadState.bright)
          // The room's own switches stay where the player left them.
          .having((s) => s.switchStates, 'states', {'s1': 0}),
    ],
  );

  blocTest<RoomBloc, RoomState>(
    'after the save, the pass card learns the next level',
    setUp: () {
      when(() => repo.load(any())).thenAnswer((_) async => Ok(room));
      when(() => findNext(room.id)).thenAnswer((_) async => 'c01_l02');
    },
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TestPressed());
    },
    verify: (bloc) {
      expect((bloc.state as RoomReady).pass?.nextLevelId, 'c01_l02');
      verifyInOrder([
        () => record(
          levelId: any(named: 'levelId'),
          bulbs: any(named: 'bulbs'),
          wiring: any(named: 'wiring'),
        ),
        () => findNext(room.id),
      ]);
    },
  );

  ChapterProgress chapterWith(int solved) => ChapterProgress(
    chapter: 1,
    homes: [
      for (var k = 0; k < 8; k++)
        k < solved
            ? const Bulbs(solved: true, withinPar: true, noHints: true)
            : Bulbs.none,
    ],
    current: 8,
  );

  blocTest<RoomBloc, RoomState>(
    'the pass learns its chapter; the pass that completes it says so',
    setUp: () {
      when(() => repo.load(any())).thenAnswer((_) async => Ok(room));
      var calls = 0;
      // Read before the save (7 lit), then after it (8 lit).
      when(() => chapterProgress(room.id))
          .thenAnswer((_) async => chapterWith(calls++ == 0 ? 7 : 8));
    },
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TestPressed());
    },
    verify: (bloc) {
      final chapter = (bloc.state as RoomReady).pass?.chapter;
      expect(chapter?.lit, 8);
      expect(chapter?.justCompleted, isTrue);
      verifyInOrder([
        () => chapterProgress(room.id),
        () => record(
          levelId: any(named: 'levelId'),
          bulbs: any(named: 'bulbs'),
          wiring: any(named: 'wiring'),
        ),
        () => chapterProgress(room.id),
      ]);
    },
  );

  blocTest<RoomBloc, RoomState>(
    'replaying a finished chapter does not complete it again',
    setUp: () {
      when(() => repo.load(any())).thenAnswer((_) async => Ok(room));
      when(() => chapterProgress(room.id))
          .thenAnswer((_) async => chapterWith(8));
    },
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TestPressed());
    },
    verify: (bloc) {
      final chapter = (bloc.state as RoomReady).pass?.chapter;
      expect(chapter?.complete, isTrue);
      expect(chapter?.justCompleted, isFalse);
    },
  );

  blocTest<RoomBloc, RoomState>(
    'a failed test opens no pass screen',
    setUp: () =>
        when(() => repo.load(any()))
            .thenAnswer((_) async => Ok(room.copyWith(wiring: Wiring.empty))),
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TestPressed());
    },
    skip: 1,
    expect: () => [
      isA<RoomReady>()
          .having((s) => s.report?.passed, 'passed', isFalse)
          .having((s) => s.pass, 'pass', isNull)
          .having((s) => s.showsPass, 'shows pass', isFalse)
          .having((s) => s.switchStates, 'states', {'s1': 0}),
    ],
  );

  blocTest<RoomBloc, RoomState>(
    'Keep wiring closes the pass screen; the result stays',
    setUp: () => when(() => repo.load(any())).thenAnswer((_) async => Ok(room)),
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TestPressed());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const PassClosed());
    },
    verify: (bloc) {
      final s = bloc.state as RoomReady;
      expect(s.pass, isNull);
      expect(s.bulbs?.solved, isTrue);
    },
  );

  blocTest<RoomBloc, RoomState>(
    'rewiring after a pass closes the pass screen',
    setUp: () => when(() => repo.load(any())).thenAnswer(
      (_) async => Ok(room.copyWith(wiring: Wiring(placed: room.wiring.all))),
    ),
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TestPressed());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const UndoPressed());
    },
    verify: (bloc) => expect((bloc.state as RoomReady).pass, isNull),
  );

  blocTest<RoomBloc, RoomState>(
    'a passed test is saved with its bulbs and wiring',
    setUp: () => when(() => repo.load(any())).thenAnswer((_) async => Ok(room)),
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TestPressed());
    },
    verify: (_) {
      final wiring =
          verify(
                () => record(
                  levelId: room.id,
                  bulbs: const Bulbs(
                    solved: true,
                    withinPar: true,
                    noHints: true,
                  ),
                  wiring: captureAny(named: 'wiring'),
                ),
              ).captured.single
              as Wiring;
      expect(wiring.placed, room.wiring.placed);
    },
  );

  blocTest<RoomBloc, RoomState>(
    'a failed save keeps the bulbs and flags the failure',
    setUp: () {
      when(() => repo.load(any())).thenAnswer((_) async => Ok(room));
      when(
        () => record(
          levelId: any(named: 'levelId'),
          bulbs: any(named: 'bulbs'),
          wiring: any(named: 'wiring'),
        ),
      ).thenAnswer((_) async => const Err(StorageFailure('disk')));
    },
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TestPressed());
    },
    skip: 2,
    expect: () => [
      isA<RoomReady>()
          .having((s) => s.bulbs?.count, 'bulbs', 3)
          .having(
            (s) => s.saveFailure,
            'saveFailure',
            const StorageFailure('disk'),
          ),
    ],
  );

  blocTest<RoomBloc, RoomState>(
    'a later switch flip keeps the last test report',
    setUp: () => when(() => repo.load(any())).thenAnswer((_) async => Ok(room)),
    build: build,
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TestPressed());
      bloc.add(const SwitchFlipped('s1'));
    },
    verify: (bloc) {
      final s = bloc.state as RoomReady;
      expect(s.report, isNotNull);
      expect(s.switchStates['s1'], 1);
    },
  );

  group('wiring', () {
    late Room blank;
    final dbP = TerminalRef.parse('db.P');
    final s1A = TerminalRef.parse('s1.A');

    setUp(() {
      blank = Room(
        id: 'blank',
        title: 'Blank',
        fittings: room.fittings,
        wiring: Wiring.empty,
        scenarios: room.scenarios,
        par: 3,
        lanes: room.lanes,
      );
      when(() => repo.load(any())).thenAnswer((_) async => Ok(blank));
    });

    Future<void> start(RoomBloc bloc) async {
      bloc.add(const RoomStarted('blank'));
      await Future<void>.delayed(Duration.zero);
    }

    blocTest<RoomBloc, RoomState>(
      'open a fitting, hold one screw, land the other: wire placed',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc
          ..add(const FittingOpened('db'))
          ..add(ScrewPicked(dbP))
          ..add(const FittingOpened('s1'))
          ..add(ScrewPicked(s1A));
      },
      skip: 1,
      expect: () => [
        isA<RoomReady>().having((s) => s.openFittingId, 'open', 'db'),
        isA<RoomReady>().having((s) => s.held, 'held', dbP),
        isA<RoomReady>()
            .having((s) => s.openFittingId, 'open', 's1')
            .having((s) => s.held, 'held', dbP),
        isA<RoomReady>().having((s) => s.held, 'held', isNull).having(
          (s) => s.room.wiring.placed,
          'placed',
          {Wire(dbP, s1A)},
        ),
      ],
    );

    blocTest<RoomBloc, RoomState>(
      'a held end survives closing the box; tapping it again lets go',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc
          ..add(const FittingOpened('db'))
          ..add(ScrewPicked(dbP))
          ..add(const FittingClosed())
          ..add(const FittingOpened('db'))
          ..add(ScrewPicked(dbP));
      },
      verify: (bloc) {
        final s = bloc.state as RoomReady;
        expect(s.held, isNull);
        expect(s.room.wiring.placed, isEmpty);
      },
    );

    blocTest<RoomBloc, RoomState>(
      'a duplicate wire is rejected and the end stays held',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc
          ..add(ScrewPicked(dbP))
          ..add(ScrewPicked(s1A))
          ..add(ScrewPicked(s1A))
          ..add(ScrewPicked(dbP));
      },
      verify: (bloc) {
        final s = bloc.state as RoomReady;
        expect(s.rejection, PickRejection.duplicateWire);
        expect(s.held, s1A);
        expect(s.room.wiring.placedCount, 1);
      },
    );

    blocTest<RoomBloc, RoomState>(
      'a new wire clears the last test; undo takes it back',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc
          ..add(const TestPressed())
          ..add(ScrewPicked(dbP))
          ..add(ScrewPicked(s1A));
        await Future<void>.delayed(Duration.zero);
        final wired = bloc.state as RoomReady;
        expect(wired.report, isNull);
        expect(wired.bulbs, isNull);
        bloc.add(const UndoPressed());
      },
      verify: (bloc) {
        expect((bloc.state as RoomReady).room.wiring.placed, isEmpty);
      },
    );

    blocTest<RoomBloc, RoomState>(
      'wiring the room fully lets Walk · Test pass',
      build: build,
      act: (bloc) async {
        await start(bloc);
        for (final (a, b) in [
          ('db.P', 's1.A'),
          ('s1.B', 'lamp1.L'),
          ('lamp1.N', 'db.N'),
        ]) {
          bloc
            ..add(ScrewPicked(TerminalRef.parse(a)))
            ..add(ScrewPicked(TerminalRef.parse(b)));
        }
        bloc.add(const TestPressed());
      },
      verify: (bloc) {
        final s = bloc.state as RoomReady;
        expect(s.report?.passed, isTrue);
        expect(s.bulbs?.count, 3);
        expect((s.layout! as RouteLaidOut).routes, hasLength(3));
      },
    );

    blocTest<RoomBloc, RoomState>(
      'opening an unknown fitting does nothing',
      build: build,
      act: (bloc) async {
        await start(bloc);
        bloc.add(const FittingOpened('nope'));
      },
      skip: 1,
      expect: () => <RoomState>[],
    );
  });

  group('drafts and best wiring', () {
    final dbP = TerminalRef.parse('db.P');
    final s1A = TerminalRef.parse('s1.A');
    late Room blank;

    setUp(() {
      blank = Room(
        id: 'blank',
        title: 'Blank',
        fittings: room.fittings,
        wiring: Wiring.empty,
        scenarios: room.scenarios,
        par: 3,
      );
      when(() => repo.load(any())).thenAnswer((_) async => Ok(blank));
    });

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    blocTest<RoomBloc, RoomState>(
      'every placed wire is kept as the draft',
      build: build,
      act: (bloc) async {
        bloc.add(const RoomStarted('blank'));
        await settle();
        bloc
          ..add(const FittingOpened('db'))
          ..add(ScrewPicked(dbP))
          ..add(ScrewPicked(s1A));
        await settle();
      },
      verify: (_) =>
          expect(drafts.drafts['blank'], WiringDraft(placed: [Wire(dbP, s1A)])),
    );

    blocTest<RoomBloc, RoomState>(
      'reopening a level resumes its draft',
      setUp: () =>
          drafts.drafts['blank'] = WiringDraft(placed: [Wire(dbP, s1A)]),
      build: build,
      act: (bloc) => bloc.add(const RoomStarted('blank')),
      expect: () => [
        isA<RoomReady>()
            .having((s) => s.room.wiring.placed, 'placed', {Wire(dbP, s1A)})
            .having((s) => s.resumed, 'resumed', isTrue),
      ],
    );

    blocTest<RoomBloc, RoomState>(
      'a draft wire to a screw the level no longer has is dropped',
      setUp: () => drafts.drafts['blank'] = WiringDraft(
        placed: [Wire(dbP, s1A), Wire.parse('db.P', 'gone.X')],
      ),
      build: build,
      act: (bloc) => bloc.add(const RoomStarted('blank')),
      expect: () => [
        isA<RoomReady>().having((s) => s.room.wiring.placed, 'placed', {
          Wire(dbP, s1A),
        }),
      ],
    );

    blocTest<RoomBloc, RoomState>(
      'Start over removes every placed wire and clears the draft',
      setUp: () =>
          drafts.drafts['blank'] = WiringDraft(placed: [Wire(dbP, s1A)]),
      build: build,
      act: (bloc) async {
        bloc.add(const RoomStarted('blank'));
        await settle();
        bloc.add(const StartOverPressed());
        await settle();
      },
      skip: 1,
      expect: () => [
        isA<RoomReady>()
            .having((s) => s.room.wiring.placed, 'placed', isEmpty)
            .having((s) => s.resumed, 'resumed', isFalse),
      ],
      verify: (_) => expect(drafts.drafts, isEmpty),
    );

    blocTest<RoomBloc, RoomState>(
      'My best loads the saved best wiring',
      setUp: () => progress.rows['blank'] = LevelProgressModel.fromEntity(
        LevelProgress(
          levelId: 'blank',
          bulbs: const Bulbs(solved: true, withinPar: true, noHints: true),
          bestWires: 1,
          updatedAt: DateTime.utc(2026, 12, 4),
          bestWiring: [Wire(dbP, s1A)],
        ),
      ),
      build: build,
      act: (bloc) async {
        bloc.add(const RoomStarted('blank'));
        await settle();
        bloc.add(const MyBestPressed());
      },
      expect: () => [
        isA<RoomReady>()
            .having((s) => s.best, 'best', [Wire(dbP, s1A)])
            .having((s) => s.room.wiring.placed, 'placed', isEmpty),
        isA<RoomReady>().having((s) => s.room.wiring.placed, 'placed', {
          Wire(dbP, s1A),
        }),
      ],
    );
  });

  blocTest<RoomBloc, RoomState>(
    'passing saves the best wiring and clears the draft',
    setUp: () {
      when(() => repo.load(any())).thenAnswer((_) async => Ok(room));
      drafts.drafts[room.id] = WiringDraft(placed: room.wiring.placed.toList());
    },
    build: () => build(
      recorder: RecordLevelResult(
        ProgressRepositoryImpl(progress, RecordingErrorReporter()),
        clock,
      ),
    ),
    act: (bloc) async {
      bloc.add(const RoomStarted('demo'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const TestPressed());
      await Future<void>.delayed(Duration.zero);
    },
    verify: (bloc) {
      final s = bloc.state as RoomReady;
      expect(s.best, room.wiring.placed.toList());
      expect(progress.rows[room.id]?.bestWiring, room.wiring.placed.toList());
      expect(drafts.drafts, isEmpty);
    },
  );

  group('hints', () {
    final dbP = TerminalRef.parse('db.P');
    final s1A = TerminalRef.parse('s1.A');
    late Room blank;

    setUp(() {
      // The pre-wired demo room bare, its wires as the stored solution.
      blank = Room(
        id: 'blank',
        title: 'Blank',
        fittings: room.fittings,
        wiring: Wiring.empty,
        scenarios: room.scenarios,
        par: room.wiring.given.length,
        solution: room.wiring.given.toList(),
      );
      when(() => repo.load(any())).thenAnswer((_) async => Ok(blank));
    });

    Future<void> settle() => Future<void>.delayed(Duration(milliseconds: 1));

    blocTest<RoomBloc, RoomState>(
      'a first open of the day has the free tokens',
      build: build,
      act: (bloc) => bloc.add(const RoomStarted('blank')),
      expect: () => [
        isA<RoomReady>().having(
          (s) => s.hintTokens,
          'tokens',
          GameRules.freeHintsPerDay,
        ),
      ],
    );

    blocTest<RoomBloc, RoomState>(
      'Hint places the first solution wire, locked, and spends a token',
      build: build,
      act: (bloc) async {
        bloc.add(const RoomStarted('blank'));
        await settle();
        bloc.add(const HintPressed());
        await settle();
      },
      skip: 1,
      expect: () => [
        isA<RoomReady>().having((s) => s.hintBusy, 'busy', isTrue),
        isA<RoomReady>()
            .having((s) => s.hintBusy, 'busy', isFalse)
            .having((s) => s.room.wiring.locked, 'locked', {
              blank.solution.first,
            })
            .having((s) => s.hintsUsed, 'hints used', 1)
            .having(
              (s) => s.hintTokens,
              'tokens',
              GameRules.freeHintsPerDay - 1,
            ),
      ],
      verify: (_) {
        expect(wallet.saved?.freeTokens, GameRules.freeHintsPerDay - 1);
        expect(
          drafts.drafts['blank'],
          WiringDraft(
            placed: [blank.solution.first],
            locked: [blank.solution.first],
          ),
        );
      },
    );

    blocTest<RoomBloc, RoomState>(
      'Undo and Start over leave the hint wire',
      build: build,
      act: (bloc) async {
        bloc.add(const RoomStarted('blank'));
        await settle();
        bloc.add(const HintPressed());
        await settle();
        bloc
          ..add(const UndoPressed())
          ..add(const StartOverPressed());
      },
      verify: (bloc) => expect((bloc.state as RoomReady).room.wiring.placed, {
        blank.solution.first,
      }),
    );

    blocTest<RoomBloc, RoomState>(
      'a pass after a hint loses the no-hints bulb and counts the day',
      build: () => build(
        recorder: RecordLevelResult(
          ProgressRepositoryImpl(progress, RecordingErrorReporter()),
          clock,
        ),
      ),
      act: (bloc) async {
        bloc.add(const RoomStarted('blank'));
        await settle();
        for (var i = 0; i < blank.par; i++) {
          bloc.add(const HintPressed());
          await settle();
        }
        bloc.add(const TestPressed());
        await settle();
      },
      verify: (bloc) {
        final s = bloc.state as RoomReady;
        expect(s.report?.passed, isTrue);
        expect(
          s.bulbs,
          const Bulbs(solved: true, withinPar: true, noHints: false),
        );
        expect(wallet.saved?.lastPlayedDay, isNotNull);
        expect(wallet.saved?.streakDays, 1);
      },
    );

    blocTest<RoomBloc, RoomState>(
      'with no tokens left, Hint says so and places nothing',
      setUp: () => wallet.saved = HintWalletModel(
        freeTokens: 0,
        bonusTokens: 0,
        refillDay: _today(),
        streakDays: 0,
      ),
      build: build,
      act: (bloc) async {
        bloc.add(const RoomStarted('blank'));
        await settle();
        bloc.add(const HintPressed());
      },
      skip: 1,
      expect: () => [
        isA<RoomReady>()
            .having((s) => s.hintNotice, 'notice', HintNotice.noTokens)
            .having((s) => s.room.wiring.placed, 'placed', isEmpty),
      ],
    );

    blocTest<RoomBloc, RoomState>(
      'a wiring that already passes needs no hint and keeps the token',
      setUp: () =>
          when(() => repo.load(any())).thenAnswer((_) async => Ok(room)),
      build: build,
      act: (bloc) async {
        bloc.add(const RoomStarted('demo'));
        await settle();
        bloc.add(const HintPressed());
        await settle();
      },
      verify: (bloc) {
        final s = bloc.state as RoomReady;
        expect(s.hintNotice, HintNotice.notNeeded);
        expect(s.hintTokens, GameRules.freeHintsPerDay);
        expect(s.hintsUsed, 0);
      },
    );

    blocTest<RoomBloc, RoomState>(
      'a short to neutral is stuck: no wire, no token',
      build: build,
      act: (bloc) async {
        bloc.add(const RoomStarted('blank'));
        await settle();
        bloc
          ..add(const FittingOpened('db'))
          ..add(ScrewPicked(dbP))
          ..add(ScrewPicked(TerminalRef.parse('db.N')))
          ..add(const HintPressed());
        await settle();
      },
      verify: (bloc) {
        final s = bloc.state as RoomReady;
        expect(s.hintNotice, HintNotice.stuck);
        expect(s.hintTokens, GameRules.freeHintsPerDay);
      },
    );

    blocTest<RoomBloc, RoomState>(
      'a draft keeps its hint wires locked',
      setUp: () => drafts.drafts['blank'] = WiringDraft(
        placed: [Wire(dbP, s1A)],
        locked: [Wire(dbP, s1A)],
      ),
      build: build,
      act: (bloc) => bloc.add(const RoomStarted('blank')),
      expect: () => [
        isA<RoomReady>()
            .having((s) => s.room.wiring.locked, 'locked', {Wire(dbP, s1A)})
            .having((s) => s.hintsUsed, 'hints used', 1),
      ],
    );
  });

  group('walk', () {
    Future<void> settle() => Future<void>.delayed(Duration.zero);

    blocTest<RoomBloc, RoomState>(
      'Walk · Test on a walk level plays the walk, then shows results',
      setUp: () =>
          when(() => repo.load(any())).thenAnswer((_) async => Ok(stairRoom())),
      build: build,
      act: (bloc) async {
        bloc.add(const RoomStarted('stairs'));
        await settle();
        bloc.add(const TestPressed());
        await settle();
        // The walker owns the switches while walking.
        bloc.add(const SwitchFlipped('s1'));
        bloc.add(const WalkFinished());
      },
      skip: 1,
      expect: () => [
        isA<RoomReady>()
            .having((s) => s.walkPlaying, 'playing', isTrue)
            .having((s) => s.walk?.passed, 'walk passed', isTrue)
            .having((s) => s.walk?.steps.length, 'steps', 5)
            .having((s) => s.report?.passed, 'cases passed', isTrue),
        isA<RoomReady>()
            .having((s) => s.walkPlaying, 'playing', isFalse)
            .having((s) => s.switchStates['s1'], 's1 untouched', 0),
      ],
    );

    blocTest<RoomBloc, RoomState>(
      'a failed step replays slowly from the room before the flip',
      setUp: () => when(() => repo.load(any()))
          .thenAnswer((_) async => Ok(stairRoom(placed: stairsOneTraveller))),
      build: build,
      act: (bloc) async {
        bloc.add(const RoomStarted('stairs'));
        await settle();
        bloc.add(const TestPressed());
        await settle();
        bloc.add(const ReplayRequested(3));
        bloc.add(const WalkFinished());
        bloc.add(const ReplayRequested(3));
        bloc.add(const ReplayClosed());
      },
      skip: 2,
      expect: () => [
        // No replay while the walk is still playing.
        isA<RoomReady>()
            .having((s) => s.walk?.firstFailure, 'stops at', 3)
            .having((s) => s.replay, 'replay', isNull),
        isA<RoomReady>()
            .having((s) => s.replay?.index, 'row', 3)
            .having((s) => s.replay?.flipped, 'flips', 's1')
            .having((s) => s.replay?.before?.switches, 'before', {
              's1': 1,
              's2': 1,
            })
            .having((s) => s.replay?.after.switches, 'after', {
              's1': 0,
              's2': 1,
            })
            .having((s) => s.replay?.stop?.flip, 'walker at', 's1')
            .having((s) => s.replay?.wrongLoads, 'wrong', ['lamp1']),
        isA<RoomReady>().having((s) => s.replay, 'closed', isNull),
      ],
    );

    blocTest<RoomBloc, RoomState>(
      'a short trips at the flip: the walk stops and the short is traced',
      setUp: () =>
          when(() => repo.load(any()))
              .thenAnswer((_) async => Ok(stairRoom(placed: stairsShort))),
      build: build,
      act: (bloc) async {
        bloc.add(const RoomStarted('stairs'));
        await settle();
        bloc.add(const TestPressed());
      },
      skip: 1,
      expect: () => [
        isA<RoomReady>()
            .having((s) => s.walk?.firstFailure, 'stops at', 1)
            .having((s) => s.walk?.steps[1].mcbTripped, 'tripped', isTrue)
            .having((s) => s.walk?.steps[1].moment.short, 'short', [
              Wire.parse('db.P', 's1.C'),
              Wire.parse('db.N', 's1.L2'),
            ]),
      ],
    );

    blocTest<RoomBloc, RoomState>(
      'flipping into a short traces it for the flash',
      setUp: () =>
          when(() => repo.load(any()))
              .thenAnswer((_) async => Ok(stairRoom(placed: stairsShort))),
      build: build,
      act: (bloc) async {
        bloc.add(const RoomStarted('stairs'));
        await settle();
        bloc.add(const SwitchFlipped('s1'));
      },
      expect: () => [
        isA<RoomReady>().having((s) => s.short, 'short', isEmpty),
        isA<RoomReady>()
            .having((s) => s.check.mcbTripped, 'tripped', isTrue)
            .having((s) => s.short, 'short', hasLength(2)),
      ],
    );

    blocTest<RoomBloc, RoomState>(
      'rewiring drops the walk and its replay',
      setUp: () => when(() => repo.load(any()))
          .thenAnswer((_) async => Ok(stairRoom(placed: stairsOneTraveller))),
      build: build,
      act: (bloc) async {
        bloc.add(const RoomStarted('stairs'));
        await settle();
        bloc.add(const TestPressed());
        bloc.add(const WalkFinished());
        bloc.add(const ReplayRequested(3));
        bloc.add(const UndoPressed());
      },
      skip: 4,
      expect: () => [
        isA<RoomReady>()
            .having((s) => s.walk, 'walk', isNull)
            .having((s) => s.walkPlaying, 'playing', isFalse)
            .having((s) => s.replay, 'replay', isNull),
      ],
    );

    blocTest<RoomBloc, RoomState>(
      'a level without a walk replays a failed case with no walker',
      setUp: () =>
          when(() => repo.load(any()))
              .thenAnswer((_) async => Ok(room.copyWith(wiring: Wiring()))),
      build: build,
      act: (bloc) async {
        bloc.add(const RoomStarted('demo'));
        await settle();
        bloc.add(const TestPressed());
        await settle();
        bloc.add(const ReplayRequested(99));
        bloc.add(const ReplayRequested(1));
      },
      skip: 2,
      expect: () => [
        isA<RoomReady>()
            .having((s) => s.walkPlaying, 'no walk', isFalse)
            .having((s) => s.replay?.index, 'row', 1)
            .having((s) => s.replay?.stop, 'no walker', isNull)
            .having((s) => s.replay?.before, 'no before', isNull),
      ],
    );
  });
}

int _today() => LocalDay.of(clock.now()).index;

/// Hints found on the test's own isolate.
class InlineHintSource implements HintDataSource {
  const InlineHintSource();

  @override
  Future<HintOutcome> find(Level level, Wiring wiring) async =>
      const HintFinder().find(level, wiring);
}
