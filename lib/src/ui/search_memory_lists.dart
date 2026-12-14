import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/search/saved_search.dart';
import 'package:niman/src/ui/menu_row.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/search_hint.dart';
import 'package:niman/src/ui/search_memory.dart';
import 'package:niman/src/ui/strings.dart';

/// What the Search screen shows before there are results (#1462): while its
/// box is empty the saved searches, then the recent ones, each a row that
/// runs its query; the [SearchHint] when there are none, or when the box
/// holds too little to search.
///
/// A saved search is renamed, moved to the top (how it is pinned) or taken
/// out from the menu at the row's end; a recent one has a button to remove
/// it, and the heading has one for all of them.
final class SearchMemoryLists extends StatefulWidget {
  /// Lists what [memory] holds; [onRun] puts a query in the box.
  const new({
    required this.memory,
    required this.onRun,
    required this.query,
    required this.searchable,
    super.key,
  });

  /// The saved and the recent searches.
  final SearchMemory memory;

  /// Runs the query of a row.
  final ValueChanged<String> onRun;

  /// The box's text, trimmed.
  final String query;

  /// Whether [query] is one that can run.
  final bool searchable;

  @override
  State<SearchMemoryLists> createState() => _SearchMemoryListsState();
}

final class _SearchMemoryListsState extends State<SearchMemoryLists> {
  @override
  void initState() {
    super.initState();
    // Read again each time the lists come on screen: a sync may have
    // brought other saved searches since they were last shown.
    unawaited(widget.memory.load());
  }

  @override
  void didUpdateWidget(covariant SearchMemoryLists oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query.isEmpty && oldWidget.query.isNotEmpty) {
      unawaited(widget.memory.load());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.memory,
      builder: (context, _) {
        final memory = widget.memory;
        if (widget.query.isNotEmpty || memory.isEmpty) {
          return SearchHint(query: widget.query, searchable: widget.searchable);
        }
        final saved = memory.saved;
        return ListView(
          key: const Key('search-memory'),
          children: [
            if (saved.isNotEmpty) ...[
              _Heading(title: AppStrings.searchSavedTitle),
              for (final (at, search) in saved.indexed)
                _SavedRow(
                  search: search,
                  first: at == 0,
                  memory: memory,
                  onRun: widget.onRun,
                ),
            ],
            if (memory.recent.isNotEmpty) ...[
              _Heading(
                title: AppStrings.searchRecentTitle,
                action: TextButton(
                  key: const Key('search-recent-clear'),
                  onPressed: memory.clearRecent,
                  child: Text(AppStrings.actionClear),
                ),
              ),
              for (final text in memory.recent)
                _RecentRow(text: text, memory: memory, onRun: widget.onRun),
            ],
          ],
        );
      },
    );
  }
}

final class _Heading extends StatelessWidget {
  const new({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// One row of a list: [icon], the [title] on one line, the [subtitle] under
/// it, and [trailing] at its end.
final class _Row extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.onTap,
    required this.trailing,
    this.subtitle,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    return ListTile(
      dense: pointerDense(Theme.of(context)),
      leading: Icon(icon),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: subtitle == null
          ? null
          : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

final class _RecentRow extends StatelessWidget {
  const new({required this.text, required this.memory, required this.onRun});

  final String text;
  final SearchMemory memory;
  final ValueChanged<String> onRun;

  @override
  Widget build(BuildContext context) {
    return _Row(
      key: Key('search-recent-$text'),
      icon: Icons.history,
      title: text,
      onTap: () => onRun(text),
      trailing: IconButton(
        key: Key('search-recent-remove-$text'),
        tooltip: AppStrings.searchRemoveRecent,
        icon: const Icon(Icons.close),
        visualDensity: VisualDensity.compact,
        onPressed: () => memory.removeRecent(text),
      ),
    );
  }
}

/// What a saved search's menu offers.
enum _SavedChoice { rename, top, remove }

final class _SavedRow extends StatelessWidget {
  const new({
    required this.search,
    required this.first,
    required this.memory,
    required this.onRun,
  });

  final SavedSearch search;
  final bool first;
  final SearchMemory memory;
  final ValueChanged<String> onRun;

  Future<void> _choose(BuildContext context, _SavedChoice choice) async {
    switch (choice) {
      case _SavedChoice.rename:
        final name = await showNameDialog(
          context,
          title: AppStrings.actionRename,
          initial: search.name,
        );
        if (name != null) memory.rename(search.query, name);
      case _SavedChoice.top:
        memory.moveToTop(search.query);
      case _SavedChoice.remove:
        memory.removeSaved(search.query);
    }
  }

  PopupMenuItem<_SavedChoice> _item(
    BuildContext context,
    _SavedChoice choice,
    String key,
    IconData icon,
    String label, {
    bool enabled = true,
  }) => menuItem<_SavedChoice>(
    context,
    key: Key('search-saved-$key'),
    value: choice,
    enabled: enabled,
    child: MenuRow(icon: icon, label: label),
  );

  @override
  Widget build(BuildContext context) {
    return _Row(
      key: Key('search-saved-${search.query}'),
      icon: Icons.bookmark,
      title: search.label,
      subtitle: search.name.isEmpty ? null : search.query,
      onTap: () => onRun(search.query),
      trailing: PopupMenuButton<_SavedChoice>(
        key: Key('search-saved-menu-${search.query}'),
        onSelected: (choice) => unawaited(_choose(context, choice)),
        itemBuilder: (context) => [
          _item(
            context,
            _SavedChoice.rename,
            'rename',
            Icons.edit_outlined,
            AppStrings.actionRename,
          ),
          _item(
            context,
            _SavedChoice.top,
            'top',
            Icons.vertical_align_top,
            AppStrings.searchSavedMoveToTop,
            enabled: !first,
          ),
          _item(
            context,
            _SavedChoice.remove,
            'remove',
            Icons.bookmark_remove_outlined,
            AppStrings.searchUnsaveQuery,
          ),
        ],
      ),
    );
  }
}
