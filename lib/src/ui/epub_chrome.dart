/// The book and what is laid around it (#621): the row, or in its place the
/// hairline of the progress, or the player of a book read aloud — and, in
/// full screen, the row floating over the text, and the clock and the
/// battery where the system's status bar was when the reader asked for them
/// (#1414): in the band the bar leaves, at the screen's top.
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
    this.sign,
    this.find,
    this.strip,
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

  /// The clock and battery in full screen (#1414), in the band the system's
  /// status bar leaves; null where the reader did not ask for them.
  final Widget? status;

  /// The sign that the book is read in incognito: a strip over it, or, in
  /// full screen, what goes in the page's corner. Null while it is not.
  final Widget? sign;

  /// The find bar (#1498), over the book; null while it is shut.
  final Widget? find;

  /// What the reader says of changes made to the book and not saved
  /// (#1535), over the book; null when there are none.
  final Widget? strip;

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

  /// The line in the band the system's status bar leaves (#1414): the bar
  /// is gone in full screen, and the clock and the battery take its place,
  /// at its ends, rather than sit under the room it kept.
  Widget? _statusBar(BuildContext context) {
    final line = status;
    if (line == null) return null;
    final band = MediaQuery.paddingOf(context).top;
    // A bar the platform does not reserve room for: the line is all there
    // is, and keeps its own height.
    if (band <= 0) return line;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: band),
      // A line taller than the band — a large text size — is kept whole.
      child: Align(heightFactor: 1, child: line),
    );
  }

  /// [page] with the [sign] in its corner, over the text.
  Widget _cornered(Widget page) => switch (sign) {
    final sign? => Stack(
      fit: StackFit.passthrough,
      children: [
        page,
        PositionedDirectional(top: 8, end: 8, child: sign),
      ],
    ),
    null => page,
  };

  @override
  Widget build(BuildContext context) {
    // Without a hairline the row is all there is to bring the controls.
    final withRow = player == null && (shown || hairline == null);
    final Widget? bottom;
    if (player != null) {
      bottom = player;
    } else if (withRow && !floating) {
      bottom = row;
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
          ?_statusBar(context),
          if (!floating) ?sign,
          ?strip,
          ?find,
          Expanded(child: floating ? _cornered(book) : book),
          ?bottom,
        ],
      ),
    );
    // The line takes the room the safe area would keep for the bar, not a
    // row of its own under it: the text stays where it is either way.
    final kept = inOverlay
        ? SafeArea(top: status == null, bottom: false, child: page)
        : page;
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
