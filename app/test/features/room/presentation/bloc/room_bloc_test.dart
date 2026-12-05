import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/error/failure.dart';
import 'package:ohmly/core/error/result.dart';
import 'package:ohmly/features/progress/data/models/level_progress_model.dart';
import 'package:ohmly/features/progress/data/repositories/draft_repository_impl.dart';
import 'package:ohmly/features/progress/data/repositories/progress_repository_impl.dart';
import 'package:ohmly/features/progress/domain/entities/level_progress.dart';
import 'package:ohmly/features/progress/domain/usecases/clear_draft.dart';
import 'package:ohmly/features/progress/domain/usecases/load_draft.dart';
import 'package:ohmly/features/progress/domain/usecases/load_level_progress.dart';
import 'package:ohmly/features/progress/domain/usecases/record_level_result.dart';
import 'package:ohmly/features/progress/domain/usecases/save_draft.dart';
import 'package:ohmly/features/room/domain/usecases/apply_saved_wires.dart';
import 'package:ohmly/features/room/domain/entities/room.dart';
import 'package:ohmly/features/room/domain/repositories/room_repository.dart';
import 'package:ohmly/features/room/domain/usecases/flip_switch.dart';
import 'package:ohmly/features/room/domain/usecases/pick_screw.dart';
import 'package:ohmly/features/room/domain/usecases/rate_room.dart';
import 'package:ohmly/features/room/domain/usecases/route_room.dart';
import 'package:ohmly/features/room/domain/usecases/run_room_check.dart';
import 'package:ohmly/features/room/domain/usecases/run_walk_test.dart';
import 'package:ohmly/features/room/domain/usecases/trace_current.dart';
import 'package:ohmly/features/room/domain/usecases/undo_wire.dart';
import 'package:ohmly/features/room/presentation/bloc/room_bloc.dart';
import 'package:ohmly/features/room/presentation/bloc/room_event.dart';
import 'package:ohmly/features/room/presentation/bloc/room_state.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

class _MockRepo extends Mock implements RoomRepository {}

class _MockRecord extends Mock implements RecordLevelResult {}

final clock = FixedClock(DateTime.utc(2026, 12, 5));

DraftRepositoryImpl _drafts(InMemoryDraftSource s) =>
    DraftRepositoryImpl(s, RecordingErrorReporter());

void main() {
  late _MockRepo repo;
  late _MockRecord record;
  late Room room;
  late InMemoryDraftSource drafts;
  late InMemoryProgressSource progress;

  setUpAll(() {
    registerFallbackValue(Bulbs.none);
    registerFallbackValue(Wiring.empty);
  });

  setUp(() async {
    repo = _MockRepo();
    record = _MockRecord();
    drafts = InMemoryDraftSource();
    progress = InMemoryProgressSource();
    when(
      () => record(
        levelId: any(named: 'levelId'),
        bulbs: any(named: 'bulbs'),
        wiring: any(named: 'wiring'),
      ),
    ).thenAnswer((_) async => const Ok(null));
    room = await demoRoom();
  });

  RoomBloc build({RecordLevelResult? recorder}) => RoomBloc(
    repository: repo,
    check: const RunRoomCheck(CircuitSimulator()),
    traceCurrent: const TraceCurrent(CurrentFlow()),
    flipSwitch: FlipSwitch(),
    runWalkTest: const RunWalkTest(ScenarioRunner()),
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
  );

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
      verify: (_) => expect(drafts.drafts['blank'], [Wire(dbP, s1A)]),
    );

    blocTest<RoomBloc, RoomState>(
      'reopening a level resumes its draft',
      setUp: () => drafts.drafts['blank'] = [Wire(dbP, s1A)],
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
      setUp: () => drafts.drafts['blank'] = [
        Wire(dbP, s1A),
        Wire.parse('db.P', 'gone.X'),
      ],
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
      setUp: () => drafts.drafts['blank'] = [Wire(dbP, s1A)],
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
      drafts.drafts[room.id] = room.wiring.placed.toList();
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
}
