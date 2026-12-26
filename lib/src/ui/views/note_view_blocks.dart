import 'package:flutter/widgets.dart';
import 'package:niman/src/markdown/render/fence_scope.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/views/view_block_view.dart';

/// Draws the `view` fences of the note at [notePath] as the notes they ask for
/// (#1599): the note's surfaces — read and `live` — put one in their scope.
///
/// Two of them are the same while they stand for the same note, so the scope
/// does not tell its readers to draw again for a rebuild that changed nothing.
@immutable
final class NoteViewBlocks implements FenceBuilder {
  /// The fences of the note at library-relative [notePath], asked of the
  /// library of [sheets].
  const new({required this.sheets, required this.notePath, this.onEdit});

  /// The library.
  final ProjectSheets sheets;

  /// The note, library-relative.
  final String notePath;

  /// Opens the editor on the fence that opens on a line of the note; null
  /// where nothing is edited.
  final void Function(int fenceLine)? onEdit;

  @override
  Widget build(
    BuildContext context, {
    required String source,
    required MarkdownTheme theme,
    void Function(int line)? onTapSource,
    int? fenceLine,
  }) => ViewBlockView(
    sheets: sheets,
    notePath: notePath,
    source: source,
    spacing: theme.blockSpacing,
    onTapSource: onTapSource,
    onEdit: fenceLine == null || onEdit == null
        ? null
        : () => onEdit!(fenceLine),
  );

  @override
  bool operator ==(Object other) =>
      other is NoteViewBlocks &&
      identical(other.sheets, sheets) &&
      other.notePath == notePath &&
      other.onEdit == onEdit;

  @override
  int get hashCode => Object.hash(sheets, notePath, onEdit);
}
