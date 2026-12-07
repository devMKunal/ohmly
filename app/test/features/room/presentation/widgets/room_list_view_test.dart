import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/features/progress/domain/entities/level_progress.dart';
import 'package:ohmly/features/room/presentation/bloc/room_list_cubit.dart';
import 'package:ohmly/features/room/presentation/bloc/room_list_state.dart';
import 'package:ohmly/features/room/presentation/widgets/glass_bulb.dart';
import 'package:ohmly/features/room/presentation/widgets/room_list_view.dart';
import 'package:ohmly/features/room/presentation/widgets/saved_bulbs.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

class _MockCubit extends MockCubit<RoomListState> implements RoomListCubit {}

void main() {
  testWidgets('a room row shows its saved bulbs', (tester) async {
    final room = await demoRoom();
    final cubit = _MockCubit();
    when(() => cubit.state).thenReturn(
      RoomListReady(
        [room],
        progress: {
          room.id: LevelProgress(
            levelId: room.id,
            bulbs: const Bulbs(solved: true, withinPar: false, noHints: true),
            bestWires: 4,
            updatedAt: DateTime.utc(2026, 12, 5),
          ),
        },
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<RoomListCubit>.value(
            value: cubit,
            child: const RoomListView(),
          ),
        ),
      ),
    );

    expect(find.text(room.title), findsOneWidget);
    expect(find.byType(SavedBulbs), findsOneWidget);
    final lit = tester
        .widgetList<GlassBulb>(find.byType(GlassBulb))
        .map((b) => b.lit)
        .toList();
    expect(lit, [true, false, true]);
    final label = tester
        .widget<Semantics>(
          find
              .descendant(
                of: find.byType(SavedBulbs),
                matching: find.byType(Semantics),
              )
              .first,
        )
        .properties
        .label;
    expect(label, '2 of 3 bulbs');
  });

  testWidgets('a locked room shows a lock instead of bulbs', (tester) async {
    final room = await demoRoom();
    final cubit = _MockCubit();
    when(() => cubit.state)
        .thenReturn(RoomListReady([room], locked: {room.id}));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<RoomListCubit>.value(
            value: cubit,
            child: const RoomListView(),
          ),
        ),
      ),
    );
    expect(find.text(AppStrings.lockedLevel), findsOneWidget);
    expect(find.byType(SavedBulbs), findsNothing);
  });
}
