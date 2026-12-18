/// The pages of a document as the reader's panel lists them: how many, how
/// each is drawn, and where a pick goes. A comic's and a PDF's share it.
library;

import 'package:flutter/widgets.dart';

/// Builds the picture of [page] (from 0), to fill [box].
typedef PageThumbnail = Widget Function(
  BuildContext context,
  int page,
  Size box,
);

/// The pages of one file.
@immutable
final class ReaderPages {
  /// [count] pages, each drawn by [thumbnail], a pick going where [onPick]
  /// takes it, by the page's index from 0.
  const new({
    required this.count,
    required this.thumbnail,
    required this.onPick,
    required this.cellKey,
    required this.sheetKey,
  });

  /// How many pages there are.
  final int count;

  /// Draws a page.
  final PageThumbnail thumbnail;

  /// Goes to a page, from 0.
  final ValueChanged<int> onPick;

  /// The prefix of each cell's key.
  final String cellKey;

  /// The key of the sheet the pages open in, on a thumb.
  final String sheetKey;
}
