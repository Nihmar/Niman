/// The blocks of the read view as they were last drawn, handed back while
/// nothing they are drawn from has changed.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/links/link_preview.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/read_block.dart';
import 'package:niman/src/markdown/render/block_view.dart';
import 'package:niman/src/markdown/render/inline_spans.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';

/// Makes the read view's blocks, and hands a block's last widget back while a
/// new one would draw the same.
///
/// The pane builds when the note changed, and gave every block on screen a new
/// widget, which the framework builds again whatever is in it. The callbacks
/// the pane is given are closures of its owner's last build, so a block is
/// given ones of its own that ask the pane when they are called.
final class ReadBlockViews {
  /// The blocks of the pane [_view] is the widget of, now.
  new(this._view);

  final MarkdownReadView Function() _view;

  /// By the block's reading, which is another when the block is, or by the
  /// piece of it drawn.
  final Expando<BlockView> _drawn = Expando<BlockView>();

  late final LinkPreviewHooks _preview = (
    onEnter: (link, at) => _view().linkPreview?.onEnter(link, at),
    onExit: () => _view().linkPreview?.onExit(),
    onLongPress: _longPress,
  );
  late final LinkPreviewHooks _previewNoPress = (
    onEnter: _preview.onEnter,
    onExit: _preview.onExit,
    onLongPress: null,
  );

  void _tapLink(String text, String? href) =>
      _view().onTapLink?.call(text, href);
  void _tapWikiLink(String inner) => _view().onTapWikiLink?.call(inner);
  void _toggleTask(int line) => _view().onToggleTask?.call(line);
  void _longPress(PreviewLink link) =>
      _view().linkPreview?.onLongPress?.call(link);

  /// The widget of the block read as [read], or of the [piece] of it that
  /// covers those lines.
  BlockView of(
    ReadBlock read, {
    required Block? piece,
    required MarkdownTheme theme,
    required double availableWidth,
    required int outerItems,
    required bool indented,
    required double blankLines,
  }) {
    final view = _view();
    final preview = view.linkPreview;
    final now = BlockView(
      read: read,
      tableLines: piece == null
          ? null
          : (
              start: piece.startLine - read.block.startLine,
              end: piece.endLine - read.block.startLine,
            ),
      theme: theme,
      mathCache: view.mathCache,
      availableWidth: availableWidth,
      onTapLink: view.onTapLink == null ? null : _tapLink,
      onTapWikiLink: view.onTapWikiLink == null ? null : _tapWikiLink,
      deadLinks: view.deadLinks,
      linkPreview: preview == null
          ? null
          : preview.onLongPress == null
          ? _previewNoPress
          : _preview,
      embedResolver: view.embedResolver,
      onToggleTask: view.onToggleTask == null ? null : _toggleTask,
      outerItems: outerItems,
      indented: indented,
      blankLines: blankLines,
    );
    final last = _drawn[piece ?? read];
    if (last != null && drawAlike(last, now)) return last;
    return _drawn[piece ?? read] = now;
  }

  /// Whether [a] and [b] draw the same, field by field.
  @visibleForTesting
  static bool drawAlike(BlockView a, BlockView b) =>
      identical(a.read, b.read) &&
      a.theme == b.theme &&
      a.mathCache == b.mathCache &&
      a.availableWidth == b.availableWidth &&
      a.onTapLink == b.onTapLink &&
      a.onTapWikiLink == b.onTapWikiLink &&
      a.deadLinks == b.deadLinks &&
      a.linkPreview == b.linkPreview &&
      a.embedResolver == b.embedResolver &&
      a.embedImages == b.embedImages &&
      a.onToggleTask == b.onToggleTask &&
      a.printed == b.printed &&
      a.tableLines == b.tableLines &&
      a.outerItems == b.outerItems &&
      a.indented == b.indented &&
      a.blankLines == b.blankLines;
}
