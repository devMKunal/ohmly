import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/features/room/presentation/widgets/current_pulse.dart';
import 'package:ohmly/features/room/presentation/widgets/wire_paint.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  Animation<double>? seen;
  Widget host({required bool running, bool reduceMotion = false}) => MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: CurrentPulse(
      running: running,
      builder: (_, pulse) {
        seen = pulse;
        return const SizedBox();
      },
    ),
  );

  testWidgets('runs only while current flows', (tester) async {
    await tester.pumpWidget(host(running: true));
    expect(seen, isNotNull);
    final before = seen!.value;
    await tester.pump(const Duration(milliseconds: 200));
    expect(seen!.value, isNot(before));

    await tester.pumpWidget(host(running: false));
    expect(seen, isNull);
  });

  testWidgets('reduced motion keeps the pulses still', (tester) async {
    await tester.pumpWidget(host(running: true, reduceMotion: true));
    expect(seen, isNull);
  });

  test('pulses: one every spacing, shifted by the phase', () {
    final paint = WirePaint(
      geometry: LaneGeometry(
        LaneMap(nodes: const {}, edges: const [], ports: const {}),
        spacing: 0.05,
      ),
      width: 2,
      dash: 4,
      gap: 4,
      pulseSpacing: 20,
      pulseLength: 5,
    );
    final line = Path()
      ..moveTo(0, 0)
      ..lineTo(100, 0);
    int count(Path p) => p.computeMetrics().length;
    // Pulses start at 0, 20, ... 80: five of them.
    expect(count(paint.pulses(line, 0)), 5);
    // Half a spacing on: the heads sit at 10, 30, ... 90.
    expect(paint.pulses(line, 0.5).getBounds().left, closeTo(5, 1e-6));
    // A pulse still entering the wire shows only its head.
    final entering = paint.pulses(line, 0.1).computeMetrics().first;
    expect(entering.length, closeTo(2, 1e-6));
  });
}
