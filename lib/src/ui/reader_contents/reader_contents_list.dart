/// The rows of a reader's contents: built as they come into view, opened at
/// the entry being read, and kept on it as the reading goes on.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_place.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_row.dart';

/// The rows of [entries] that [rows] name, by their index.
final class ReaderContentsList extends StatefulWidget {
  /// The list.
  const new({
    required this.entries,
    required this.rows,
    required this.nested,
    required this.current,
    required this.cursor,
    required this.onPick,
    this.foot = 0,
    super.key,
  });

  /// Every entry of the contents.
  final List<ReaderContentsEntry> entries;

  /// The entries listed, in order.
  final List<int> rows;

  /// Whether the rows are moved in to their depth: the whole contents are
  /// listed, not what a filter leaves.
  final bool nested;

  /// The entry being read.
  final ValueListenable<int> current;

  /// The entry the keys are on; null while they are on none.
  final ValueListenable<int?> cursor;

  /// Goes to an entry.
  final ValueChanged<int> onPick;

  /// The height at the list's bottom something else may cover.
  final double foot;

  @override
  State<ReaderContentsList> createState() => _ReaderContentsListState();
}

final class _ReaderContentsListState extends State<ReaderContentsList> {
  /// The rows built, by their entry.
  final Map<int, BuildContext> _built = {};

  ReaderContentsMetrics? _metrics;

  /// Where the list was last put; null when it is to be put anew, with the
  /// row [_target] in view.
  ReaderContentsPlace? _place;
  int _target = 0;

  /// Counts the places the list was put at: each is a scroll view of its
  /// own, opened there.
  int _places = 0;

  /// Whether a pointer is over the list: whoever is looking through it does
  /// not have it moved.
  bool _pointed = false;

  /// Whether the reading reached another entry meanwhile.
  bool _missed = false;

  @override
  void initState() {
    super.initState();
    _aim();
    widget.current.addListener(_follow);
    widget.cursor.addListener(_followCursor);
  }

  @override
  void didUpdateWidget(ReaderContentsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.current, widget.current)) {
      oldWidget.current.removeListener(_follow);
      widget.current.addListener(_follow);
    }
    if (!identical(oldWidget.cursor, widget.cursor)) {
      oldWidget.cursor.removeListener(_followCursor);
      widget.cursor.addListener(_followCursor);
    }
    if (!identical(oldWidget.rows, widget.rows)) _aim();
  }

  @override
  void dispose() {
    widget.current.removeListener(_follow);
    widget.cursor.removeListener(_followCursor);
    super.dispose();
  }

  /// The list is to be put anew: what a filter leaves from its top, and the
  /// whole of it at the entry being read.
  void _aim() {
    _place = null;
    _target = widget.nested ? widget.rows.indexOf(widget.current.value) : 0;
  }

  /// The reading reached another entry: its row is brought into view when it
  /// has left it.
  void _follow() {
    _missed = _pointed;
    if (_pointed || !widget.nested) return;
    final entry = widget.current.value;
    if (entry < 0 || _inView(entry)) return;
    _bring(entry);
  }

  /// The keys moved: their row is brought in by as little as it takes.
  void _followCursor() {
    final entry = widget.cursor.value;
    if (entry == null || _inView(entry)) return;
    final row = _built[entry];
    if (row == null || !row.mounted) return _bring(entry);
    for (final policy in const [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(row, alignmentPolicy: policy);
    }
  }

  void _bring(int entry) {
    final row = widget.rows.indexOf(entry);
    if (row == -1) return;
    setState(() {
      _target = row;
      _place = null;
    });
  }

  /// Whether the whole row of [entry] is in view.
  bool _inView(int entry) {
    final row = _built[entry];
    final view = context.findRenderObject();
    if (row == null || !row.mounted || view is! RenderBox) return false;
    final box = row.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !view.hasSize) return false;
    final top = box.localToGlobal(Offset.zero, ancestor: view).dy;
    return top > -0.5 &&
        top + box.size.height < view.size.height - widget.foot + 0.5;
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => _pointed = true,
    onExit: (_) {
      _pointed = false;
      if (_missed) _follow();
    },
    child: LayoutBuilder(
      builder: (context, box) {
        final metrics = _measured(context, box.maxWidth);
        var place = _place;
        if (place == null) {
          place = _place = readerContentsPlace(
            count: widget.rows.length,
            row: _target,
            viewport: box.maxHeight - widget.foot,
            heightOf: (row) =>
                metrics.heightOf(widget.rows[row], nested: widget.nested),
          );
          _places++;
        }
        return _Rows(
          key: ValueKey(_places),
          place: place,
          count: widget.rows.length,
          foot: widget.foot,
          row: (row) => ReaderContentsRow(
            key: Key('reader-contents-${widget.rows[row]}'),
            metrics: metrics,
            index: widget.rows[row],
            nested: widget.nested,
            current: widget.current,
            cursor: widget.cursor,
            built: _built,
            onPick: widget.onPick,
          ),
        );
      },
    ),
  );

  /// The rows' measures at [width], kept while they are the same.
  ReaderContentsMetrics _measured(BuildContext context, double width) {
    final now = ReaderContentsMetrics(context, widget.entries, width);
    final kept = _metrics;
    return kept != null && kept.sameAs(now) ? kept : _metrics = now;
  }
}

/// The scroll view, laid out from the row its [place] starts at: the rows
/// above that one are built upwards, as they are scrolled to.
final class _Rows extends StatefulWidget {
  const new({
    required this.place,
    required this.count,
    required this.foot,
    required this.row,
    super.key,
  });

  final ReaderContentsPlace place;
  final int count;
  final double foot;
  final Widget Function(int row) row;

  @override
  State<_Rows> createState() => _RowsState();
}

final class _RowsState extends State<_Rows> {
  final GlobalKey _from = GlobalKey();
  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: widget.place.offset,
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final first = widget.place.first;
    return CustomScrollView(
      key: const Key('reader-contents-list'),
      controller: _scroll,
      center: _from,
      slivers: [
        SliverList.builder(
          itemCount: first,
          itemBuilder: (context, at) => widget.row(first - 1 - at),
        ),
        SliverList.builder(
          key: _from,
          itemCount: widget.count - first,
          itemBuilder: (context, at) => widget.row(first + at),
        ),
        SliverToBoxAdapter(child: SizedBox(height: widget.foot)),
      ],
    );
  }
}
