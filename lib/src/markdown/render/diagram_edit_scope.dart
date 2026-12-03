import 'package:flutter/widgets.dart';

/// What a diagram's Edit button calls (#1415): the note's way of reopening
/// the block whose fence opens on a line.
///
/// A scope, as `TodoBlockScope` is, so the diagram view needs nothing from
/// the note above it: without one — an export, a preview with no note
/// behind it — a diagram has no Edit button.
final class DiagramEditScope extends InheritedWidget {
  /// A scope over [child] calling [onEdit] with the 0-based line of the
  /// fence's opening; null offers no editing.
  const new({required this.onEdit, required super.child, super.key});

  /// Reopens the block whose fence opens on the line, or null.
  final void Function(int fenceLine)? onEdit;

  /// The nearest scope's callback, or null; the caller is rebuilt when it
  /// changes.
  static void Function(int fenceLine)? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DiagramEditScope>()?.onEdit;

  @override
  bool updateShouldNotify(DiagramEditScope oldWidget) =>
      onEdit != oldWidget.onEdit;
}
