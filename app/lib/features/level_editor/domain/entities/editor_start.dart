import 'package:equatable/equatable.dart';
import 'package:ohmly_domain/ohmly_domain.dart';

/// What the editor offers to open: the bundled levels and the scene art a
/// new level can use.
final class EditorStart extends Equatable {
  const EditorStart({required this.levelIds, required this.scenes});

  final List<String> levelIds;
  final List<SceneRef> scenes;

  @override
  List<Object?> get props => [levelIds, scenes];
}
