import 'package:equatable/equatable.dart';

/// A level file ready to save: its file name and text.
final class ExportedLevel extends Equatable {
  const ExportedLevel({required this.fileName, required this.text});

  final String fileName;
  final String text;

  @override
  List<Object?> get props => [fileName, text];
}
