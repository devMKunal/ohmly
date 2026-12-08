import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/features/room/presentation/widgets/close_up/fitting_symbol_painter.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

void main() {
  Future<RenderObject> pump(WidgetTester tester, FittingKind kind) async {
    await tester.pumpWidget(
      Center(
        child: CustomPaint(
          key: const ValueKey('symbol'),
          size: const Size(84, 30),
          painter: FittingSymbolPainter(
            kind: kind,
            textStyle: const TextStyle(fontSize: 8),
          ),
        ),
      ),
    );
    return tester.renderObject(find.byKey(const ValueKey('symbol')));
  }

  testWidgets('the intermediate switch draws its straight pairs and the '
      'crossed pair a flip makes', (tester) async {
    final symbol = await pump(tester, FittingKinds.intermediate);
    bool line(Object? method, List<Object?> args, Offset a, Offset b) =>
        method == #drawLine && args[0] == a && args[1] == b;
    for (final (a, b) in const [
      // Straight: A1-B1 on top, A2-B2 below.
      (Offset(26, 6), Offset(58, 6)),
      (Offset(26, 24), Offset(58, 24)),
      // Crossed, after a flip.
      (Offset(26, 8), Offset(58, 22)),
      (Offset(26, 22), Offset(58, 8)),
    ]) {
      expect(
        symbol,
        paints..something((m, args) => line(m, args, a, b)),
        reason: '$a-$b',
      );
    }
  });

  testWidgets('the junction draws its conductors meeting at a dot', (
    tester,
  ) async {
    final symbol = await pump(tester, FittingKinds.junction);
    expect(
      symbol,
      paints..circle(x: 42, y: 15, radius: 4, style: PaintingStyle.fill),
    );
    expect(symbol, paintsExactlyCountTimes(#drawLine, 3));
  });

  testWidgets('a kind without a symbol draws nothing', (tester) async {
    final symbol = await pump(tester, FittingKinds.fuse);
    expect(symbol, paintsExactlyCountTimes(#drawLine, 0));
  });
}
