/// A book turned a page at a time or scrolled, as the books' look asks: the
/// pane's side of the pages.
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/epub/epub_spacing.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/read_pages.dart';
import 'package:niman/src/ui/epub_own_look.dart';
import 'package:niman/src/ui/epub_paged_view.dart';
import 'package:niman/src/ui/epub_progress_line.dart';
import 'package:niman/src/ui/epub_theme.dart';

/// Turns the book of one pane.
final class EpubPager {
  /// Turns what [view] shows, and tells [onTurned] when the reader did.
  new({required this.own, required this.view, required this.onTurned});

  /// The look the book is drawn in.
  final EpubOwnLook own;

  /// The view the book is drawn by, while there is one.
  final MarkdownReadViewState? Function() view;

  /// The reader turned a page.
  final VoidCallback onTurned;

  final ReadPages _pages = ReadPages();

  /// Whether books are turned rather than scrolled.
  bool get on => own.look.spacing.isOn(EpubToggle.pages);

  /// [document] is the book now: each of its chapters opens a page.
  void open(EpubDocument document) =>
      _pages.openings = [for (final chapter in document.chapters) chapter.line];

  /// Whether the book's end is on screen, moved by [scroll].
  bool atEnd(ScrollController scroll) =>
      on ? _pages.atEnd : epubScrolledToEnd(scroll);

  /// The room around the text inside the view: a page's own is outside it
  /// above and below, where the text of the next must not show.
  EdgeInsets get padding => EdgeInsets.symmetric(
    vertical: on ? 0 : 8,
    horizontal: epubSideInset(own.look),
  );

  /// The book [builder] draws, turned or scrolled; [onCenterTap] hears the tap
  /// that turns nothing.
  Widget read({
    required VoidCallback onCenterTap,
    required Widget Function(EpubPageHand hand) builder,
  }) => on
      ? EpubPagedView(
          turn: ({required forward}) => view()?.turn(forward: forward) ?? false,
          pages: _pages,
          margin: own.look.spacing.of(EpubMeasure.margin),
          two: own.look.spacing.isOn(EpubToggle.twoPages),
          onTurned: onTurned,
          onCenterTap: onCenterTap,
          builder: builder,
        )
      : builder((
          pages: null,
          facing: false,
          tap: onCenterTap,
          turn: null,
          around: null,
        ));
}
