/// A reader's contents as the panel and the sheet show them: how far along
/// the reading is, a filter over the titles, and the list.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_list.dart';
import 'package:niman/src/ui/reader_contents/reader_panel_filter.dart';
import 'package:niman/src/ui/reader_contents/reader_panel_header.dart';
import 'package:niman/src/ui/strings.dart';

/// The contents [entries], the one being read being [current].
///
/// The filter has the keyboard, and its arrows move over the rows: Enter
/// goes to the one they are on, and Esc clears the filter, then leaves.
final class ReaderContentsView extends StatefulWidget {
  /// The view.
  const new({
    required this.entries,
    required this.current,
    required this.onPick,
    required this.onLeave,
    this.edit,
    this.switcher,
    this.onClose,
    this.keyboard = false,
    this.foot = 0,
    super.key,
  });

  /// The entries, in the file's order.
  final List<ReaderContentsEntry> entries;

  /// The entry being read, by its index; -1 before the first.
  final ValueListenable<int> current;

  /// Goes to an entry, picked with the keyboard or not.
  final void Function(int index, {required bool byKey}) onPick;

  /// Esc, with no filter to clear.
  final VoidCallback onLeave;

  /// Their editing; null for contents that have none.
  final ReaderContentsEdit? edit;

  /// The switch to the file's bookmarks, in the title's place; null for a file
  /// that has none to have.
  final Widget? switcher;

  /// The button that closes the contents; null for none.
  final VoidCallback? onClose;

  /// Whether the filter takes the keyboard as the contents open.
  final bool keyboard;

  /// The height at the list's bottom something else may cover.
  final double foot;

  @override
  State<ReaderContentsView> createState() => _ReaderContentsViewState();
}

final class _ReaderContentsViewState extends State<ReaderContentsView> {
  late final ReaderPanelFilter _filter = ReaderPanelFilter(
    textOf: (index) => widget.entries[index].title,
    isEnabled: (index) => widget.entries[index].enabled,
    current: () => widget.current.value,
    onPick: (index) => widget.onPick(index, byKey: true),
    onLeave: () => widget.onLeave(),
  );
  static const Key _field = ValueKey('contents filter');

  @override
  void initState() {
    super.initState();
    _filter.relist(widget.entries.length);
    if (widget.keyboard && widget.entries.isNotEmpty) {
      _filter.focus.requestFocus();
    }
  }

  @override
  void didUpdateWidget(ReaderContentsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.entries, widget.entries)) return;
    _filter.relist(widget.entries.length);
  }

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ReaderPanelFilterKeys(
    filter: _filter,
    child: LayoutBuilder(
      builder: (context, box) => ListenableBuilder(
        listenable: _filter,
        builder: (context, _) =>
            _column(context, headed: box.maxHeight >= readerPanelLeastHeaded),
      ),
    ),
  );

  Widget _column(BuildContext context, {required bool headed}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (headed) _header(context),
      if (widget.entries.isEmpty)
        Expanded(child: _empty(context))
      else
        ..._listed(context),
    ],
  );

  /// A file with no contents, that can be given some.
  Widget _empty(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Column(
      key: const Key('reader-contents-empty'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.epubContentsNone),
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          key: const Key('reader-contents-give'),
          autofocus: widget.keyboard,
          icon: const Icon(Icons.edit_outlined),
          label: Text(AppStrings.epubContentsEdit),
          onPressed: widget.edit?.run,
        ),
      ],
    ),
  );

  List<Widget> _listed(BuildContext context) => [
    ReaderPanelFilterField(
      key: _field,
      filter: _filter,
      fieldKey: const Key('reader-contents-filter'),
      hint: AppStrings.readerContentsFilter,
      count: widget.switcher == null ? null : _counted(),
    ),
    Expanded(child: _filter.rows.isEmpty ? _none(context) : _list()),
  ];

  Widget _header(BuildContext context) => ReaderPanelHeader(
    title: AppStrings.outlineTooltip,
    closeKey: const Key('reader-contents-close'),
    onClose: widget.onClose,
    switcher: widget.switcher,
    action: switch (widget.edit) {
      (:final run, :final reason) => IconButton(
        key: const Key('reader-contents-edit'),
        tooltip: reason ?? AppStrings.epubContentsEdit,
        icon: const Icon(Icons.edit_outlined),
        visualDensity: VisualDensity.compact,
        onPressed: run,
      ),
      null => null,
    },
    count: _counted(),
  );

  Widget _counted() => ValueListenableBuilder(
    valueListenable: widget.current,
    builder: (context, current, _) =>
        Text(_count(current), key: const Key('reader-contents-count')),
  );

  /// How many entries the filter leaves, or which one is being read, of all.
  String _count(int current) {
    final all = _filter.length;
    if (_filter.isActive) return '${_filter.rows.length} / $all';
    return current < 0 ? '$all' : '${current + 1} / $all';
  }

  Widget _none(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        AppStrings.searchNoMatches,
        key: const Key('reader-contents-none'),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _list() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: ReaderContentsList(
      entries: widget.entries,
      rows: _filter.rows,
      nested: !_filter.isActive,
      current: widget.current,
      cursor: _filter.cursor,
      onPick: (index) => widget.onPick(index, byKey: false),
      foot: widget.foot,
    ),
  );
}
