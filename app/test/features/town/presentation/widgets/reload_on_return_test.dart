import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ohmly/features/town/presentation/widgets/reload_on_return.dart';

void main() {
  testWidgets('calls back when a page above it closes', (tester) async {
    final observer = RouteObserver<ModalRoute<void>>();
    var returns = 0;
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        navigatorObservers: [observer],
        home: ReloadOnReturn(
          observer: observer,
          onReturn: () => returns++,
          child: const Text('town'),
        ),
      ),
    );
    expect(returns, 0);

    navigator.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const Text('street')),
    );
    await tester.pumpAndSettle();
    expect(returns, 0);

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(returns, 1);
  });
}
