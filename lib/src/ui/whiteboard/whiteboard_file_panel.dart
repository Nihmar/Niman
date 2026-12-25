/// Finding a file of the library to put on a whiteboard (#1610): the inside
/// of the picker's dialog, and of a panel beside the surface.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/frontmatter/typed_note.dart';
import 'package:niman/src/ui/palette/palette_reveal.dart';
import 'package:niman/src/ui/projects/project_icons.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_file_row.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_project.dart';
import 'package:niman/src/whiteboard/whiteboard_note_content.dart';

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
    this.project,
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

  /// The project the whiteboard is in: with nothing typed its notes are
  /// offered, by kind, in the place of the recent files (#1617).
  final WhiteboardProject? project;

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
  List<String> _found = const [];

  /// What the list draws, and the files of it, which the keys walk.
  List<_Row> _rows = const [];
  List<String> _paths = const [];
  int _selected = 0;

  /// The text [_paths] are the answer to; null while none came.
  String? _answered;
  Timer? _debounce;
  int _run = 0;
  bool _absent = false;
  final Set<String> _folded = {};

  @override
  void initState() {
    super.initState();
    widget.project?.addListener(_projectRead);
    unawaited(_search());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.project?.removeListener(_projectRead);
    _field.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Whether the notes of the project are what is offered.
  bool get _ofProject =>
      _field.text.trim().isEmpty &&
      (widget.project?.groups.isNotEmpty ?? false);

  void _projectRead() {
    if (mounted) setState(_arrange);
  }

  void _arrange() {
    final project = widget.project;
    _rows = [
      if (_ofProject)
        for (final group in project!.groups)
          if ([
                for (final note in group.notes)
                  if (!_absent || !widget.present.contains(note.path)) note,
              ]
              case final notes when notes.isNotEmpty) ...[
            _Head(group.name, notes.length),
            if (!_folded.contains(group.name))
              for (final note in notes) _File(note.path, note),
          ],
      if (!_ofProject)
        for (final path in _found)
          if (!_absent || !widget.present.contains(path)) _File(path, null),
    ];
    _paths = [
      for (final row in _rows)
        if (row case _File(:final path)) path,
    ];
    if (_selected >= _paths.length) _selected = 0;
  }

  @override
  void didUpdateWidget(WhiteboardFilePanel old) {
    super.didUpdateWidget(old);
    if (old.project != widget.project) {
      old.project?.removeListener(_projectRead);
      widget.project?.addListener(_projectRead);
    }
    _arrange();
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
      _found = [
        for (final path in found)
          if (path != widget.exclude) path,
      ];
      _arrange();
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
      if (widget.project?.project != null)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilterChip(
            key: const Key('whiteboard-only-absent'),
            label: Text(AppStrings.whiteboardOnlyAbsent),
            selected: _absent,
            onSelected: (on) => setState(() {
              _absent = on;
              _arrange();
            }),
          ),
        ),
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
                  itemCount: _rows.length,
                  itemBuilder: (context, index) {
                    final item = _rows[index];
                    if (item is! _File) return _head(context, item as _Head);
                    final path = item.path;
                    final selected =
                        _paths.isNotEmpty && path == _paths[_selected];
                    final row = WhiteboardFileRow(
                      path: path,
                      name: item.note?.name,
                      icon: item.note == null
                          ? null
                          : projectNoteIcon(item.note!.type, path),
                      about: item.note == null
                          ? null
                          : [
                              for (final field
                                  in widget.project!.fieldsOf(path) ??
                                      const <WhiteboardNoteField>[])
                                field.value,
                            ].join(' · '),
                      here: widget.present.contains(path),
                      selected: selected,
                      draggable: widget.draggable,
                      onTap: () => widget.onPicked(path),
                    );
                    return selected
                        ? KeyedSubtree(key: _selectedRow, child: row)
                        : row;
                  },
                ),
              ),
      ),
    ],
  );

  /// The name of a part of the project and how much of it is listed; a press
  /// folds it.
  Widget _head(BuildContext context, _Head head) {
    final theme = Theme.of(context);
    final folded = _folded.contains(head.name);
    return InkWell(
      key: Key('whiteboard-part-${head.name}'),
      onTap: () => setState(() {
        folded ? _folded.remove(head.name) : _folded.add(head.name);
        _arrange();
      }),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(folded ? Icons.chevron_right : Icons.expand_more, size: 18),
            const SizedBox(width: 4),
            Expanded(child: Text(head.name, style: theme.textTheme.labelLarge)),
            Text(
              '${head.count}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row of the list.
sealed class _Row {
  const new();
}

final class _Head extends _Row {
  const new(this.name, this.count);

  final String name;
  final int count;
}

final class _File extends _Row {
  const new(this.path, this.note);

  final String path;

  /// The project's note, when it is offered as one.
  final TypedNote? note;
}
