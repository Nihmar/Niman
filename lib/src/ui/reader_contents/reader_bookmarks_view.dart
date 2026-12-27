/// A file's bookmarks as the panel and the sheet show them (#1573): the filter
/// over them, and the list.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/reader_contents/reader_bookmark_row.dart';
import 'package:niman/src/ui/reader_contents/reader_bookmarks.dart';
import 'package:niman/src/ui/reader_contents/reader_panel_filter.dart';
import 'package:niman/src/ui/reader_contents/reader_panel_header.dart';
import 'package:niman/src/ui/strings.dart';

/// The list of [bookmarks], followed as they change.
///
/// Its filter and its keys are the contents' (`ReaderContentsView`): it looks
/// in the names, and in the words the bookmarks are on.
final class ReaderBookmarksView extends StatefulWidget {
  /// The view.
  const new({
    required this.bookmarks,
    required this.onPick,
    required this.onLeave,
    this.switcher,
    this.onClose,
    this.keyboard = false,
    this.foot = 0,
    super.key,
  });

  /// The file's bookmarks.
  final ReaderBookmarks bookmarks;

  /// The switch to the file's contents, in the title's place; null for a file
  /// that has none to have.
  final Widget? switcher;

  /// Goes to a bookmark, picked with the keyboard or not.
  final void Function(int index, {required bool byKey}) onPick;

  /// Esc, with no filter to clear.
  final VoidCallback onLeave;

  /// The button that closes the list; null for none.
  final VoidCallback? onClose;

  /// Whether the filter takes the keyboard as the list opens.
  final bool keyboard;

  /// The height at the list's bottom something else may cover.
  final double foot;

  @override
  State<ReaderBookmarksView> createState() => _ReaderBookmarksViewState();
}

final class _ReaderBookmarksViewState extends State<ReaderBookmarksView> {
  late final ReaderPanelFilter _filter = ReaderPanelFilter(
    textOf: (index) => '${_rows[index].name}\n${_rows[index].words}',
    isEnabled: (_) => true,
    current: () => widget.bookmarks.current.value,
    onPick: (index) => widget.onPick(index, byKey: true),
    onLeave: () => widget.onLeave(),
  );
  static const Key _field = ValueKey('bookmarks filter');

  /// The rows shown, each with a key it is brought into view by.
  List<ReaderBookmark> _rows = const [];
  List<GlobalKey> _keys = const [];

  @override
  void initState() {
    super.initState();
    _listen();
    if (widget.keyboard && _rows.isNotEmpty) _filter.focus.requestFocus();
    _filter.cursor.addListener(_followCursor);
    // Opened at the one on screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _bring(widget.bookmarks.current.value, alignment: 0.5);
    });
  }

  @override
  void didUpdateWidget(ReaderBookmarksView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.bookmarks, widget.bookmarks)) return;
    oldWidget.bookmarks.removeListener(_onBookmarks);
    _listen();
  }

  @override
  void dispose() {
    widget.bookmarks.removeListener(_onBookmarks);
    _filter.dispose();
    super.dispose();
  }

  void _listen() {
    widget.bookmarks.addListener(_onBookmarks);
    _take(keep: false);
  }

  /// One was put, renamed or taken away: what is filtered stays so.
  void _onBookmarks() => setState(() => _take(keep: true));

  void _take({required bool keep}) {
    _rows = widget.bookmarks.rows;
    _keys = [for (final _ in _rows) GlobalKey()];
    _filter.relist(_rows.length, keep: keep);
  }

  void _followCursor() {
    final on = _filter.cursor.value;
    if (on != null) _bring(on);
  }

  /// Brings the row at [index] into view: to [alignment] of it, or by as
  /// little as it takes.
  void _bring(int index, {double? alignment}) {
    if (index < 0 || index >= _keys.length) return;
    final row = _keys[index].currentContext;
    if (row == null) return;
    if (alignment != null) {
      Scrollable.ensureVisible(row, alignment: alignment);
      return;
    }
    for (final policy in const [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(row, alignmentPolicy: policy);
    }
  }

  /// What the menu of [bookmark], at [shown] when it opened, was asked: from a
  /// context that outlives its row. A sync may have moved it since, or taken
  /// it away.
  void _act(ReaderBookmark bookmark, int shown, ReaderBookmarkAct act) {
    if (!mounted) return;
    final bookmarks = widget.bookmarks;
    final index = shown < _rows.length && _rows[shown] == bookmark
        ? shown
        : _rows.indexOf(bookmark);
    if (index == -1) return;
    unawaited(switch (act) {
      ReaderBookmarkAct.rename => bookmarks.rename(context, index),
      ReaderBookmarkAct.copyLink => bookmarks.copyLink(context, index),
      ReaderBookmarkAct.remove => bookmarks.remove(context, index),
    });
  }

  @override
  Widget build(BuildContext context) => ReaderPanelFilterKeys(
    filter: _filter,
    child: LayoutBuilder(
      builder: (context, box) => ListenableBuilder(
        listenable: _filter,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (box.maxHeight >= readerPanelLeastHeaded)
              ReaderPanelHeader(
                title: AppStrings.bookmarks,
                count: const SizedBox.shrink(),
                switcher: widget.switcher,
                closeKey: const Key('reader-contents-close'),
                onClose: widget.onClose,
              ),
            if (_rows.isEmpty)
              Expanded(child: _none(context, AppStrings.bookmarksEmpty))
            else ...[
              ReaderPanelFilterField(
                key: _field,
                filter: _filter,
                fieldKey: const Key('reader-bookmarks-filter'),
                hint: AppStrings.bookmarksFilter,
                count: Text(_count, key: const Key('reader-bookmarks-count')),
              ),
              Expanded(
                child: _filter.rows.isEmpty
                    ? _none(context, AppStrings.searchNoMatches)
                    : _list(),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  /// How many there are, and how many of them the filter leaves.
  String get _count => _filter.isActive
      ? '${_filter.rows.length} / ${_rows.length}'
      : '${_rows.length}';

  Widget _none(BuildContext context, String text) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        text,
        key: const Key('reader-bookmarks-none'),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  /// All of them laid out: a book has tens of bookmarks, not the thousands of
  /// entries its contents may have.
  Widget _list() => SingleChildScrollView(
    key: const Key('reader-bookmarks-list'),
    padding: EdgeInsets.fromLTRB(4, 0, 4, widget.foot),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, bookmark) in [
          for (final index in _filter.rows) (index, _rows[index]),
        ])
          KeyedSubtree(
            key: _keys[index],
            child: ReaderBookmarkRow(
              key: Key('reader-bookmark-$index'),
              bookmark: bookmark,
              index: index,
              current: widget.bookmarks.current,
              cursor: _filter.cursor,
              onPick: () => widget.onPick(index, byKey: false),
              onAct: (act) => _act(bookmark, index, act),
            ),
          ),
      ],
    ),
  );
}
