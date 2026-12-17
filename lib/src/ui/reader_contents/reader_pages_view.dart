/// A reader's pages as the panel and the sheet show them (#1420, #1472): a
/// grid of thumbnails built as they come into view, the page being read
/// outlined, and kept in view as the reading goes on.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/reader_contents/reader_pages.dart';
import 'package:niman/src/ui/reader_contents/reader_panel_header.dart';
import 'package:niman/src/ui/strings.dart';

/// The least a thumbnail is wide: the columns are as many as fit.
const double _leastCell = 120;

/// The height over the width of a cell: a page, and its number under it.
const double _cellRatio = 0.6;

const double _gapAcross = 12;
const double _gapDown = 14;
const double _inset = 12;

/// The height of the page number under a thumbnail, and its gap.
const double _labelHeight = 22;

/// The grid of [pages], the page [current] (from 0) outlined.
///
/// Esc leaves, as it does in the contents: beside the text the panel stays
/// and the text has the keyboard.
final class ReaderPagesView extends StatefulWidget {
  /// The view.
  const new({
    required this.pages,
    required this.current,
    required this.onPick,
    required this.onLeave,
    this.onClose,
    this.keyboard = false,
    this.foot = 0,
    super.key,
  });

  /// The pages.
  final ReaderPages pages;

  /// The page being read, from 0.
  final ValueListenable<int> current;

  /// Goes to a page, from 0.
  final ValueChanged<int> onPick;

  /// Esc.
  final VoidCallback onLeave;

  /// The button that closes the panel; null for none.
  final VoidCallback? onClose;

  /// Whether the grid takes the keyboard as the panel opens.
  final bool keyboard;

  /// The height at the grid's bottom something else may cover.
  final double foot;

  @override
  State<ReaderPagesView> createState() => _ReaderPagesViewState();
}

/// How the grid is laid out at one width.
typedef _Grid = ({int columns, double cell, double row, double view});

final class _ReaderPagesViewState extends State<ReaderPagesView> {
  final FocusNode _focus = FocusNode(debugLabel: 'pages');
  ScrollController? _scroll;
  _Grid? _grid;

  /// Whether a pointer is over the grid: whoever is looking through it does
  /// not have it moved.
  bool _pointed = false;

  /// Whether the reading reached another page meanwhile.
  bool _missed = false;

  @override
  void initState() {
    super.initState();
    if (widget.keyboard) _focus.requestFocus();
    widget.current.addListener(_follow);
  }

  @override
  void didUpdateWidget(ReaderPagesView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.current, widget.current)) {
      oldWidget.current.removeListener(_follow);
      widget.current.addListener(_follow);
    }
  }

  @override
  void dispose() {
    widget.current.removeListener(_follow);
    _scroll?.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// The reading reached another page: it is brought into view when it has
  /// left it, and not under a pointer.
  void _follow() {
    _missed = _pointed;
    if (!_pointed) _bring();
  }

  void _bring() {
    final grid = _grid;
    final scroll = _scroll;
    if (grid == null || scroll == null || !scroll.hasClients) return;
    final position = scroll.position;
    final top = (widget.current.value ~/ grid.columns) * grid.row;
    final bottom = top + grid.row - _gapDown;
    if (top >= position.pixels - 0.5 &&
        bottom <= position.pixels + grid.view - widget.foot + 0.5) {
      return;
    }
    scroll.jumpTo(
      (top - (grid.view - widget.foot - grid.row) / 2).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!const SingleActivator(LogicalKeyboardKey.escape)
        .accepts(event, HardwareKeyboard.instance)) {
      return KeyEventResult.ignored;
    }
    widget.onLeave();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _focus,
    onKeyEvent: _onKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReaderPanelHeader(
          title: AppStrings.ocrPagesTitle,
          closeKey: const Key('reader-pages-close'),
          onClose: widget.onClose,
          count: ValueListenableBuilder(
            valueListenable: widget.current,
            builder: (context, current, _) => Text(
              '${current + 1} / ${widget.pages.count}',
              key: const Key('reader-pages-count'),
            ),
          ),
        ),
        Expanded(
          child: MouseRegion(
            onEnter: (_) => _pointed = true,
            onExit: (_) {
              _pointed = false;
              if (_missed) _follow();
            },
            child: LayoutBuilder(builder: _gridOf),
          ),
        ),
      ],
    ),
  );

  Widget _gridOf(BuildContext context, BoxConstraints box) {
    final across = box.maxWidth - 2 * _inset;
    final columns = math.max(
      1,
      ((across + _gapAcross) / (_leastCell + _gapAcross)).floor(),
    );
    final cell = (across - (columns - 1) * _gapAcross) / columns;
    final row = cell / _cellRatio + _gapDown;
    final grid = _grid = (
      columns: columns,
      cell: cell,
      row: row,
      view: box.maxHeight,
    );
    // Opens with the page being read in the middle of the grid.
    final offset = math.max<double>(
      0,
      (widget.current.value ~/ columns) * row - (box.maxHeight - row) / 2,
    );
    final pages = widget.pages;
    return GridView.builder(
      key: const Key('reader-pages-grid'),
      controller: _scroll ??= ScrollController(initialScrollOffset: offset),
      padding: EdgeInsets.fromLTRB(_inset, 0, _inset, _inset + widget.foot),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: grid.columns,
        mainAxisSpacing: _gapDown,
        crossAxisSpacing: _gapAcross,
        childAspectRatio: _cellRatio,
      ),
      itemCount: pages.count,
      itemBuilder: (context, page) => _Cell(
        key: Key('${pages.cellKey}$page'),
        page: page,
        current: widget.current,
        onPick: widget.onPick,
        picture: pages.thumbnail(
          context,
          page,
          Size(grid.cell, grid.cell / _cellRatio - _labelHeight),
        ),
      ),
    );
  }
}

/// One page: its picture, outlined when it is the one being read, and its
/// number.
final class _Cell extends StatelessWidget {
  const new({
    required this.page,
    required this.current,
    required this.onPick,
    required this.picture,
    super.key,
  });

  final int page;
  final ValueListenable<int> current;
  final ValueChanged<int> onPick;
  final Widget picture;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: () => onPick(page),
      // The picture is built once; the outline follows the reading.
      child: ValueListenableBuilder(
        valueListenable: current,
        child: picture,
        builder: (context, now, picture) {
          final read = now == page;
          return Column(
            children: [
              Expanded(
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      width: read ? 2 : 1,
                      color: read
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
                  color: read
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: read ? FontWeight.w600 : null,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
