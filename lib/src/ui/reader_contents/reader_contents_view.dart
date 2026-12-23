/// A reader's contents as the panel and the sheet show them: how far along
/// the reading is, a filter over the titles, and the list.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_list.dart';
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
  final TextEditingController _filter = TextEditingController();
  final FocusNode _focus = FocusNode(debugLabel: 'contents filter');
  static const Key _field = ValueKey('contents filter');
  final ValueNotifier<int?> _cursor = ValueNotifier<int?>(null);

  late List<int> _all = _every();
  late List<int> _rows = _all;

  /// The titles as the filter compares them, read once it is used.
  List<String>? _folded;

  /// The filter as it was last applied.
  String _query = '';

  List<int> _every() =>
      List.generate(widget.entries.length, (index) => index, growable: false);

  @override
  void initState() {
    super.initState();
    if (widget.keyboard && _all.isNotEmpty) _focus.requestFocus();
  }

  @override
  void didUpdateWidget(ReaderContentsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.entries, widget.entries)) return;
    // Another file's: the filter was of the one before.
    _filter.clear();
    _query = '';
    _folded = null;
    _rows = _all = _every();
    _cursor.value = null;
  }

  @override
  void dispose() {
    _filter.dispose();
    _focus.dispose();
    _cursor.dispose();
    super.dispose();
  }

  /// The entries the filter leaves: those with it in their title, whatever
  /// their case and their accents.
  List<int> _matching() {
    if (_query.isEmpty) return _all;
    final titles = _folded ??= [
      for (final entry in widget.entries) foldName(entry.title),
    ];
    return [
      for (final index in _all)
        if (titles[index].contains(_query)) index,
    ];
  }

  void _filtered(String text) {
    final query = foldName(text).trim();
    if (query == _query) return;
    setState(() {
      _query = query;
      _rows = _matching();
    });
    // Enter goes to the first found, until the arrows say another.
    _cursor.value = query.isEmpty ? null : _enabledFrom(0, 1);
  }

  /// The first entry listed, from the row [from] on by [step], there is a
  /// place to go to; null when there is none.
  int? _enabledFrom(int from, int step) {
    for (var row = from; row >= 0 && row < _rows.length; row += step) {
      if (widget.entries[_rows[row]].enabled) return _rows[row];
    }
    return null;
  }

  /// An arrow: from the row the keys are on, else from the entry read.
  void _move(int step) {
    final on = _rows.indexOf(_cursor.value ?? widget.current.value);
    final next = _enabledFrom(on == -1 ? 0 : on + step, step);
    if (next != null) _cursor.value = next;
  }

  void _enter() {
    final on = _cursor.value;
    if (on != null) widget.onPick(on, byKey: true);
  }

  void _escape() {
    if (_filter.text.isEmpty) return widget.onLeave();
    _filter.clear();
    _filtered('');
  }

  late final Map<ShortcutActivator, VoidCallback> _keys = {
    const SingleActivator(LogicalKeyboardKey.arrowDown): () => _move(1),
    const SingleActivator(LogicalKeyboardKey.arrowUp): () => _move(-1),
    const SingleActivator(LogicalKeyboardKey.escape): _escape,
  };

  /// The keys are the input method's while it composes a word: the arrows
  /// choose among its candidates, Esc cancels it.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final composing = _filter.value.composing;
    if (composing.isValid && !composing.isCollapsed) {
      return KeyEventResult.ignored;
    }
    for (final MapEntry(key: activator, value: run) in _keys.entries) {
      if (!activator.accepts(event, HardwareKeyboard.instance)) continue;
      run();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: _onKey,
    child: LayoutBuilder(
      builder: (context, box) =>
          _column(context, headed: box.maxHeight >= _leastHeaded),
    ),
  );

  /// The least height the header is shown in: under it, as on a phone on its
  /// side with the keyboard up, the room is the filter's and the list's.
  static const double _leastHeaded = 160;

  Widget _column(BuildContext context, {required bool headed}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (headed) _header(context),
      if (_all.isEmpty)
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
    Padding(
      key: _field,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: TextField(
        key: const Key('reader-contents-filter'),
        controller: _filter,
        focusNode: _focus,
        textInputAction: TextInputAction.go,
        decoration: InputDecoration(
          hintText: AppStrings.readerContentsFilter,
          prefixIcon: const Icon(Icons.search),
          isDense: true,
          border: const OutlineInputBorder(),
        ),
        onChanged: _filtered,
        // Not the field's own way to finish, which lets go of the
        // keyboard: the next arrow is for the list.
        onEditingComplete: _enter,
      ),
    ),
    Expanded(child: _rows.isEmpty ? _none(context) : _list()),
  ];

  Widget _header(BuildContext context) => ReaderPanelHeader(
    title: AppStrings.outlineTooltip,
    closeKey: const Key('reader-contents-close'),
    onClose: widget.onClose,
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
    count: ValueListenableBuilder(
      valueListenable: widget.current,
      builder: (context, current, _) =>
          Text(_count(current), key: const Key('reader-contents-count')),
    ),
  );

  /// How many entries the filter leaves, or which one is being read, of all.
  String _count(int current) {
    final all = _all.length;
    if (_query.isNotEmpty) return '${_rows.length} / $all';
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
      rows: _rows,
      nested: _query.isEmpty,
      current: widget.current,
      cursor: _cursor,
      onPick: (index) => widget.onPick(index, byKey: false),
      foot: widget.foot,
    ),
  );
}
