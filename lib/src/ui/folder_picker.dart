import 'dart:async';

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/folder_picker_tree.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';

/// Picks one of the library's folders; resolves to its library-relative
/// path, or null when dismissed.
///
/// The one place in the app where the question "which folder?" is asked:
/// the folder settings ask it, and so does moving a note ([allowRoot]
/// adds the library root as a target, which is what a move needs and a
/// folder setting does not, and [from] says where the thing moved is now, for
/// the tree to open there). Before, a move asked it with a bare
/// dropdown that could not create a folder, so the same question wore
/// two faces and only one of them could answer "a folder I have not
/// made yet".
///
/// Where a pointer is the folders are the tree they are, and a double click
/// takes one. Under a thumb, and wherever the list is filtered, the list is
/// the indexed folders, flat and sorted by path, narrowed by
/// the field above it as it is typed (#1072) — the arrows move the choice
/// through what is left and `Enter` takes it; a folder
/// that does not exist yet is created from the dialog itself, so the
/// caller never has to accept a typed path. [current] starts out
/// selected only if the library holds it, so the new folder lands where
/// the user put it and not inside a setting's default that was never
/// created (issue #94).
Future<String?> showFolderPicker(
  BuildContext context, {
  required String title,
  required List<Note> folders,
  required NoteOperations ops,
  String? current,
  String? subtitle,
  String? confirmLabel,
  bool allowRoot = false,
  String? from,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => FolderPicker(
      title: title,
      folders: folders,
      ops: ops,
      current: current,
      subtitle: subtitle,
      confirmLabel: confirmLabel,
      allowRoot: allowRoot,
      from: from,
    ),
  );
}

/// The folder picker dialog body.
final class FolderPicker extends StatefulWidget {
  /// Creates the dialog.
  const new({
    required this.title,
    required this.folders,
    required this.ops,
    required this.current,
    this.subtitle,
    this.confirmLabel,
    this.allowRoot = false,
    this.from,
    super.key,
  });

  /// The dialog title.
  final String title;

  /// The library's folders (any order).
  final List<Note> folders;

  /// Used to create a folder from within the dialog.
  final NoteOperations ops;

  /// The setting's folder, selected when the dialog opens — but only
  /// when [folders] holds it; otherwise it merely names what *New
  /// folder* offers to create.
  final String? current;

  /// A line under the title, for the caller whose title does not say on
  /// its own what the choice is for.
  final String? subtitle;

  /// What the confirming button reads; *Choose* when left out.
  final String? confirmLabel;

  /// Whether the library root is offered as a target (`''`).
  final bool allowRoot;

  /// The folder that what is being moved is in, or null: the tree opens on it
  /// and marks it.
  final String? from;

  @override
  State<FolderPicker> createState() => _FolderPickerState();
}

final class _FolderPickerState extends State<FolderPicker> {
  /// Whether the folders are drawn as a pointer's tree.
  late bool _dense;

  /// What a row is high: the list scrolls the choice into view by it.
  double get _rowHeight => _dense ? FolderPickerTreeRow.height : 56;

  late final FolderPickerTree _tree;

  /// The row clicked last and when, for a second click to take it.
  (String, DateTime)? _clicked;

  late List<String> _paths;

  /// [_paths] as a set, for the questions "is this a folder?".
  late Set<String> _known;
  String? _selected;
  final TextEditingController _filter = TextEditingController();
  final ScrollController _scroll = ScrollController();

  /// The filter's words, lower-cased once rather than for each row.
  String _query = '';

  @override
  void dispose() {
    _filter.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dense = pointerDense(Theme.of(context));
  }

  @override
  void initState() {
    super.initState();
    _paths = [for (final folder in widget.folders) folder.path]..sort();
    _known = _paths.toSet();
    // Only a folder the library actually holds can start out selected.
    // A setting carries its default whether or not that folder was ever
    // created — `assets` for the attachments, `Lists` for the lists — and
    // selecting one that is not there both offered it as a choice and
    // made *New folder* nest inside it: `assets/attachments` instead of
    // `attachments`, with `assets/` brought into being on the way
    // (issue #94).
    _selected = _known.contains(widget.current) ? widget.current : null;
    _tree = FolderPickerTree(_paths, root: widget.allowRoot);
    if (_selected ?? widget.from case final shown?) _tree.reveal(shown);
  }

  /// The rows, the library root first where it is offered: the folders
  /// whose path holds the filter's text, or all of them while it is empty.
  /// A tree with no filter is what is open of it.
  List<String> get _targets => _query.isEmpty && _dense
      ? _tree.rows
      : _query.isEmpty
      ? [if (widget.allowRoot) '', ..._paths]
      : [
          for (final path in _paths)
            if (path.toLowerCase().contains(_query)) path,
        ];

  /// The filter changed: the choice stays where it was while that row is
  /// still listed, and moves to the first one left when it is not — so
  /// `Enter` always takes a folder that is on screen.
  void _onFilter(String text) {
    setState(() {
      _query = text.trim().toLowerCase();
      final targets = _targets;
      if (!targets.contains(_selected)) {
        _selected = targets.isEmpty ? null : targets.first;
      }
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// Moves the choice [by] rows through what is listed, and keeps it in
  /// view.
  void _step(int by) {
    final targets = _targets;
    if (targets.isEmpty) return;
    final from = _selected == null ? -1 : targets.indexOf(_selected!);
    final to = (from + by).clamp(0, targets.length - 1);
    setState(() => _selected = targets[to]);
    _reveal(to);
  }

  /// Scrolls the row at [to] into view.
  void _reveal(int to) {
    if (!_scroll.hasClients) return;
    final top = to * _rowHeight;
    final position = _scroll.position;
    if (top < position.pixels) {
      _scroll.jumpTo(top);
    } else if (top + _rowHeight >
        position.pixels + position.viewportDimension) {
      _scroll.jumpTo(top + _rowHeight - position.viewportDimension);
    }
  }

  /// Up and Down move the choice from within the field, whose own caret
  /// has no use for them on one line.
  KeyEventResult _onFilterKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _step(1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _step(-1);
      return KeyEventResult.handled;
    }
    // With nothing typed the caret has nowhere to go: the arrows open and
    // close the folder, as in the tree.
    final selected = _selected;
    if (_dense && _filter.text.isEmpty && selected != null) {
      if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
        setState(() => _tree.setOpen(selected, open: true));
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
        _closeOrLeave(selected);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  /// Left: closes [path], or goes to the folder it is in.
  void _closeOrLeave(String path) {
    if (_tree.isOpen(path)) {
      setState(() => _tree.setOpen(path, open: false));
      return;
    }
    final parent = FolderPickerTree.parentOf(path);
    final to = _targets.indexOf(parent);
    if (path.isEmpty || to < 0) return;
    setState(() => _selected = parent);
    _reveal(to);
  }

  /// Opens or closes [path] from its arrow. A choice that goes out of sight
  /// moves to the folder that closed over it.
  void _toggle(String path) {
    setState(() {
      final open = !_tree.isOpen(path);
      _tree.setOpen(path, open: open);
      if (!open && (_selected?.startsWith('$path/') ?? false)) {
        _selected = path;
      }
    });
  }

  /// A click chooses [path]; a second one right after takes it.
  void _click(String path) {
    final now = DateTime.now();
    final again = switch (_clicked) {
      (final last, final at) =>
        last == path && now.difference(at) < kDoubleTapTimeout,
      null => false,
    };
    if (again) return Navigator.pop(context, path);
    _clicked = (path, now);
    setState(() => _selected = path);
  }

  /// The name *New folder* opens with: the folder the setting points at
  /// while the library has none, so the library that never created its
  /// `assets` is one tap from having it. Nothing to offer once a real
  /// folder is selected — that one is a parent, not a name.
  String get _suggestedName {
    final current = widget.current;
    if (current == null || _selected != null) return '';
    return current.split('/').last;
  }

  /// Creates a folder inside the selected one (or at the library root)
  /// and selects it, so a library without the wanted folder still needs
  /// no typed path.
  Future<void> _newFolder() async {
    final parent = _selected ?? '';
    final name = await showNameDialog(
      context,
      title: AppStrings.folderPickerNewFolder,
      initial: _suggestedName,
    );
    if (name == null) return;
    final created = await widget.ops.createFolder(
      parentPath: parent,
      name: name,
    );
    if (!mounted) return;
    setState(() {
      if (_known.add(created.path)) {
        _paths = [..._paths, created.path]..sort();
        _tree.reset(_paths);
      }
      _tree.reveal(created.path);
      // The new folder may not match what was typed: it is shown, not
      // hidden behind a filter.
      _filter.clear();
      _query = '';
      _selected = created.path;
    });
  }

  /// One target row: the same radio the settings dialogs mark a choice
  /// with, so picking a folder and picking a theme read alike.
  Widget _row(String path) {
    final theme = Theme.of(context);
    final selected = path == _selected;
    final root = path.isEmpty;
    final key = Key('folder-picker-row-${root ? '.' : path}');
    if (_dense) {
      final filtered = _query.isNotEmpty;
      return FolderPickerTreeRow(
        key: key,
        // Out of its tree a folder is told by its path.
        label: filtered ? path : path.split('/').last,
        depth: filtered ? 0 : _tree.depthOf(path),
        selected: selected,
        open: filtered || !_tree.hasFolders(path) ? null : _tree.isOpen(path),
        root: root,
        marked: path == widget.from,
        onTap: () => _click(path),
        onToggle: () => _toggle(path),
      );
    }
    return ListTile(
      key: key,
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            selected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: selected ? theme.colorScheme.primary : null,
          ),
          const SizedBox(width: 10),
          Icon(root ? Icons.home_outlined : Icons.folder_outlined),
        ],
      ),
      title: Text(root ? AppStrings.libraryRoot : path),
      selected: selected,
      onTap: () => setState(() => _selected = path),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = widget.subtitle;
    final targets = _targets;
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: _dense ? 420 : 320,
        height: _dense ? 360 : 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            Focus(
              onKeyEvent: _onFilterKey,
              child: TextField(
                key: const Key('folder-picker-filter'),
                controller: _filter,
                autofocus: true,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  hintText: AppStrings.folderPickerFilter,
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  border: _dense ? const OutlineInputBorder() : null,
                ),
                onChanged: _onFilter,
                onSubmitted: (_) {
                  final chosen = _selected;
                  if (chosen != null) Navigator.pop(context, chosen);
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: targets.isEmpty
                  ? Center(
                      child: Text(
                        _query.isEmpty
                            ? AppStrings.folderPickerEmpty
                            : AppStrings.searchNoMatches,
                      ),
                    )
                  : ListView.builder(
                      controller: _scroll,
                      itemExtent: _rowHeight,
                      itemCount: targets.length,
                      itemBuilder: (context, index) => _row(targets[index]),
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => unawaited(_newFolder()),
          child: Text(AppStrings.folderPickerNewFolder),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionCancel),
        ),
        FilledButton(
          key: const Key('folder-picker-choose'),
          onPressed: _selected == null
              ? null
              : () => Navigator.pop(context, _selected),
          child: Text(widget.confirmLabel ?? AppStrings.actionChoose),
        ),
      ],
    );
  }
}
