/// The `todo` and `view` fences of a page drawn as what they were at the moment
/// of the export, for the PDF drawn as pictures (#1152, #1599).
library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:niman/src/export/printed_fence.dart';
import 'package:niman/src/export/printed_todo_block.dart';
import 'package:niman/src/export/printed_view.dart';
import 'package:niman/src/markdown/render/fence_scope.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';

const String _openBox = '☐';
const String _doneBox = '☑';
const double _picture = 120;
const Color _failed = Color(0xFFE45649);

/// Draws a fence as its [PrintedFence]: the head, then what it lists — the page
/// the printed HTML makes, in the theme's own type, with no Material to lean
/// on: the offscreen layout has none.
final class PrintedFenceBuilder implements FenceBuilder {
  /// A builder of the fences called [language], over what the export found.
  /// [pictures] are those of the `view` blocks, decoded: the offscreen layout
  /// has no frame to wait for one in.
  const new(this.language, this.fences, {this.pictures = const {}});

  /// The name of the fences it draws.
  final String language;

  /// The answers, by `fenceKey`.
  final PrintedFences fences;

  /// The pictures, by their bytes.
  final Map<Uint8List, ui.Image> pictures;

  @override
  Widget? build(
    BuildContext context, {
    required String source,
    required MarkdownTheme theme,
    void Function(int line)? onTapSource,
    int? fenceLine,
  }) => switch (fences[fenceKey(fenceSource(language, source))]) {
    final PrintedTodoBlock block => _box(
      theme,
      head: block.head,
      problems: block.problems,
      empty: block.empty,
      body: [
        for (final (:done, :text) in block.tasks)
          Text(
            '${done ? _doneBox : _openBox} $text',
            style: done
                ? theme.body.copyWith(
                    color: theme.markerDim,
                    decoration: TextDecoration.lineThrough,
                  )
                : theme.body,
          ),
      ],
    ),
    final PrintedView view => _box(
      theme,
      head: view.head,
      problems: view.problems,
      empty: view.empty,
      body: [_table(view, theme)],
    ),
    _ => null,
  };

  Widget _box(
    MarkdownTheme theme, {
    required String head,
    required List<String> problems,
    required String? empty,
    required List<Widget> body,
  }) {
    final line = theme.body;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: theme.blockSpacing / 2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: problems.isEmpty ? theme.tableBorder : _failed,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Padding(
          padding: EdgeInsets.all(theme.codePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(head, style: line.copyWith(fontWeight: FontWeight.w600)),
              for (final problem in problems)
                Text(problem, style: line.copyWith(color: _failed)),
              if (problems.isEmpty)
                if (empty != null)
                  Text(empty, style: line.copyWith(color: theme.markerDim))
                else
                  ...body,
            ],
          ),
        ),
      ),
    );
  }

  Widget _table(PrintedView view, MarkdownTheme theme) {
    final bold = theme.body.copyWith(fontWeight: FontWeight.w600);
    final columns = view.counts ? 2 : view.labels.length;
    TableRow line(List<Widget> cells) => TableRow(
      children: [
        for (var at = 0; at < columns; at++)
          Padding(
            padding: theme.tableCellPadding,
            child: at < cells.length ? cells[at] : const SizedBox.shrink(),
          ),
      ],
    );
    TableRow words(List<String> cells, TextStyle style) =>
        line([for (final cell in cells) Text(cell, style: style)]);
    return Table(
      border: TableBorder(
        horizontalInside: BorderSide(color: theme.tableBorder),
      ),
      children: [
        if (!view.counts) words(view.labels, bold),
        for (final group in view.groups) ...[
          if (view.counts)
            words([group.name ?? '', '${group.count}'], theme.body)
          else if (group.name case final name?)
            words(['$name · ${group.count}'], bold),
          for (final row in group.rows)
            line([
              for (final (:text, :picture) in row)
                if (pictures[picture] case final image?)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _picture,
                        maxHeight: _picture,
                      ),
                      child: RawImage(image: image),
                    ),
                  )
                else
                  Text(text, style: theme.body),
            ]),
        ],
      ],
    );
  }
}
