/// The book and what is laid around it (#621): the row, or in its place the
/// hairline of the progress, or the player of a book read aloud — and, in
/// full screen, the row floating over the text, with the clock and the
/// battery over the hairline when the reader asked for them (#1414).
///
/// Where the screen is not whole the row takes a row of its own under the
/// book, and the hairline the same, smaller. In full screen the book keeps
/// the room the hairline leaves, and the row comes over it: a Material
/// surface at the book's bottom that resizes nothing, so the text stays
/// where it is read. A pointer that rests over the bottom band brings it,
/// and leaves it.
library;

import 'package:flutter/material.dart';

/// The layout of one book's pane.
final class EpubChrome extends StatelessWidget {
  /// Lays [book] out with its [row], its [hairline] and its [player].
  const new({
    required this.book,
    required this.row,
    required this.hairline,
    required this.player,
    required this.shown,
    required this.floating,
    required this.inOverlay,
    required this.onScroll,
    required this.onPointer,
    this.status,
    super.key,
  });

  /// The height of the band at the screen's bottom a pointer shows the row
  /// from: the least the row is, so that the row always covers it.
  static const double bandHeight = kMinInteractiveDimension;

  /// The book.
  final Widget book;

  /// The book's row.
  final Widget row;

  /// The progress as a hairline; null while the book is read, or when it
  /// has no text, and the row stays.
  final Widget? hairline;

  /// The clock and battery over the book in full screen (#1414), above the
  /// hairline; null where the reader did not ask for them.
  final Widget? status;

  /// The player of a book read aloud, while the voice reads: it is the
  /// control of something under way, and takes the place of the row and of
  /// the hairline.
  final Widget? player;

  /// Whether the controls are shown.
  final bool shown;

  /// Whether the row floats over the book rather than takes a row.
  final bool floating;

  /// Whether the pane is over the shell, where the system's top and sides
  /// are the pane's to keep clear of.
  final bool inOverlay;

  /// The reader dragged the page.
  final VoidCallback onScroll;

  /// A pointer came over the band, or left the row: whether it is over.
  final void Function({required bool over}) onPointer;

  @override
  Widget build(BuildContext context) {
    // Without a hairline the row is all there is to bring the controls.
    final withRow = player == null && (shown || hairline == null);
    final statusLine = status;
    final Widget? bottom;
    if (player != null) {
      bottom = player;
    } else if (withRow && !floating) {
      bottom = row;
    } else if (statusLine != null) {
      bottom = Column(
        mainAxisSize: MainAxisSize.min,
        children: [statusLine, ?hairline],
      );
    } else {
      bottom = hairline;
    }
    final page = NotificationListener<ScrollStartNotification>(
      onNotification: (start) {
        if (start.dragDetails != null) onScroll();
        return false;
      },
      child: Column(
        children: [
          Expanded(child: book),
          ?bottom,
        ],
      ),
    );
    final kept = inOverlay ? SafeArea(bottom: false, child: page) : page;
    if (!floating || player != null) return kept;
    return Stack(
      children: [
        Positioned.fill(child: kept),
        if (withRow)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: MouseRegion(
              onExit: (_) => onPointer(over: false),
              child: Material(
                elevation: 3,
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                child: row,
              ),
            ),
          )
        else
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: bandHeight + MediaQuery.paddingOf(context).bottom,
            child: MouseRegion(
              hitTestBehavior: HitTestBehavior.translucent,
              onEnter: (_) => onPointer(over: true),
            ),
          ),
      ],
    );
  }
}
