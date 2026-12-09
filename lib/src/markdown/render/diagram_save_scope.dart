import 'package:flutter/widgets.dart';
import 'package:niman/src/diagrams/diagram_drawing.dart';
import 'package:niman/src/diagrams/diagram_image.dart';
import 'package:niman/src/diagrams/diagram_style.dart';

/// A diagram to save as an image: the drawing as the note shows it, the
/// format picked, and where its fence is, for the file's name.
typedef DiagramSaveRequest = ({
  DiagramDrawing drawing,
  DiagramStyle style,
  Color background,
  DiagramImageFormat format,
  String source,
  int? fenceLine,
});

/// What a diagram's Save as image button calls: the note's way of writing
/// one of its diagrams to a file.
///
/// A scope, as `DiagramEditScope` is, so the diagram view needs nothing from
/// the note above it: without one — an export, a preview with no library
/// behind it, the source mode — a diagram has no Save button.
final class DiagramSaveScope extends InheritedWidget {
  /// A scope over [child] calling [onSave] with the diagram to save; null
  /// offers no saving.
  const new({required this.onSave, required super.child, super.key});

  /// Saves a diagram, or null.
  final void Function(DiagramSaveRequest request)? onSave;

  /// The nearest scope's callback, or null; the caller is rebuilt when it
  /// changes.
  static void Function(DiagramSaveRequest request)? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DiagramSaveScope>()?.onSave;

  @override
  bool updateShouldNotify(DiagramSaveScope oldWidget) =>
      onSave != oldWidget.onSave;
}
