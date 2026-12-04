import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

/// A room the player wires: fixed fittings plus the current wiring.
class Room extends Equatable {
  const Room({
    required this.id,
    required this.title,
    required this.fittings,
    required this.wiring,
  });

  final String id;
  final String title;
  final List<Fitting> fittings;
  final Wiring wiring;

  Iterable<Fitting> get switches => fittings.where((f) => f.kind.isSwitch);
  Iterable<Fitting> get loads => fittings.where((f) => f.kind.load != null);

  Room copyWith({Wiring? wiring}) => Room(
    id: id,
    title: title,
    fittings: fittings,
    wiring: wiring ?? this.wiring,
  );

  @override
  List<Object?> get props => [id, title, fittings, wiring.given, wiring.placed];
}
