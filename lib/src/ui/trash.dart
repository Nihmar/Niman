import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/note_ops.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/floating_window.dart';
import 'package:niman/src/ui/history/history_labels.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_trash_history.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/trash_marked_bar.dart';
import 'package:niman/src/ui/trash_marks.dart';
import 'package:path/path.dart' as p;

/// Lists trash items and supports restoring / permanent deletion.
///
/// Flat rows like every other list in the app (issue #131): the only
/// `Card` list is gone. **Empty** sits in the app bar — the corner it
/// used to own is where every other screen puts *create* — and the
/// auto-empty setting rides at the bottom, reachable from the screen
/// it governs.
///
/// Several rows can be marked (#1456) — `Ctrl`/`Shift`+click on a desktop, a
/// long press on a phone — and restored or deleted together; a field over
/// the list keeps the rows whose name has what is typed in it.
final class TrashScreen extends StatefulWidget {
  /// Creates the trash screen.
  const new({required this.controller, this.embedded = false, super.key});

  /// The session of the library whose trash this screen lists.
  final LibrarySession controller;

  /// Whether the screen is drawn inside a floating window (#712): the
  /// window's header carries the title, so the body brings a compact
  /// one of its own instead of a [Scaffold]'s app bar.
  final bool embedded;

  @override
  State<TrashScreen> createState() => _TrashScreenState();
}

final class _TrashScreenState extends State<TrashScreen> {
  List<TrashItem>? _items;
  int _autoEmptyDays = 0;
  bool _busy = false;
  TrashMarks _marks = const TrashMarks();
  final TextEditingController _filter = TextEditingController();

  /// The height of what is over the list: the filter, or the marked rows'
  /// bar in its place.
  static const double _headHeight = 56;

  /// The rows the filter leaves, in the order of the trash.
  List<TrashItem> get _shown => trashMatching(_items ?? const [], _filter.text);

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final controller = widget.controller;
    final ops = controller.ops;
    if (ops == null) return;
    final items = await ops.trashItems();
    final autoEmptyDays = await controller.librarySettings.trashAutoEmptyDays;
    if (mounted) {
      setState(() {
        _items = items;
        _autoEmptyDays = autoEmptyDays;
        _marks = _marks.within([for (final item in _shown) item.name]);
      });
    }
  }

  Future<void> _act(
    Future<void> Function(TrashItem) action,
    TrashItem item,
  ) async {
    setState(() => _busy = true);
    try {
      await action(item);
      await _load();
    } on Object catch (error) {
      const AppLogger(name: 'trash')
          .error('restore or delete of "${item.name}" failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(AppStrings.trashActionFailed)));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _confirmPermanently(TrashItem item) async {
    final ops = widget.controller.ops;
    if (ops == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.trashDeletePermanently),
        content: Text(AppStrings.trashDeleteConfirm(item.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _act((item) => ops.deleteTrashPermanently(item.name), item);
  }

  /// Restores every marked row, one after the other: one that fails does
  /// not stop the others, and the failure is told once at the end.
  Future<void> _restoreMarked() async {
    final ops = widget.controller.ops;
    if (ops == null || _marks.isEmpty) return;
    await _actMarked((names) async {
      final failed = <String, Object>{};
      for (final name in names) {
        try {
          await ops.restoreTrash(name);
        } on Object catch (error) {
          failed[name] = error;
        }
      }
      return failed;
    });
  }

  /// Deletes every marked row for good, once asked.
  Future<void> _deleteMarked() async {
    final ops = widget.controller.ops;
    if (ops == null || _marks.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.trashDeletePermanently),
        content: Text(AppStrings.treeMarkedCount(_marks.length)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.actionCancel),
          ),
          TextButton(
            key: const Key('trash-marked-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.actionDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _actMarked(ops.deleteAllTrash);
  }

  /// Runs [action] on the marked rows; it answers what stopped each of the
  /// ones it could not do.
  Future<void> _actMarked(
    Future<Map<String, Object>> Function(List<String> names) action,
  ) async {
    final names = _marks.names.toList();
    setState(() => _busy = true);
    var failed = 0;
    try {
      final stopped = await action(names);
      failed = stopped.length;
      for (final MapEntry(key: name, value: error) in stopped.entries) {
        const AppLogger(name: 'trash')
            .error('restore or delete of "$name" failed: $error');
      }
    } on Object catch (error) {
      const AppLogger(name: 'trash')
          .error('restore or delete of the marked failed: $error');
      failed = names.length;
    }
    try {
      await _load();
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _marks = const TrashMarks();
        });
        if (failed > 0) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(AppStrings.trashActionFailed)));
        }
      }
    }
  }

  /// A tap on a row: with `Shift` the rows from the last marked, with `Ctrl`
  /// or `⌘` this one, and — while any is marked — this one alone, as a
  /// plain click on a checked list does.
  void _tapRow(TrashItem item) {
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isShiftPressed) {
      setState(
        () => _marks = _marks.rangeTo(item.name, [
          for (final shown in _shown) shown.name,
        ]),
      );
    } else if (keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        !_marks.isEmpty) {
      setState(() => _marks = _marks.toggled(item.name));
    }
  }

  void _filterChanged(String _) => setState(
    () => _marks = _marks.within([for (final item in _shown) item.name]),
  );

  Future<void> _confirmEmptyTrash() async {
    final ops = widget.controller.ops;
    if (ops == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.trashEmptyAction),
        content: Text(AppStrings.trashEmptyConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.actionCancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.actionEmpty),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await ops.emptyTrash();
      await _load();
    } on Object catch (error) {
      const AppLogger(name: 'trash').error('emptying the trash failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(AppStrings.trashEmptyFailed)));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  /// Opens the auto-empty setting and re-reads it on the way back:
  /// the footer row shows its value, which the pushed screen changes.
  Future<void> _openAutoEmpty() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SettingsTrashHistoryScreen(
          controller: widget.controller,
          highlight: SettingsKeys.trashAutoEmpty,
        ),
      ),
    );
    if (mounted) unawaited(_load());
  }

  /// Where the item was deleted from: the parent folder, or the
  /// library root for a top-level note.
  static String _wasAt(String originalPath) {
    // `parentOf`, not `p.dirname`: these are library-relative paths, cut
    // on '/' whatever the host spells its separator.
    final parent = parentOf(originalPath);
    return parent.isEmpty
        ? AppStrings.trashOriginalRoot
        : AppStrings.trashOriginalPath(parent);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = _items;
    final canEmpty = !_busy && items != null && items.isNotEmpty;
    final library = p.basename(widget.controller.root ?? '');
    if (widget.embedded) return _embedded(theme, items, canEmpty, library);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.trashTitle),
            if (items != null)
              Text(
                '${AppStrings.trashItemCount(items.length)} · '
                '${AppStrings.settingsGroupLibrary(library)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          Tooltip(
            message: AppStrings.trashEmptyAction,
            child: TextButton(
              key: SettingsKeys.trashEmptyAction,
              onPressed: canEmpty ? _confirmEmptyTrash : null,
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              child: Text(AppStrings.actionEmpty),
            ),
          ),
        ],
      ),
      body: _content(theme, items),
    );
  }

  /// The same screen inside a floating window (#712). The window's header
  /// carries the title and its close, so the count and Empty come along in
  /// a compact row of their own instead of an app bar.
  Widget _embedded(
    ThemeData theme,
    List<TrashItem>? items,
    bool canEmpty,
    String library,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  items == null
                      ? AppStrings.trashTitle
                      : '${AppStrings.trashTitle} · '
                            '${AppStrings.trashItemCount(items.length)} · '
                            '${AppStrings.settingsGroupLibrary(library)}',
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Tooltip(
                message: AppStrings.trashEmptyAction,
                child: TextButton(
                  key: SettingsKeys.trashEmptyAction,
                  onPressed: canEmpty ? _confirmEmptyTrash : null,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  child: Text(AppStrings.actionEmpty),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _content(theme, items)),
      ],
    );
  }

  /// The list, the divider and the auto-empty row: the body both shapes
  /// draw, the page under its app bar and the window under its header.
  Widget _content(ThemeData theme, List<TrashItem>? items) {
    if (items == null) return const Center(child: CircularProgressIndicator());
    final shown = _shown;
    return Column(
      children: [
        if (items.isNotEmpty)
          // The marked rows' bar covers the filter, in the room it has: the
          // list below does not move when the first row is marked.
          SizedBox(
            height: _headHeight,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: TextField(
                    key: const Key('trash-filter'),
                    controller: _filter,
                    onChanged: _filterChanged,
                    decoration: InputDecoration(
                      isDense: true,
                      prefixIcon: const Icon(Icons.search),
                      hintText: AppStrings.trashFilterHint,
                      suffixIcon: _filter.text.isEmpty
                          ? null
                          : IconButton(
                              key: const Key('trash-filter-clear'),
                              tooltip: AppStrings.actionClear,
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _filter.clear();
                                _filterChanged('');
                              },
                            ),
                    ),
                  ),
                ),
                if (!_marks.isEmpty)
                  Positioned.fill(
                    child: TrashMarkedBar(
                      count: _marks.length,
                      busy: _busy,
                      onRestore: _restoreMarked,
                      onDelete: _deleteMarked,
                      onClear: () =>
                          setState(() => _marks = const TrashMarks()),
                    ),
                  ),
              ],
            ),
          ),
        Expanded(
          child: items.isEmpty
              ? Center(child: Text(AppStrings.trashEmpty))
              : shown.isEmpty
              ? Center(child: Text(AppStrings.trashNoMatches))
              : ListView.separated(
                  itemCount: shown.length,
                  separatorBuilder: (context, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = shown[index];
                    // The day, written the way the history screen
                    // writes it (today, yesterday, "12 Sep")
                    // rather than the ISO date the string happened
                    // to start with.
                    final deletedOn = historyDay(
                      item.deletedAt,
                      DateTime.now(),
                    );
                    final marked = _marks.contains(item.name);
                    return ListTile(
                      key: Key('trash-row-${item.name}'),
                      selected: marked,
                      title: Text(item.name),
                      subtitle: Text(
                        '${_wasAt(item.originalPath)}\n$deletedOn',
                      ),
                      isThreeLine: true,
                      onTap: () => _tapRow(item),
                      onLongPress: () => setState(
                        () => _marks = marked
                            ? _marks
                            : _marks.toggled(item.name),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // The mark's own slot, there whether or not any row
                          // is marked: the text does not move when one is.
                          SizedBox(
                            width: 24,
                            child: _marks.isEmpty
                                ? null
                                : Icon(
                                    marked
                                        ? Icons.check_box
                                        : Icons.check_box_outline_blank,
                                  ),
                          ),
                          IconButton(
                            tooltip: AppStrings.actionRestore,
                            icon: const Icon(Icons.restore),
                            onPressed: _busy
                                ? null
                                : () => _act(
                                    (item) => widget.controller.ops!
                                        .restoreTrash(item.name),
                                    item,
                                  ),
                          ),
                          IconButton(
                            tooltip: AppStrings.trashDeletePermanently,
                            icon: Icon(
                              Icons.delete_forever,
                              color: theme.colorScheme.error,
                            ),
                            onPressed: _busy
                                ? null
                                : () => _confirmPermanently(item),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        const Divider(height: 1),
        ListTile(
          key: const Key('trash-auto-empty-row'),
          title: Text(AppStrings.trashAutoEmptyTitle),
          subtitle: Text(AppStrings.trashAutoEmptySubtitle),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.trashAutoEmptyValue(_autoEmptyDays),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
          onTap: _openAutoEmpty,
        ),
      ],
    );
  }
}

/// Opens the trash: a floating window where a pointer aims (#712), the
/// page a phone keeps.
Future<void> openTrash(BuildContext context, LibrarySession controller) {
  if (pointerDense(Theme.of(context))) {
    return showFloatingWindow(
      context,
      title: AppStrings.trashTitle,
      panelKey: const Key('trash-window'),
      builder: (context) => TrashScreen(controller: controller, embedded: true),
    );
  }
  return Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (context) => TrashScreen(controller: controller),
    ),
  );
}
