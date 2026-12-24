/// Finding a file of the library to put on a whiteboard (#1610): the inside
/// of the picker's dialog, and of a panel beside the surface.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ui/palette/palette_reveal.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_file_row.dart';

/// A search field and the files it finds. It fills the box it is given.
///
/// The keys stay in the field: the arrows move over the files found and
/// `Enter` picks one.
final class WhiteboardFilePanel extends StatefulWidget {
  /// Finds files with [find] and hands the one chosen to [onPicked].
  const new({
    required this.find,
    required this.onPicked,
    this.recent,
    this.present = const {},
    this.exclude,
    this.draggable = false,
    this.autofocus = true,
    super.key,
  });

  /// The library-relative paths of the files a text finds, the best first.
  final Future<List<String>> Function(String query) find;

  /// Hears the library-relative path of the file chosen.
  final ValueChanged<String> onPicked;

  /// The files listed before anything is typed; null lists what [find]
  /// answers to an empty text.
  final Future<List<String>> Function()? recent;

  /// The files the whiteboard has a card of, which are marked.
  final Set<String> present;

  /// A file that is not offered: the open whiteboard itself.
  final String? exclude;

  /// Whether a row can be dragged onto the surface beside it.
  final bool draggable;

  /// Whether the field takes the focus when it opens.
  final bool autofocus;

  @override
  State<WhiteboardFilePanel> createState() => _WhiteboardFilePanelState();
}

final class _WhiteboardFilePanelState extends State<WhiteboardFilePanel> {
  static const Duration _pause = Duration(milliseconds: 150);
  static const AppLogger _log = AppLogger(name: 'whiteboard-files');

  final TextEditingController _field = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final GlobalKey _selectedRow = GlobalKey();
  List<String> _paths = const [];
  int _selected = 0;

  /// The text [_paths] are the answer to; null while none came.
  String? _answered;
  Timer? _debounce;
  int _run = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_search());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _field.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _typed(String _) {
    _debounce?.cancel();
    _debounce = Timer(_pause, () => unawaited(_search()));
  }

  Future<void> _search() async {
    _debounce?.cancel();
    final run = ++_run;
    final query = _field.text.trim();
    final recent = widget.recent;
    List<String> found;
    try {
      found = query.isEmpty && recent != null
          ? await recent()
          : await widget.find(query);
    } on Object catch (error) {
      _log.warning('files not found: $error');
      found = const [];
    }
    if (!mounted || run != _run) return;
    setState(() {
      _answered = query;
      _paths = [
        for (final path in found)
          if (path != widget.exclude) path,
      ];
      _selected = 0;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _submitted() async {
    // `Enter` right after the last letter is about what was typed, not about
    // the list still there from before it.
    if (_answered != _field.text.trim()) await _search();
    if (!mounted || _selected >= _paths.length) return;
    widget.onPicked(_paths[_selected]);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || _field.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => 1,
      LogicalKeyboardKey.arrowUp => -1,
      _ => 0,
    };
    if (step == 0) return KeyEventResult.ignored;
    if (_paths.isNotEmpty) {
      setState(() => _selected = (_selected + step) % _paths.length);
      revealPaletteRow(
        _scroll,
        _selectedRow,
        first: _selected == 0,
        last: _selected == _paths.length - 1,
      );
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _onKey,
        child: TextField(
          key: const Key('whiteboard-note-search'),
          controller: _field,
          autofocus: widget.autofocus,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            hintText: AppStrings.whiteboardFindFile,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: _typed,
          // Not `onSubmitted`, which would let go of the focus.
          onEditingComplete: () => unawaited(_submitted()),
        ),
      ),
      const SizedBox(height: 8),
      Expanded(
        child: _paths.isEmpty && (_answered ?? '').isNotEmpty
            ? Padding(
                padding: const EdgeInsets.all(12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    AppStrings.searchNoMatches,
                    key: const Key('whiteboard-note-none'),
                  ),
                ),
              )
            : Material(
                type: MaterialType.transparency,
                child: ListView.builder(
                  controller: _scroll,
                  itemCount: _paths.length,
                  itemBuilder: (context, index) {
                    final path = _paths[index];
                    final row = WhiteboardFileRow(
                      path: path,
                      here: widget.present.contains(path),
                      selected: index == _selected,
                      draggable: widget.draggable,
                      onTap: () => widget.onPicked(path),
                    );
                    return index == _selected
                        ? KeyedSubtree(key: _selectedRow, child: row)
                        : row;
                  },
                ),
              ),
      ),
    ],
  );
}
