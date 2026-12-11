/// The pages of a document as a grid of thumbnails (#1420, #1472): the page
/// being read outlined, a tap going to the page. A comic's and a PDF's
/// share it; each brings its own thumbnail.
///
/// A sheet from the bottom on a phone, a dialog where a pointer is. A grid is
/// a lazy list, which a pop-up menu cannot hold (it measures its rows), so
/// this is not `showActionSheet`; the thumbnails are built as they scroll
/// into view.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// How many thumbnails sit in a row.
const int _columns = 3;

/// The height over the width of a cell: a page, and its number under it.
const double _cellRatio = 0.6;

const double _gapAcross = 12;
const double _gapDown = 14;
const double _inset = 20;

/// The height of the page number under a thumbnail, and its gap.
const double _labelHeight = 22;

/// Builds the picture of [page] (from 0), to fill [box].
typedef PageThumbnail = Widget Function(
  BuildContext context,
  int page,
  Size box,
);

/// Shows the [pageCount] pages under [title], the page [current] (from 0)
/// outlined, each drawn by [thumbnail]; resolves to the page picked, from
/// 0, or null when it was dismissed.
///
/// [sheetKey] marks the sheet, and a cell is `Key('$cellKey$page')`.
Future<int?> showPagesSheet(
  BuildContext context, {
  required String title,
  required int pageCount,
  required int current,
  required PageThumbnail thumbnail,
  required String sheetKey,
  required String cellKey,
}) {
  return showPanelSheet<int>(
    context,
    sheetKey: sheetKey,
    panel: PagesPanel(
      title: title,
      pageCount: pageCount,
      current: current,
      thumbnail: thumbnail,
      cellKey: cellKey,
    ),
  );
}

/// Shows [panel] in a sheet from the bottom on a phone and a dialog where a
/// pointer is, marked [sheetKey]: for what is a lazy list, which a pop-up
/// menu cannot hold (it measures its rows). Resolves to what the panel
/// pops with, or null when it was dismissed.
Future<T?> showPanelSheet<T>(
  BuildContext context, {
  required String sheetKey,
  required Widget panel,
}) {
  final height = MediaQuery.sizeOf(context).height;
  if (pointerDense(Theme.of(context))) {
    return showDialog<T>(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          key: Key(sheetKey),
          width: 480,
          height: math.min(640, height * 0.8),
          child: panel,
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SizedBox(key: Key(sheetKey), height: height * 0.8, child: panel),
    ),
  );
}

/// The title and the grid.
final class PagesPanel extends StatefulWidget {
  /// The panel of [pageCount] pages.
  const new({
    required this.title,
    required this.pageCount,
    required this.current,
    required this.thumbnail,
    required this.cellKey,
    super.key,
  });

  /// The title over the grid.
  final String title;

  /// How many pages there are.
  final int pageCount;

  /// The page being read, from 0.
  final int current;

  /// Draws a page.
  final PageThumbnail thumbnail;

  /// The prefix of each cell's key.
  final String cellKey;

  @override
  State<PagesPanel> createState() => _PagesPanelState();
}

final class _PagesPanelState extends State<PagesPanel> {
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ActionSheetTitle(widget.title),
      Expanded(
        child: LayoutBuilder(
          builder: (context, box) {
            final cell =
                (box.maxWidth - 2 * _inset - (_columns - 1) * _gapAcross) /
                _columns;
            final row = cell / _cellRatio + _gapDown;
            // Opens with the page being read in the middle of the grid.
            final offset = math.max<double>(
              0,
              (widget.current ~/ _columns) * row - (box.maxHeight - row) / 2,
            );
            return GridView.builder(
              controller: _scroll ??= ScrollController(
                initialScrollOffset: offset,
              ),
              padding: const EdgeInsets.fromLTRB(_inset, 0, _inset, _inset),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _columns,
                mainAxisSpacing: _gapDown,
                crossAxisSpacing: _gapAcross,
                childAspectRatio: _cellRatio,
              ),
              itemCount: widget.pageCount,
              itemBuilder: (context, page) => _Cell(
                key: Key('${widget.cellKey}$page'),
                page: page,
                current: page == widget.current,
                picture: widget.thumbnail(
                  context,
                  page,
                  Size(cell, cell / _cellRatio - _labelHeight),
                ),
              ),
            );
          },
        ),
      ),
    ],
  );
}

/// One page: its picture, outlined when it is the one being read, and its
/// number.
final class _Cell extends StatelessWidget {
  const new({
    required this.page,
    required this.current,
    required this.picture,
    super.key,
  });

  final int page;
  final bool current;
  final Widget picture;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => Navigator.of(context).pop(page),
      child: Column(
        children: [
          Expanded(
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  width: current ? 2 : 1,
                  color: current
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outlineVariant,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: picture,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${page + 1}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: current
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: current ? FontWeight.w600 : null,
            ),
          ),
        ],
      ),
    );
  }
}
