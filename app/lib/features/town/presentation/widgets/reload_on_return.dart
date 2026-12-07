import 'package:material_ui/material_ui.dart';

/// Calls [onReturn] each time the page holding [child] is shown again
/// after a page above it closes, so it can show what changed meanwhile
/// (bulbs earned in a room reached through a street, say).
class ReloadOnReturn extends StatefulWidget {
  const ReloadOnReturn({
    super.key,
    required this.observer,
    required this.onReturn,
    required this.child,
  });

  final RouteObserver<ModalRoute<void>> observer;
  final VoidCallback onReturn;
  final Widget child;

  @override
  State<ReloadOnReturn> createState() => _ReloadOnReturnState();
}

class _ReloadOnReturnState extends State<ReloadOnReturn> with RouteAware {
  ModalRoute<void>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route) {
      if (_route != null) widget.observer.unsubscribe(this);
      _route = route;
      if (route != null) widget.observer.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    widget.observer.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() => widget.onReturn();

  @override
  Widget build(BuildContext context) => widget.child;
}
