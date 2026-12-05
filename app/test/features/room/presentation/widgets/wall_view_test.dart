import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/features/room/presentation/widgets/wall_view.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

import '../../../../helpers/fakes.dart';

void main() {
  testWidgets('paints the wall with every laid wire', (tester) async {
    final room = await demoRoom();
    final out = const LaneRouter().route(
      map: room.lanes!,
      fittings: room.fittings,
      wiring: room.wiring,
    ) as RouteLaidOut;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WallView(
            lanes: room.lanes!,
            fittings: room.fittings,
            routes: out.routes,
          ),
        ),
      ),
    );
    final painter =
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(WallView),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as WallPainter;
    expect(painter.routes, hasLength(3));
    expect(tester.takeException(), isNull);
  });

  test('the room gives the wire roles the wall draws with', () async {
    final roles = (await demoRoom()).roles;
    expect(roles[Wire.parse('lamp1.N', 'db.N')], WireRole.neutral);
    expect(roles[Wire.parse('db.P', 's1.A')], WireRole.phase);
  });
}
