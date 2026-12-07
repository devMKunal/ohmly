import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/core/constants/app_strings.dart';
import 'package:ohmly/features/hints/presentation/widgets/hint_button.dart';

void main() {
  Future<int> pump(
    WidgetTester tester, {
    int? tokens,
    bool busy = false,
  }) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HintButton(tokens: tokens, busy: busy, onPressed: () => taps++),
        ),
      ),
    );
    await tester.tap(find.byType(OutlinedButton));
    return taps;
  }

  testWidgets('shows the tokens left and takes a tap', (tester) async {
    expect(await pump(tester, tokens: 3), 1);
    expect(find.text('${AppStrings.hint} · 3'), findsOneWidget);
  });

  testWidgets('with no tokens it still takes a tap, to say why', (
    tester,
  ) async {
    expect(await pump(tester, tokens: 0), 1);
  });

  testWidgets('off while busy, with a spinner', (tester) async {
    expect(await pump(tester, tokens: 2, busy: true), 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('off when the tokens could not be read', (tester) async {
    expect(await pump(tester), 0);
    expect(find.text(AppStrings.hint), findsOneWidget);
  });
}
