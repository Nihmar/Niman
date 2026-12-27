/// A block of the read view with a bookmark's ribbon beside it (#1573).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// [child], a block, with the ribbon in the margin before it when it is
/// [bookmarked]: beside its first line, [lineHeight] high.
///
/// The ribbon takes no room of the block's. A block is in one of these
/// whether it has a ribbon or not, so that a bookmark put or taken away leaves
/// it where it is in the tree, and the text selected in it selected.
final class RibbonedBlock extends StatelessWidget {
  /// The block, and whether it is bookmarked.
  const new({
    required this.bookmarked,
    required this.lineHeight,
    required this.child,
    super.key,
  });

  /// Whether the block has the ribbon.
  final bool bookmarked;

  /// How high a line of the text is.
  final double lineHeight;

  /// The block.
  final Widget child;

  /// The ribbon's width, and the room between it and the text: the two fit in
  /// the least margin a page has (`NoteColumn.textInset`).
  static const double width = 9;
  static const double _gap = 5;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    fit: StackFit.passthrough,
    children: [
      child,
      if (bookmarked)
        PositionedDirectional(
          start: -(width + _gap),
          top: 0,
          width: width,
          height: lineHeight,
          child: const BookmarkRibbon(),
        ),
    ],
  );
}

/// The ribbon a bookmarked place has, in the box it is given.
final class BookmarkRibbon extends StatelessWidget {
  /// The ribbon.
  const new() : super(key: const Key('bookmark-ribbon'));

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Semantics(
      label: AppStrings.bookmark,
      child: CustomPaint(
        painter: _Ribbon(Theme.of(context).colorScheme.primary),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

/// The ribbon, in the middle of its line: twelve wide and eighteen high, its
/// foot cut in to a point.
final class _Ribbon extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 12;
    final height = 18 * unit;
    final top = (size.height - height) / 2;
    canvas.drawPath(
      Path()
        ..moveTo(0, top)
        ..lineTo(size.width, top)
        ..lineTo(size.width, top + height)
        ..lineTo(size.width / 2, top + height - 5 * unit)
        ..lineTo(0, top + height)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Ribbon oldDelegate) => color != oldDelegate.color;
}
