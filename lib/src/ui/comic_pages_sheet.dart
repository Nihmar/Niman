/// The pages of a comic as a grid of thumbnails, from its row (#1420): the
/// page being read outlined, a tap going to the page.
///
/// A sheet from the bottom on a phone, a dialog where a pointer is. A grid is
/// a lazy list, which a pop-up menu cannot hold (it measures its rows), so
/// this is not `showActionSheet`; the thumbnails are decoded small, as they
/// scroll into view.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/comic_picture.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';

/// How many thumbnails sit in a row.
const int _columns = 3;

/// The height over the width of a cell: a page, and its number under it.
const double _cellRatio = 0.6;

const double _gapAcross = 12;
const double _gapDown = 14;
const double _inset = 20;

/// Shows the pages of [session], the page [current] (from 0) outlined;
/// resolves to the page picked, from 0, or null when it was dismissed.
Future<int?> showComicPages(
  BuildContext context,
  ComicSession session, {
  required int current,
}) {
  final panel = _ComicPagesPanel(session: session, current: current);
  final height = MediaQuery.sizeOf(context).height;
  if (pointerDense(Theme.of(context))) {
    return showDialog<int>(
      context: context,
      builder: (context) => Dialog(
        child: SizedBox(
          key: const Key('comic-pages-sheet'),
          width: 480,
          height: math.min(640, height * 0.8),
          child: panel,
        ),
      ),
    );
  }
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SizedBox(
        key: const Key('comic-pages-sheet'),
        height: height * 0.8,
        child: panel,
      ),
    ),
  );
}

/// The title and the grid.
final class _ComicPagesPanel extends StatefulWidget {
  const new({required this.session, required this.current});

  final ComicSession session;
  final int current;

  @override
  State<_ComicPagesPanel> createState() => _ComicPagesPanelState();
}

final class _ComicPagesPanelState extends State<_ComicPagesPanel> {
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
      ActionSheetTitle(AppStrings.ocrPagesTitle),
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
              itemCount: widget.session.pageCount,
              itemBuilder: (context, page) => _Thumbnail(
                session: widget.session,
                page: page,
                current: page == widget.current,
                box: Size(cell, cell / _cellRatio),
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
final class _Thumbnail extends StatelessWidget {
  const new({
    required this.session,
    required this.page,
    required this.current,
    required this.box,
  });

  final ComicSession session;
  final int page;
  final bool current;
  final Size box;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      key: Key('comic-page-$page'),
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
                child: ComicPicture(
                  session: session,
                  page: page,
                  box: Size(box.width, box.height - 22),
                ),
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
